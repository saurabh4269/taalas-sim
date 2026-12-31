#!/usr/bin/env python3
"""Independent recomputation checks vs Codex meta 1231 headline numbers."""

from __future__ import annotations

from eval.track_c.geometry_seed_analysis import build_geometry_seed_report, codex_discrepancy_report


def test_headline_counts_match_codex_meta() -> None:
    doc = build_geometry_seed_report()
    disc = codex_discrepancy_report(doc)
    mismatches = [d for d in disc if not d["agrees_with_codex"]]
    assert doc["pr16_seed_variability"]["comparison_count"] == 40
    p16 = doc["t16_replication"]["t16_p16_bram_vs_lutram"]
    assert p16["bram_faster_seed_count"] == 10
    assert p16["seed_count"] == 10
    # Report mismatches explicitly for debugging (fail only on ratio mismatches, allow float tolerance handled in report)
    ratio_keys = {
        "t16_pr16_non_logic_seed7",
        "t16_pr16_non_logic_all",
        "t16_pr16_logic_seed7",
        "pilot7_t2_non_logic",
        "pilot7_t2_logic",  # full routed coordinates, not packed-only
        "pr16_seed_lutx",
        "pr16_seed_ffx",
        "pr16_seed_bram",
        "pr16_seed_occupied",
        "pr16_seed_fmax",
        "t16_p64_init_s_wins",
        "t16_p16_bram_wins",
    }
    bad = [m for m in mismatches if m["metric"] in ratio_keys]
    assert not bad, f"Codex headline mismatch: {bad}"


def test_pr16_mean_dfmax_near_codex() -> None:
    doc = build_geometry_seed_report()
    mean = doc["pr16_seed_variability"]["summary"]["mean_abs_delta_routed_fmax_mhz"]
    assert mean is not None
    assert abs(mean - 12.01) < 0.05


def _run() -> None:
    test_headline_counts_match_codex_meta()
    test_pr16_mean_dfmax_near_codex()
    print("eval/test_geometry_seed_analysis.py: ok")


if __name__ == "__main__":
    _run()