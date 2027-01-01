#!/usr/bin/env python3
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fpga.matched_v2.reuse.init_p_prjxray_calib import (
    bel_to_fasm_init_lhs,
    discover_global_perm,
    extract_init_p_template_bel,
    lhs_for_cell_bel,
)

_FAKE_SITE_INDEX = {
    "SLICE_X10Y20": ("CLBLM_R_X10Y20", "SLICEM_X0"),
    "SLICE_X3Y4": ("CLBLM_L_X3Y4", "SLICEL_X1"),
}


class InitPPrjxrayCalibTest(unittest.TestCase):
    def test_bel_to_lhs_and_template(self) -> None:
        fasm_map = {
            "CLBLM_R_X10Y20.SLICEM_X0.ALUT.INIT[63:0]": "64'h00000000000000aa",
            "CLBLM_R_X10Y20.SLICEM_X0.A5LUT.INIT[63:0]": "64'h00000000000000bb",
        }
        bel = "SLICE_X10Y20/A6LUT"
        lhs = lhs_for_cell_bel(
            bel=bel,
            parent_fasm_map=fasm_map,
            site_index=_FAKE_SITE_INDEX,
        )
        self.assertEqual(lhs, "CLBLM_R_X10Y20.SLICEM_X0.ALUT.INIT[63:0]")

        doc = {
            "modules": {
                "top": {
                    "cells": {
                        "u_unit.g_init_p.u_store.u.u_p0_g0$LUT6": {
                            "type": "SLICE_LUTX",
                            "parameters": {"INIT": "64'h00000000000000aa"},
                            "attributes": {"NEXTPNR_BEL": bel},
                        },
                        "u_unit.g_init_p.u_store.u.u_p0_g0$LUT5": {
                            "type": "SLICE_LUTX",
                            "parameters": {"INIT": "64'h00000000000000bb"},
                            "attributes": {"NEXTPNR_BEL": "SLICE_X10Y20/A5LUT"},
                        },
                    }
                }
            }
        }
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "routed.json").write_text(json.dumps(doc))
            fasm_lines = [
                "CLBLM_R_X10Y20.SLICEM_X0.ALUT.INIT[63:0] = 64'h00000000000000aa",
                "CLBLM_R_X10Y20.SLICEM_X0.A5LUT.INIT[63:0] = 64'h00000000000000bb",
            ]
            (root / "routed.fasm").write_text("\n".join(fasm_lines) + "\n")
            with patch(
                "fpga.matched_v2.reuse.init_p_prjxray_calib._load_tilegrid_site_index",
                return_value=_FAKE_SITE_INDEX,
            ):
                tpl = extract_init_p_template_bel(root)
            self.assertEqual(tpl["n_lhs_mapped"], 2)
            self.assertEqual(tpl["n_lhs_missing"], 0)

    def test_discover_identity_perm(self) -> None:
        pairs = [
            {"yosys_init": 0xA, "fasm_init": 0xA, "equal": True},
            {"yosys_init": 0xB, "fasm_init": 0xB, "equal": True},
        ]
        perm = discover_global_perm(pairs, width=8)
        self.assertIsNotNone(perm)
        self.assertTrue(perm["all_equal_without_perm"])

    def test_bel_to_fasm_lhs(self) -> None:
        lhs = bel_to_fasm_init_lhs("SLICE_X3Y4/B6LUT", site_index=_FAKE_SITE_INDEX)
        self.assertEqual(lhs, "CLBLM_L_X3Y4.SLICEL_X1.BLUT.INIT[63:0]")


if __name__ == "__main__":
    unittest.main()