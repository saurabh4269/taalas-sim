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
from fpga.matched_v2.reuse.patched_hardware import read_op_words_init_p
from fpga.matched_v2.reuse.structural import structural_fingerprint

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


if __name__ == "__main__":
    unittest.main()