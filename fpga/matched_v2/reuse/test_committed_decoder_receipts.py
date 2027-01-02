#!/usr/bin/env python3
"""Import stack for EXT2 decode receipts; rerun decoder self-checks against committed rows."""

from __future__ import annotations

import importlib
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
COMMITTED = ROOT / "results/matched_v2/reuse/committed"

# Modules named in committed receipts (main@0fb8717e lacks this tree).
DECODER_STACK = (
    "fpga.matched_v2.reuse.bram_fasm_decode",
    "fpga.matched_v2.reuse.bram_yosys_init",
    "fpga.matched_v2.reuse.bram_prjxray_map",
    "fpga.matched_v2.reuse.lut_fasm_decode",
    "fpga.matched_v2.reuse.fasm_physical_decode",
    "fpga.matched_v2.reuse.fasm_coefficient",
    "fpga.matched_v2.reuse.init_p_lut_pin_perm",
    "fpga.matched_v2.reuse.init_p_prjxray_calib",
    "fpga.matched_v2.reuse.ram_post_route",
    "fpga.matched_v2.reuse.verified_update_template",
    "fpga.matched_v2.reuse.patched_implementation_reconstruct",
)


class DecoderStackImportTests(unittest.TestCase):
    def test_decoder_modules_import(self) -> None:
        for mod in DECODER_STACK:
            with self.subTest(module=mod):
                importlib.import_module(mod)


class CommittedVerifiedDecoderRerunTests(unittest.TestCase):
    def test_rerun_template_selfcheck_against_committed_rows(self) -> None:
        path = COMMITTED / "verified_independent_update.json"
        if not path.is_file():
            self.skipTest("verified_independent_update.json not committed")
        doc = json.loads(path.read_text())
        rows = doc.get("rows") or []
        if not rows:
            self.skipTest("no rows in verified receipt")

        from fpga.matched_v2.reuse.bram_fasm_decode import (
            calibrate_bram_yosys_perms,
            template_selfcheck_mismatches,
        )
        from fpga.matched_v2.reuse.verified_update_template import load_template

        ran = 0
        for row in rows:
            fam = row.get("family")
            steps = row.get("steps") or {}
            tpl_step = steps.get("template_mapping") or {}
            tpl_path = tpl_step.get("path")
            sc = steps.get("template_fasm_decoder_selfcheck")
            if fam != "bram" or not sc or not tpl_path:
                continue
            tpl_file = Path(tpl_path)
            parent_run = (steps.get("template_route") or {}).get("parent_run")
            if not tpl_file.is_file() or not parent_run:
                continue
            parent = Path(parent_run)
            if not (parent / "routed.fasm").is_file():
                continue
            tpl = load_template(tpl_file)
            cal = calibrate_bram_yosys_perms(parent, tpl["entries"])
            mm, _ = template_selfcheck_mismatches(parent, tpl["entries"], calibration=cal)
            self.assertEqual(
                mm,
                int(sc.get("trit_mismatch_16384") or 0),
                f"bram P{row.get('p')}: selfcheck mismatch count drift vs receipt",
            )
            ran += 1
        if ran == 0:
            self.skipTest("no bram rows with on-disk parent+template for selfcheck rerun")


if __name__ == "__main__":
    unittest.main()