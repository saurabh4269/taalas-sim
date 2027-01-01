#!/usr/bin/env python3
"""Acceptance tests for WP04 histogram-preserving intervention (derived only)."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))

from eval.matched_v2.intervention.histogram_regularity import (  # noqa: E402
    EXPECTED_CHANGED_POSITIONS,
    EXPECTED_DISTINCT_INIT_P_REARRANGED,
    EXPECTED_DISTINCT_INIT_S_REARRANGED,
    EXPECTED_ORIGINAL_SHA256,
    EXPECTED_REARRANGED_SHA256,
    BLOCK_WORDS,
    PRIMARY_P,
    assert_histogram_invariants,
    derive_metrics,
    histogram_preserving_lane_sort,
    load_t16_b0_q,
    op_scheduled_coefficients,
)
from eval.s0_oracle import build_op_stream, trits_from_word  # noqa: E402


def _skip_if_no_checkpoint() -> Path:
    ckpt = ROOT / "model/checkpoint"
    if not ckpt.is_dir():
        raise SystemExit("skip intervention tests: no model/checkpoint")
    return ckpt


def test_op_stream_matches_oracle_packed_words() -> None:
    ckpt = _skip_if_no_checkpoint()
    pw = load_t16_b0_q(ckpt)
    flat = op_scheduled_coefficients(pw, PRIMARY_P)
    words = build_op_stream(pw, PRIMARY_P)
    unpacked: list[int] = []
    for w in words:
        for trit in trits_from_word(w, PRIMARY_P):
            unpacked.append({0: 0, 1: 1, -1: 2}[trit])
    assert flat == unpacked


def test_transformation_reproduces_planning_review_numbers() -> None:
    ckpt = _skip_if_no_checkpoint()
    pw = load_t16_b0_q(ckpt)
    original = op_scheduled_coefficients(pw, PRIMARY_P)
    rearranged = histogram_preserving_lane_sort(original, p=PRIMARY_P)
    metrics = derive_metrics(original, rearranged, p=PRIMARY_P)

    assert len(original) == 16_384
    assert metrics.n_blocks == len(original) // (BLOCK_WORDS * PRIMARY_P)
    assert metrics.original_scheduled_sha256 == EXPECTED_ORIGINAL_SHA256
    assert metrics.rearranged_scheduled_sha256 == EXPECTED_REARRANGED_SHA256
    assert metrics.changed_positions == EXPECTED_CHANGED_POSITIONS
    assert (
        metrics.init_payloads_original["distinct_init_p_payloads"]
        == metrics.init_payloads_original["nominal_init_p_leaves"]
    )
    assert (
        metrics.init_payloads_original["distinct_init_s_payloads"]
        == metrics.init_payloads_original["nominal_init_s_leaves"]
    )
    assert (
        metrics.init_payloads_rearranged["distinct_init_p_payloads"]
        == EXPECTED_DISTINCT_INIT_P_REARRANGED
    )
    assert (
        metrics.init_payloads_rearranged["distinct_init_s_payloads"]
        == EXPECTED_DISTINCT_INIT_S_REARRANGED
    )
    assert_histogram_invariants(original, rearranged, p=PRIMARY_P)


def test_idempotent_on_already_sorted_lanes() -> None:
    ckpt = _skip_if_no_checkpoint()
    pw = load_t16_b0_q(ckpt)
    original = op_scheduled_coefficients(pw, PRIMARY_P)
    once = histogram_preserving_lane_sort(original, p=PRIMARY_P)
    twice = histogram_preserving_lane_sort(once, p=PRIMARY_P)
    assert once == twice


def main() -> None:
    test_op_stream_matches_oracle_packed_words()
    test_transformation_reproduces_planning_review_numbers()
    test_idempotent_on_already_sorted_lanes()
    print("eval/matched_v2/intervention acceptance ok")


if __name__ == "__main__":
    main()