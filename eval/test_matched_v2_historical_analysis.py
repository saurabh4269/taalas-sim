#!/usr/bin/env python3
"""Analyst B: historical linear-layout geometry bundle and population reconciliation."""

from __future__ import annotations

from eval.matched_v2.analysis.bundle import build_full_historical_bundle_doc, codex_meta_discrepancies
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL


def test_series_label_and_populations_complete() -> None:
    doc = build_full_historical_bundle_doc()
    assert doc["series"]["series_id"] == LINEAR_LAYOUT_HISTORICAL
    pop = doc["population_reconciliation"]
    t16pr = pop["t16_vs_pr16"]
    assert t16pr["summary"]["expected_pairs"] == 75
    assert t16pr["analysis_complete_pairs"] == 33
    assert t16pr["analysis_non_logic_pairs"] == 28
    assert pop["pilot7_vs_t2"]["analysis_complete_pairs"] == 55
    assert pop["pr16_seed_change"]["summary"]["complete_pairs"] == 40
    disc = codex_meta_discrepancies(doc)
    bad = [d for d in disc if not d["agrees_with_codex"] and "packed_lutx" not in d["metric"]]
    assert not bad, bad


def test_headline_ratios() -> None:
    doc = build_full_historical_bundle_doc()
    nl = doc["t16_pr16_transfer"]["seeds_all_available"]["non_logic_inferred"]
    assert nl["coordinates_exact"] == nl["n"] == 28
    assert doc["pr16_seed_variability"]["comparison_count"] == 40
    assert doc["t16_replication"]["t16_p16_bram_vs_lutram"]["bram_faster_seed_count"] == 10


def _run() -> None:
    test_series_label_and_populations_complete()
    test_headline_ratios()
    print("eval/test_matched_v2_historical_analysis.py: ok")


if __name__ == "__main__":
    _run()