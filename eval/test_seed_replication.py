#!/usr/bin/env python3
"""Simulated checks for seed replication corner selection and report schema."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]


def test_default_corners_include_p8_bram():
    from eval.track_c.near_crossover import default_seed10_corners

    keys = [c.key() for c in default_seed10_corners()]
    assert "pilot7_clean_v1:P8:bram" in keys
    assert len(keys) == 5


def test_near_crossover_identifies_bram_p8():
    from eval.track_c.near_crossover import near_crossover_corners

    rows = near_crossover_corners(max_corners=10)
    bram_p8 = [r for r in rows if r["read_parallelism_p"] == 8 and r["storage_style"] == "bram"]
    assert bram_p8
    assert bram_p8[0]["family_seed_swing_mhz"] > bram_p8[0]["cross_family_gap_mhz"]


def test_seed_replication_report_on_existing_seeds():
    from eval.track_c.near_crossover import Corner
    from eval.track_c.seed_replication_report import build_report

    # P8 BRAM pilot7: seeds 7/13/29 already committed
    report = build_report(
        [Corner("PILOT7", "pilot7_clean_v1", 8, "bram")],
        seeds=(7, 13, 29),
    )
    row = report["per_corner"][0]
    assert row["n"] == 3
    assert row["fmax_mhz_max"] >= row["fmax_mhz_min"]
    assert report["label"] == "measured_eda"
    assert report["fmax_label"] == "nextpnr_timed"


def test_wilcoxon_all_positive_deltas():
    from eval.track_c.paired_family_replication_report import _wilcoxon_signed_rank

    w = _wilcoxon_signed_rank([1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
    assert w["p_value_two_sided"] < 0.05


def test_paired_report_schema_on_seed7_only():
    from eval.track_c.paired_family_replication_report import build_t16_p16_report

    report = build_t16_p16_report(seeds=(7,))
    bram_path = ROOT / "results/p_storage_P16_bram_s7_t16_clean_v1.json"
    dist_path = ROOT / "results/p_storage_P16_dist_s7_t16_clean_v1.json"
    if not bram_path.is_file() or not dist_path.is_file():
        pytest.skip("T16 P16 seed-7 receipts missing")
    assert report["schema"] == "paired_family_replication/1"
    assert report["n_paired"] == 1
    row = report["per_seed"][0]
    assert row["seed"] == 7
    assert "wilcoxon_signed_rank" in report


def test_paired_bram_lutram_shared_inputs_seed7():
    from eval.track_c.paired_family_replication import verify_matched_inputs

    rows = verify_matched_inputs("pilot7_clean_v1", 8, [7], "bram", "dist")
    bram = ROOT / "results/p_storage_P8_bram_s7_pilot7_clean_v1.json"
    dist = ROOT / "results/p_storage_P8_dist_s7_pilot7_clean_v1.json"
    if not bram.is_file() or not dist.is_file():
        pytest.skip("paired receipts not present")
    assert rows[0]["status"] == "ok"


def test_paired_report_partial_seeds():
    from eval.track_c.paired_family_replication import build_paired_report

    bram = ROOT / "results/p_storage_P8_bram_s7_pilot7_clean_v1.json"
    if not bram.is_file():
        pytest.skip("receipts not present")
    report = build_paired_report(seeds=(7, 13, 29))
    assert report["n_pairs"] == 3
    assert report["summary"]["wilcoxon"]["n_nonzero"] >= 1


def test_existing_bram_swing_about_55mhz():
    path = ROOT / "results" / "p_storage_P8_bram_s7_pilot7_clean_v1.json"
    if not path.is_file():
        pytest.skip("receipts not present")
    vals = []
    for s in (7, 13, 29):
        p = ROOT / f"results/p_storage_P8_bram_s{s}_pilot7_clean_v1.json"
        doc = json.loads(p.read_text())
        vals.append(doc["resources"]["routed_fmax_mhz"])
    assert max(vals) - min(vals) >= 50.0