#!/usr/bin/env python3
"""Regression: INIT leaf expectations must use receipt image depth N, not PILOT7 default."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.explicit_init import (  # noqa: E402
    expected_init_p_leaves,
    expected_init_s_leaves,
    word_depth,
)
from fpga.p_storage.verify_ooc_datapath import expected_weight_leaves  # noqa: E402


class InitLeafDepthRegression(unittest.TestCase):
    def test_init_p_p8_n2048(self) -> None:
        dw = word_depth(2048, 8)
        self.assertEqual(expected_init_p_leaves(8, dw), 64)
        self.assertEqual(expected_weight_leaves("init_p", 8, 2048), 64)

    def test_init_p_p8_n16384(self) -> None:
        dw = word_depth(16384, 8)
        self.assertEqual(expected_init_p_leaves(8, dw), 512)
        self.assertEqual(expected_weight_leaves("init_p", 8, 16384), 512)

    def test_init_s_p8_n16384(self) -> None:
        dw = word_depth(16384, 8)
        self.assertEqual(expected_init_s_leaves(8, dw), 512)
        self.assertEqual(expected_weight_leaves("init_s", 8, 16384), 512)

    def test_init_p_p64_n16384(self) -> None:
        dw = word_depth(16384, 64)
        self.assertEqual(expected_init_p_leaves(64, dw), 512)
        self.assertEqual(expected_weight_leaves("init_p", 64, 16384), 512)

    def test_init_p_p8_n32768(self) -> None:
        dw = word_depth(32768, 8)
        self.assertEqual(expected_init_p_leaves(8, dw), 1024)
        self.assertEqual(expected_weight_leaves("init_p", 8, 32768), 1024)

    def test_init_s_p8_n32768(self) -> None:
        dw = word_depth(32768, 8)
        self.assertEqual(expected_init_s_leaves(8, dw), 1024)
        self.assertEqual(expected_weight_leaves("init_s", 8, 32768), 1024)


if __name__ == "__main__":
    unittest.main()