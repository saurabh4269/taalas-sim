#!/usr/bin/env python3
"""Mutation tests: scoreboard must reject defective DUT behavior (Brief C2)."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.s0_oracle import (  # noqa: E402
    CheckpointBundle,
    IllegalCoefficientError,
    iter_op_transactions,
    trits_from_word,
)
from eval.s0_scoreboard import DutWeightResponse, Scoreboard  # noqa: E402


def _golden_op_run(pw, p: int, activation: int) -> Scoreboard:
    sb = Scoreboard(schedule="OP", p=p)
    txs = list(iter_op_transactions(pw, p))[:16]
    sb.expect_stream(txs)
    for tx in txs:
        act = (activation,)
        sb.accept_request(tx, act)
        sb.observe_response(
            DutWeightResponse(tag=tx.tag, trit_word=tx.trit_word, activation=act, result=0)
        )
    sb.drain_complete()
    return sb


def _must_fail(kind: str, sb: Scoreboard) -> None:
    if sb.ok:
        raise AssertionError(f"mutation {kind} should fail scoreboard")


def test_undelayed_activation_mismatch() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "q" and p.layer == 0)
    sb = Scoreboard(schedule="OP", p=8)
    txs = list(iter_op_transactions(pw, 8))[:3]
    a_vals = (5, -9, 17)
    for tx, a in zip(txs, a_vals):
        sb.accept_request(tx, (a,))
        # Bug: response still carries previous activation
        wrong_a = (a_vals[0],)
        sb.observe_response(
            DutWeightResponse(tag=tx.tag, trit_word=tx.trit_word, activation=wrong_a, result=0)
        )
    _must_fail("undelayed_activation", sb)


def test_swapped_init_planes() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "q" and p.layer == 0)
    tx = next(iter_op_transactions(pw, 8))
    word = tx.trit_word
    # Swap O5/O6 pairs per lane (invert bit order within each 2-bit lane)
    mutated = 0
    for k in range(8):
        pair = (word >> (2 * k)) & 3
        swapped = ((pair & 1) << 1) | ((pair >> 1) & 1)
        mutated |= swapped << (2 * k)
    sb = Scoreboard(schedule="OP", p=8)
    sb.accept_request(tx, (3,))
    sb.observe_response(DutWeightResponse(tag=tx.tag, trit_word=mutated, activation=(3,), result=0))
    # trit payload still must match expected transaction word
    _must_fail("swapped_init_planes", sb)


def test_stale_response_after_reset() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "v" and p.layer == 0)
    sb = Scoreboard(schedule="OP", p=1)
    tx = next(iter_op_transactions(pw, 1))
    sb.accept_request(tx, (7,))
    sb.after_reset(response_seen=True)
    _must_fail("stale_reset", sb)


def test_illegal_coefficient_fatal() -> None:
    try:
        trits_from_word(0xFFFF, 8)
    except IllegalCoefficientError:
        pass
    else:
        raise AssertionError("expected illegal code detection")


def test_missing_final_accumulation() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "k" and p.layer == 0)
    sb = Scoreboard(schedule="OP", p=4)
    txs = list(iter_op_transactions(pw, 4))
    sb.expect_stream(txs)
    # Complete all but the last transaction
    for tx in txs[:-1]:
        a = (11,)
        sb.accept_request(tx, a)
        sb.observe_response(
            DutWeightResponse(tag=tx.tag, trit_word=tx.trit_word, activation=a, result=0)
        )
    sb.drain_complete()
    _must_fail("missing_accumulation", sb)


def test_duplicated_response() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "o" and p.layer == 0)
    sb = Scoreboard(schedule="OP", p=2)
    tx = next(iter_op_transactions(pw, 2))
    sb.accept_request(tx, (4,))
    sb.observe_response(DutWeightResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(4,), result=0))
    sb.observe_response(DutWeightResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(4,), result=0))
    _must_fail("duplication", sb)


def test_wrong_tag_ordering() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "gate" and p.layer == 0)
    txs = list(iter_op_transactions(pw, 16))[:2]
    sb = Scoreboard(schedule="OP", p=16)
    sb.expect_stream(txs)
    sb.accept_request(txs[1], (1,))
    sb.observe_response(
        DutWeightResponse(tag=txs[1].tag, trit_word=txs[1].trit_word, activation=(1,), result=0)
    )
    _must_fail("wrong_order", sb)


def test_golden_path_passes() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "q" and p.layer == 0)
    sb = _golden_op_run(pw, 8, 42)
    if not sb.ok:
        raise AssertionError(sb.mismatches)


def main() -> None:
    test_undelayed_activation_mismatch()
    test_swapped_init_planes()
    test_stale_response_after_reset()
    test_illegal_coefficient_fatal()
    test_missing_final_accumulation()
    test_duplicated_response()
    test_wrong_tag_ordering()
    test_golden_path_passes()
    print("test_s0_mutations ok")


if __name__ == "__main__":
    main()