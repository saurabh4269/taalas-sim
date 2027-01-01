#!/usr/bin/env python3
"""Unit tests for EXT2 INIT patching (no EDA required)."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.content_patch import patch_routed_json
from fpga.matched_v2.reuse.eligibility import eligibility_for_family
from fpga.matched_v2.reuse.fasm_patch import patch_fasm_lines
from fpga.matched_v2.reuse.fasm_mechanism import strip_content_fasm_features
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed, read_op_words_init_p
from fpga.matched_v2.reuse.structural import structural_fingerprint

ROOT = Path(__file__).resolve().parents[3]
FIXTURES = Path(__file__).resolve().parent / "fixtures"


def _load(name: str) -> dict:
    return json.loads((FIXTURES / name).read_text())


class Ext2ReuseTests(unittest.TestCase):
    def test_structural_match_ignores_init(self) -> None:
        a = _load("lut_pair_source.json")
        b = _load("lut_pair_donor.json")
        self.assertEqual(structural_fingerprint(a), structural_fingerprint(b))

    def test_init_patch_updates_content_only(self) -> None:
        src = _load("lut_pair_source.json")
        don = _load("lut_pair_donor.json")
        patched, rep = patch_routed_json(src, don, family="init_p")
        self.assertEqual(rep["patched_cells"], 1)
        init_a = src["modules"]["top"]["cells"]["u_p0_g0"]["parameters"]["INIT"]
        init_b = don["modules"]["top"]["cells"]["u_p0_g0"]["parameters"]["INIT"]
        init_p = patched["modules"]["top"]["cells"]["u_p0_g0"]["parameters"]["INIT"]
        self.assertNotEqual(init_a, init_b)
        self.assertEqual(init_p, init_b)
        self.assertEqual(structural_fingerprint(src), structural_fingerprint(patched))

    def test_logic_family_not_eligible(self) -> None:
        elig = eligibility_for_family("logic")
        self.assertFalse(elig.eligible_for_init_patch())

    def test_topology_mismatch_rejects_patch(self) -> None:
        src = _load("lut_pair_source.json")
        don = _load("lut_topology_donor.json")
        with self.assertRaises(ValueError):
            patch_routed_json(src, don, family="init_p")

    def test_strip_nextpnr_clut_init_line(self) -> None:
        line = (
            "CLBLM_R_X53Y141.SLICEM_X0.CLUT.INIT[63:0] = "
            "64'b0001100000100010110001100110001111000010000010010011000100010100"
        )
        self.assertEqual(strip_content_fasm_features(line), "")
        keep = "CLBLM_R_X53Y141.SLICEM_X0.AOUTMUX.O5"
        self.assertIn("AOUTMUX", strip_content_fasm_features(keep))

    def test_patched_hardware_lut6_split_init(self) -> None:
        doc = {
            "modules": {
                "top": {
                    "cells": {
                        "u_unit.u_p0_g0$LUT6": {
                            "type": "SLICE_LUTX",
                            "parameters": {"INIT": "0" * 32},
                        },
                        "u_unit.u_p0_g0$LUT5": {
                            "type": "SLICE_LUTX",
                            "parameters": {"INIT": "1" * 32},
                        },
                    }
                }
            }
        }
        lo = int("0" * 32, 2)
        hi = int("1" * 32, 2)
        merged = (lo << 32) | hi
        words = read_op_words_init_p(doc, p=1, depth_words=1)
        self.assertEqual(len(words), 1)
        from fpga.init_decode import decode_lut_init

        self.assertEqual(words[0] & 3, decode_lut_init(merged)[0] & 3)

    def test_fasm_line_patch(self) -> None:
        lines = [
            "SLICE_X0Y0.SLICEL.SLICE_LUTA CELLTYPE=LUT6 INIT[63:0]=64'h0000000000000001",
        ]
        site_map = {
            "SLICE_X0Y0.SLICEL.SLICE_LUTA": {"INIT[63:0]": "64'h00000000000000ff"},
        }
        out, n = patch_fasm_lines(lines, site_map)
        self.assertGreaterEqual(n, 1)
        self.assertIn("000000ff", out[0].lower())


    def test_lutram_post_route_fixture_p8(self) -> None:
        base = ROOT / "results/matched_v2/reuse/eda_runs_wp03/lutram/PR16_OP_lutram_P8__seed7/ext2_pr16_lutram_s7"
        if not (base / "routed.json").is_file():
            self.skipTest("P8 lutram EDA fixture not in checkout")
        routed = base / "routed.json"
        hex_path = base / "gen/weight_words_P8.hex"
        want = [int(l, 16) for l in hex_path.read_text().splitlines() if l.strip()]
        rep = read_op_words_from_patched_routed(
            routed, family="lutram", p=8, depth_words=2048
        )
        self.assertTrue(rep.get("ok"))
        got = rep.get("words") or []
        self.assertEqual(len(got), 2048)
        self.assertEqual(got, want)

    def test_bram_donor_init_witness_p8(self) -> None:
        base = ROOT / "results/matched_v2/reuse/eda_runs_wp03/bram/PR16_OP_bram_P8__seed7/ext2_pr16_bram_s7"
        if not (base / "routed.json").is_file():
            self.skipTest("P8 bram EDA fixture not in checkout")
        routed = base / "routed.json"
        gen = base / "gen"
        rep = read_op_words_from_patched_routed(
            routed,
            family="bram",
            p=8,
            depth_words=2048,
            gen_dir=gen,
            donor_routed=routed,
        )
        self.assertTrue(rep.get("ok"), rep)
        want = [int(l, 16) for l in (gen / "weight_words_P8.hex").read_text().splitlines() if l.strip()]
        self.assertEqual((rep.get("words") or [])[:2048], want)

    def test_prjxray_fasm_coefficient_patch_init_p_p8(self) -> None:
        from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients

        t16 = ROOT / "results/matched_v2/reuse/eda_runs_wp03/init_p/T16_OP_init_p_P8__seed7/ext2_t16_init_p_s7"
        pr16 = ROOT / "results/matched_v2/reuse/eda_runs_wp03/init_p/PR16_OP_init_p_P8__seed7/ext2_pr16_init_p_s7"
        if not (t16 / "routed.fasm").is_file():
            self.skipTest("P8 init_p FASM fixture not in checkout")
        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "patched.fasm"
            rep = patch_parent_fasm_from_donor_coefficients(t16 / "routed.fasm", pr16 / "routed.fasm", out)
            self.assertGreater(rep["keys_requiring_edit"], 0)
            self.assertGreater(rep["patched_init_feature_writes"], 0)
            self.assertTrue(rep["pr16_coefficient_readback_ok"])

    def test_patched_scoreboard_lutram_bram_p8(self) -> None:
        from fpga.matched_v2.reuse.reviewer_verify import verify_scoreboard_on_patched_hardware
        from fpga.matched_v2.reuse.content_patch import patch_file

        for family in ("lutram", "bram"):
            with self.subTest(family=family):
                t16 = ROOT / f"results/matched_v2/reuse/eda_runs_wp03/{family}/T16_OP_{family}_P8__seed7/ext2_t16_{family}_s7"
                pr16 = ROOT / f"results/matched_v2/reuse/eda_runs_wp03/{family}/PR16_OP_{family}_P8__seed7/ext2_pr16_{family}_s7"
                if not (t16 / "routed.json").is_file():
                    self.skipTest(f"{family} T16 fixture missing")
                with tempfile.TemporaryDirectory() as td:
                    patched = Path(td) / "patched.json"
                    patch_file(
                        t16 / "routed.json",
                        pr16 / "routed.json",
                        patched,
                        family=family,
                        source_netlist=t16 / "netlist.json",
                        donor_netlist=pr16 / "netlist.json",
                    )
                    meta = json.loads((pr16 / "cell_meta.json").read_text())
                    depth = int(meta["depth_words"])
                    p = int(meta["p"])
                    sb = verify_scoreboard_on_patched_hardware(
                        patched_routed=patched,
                        donor_image="PR16",
                        family=family,
                        p=p,
                        depth_words=depth,
                        gen_dir=pr16 / "gen",
                        donor_routed=pr16 / "routed.json",
                    )
                    self.assertFalse(sb.get("simulate_blocked"), sb)
                    if family == "bram":
                        self.assertFalse(sb.get("ok"), sb)
                        self.assertIn("donor gen hex", (sb.get("functional_block_reason") or "").lower())
                    else:
                        self.assertTrue(sb.get("ok"), sb)

    def test_legacy_vs_template_committed_lutram_ok(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/legacy_vs_template_update.json"
        if not path.is_file():
            self.skipTest("legacy_vs_template receipt not in checkout")
        doc = json.loads(path.read_text())
        self.assertEqual(doc.get("schema"), "matched_v2_legacy_vs_template_v1")
        for row in doc.get("rows", []):
            if row.get("status") != "ok":
                continue
            self.assertTrue(row.get("equivalent_verified_outputs"))
            self.assertTrue(row["legacy_update"].get("physical_ok"))
            self.assertTrue(row["template_update"].get("coefficient_map_matches_legacy"))


if __name__ == "__main__":
    unittest.main()