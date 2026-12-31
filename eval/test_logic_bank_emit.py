#!/usr/bin/env python3
"""Unit tests for banked LOGIC ROM emission (ADR-103)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.explicit_init import (  # noqa: E402
    LOGIC_BANK_MAX_DEPTH,
    _logic_bank_plan,
    emit_logic_inferred_sv,
    write_logic_bank_hex_files,
)
from fpga.p_storage.layout import pack_words, word_depth  # noqa: E402


class LogicBankEmitTest(unittest.TestCase):
    def test_bank_plan_t32_p8(self) -> None:
        dw = word_depth(32768, 8)
        self.assertEqual(dw, 4096)
        bank_depth, n_banks, _ = _logic_bank_plan(dw)
        self.assertEqual(bank_depth, LOGIC_BANK_MAX_DEPTH)
        self.assertGreater(n_banks, 1)

    def test_t32_p64_uses_readmemh_not_case_rom(self) -> None:
        text = emit_logic_inferred_sv([0] * 32768, 64, 32768)
        self.assertIn("readmemh", text)
        self.assertIn('rom_style = "logic"', text)
        self.assertNotIn("unique case (word_addr)", text)

    def test_t32_p16_banked_two_banks(self) -> None:
        text = emit_logic_inferred_sv([0] * 32768, 16, 32768)
        self.assertIn("BANKS = 2", text)
        self.assertIn("readmemh", text)

    def test_bank_hex_files(self) -> None:
        words = list(range(3000))
        tmp = ROOT / "runs" / "test_logic_bank"
        write_logic_bank_hex_files(words, 8, tmp)
        self.assertTrue((tmp / "weight_words_P8_logic_bank0.hex").is_file())
        self.assertTrue((tmp / "weight_words_P8_logic_bank2.hex").is_file())


if __name__ == "__main__":
    unittest.main()