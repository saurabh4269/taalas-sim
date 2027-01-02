"""Oracle scoreboard directed tests (simulated reference, WP01-only)."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.oracle.accumulate import SIGNED_A8_PROBE
from eval.matched_v2.oracle.checkpoint import load_wp01_projection
from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard
from eval.matched_v2.oracle.transactions import iter_op_transactions

ROOT = Path(__file__).resolve().parents[3]


@dataclass
class SBResult:
    name: str
    passed: bool
    label: str
    detail: str


def run_op_stream_directed(
    *, image: str, p: int, max_txns: int | None = None
) -> list[SBResult]:
    label = "simulated"
    pw = load_wp01_projection(image, ROOT / "model" / "checkpoint")
    txs = list(iter_op_transactions(pw, p))
    if max_txns is not None:
        txs = txs[:max_txns]
    results: list[SBResult] = []

    sb = Scoreboard(p=p)
    sb.expect_stream(txs)
    for tx in txs:
        act = SIGNED_A8_PROBE[tx.input_index % len(SIGNED_A8_PROBE)]
        sb.accept_request(tx, (act,))
        sb.observe_response(
            DutResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(act,))
        )
    drained = sb.drain_complete()
    ok = drained and sb.ok
    results.append(
        SBResult(
            "oracle_scoreboard_full_stream",
            ok,
            label,
            f"checked {len(txs)} transactions" + ("" if ok else f" mismatches={sb.mismatches[:3]}"),
        )
    )

    stall_sb = Scoreboard(p=p)
    tx0 = txs[0]
    stall_sb.accept_request(tx0, (1,))
    stall_sb.observe_response(
        DutResponse(tag=tx0.tag, trit_word=tx0.trit_word, activation=(1,), stalled_hold_violation=True)
    )
    results.append(
        SBResult(
            "oracle_scoreboard_stall_semantics",
            not stall_sb.ok,
            label,
            "stall hold violation must fail scoreboard",
        )
    )
    return results