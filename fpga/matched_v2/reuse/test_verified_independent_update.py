#!/usr/bin/env python3
"""Verified independent update — unit tests (no full P&R required)."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.decode_words import trit_mismatch_words
from fpga.matched_v2.reuse.ram_post_route import (
    read_op_words_bram,
    yosys_bram_init_params_from_words,
    _ival_inv_18,
    _ival_pack_18,
)
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir

ROOT = Path(__file__).resolve().parents[3]


class TritMismatchPackedTests(unittest.TestCase):
    def test_single_lane_flip_detected_packed_not_flat(self) -> None:
        from fpga.p_storage.layout import trit_at_packed_word, trit_at_word, word_depth

        p = 8
        depth = word_depth(16384, p)
        words_a = [0] * depth
        words_b = [0] * depth
        words_b[0] = 4  # lane 1 only: code 1 in bits 3:2
        self.assertEqual(trit_at_packed_word(words_a, p, 0, 1), 0)
        self.assertEqual(trit_at_packed_word(words_b, p, 0, 1), 1)
        flat_wrong = 0
        for addr in range(depth):
            for lane in range(p):
                if trit_at_word(words_a, p, addr, lane) != trit_at_word(words_b, p, addr, lane):
                    flat_wrong += 1
        self.assertEqual(flat_wrong, 0, "flat stream accessor misses packed lane edits")
        self.assertEqual(trit_mismatch_words(words_a, words_b, p=p, depth=depth), 1)

    def test_length_assertions(self) -> None:
        with self.assertRaises(ValueError):
            trit_mismatch_words([0], [0, 0], p=8, depth=1)


class PackedWordLayoutTests(unittest.TestCase):
    def test_coeffs_from_packed_words_matches_pack_words(self) -> None:
        from fpga.p_storage.layout import (
            coeffs_from_packed_words,
            pack_words,
            trit_at_packed_word,
            trit_at_word,
        )

        p = 8
        trits = [(i * 3 + j) % 3 for i in range(200) for j in range(3)][:16384]
        words = pack_words(trits, p)
        coeffs = coeffs_from_packed_words(words, p, len(trits))
        for addr in range(len(words)):
            for lane in range(p):
                idx = addr * p + lane
                if idx >= len(trits):
                    break
                self.assertEqual(trit_at_word(coeffs, p, addr, lane), trits[idx])
                self.assertEqual(trit_at_packed_word(words, p, addr, lane), trits[idx])


class VerifiedUpdateBramTests(unittest.TestCase):
    def test_ival_pack_inv_roundtrip(self) -> None:
        for sample in (0, 1, 0xABCD, (1 << 16) - 1, (1 << 18) - 1):
            packed = _ival_pack_18(sample)
            self.assertEqual(_ival_inv_18(packed), sample & ((1 << 18) - 1))

    def test_bram_yosys_init_roundtrip_words(self) -> None:
        from fpga.matched_v2.reuse.bram_yosys_init import yosys_bram_init_params_from_words

        p = 8
        depth = 64
        words = [(w * 17 + 3) & 0xFFFF for w in range(depth)]
        try:
            params = yosys_bram_init_params_from_words(words, p=p)
        except FileNotFoundError:
            self.skipTest("yosys not installed")
        doc = {
            "modules": {
                "top": {
                    "cells": {
                        "u.u_store.mem": {
                            "type": "RAMB36E1",
                            "parameters": params,
                        }
                    }
                }
            }
        }
        back = read_op_words_bram(doc, depth_words=depth, p=p)
        self.assertEqual(back, words)


class VerifiedUpdateIntegration(unittest.TestCase):
    def test_lutram_bound_parent_if_present(self) -> None:
        parent = bound_t16_attempt_dir("lutram", p=8, seed=7)
        if not (parent / "routed.json").is_file():
            self.skipTest("bound lutram parent route not in workspace")
        from fpga.matched_v2.reuse.run_verified_independent_update import run_case

        work = ROOT / "results/matched_v2/reuse/verified_update_work_test"
        rep = run_case(
            family="lutram",
            p=8,
            seed=7,
            bootstrap_parent=False,
            run_rebuild_timing=False,
            work=work / "lutram_smoke",
        )
        self.assertTrue(rep["overall_pass"], rep)


if __name__ == "__main__":
    unittest.main()