#!/usr/bin/env python3
"""Regression tests for T16/PR16 geometry invariance and copy baseline (ADR-121)."""

from __future__ import annotations

from eval.track_c.geometry_invariance import (
    T16_CAL_WIDTHS,
    copy_baseline_report,
    exhaustive_geometry_comparison,
    load_t16_receipt,
    load_pr16_receipt,
)


def test_p8_init_s_seed7_identical_coordinates() -> None:
    t16 = load_t16_receipt(8, "init_s", 7)
    pr16 = load_pr16_receipt(8, "init_s", 7)
    assert t16 and pr16
    bel_t = (t16["resources"]["routed_physical_bels"])
    bel_p = (pr16["resources"]["routed_physical_bels"])
    assert bel_t["slice_lutx"] == bel_p["slice_lutx"] == 2575
    assert t16["resources"]["routed_fmax_mhz"] == pr16["resources"]["routed_fmax_mhz"]


def test_non_logic_invariance_seed7() -> None:
    doc = exhaustive_geometry_comparison(seeds=(7,))
    nl = doc["non_logic_inferred"]
    assert nl["n"] >= 20
    assert nl["exact_coordinate_matches"] == nl["n"]


def test_codex_non_logic_across_available_seeds() -> None:
    doc = exhaustive_geometry_comparison()
    nl = doc["non_logic_inferred"]
    assert nl["n"] >= 24
    assert nl["exact_coordinate_matches"] == nl["n"]


def test_copy_baseline_mae_matches_codex_audit() -> None:
    doc = copy_baseline_report()
    by_id = {s["scenario_id"]: s for s in doc["scenarios"]}

    cal = by_id["calibration_widths_primary_rules"]
    assert cal["ridge_production"]["n"] == 27
    assert abs(cal["ridge_production"]["slice_lutx_mae"] - 503.46) < 0.01
    assert abs(cal["ridge_production"]["routed_fmax_mhz_mae"] - 22.06) < 0.01
    assert abs(cal["copy_t16_seed7_measurement"]["slice_lutx_mae"] - 19.11) < 0.01
    assert abs(cal["copy_t16_seed7_measurement"]["routed_fmax_mhz_mae"] - 10.20) < 0.01

    init_inc = by_id["calibration_widths_init_inclusive"]
    assert init_inc["ridge_production"]["n"] == 45
    assert abs(init_inc["ridge_production"]["slice_lutx_mae"] - 499.50) < 0.01
    assert abs(init_inc["copy_t16_seed7_measurement"]["slice_lutx_mae"] - 11.47) < 0.01
    assert abs(init_inc["copy_t16_seed7_measurement"]["routed_fmax_mhz_mae"] - 9.55) < 0.01


def test_t16_calibration_widths_tuple() -> None:
    assert T16_CAL_WIDTHS == (8, 32, 64)


def _run() -> None:
    test_p8_init_s_seed7_identical_coordinates()
    test_non_logic_invariance_seed7()
    test_codex_non_logic_24_across_available_seeds()
    test_copy_baseline_mae_matches_codex_audit()
    test_t16_calibration_widths_tuple()
    print("eval/test_geometry_invariance.py: ok")


if __name__ == "__main__":
    _run()