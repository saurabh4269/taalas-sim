#!/usr/bin/env python3
"""Scoreboard protocol failures (ERROR/FATAL) must not pass as success."""

from __future__ import annotations

import unittest

from eval.matched_v2.oracle.checkpoint import load_b2_q  # noqa: E402
from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: E402
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


class ScoreboardProtocolTests(unittest.TestCase):
    def test_fatal_mocked_response_not_ok(self) -> None:
        p = 8
        txs = list(iter_op_transactions(load_b2_q(ROOT / "model" / "checkpoint"), p))[:1]
        sb = Scoreboard(p=p)
        sb.expect_stream(txs)
        sb.accept_request(txs[0], (1,))
        sb.observe_response(
            DutResponse(tag=txs[0].tag, trit_word=txs[0].trit_word, activation=(1,), fatal=True)
        )
        sb.drain_complete()
        self.assertFalse(sb.ok)


if __name__ == "__main__":
    unittest.main()