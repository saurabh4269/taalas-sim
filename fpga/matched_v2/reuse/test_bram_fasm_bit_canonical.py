#!/usr/bin/env python3
from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.bram_fasm_bit_canonical import (
    _ones_from_ranged_assignment,
    audit_bram_tiles_bit_level,
    compare_bram_init_one_sets,
    reconstruct_full_init_fasm,
)


class BramFasmBitCanonicalTests(unittest.TestCase):
    def test_sparse_range_matches_full_width(self) -> None:
        tile = "BRAM_R_X1Y1"
        full_lhs = f"{tile}.RAMB18_Y1.INIT_00[255:0]"
        sparse_lhs = f"{tile}.RAMB18_Y1.INIT_00[249:0]"
        lit = "250'b" + "0" * 200 + "1" + "0" * 49
        full_ones = _ones_from_ranged_assignment(full_lhs, lit)
        sparse_ones = _ones_from_ranged_assignment(sparse_lhs, lit[: len(lit)])
        self.assertEqual(full_ones, sparse_ones)

    def test_reconstruct_zero_fills_missing_rows(self) -> None:
        tile = "BRAM_R_X1Y2"
        ones = {(tile, "RAMB18_Y0", "INIT_00", 3)}
        bases = {(tile, "RAMB18_Y0", "INIT_00"), (tile, "RAMB18_Y0", "INIT_01")}
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "r.fasm"
            reconstruct_full_init_fasm(ones=ones, required_bases=bases, dest=path)
            text = path.read_text()
            self.assertIn("INIT_00", text)
            self.assertIn("INIT_01", text)
            self.assertIn("256'b", text)

    def test_compare_empty_diff(self) -> None:
        s = {("T", "RAMB18_Y0", "INIT_00", 1)}
        cmp = compare_bram_init_one_sets(s, set(s))
        self.assertEqual(cmp["bit_level_diff_total"], 0)

    def test_prjxray_single_bit_lhs_no_value(self) -> None:
        lhs = "BRAM_R_X1Y1.RAMB18_Y1.INIT_0C[102]"
        ones = _ones_from_ranged_assignment(lhs, "")
        self.assertEqual(ones, {("BRAM_R_X1Y1", "RAMB18_Y1", "INIT_0C", 102)})


if __name__ == "__main__":
    unittest.main()