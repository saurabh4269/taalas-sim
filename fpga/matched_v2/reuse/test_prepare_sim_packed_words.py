#!/usr/bin/env python3
"""INIT-S/INIT-P cosim dirs reject illegal packed lane codes before leaf emit."""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

from fpga.matched_v2.reuse.run_patched_implementation_sim import (  # noqa: E402
    _prepare_sim_dir,
    _validate_packed_storage_words,
)


class PackedWordValidationTests(unittest.TestCase):
    def test_illegal_code_three_rejected(self) -> None:
        words = [0, 3]  # lane0 code 3 at addr 1
        with self.assertRaises(ValueError) as ctx:
            _validate_packed_storage_words(words, p=1)
        self.assertIn("illegal code 3", str(ctx.exception))

    def test_prepare_init_s_emits_rtl_for_legal_words(self) -> None:
        gen = ROOT / "runs/cosim_smoke_init/init_s_P8/gen"
        if not (gen / "weight_words.hex").is_file():
            self.skipTest("smoke gen dir missing; run cosim smoke first")
        from fpga.matched_v2.reuse.decode_words import load_words_hex

        words = load_words_hex(gen / "weight_words.hex")
        with tempfile.TemporaryDirectory(dir=ROOT / "runs") as td:
            sim = Path(td) / "sim"
            _prepare_sim_dir(
                storage_words=words,
                sim_dir=sim,
                family="init_s",
                p=8,
                meta_template=gen,
            )
            self.assertTrue((sim / "weight_init_s_P8.sv").is_file())


if __name__ == "__main__":
    unittest.main()