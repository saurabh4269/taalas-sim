#!/usr/bin/env python3
"""Light tests for patched implementation sim (no full EDA)."""

from __future__ import annotations

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

from eval.matched_v2.oracle.checkpoint import load_b2_q
from eval.matched_v2.oracle.streams import pack_op_words
from fpga.matched_v2.reuse.patched_implementation_reconstruct import probe_fasm2bels
from fpga.matched_v2.reuse.run_patched_implementation_sim import _scoreboard_only


class PatchedImplementationSimTests(unittest.TestCase):
    def test_fasm2bels_probe_shape(self) -> None:
        rep = probe_fasm2bels()
        self.assertIn("available", rep)
        self.assertIn("label", rep)

    def test_scoreboard_mismatch_on_wrong_words(self) -> None:
        p = 8
        words = pack_op_words(load_b2_q(ROOT / "model" / "checkpoint"), p)
        bad = [w ^ 1 for w in words]
        good = _scoreboard_only(p=p, words=words, n_txn=32)
        bad_rep = _scoreboard_only(p=p, words=bad, n_txn=32)
        self.assertTrue(good["ok"])
        self.assertFalse(bad_rep["ok"])


if __name__ == "__main__":
    unittest.main()