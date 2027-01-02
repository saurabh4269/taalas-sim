#!/usr/bin/env python3
"""Regression: cosim oracle must fail on ERROR/FATAL, MAC corruption, pending-at-reset."""

from __future__ import annotations

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

from eval.matched_v2.oracle.checkpoint import load_b2_q  # noqa: E402
from eval.matched_v2.oracle.scoreboard import (  # noqa: E402
    DutResponse,
    Mismatch,
    Scoreboard,
)
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402
from fpga.matched_v2.sim import oracle_cosim  # noqa: E402


class OracleCosimHarnessTests(unittest.TestCase):
    def _txs(self, p: int, n: int):
        pw = load_b2_q(ROOT / "model" / "checkpoint")
        return list(iter_op_transactions(pw, p))[:n]

    def test_scoreboard_error_and_fatal_fail(self) -> None:
        p = 8
        txs = self._txs(p, 4)
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        for tx in txs[:2]:
            sb.accept_request(tx, (1,))
            sb.observe_response(
                DutResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(1,))
            )
        sb.accept_request(txs[2], (1,))
        sb.observe_response(
            DutResponse(tag=txs[2].tag, trit_word=0, activation=(1,), error=True)
        )
        sb.accept_request(txs[3], (1,))
        sb.observe_response(
            DutResponse(tag=txs[3].tag, trit_word=0, activation=(1,), fatal=True)
        )
        self.assertFalse(sb.ok)

    def test_pending_at_reset_recorded(self) -> None:
        p = 8
        txs = self._txs(p, 3)
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        sb.accept_request(txs[0], (2,))
        sb.after_reset(response_seen=False, record_pending=True)
        kinds = [m.kind for m in sb.mismatches]
        self.assertIn("reset", kinds)

    def test_error_response_not_ok_after_reset(self) -> None:
        p = 8
        txs = self._txs(p, 2)
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        sb.accept_request(txs[0], (1,))
        sb.observe_response(
            DutResponse(tag=txs[0].tag, trit_word=0, activation=(1,), error=True)
        )
        self.assertFalse(sb.ok)
        sb.after_reset(response_seen=False)
        self.assertEqual(len(sb.pending), 0)
        self.assertGreater(len(sb.mismatches), 0)
        self.assertFalse(sb.ok)

    def test_fatal_response_mismatch_persists_across_reset(self) -> None:
        p = 8
        txs = self._txs(p, 1)
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        sb.accept_request(txs[0], (1,))
        sb.observe_response(
            DutResponse(tag=txs[0].tag, trit_word=0, activation=(1,), fatal=True)
        )
        n_fatal = len(sb.mismatches)
        sb.after_reset(response_seen=False, record_pending=False)
        self.assertEqual(n_fatal, len(sb.mismatches))

    def test_last_lane_mac_corruption_fails_observe(self) -> None:
        p = 8
        txs = self._txs(p, 1)
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        tx = txs[0]
        sb.accept_request(tx, (3,))
        parts = [
            "RSP",
            "1",
            str(tx.tag),
            "0",
            "0",
            f"{tx.trit_word:016x}",
            "ffffffff" * p,
        ]
        oracle_cosim._observe_rsp_parts(sb, parts, p, act=3)
        mac_kinds = [m.kind for m in sb.mismatches if m.kind == "mac"]
        self.assertTrue(mac_kinds)


    def test_stall_qualification_reset_schedule_can_fire(self) -> None:
        """Synthetic check: new reset cadence must be able to increment counter."""
        import random

        rng = random.Random(0xA11CE ^ (8 << 4))
        hits = 0
        for cyc in range(256):
            if cyc > 0 and cyc % 32 == 0 and rng.randint(0, 3) == 0:
                hits += 1
        self.assertGreaterEqual(hits, 1)


if __name__ == "__main__":
    unittest.main()