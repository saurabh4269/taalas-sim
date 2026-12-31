#!/usr/bin/env python3
"""Tests for eval/track_c/stats_rigor.py (Codex findings 13–15)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.track_c.stats_rigor import (
    build_paired_null_rigor_report,
    build_prospective_cluster_report,
    build_prospective_seal_chronology,
    hodges_lehmann_median,
    wilcoxon_signed_rank_exact_with_ties,
    write_bundle,
)


def test_wilcoxon_matches_codex_pilot7() -> None:
    doc = json.loads((ROOT / "results" / "pilot7_p8_bram_lutram_paired.json").read_text())
    diffs = [r["delta_mhz_lutram_minus_bram"] for r in doc["per_seed"]]
    w = wilcoxon_signed_rank_exact_with_ties(diffs)
    assert w["p_value_two_sided"] == doc["summary"]["wilcoxon"]["p_value_two_sided"]


def test_wilcoxon_t16_p16_significant() -> None:
    doc = json.loads((ROOT / "results" / "t16_p16_bram_lutram_paired_replication.json").read_text())
    diffs = doc["delta_bram_minus_lutram_mhz"]["per_seed"]
    w = wilcoxon_signed_rank_exact_with_ties(diffs)
    assert w["p_value_two_sided"] == 0.001953


def test_p64_null_and_discovery_excluded() -> None:
    paired = build_paired_null_rigor_report()
    p64 = next(c for c in paired["comparisons"] if c["comparison_id"] == "t16_p64_init_s_minus_bram")
    assert p64["wilcoxon_exact"]["p_value_two_sided"] == 1.0
    ex = p64["discovery_seed_excluded"]
    assert ex["n_pairs"] == 9
    assert ex["median_diff_mhz"] == -3.32
    assert ex["wilcoxon_exact"]["p_value_two_sided"] == 0.652344
    ref = p64["seed7_reference_measured"]
    assert ref["status"] == "ok"
    assert ref["diff_a_minus_b_mhz"] == 36.08


def test_prospective_cluster_cis_match_score_json() -> None:
    score_path = ROOT / "paper" / "track_c" / "generated" / "prospective_v1_score.json"
    if not score_path.is_file():
        return
    base = json.loads(score_path.read_text())
    rigor = build_prospective_cluster_report(score_path)
    bci = base["bootstrap_ci"]["slice_lutx_mae"]
    got = rigor["cluster_bootstrap"]["slice_lutx_mae"]["workload_clustered_ci95"]
    assert round(got["low"], 2) == round(bci["ci95_low"], 2)
    assert round(got["high"], 2) == round(bci["ci95_high"], 2)
    w = rigor["cluster_bootstrap"]["slice_lutx_mae"]["width_clustered_ci95_post_hoc"]
    assert 300 < w["low"] < w["high"] < 600
    assert rigor["distinct_coefficient_images"] == 1
    assert rigor["winner_agreement_rigor"]["fixed_bram_baseline_agreement"] == 1.0


def test_hodges_lehmann_symmetric() -> None:
    assert hodges_lehmann_median([1.0, 3.0, 5.0]) == 3.0


def test_write_bundle_creates_artifacts(tmp_path: Path) -> None:
    out = tmp_path / "gen"
    paths = write_bundle(out)
    for name in (
        "stats_rigor_prospective.json",
        "stats_rigor_paired_null.json",
        "prospective_seal_chronology.json",
        "macros_stats_rigor.tex",
    ):
        assert (out / name).is_file(), name
        assert name in paths


def test_chronology_has_earliest_receipt() -> None:
    ch = build_prospective_seal_chronology()
    earliest = next(e for e in ch["timeline"] if e["event"] == "earliest_pr16_receipt_created_at_utc")
    assert earliest["timestamp_utc"] == "2026-12-30T16:48:54Z"


def main() -> None:
    test_wilcoxon_matches_codex_pilot7()
    test_wilcoxon_t16_p16_significant()
    test_p64_null_and_discovery_excluded()
    test_prospective_cluster_cis_match_score_json()
    test_hodges_lehmann_symmetric()
    test_chronology_has_earliest_receipt()
    print("stats_rigor tests passed (6 cases)")


if __name__ == "__main__":
    main()