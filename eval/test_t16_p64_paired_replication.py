#!/usr/bin/env python3
"""Simulated checks for T16 P64 paired replication report."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]


def test_report_schema_when_complete():
    from eval.track_c.t16_p64_paired_replication import ATTEMPT, P, build_report
    from eval.track_c.seed_replication_report import ALL_SEEDS, _load_receipt

    if not all(
        _load_receipt(ATTEMPT, P, style, s)
        for s in ALL_SEEDS
        for style in ("init_s", "bram")
    ):
        pytest.skip("not all paired receipts committed")
    report = build_report()
    assert report["schema"] == "t16_p64_paired_replication/1"
    assert report["n_paired"] == len(ALL_SEEDS)
    assert report["summary"]["median_diff_init_s_minus_bram_mhz"] is not None
    assert report["wilcoxon_signed_rank"]["p_value_two_sided"] is not None


def test_seed7_matches_paper_reference():
    path = ROOT / "results" / "p_storage_P64_init_s_s7_t16_clean_v1.json"
    bram = ROOT / "results" / "p_storage_P64_bram_s7_t16_clean_v1.json"
    if not path.is_file() or not bram.is_file():
        pytest.skip("seed 7 receipts missing")
    init_doc = json.loads(path.read_text())
    bram_doc = json.loads(bram.read_text())
    assert round(init_doc["resources"]["routed_fmax_mhz"], 1) == 152.2
    assert round(bram_doc["resources"]["routed_fmax_mhz"], 1) == 116.1