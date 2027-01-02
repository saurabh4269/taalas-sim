#!/usr/bin/env python3
"""Regression tests for non-circular independent physical verified update."""

from __future__ import annotations

import unittest

from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_primitive_from_fasm
from fpga.matched_v2.reuse.independent_map_audit import (
    load_verified_p64_adjudicated_bram_map,
    pass_path_bram_calibration,
)
from fpga.matched_v2.reuse.run_independent_physical_verified_update import COMMITTED


class IndependentPhysicalUpdateTests(unittest.TestCase):
    def test_committed_adjudicated_map_sha256(self) -> None:
        if not (COMMITTED / "p64_adjudicated_bram_map.json").is_file():
            self.skipTest("adjudicated map not committed")
        doc = load_verified_p64_adjudicated_bram_map(COMMITTED)
        self.assertEqual(doc.get("schema"), "p64_adjudicated_bram_map_v1")
        self.assertTrue(str(doc.get("arbiter_verdict", "")).startswith("learned"))
        self.assertGreaterEqual(len(doc.get("perms") or {}), 1)

    def test_pass_path_uses_pinned_perms_at_p64(self) -> None:
        learned = {
            "perms": {
                "BRAM_R_X1Y1:INIT_00": {
                    "perm": [9],
                    "fasm_row": 0,
                    "seg_start": 0,
                    "parity": False,
                }
            }
        }
        adj = {
            "sha256": "a" * 64,
            "arbiter_verdict": "learned_greedy_subseq",
            "perms": {"BRAM_R_X1Y1:INIT_00": {"perm": [0]}},
        }
        cal, src = pass_path_bram_calibration(
            adjudicated_map=adj, learned_parent_cal=learned, p=64
        )
        self.assertEqual(cal["perms"]["BRAM_R_X1Y1:INIT_00"]["perm"], [0])
        self.assertIn("p64_adjudicated_bram_map_v1", src)

    def test_primitive_bram_decode_without_calibration(self) -> None:
        tile = "BRAM_L_X1Y1"
        pmap = {
            f"{tile}.RAMB18_Y0.INIT_00": "256'b1" + "0" * 255,
        }
        from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
        import tempfile
        from pathlib import Path

        with tempfile.NamedTemporaryFile("w", suffix=".fasm", delete=False) as tmp:
            for k, v in pmap.items():
                tmp.write(f"{k} = {v}\n")
            path = Path(tmp.name)
        try:
            words = read_op_words_bram_primitive_from_fasm(
                path,
                parent_doc=None,
                depth_words=4,
                p=8,
                tile=tile,
            )
            self.assertEqual(len(words), 4)
        finally:
            path.unlink(missing_ok=True)
        _ = coefficient_map_from_fasm  # import used indirectly via read path


if __name__ == "__main__":
    unittest.main()