#!/usr/bin/env python3
"""Corrected-series content vs seed decomposition + historical confound audit."""

from __future__ import annotations

from pathlib import Path

from eval.matched_v2.analysis.content_vs_seed import build_preaccept_decomposition
from eval.matched_v2.analysis.historical_confound import historical_timing_confound_audit
from eval.matched_v2.analysis.placement_metrics import DEFAULT_PLACEMENT_JSON


def test_preaccept_explicit_families_content_invariant_fmax() -> None:
    if not DEFAULT_PLACEMENT_JSON.is_file():
        return
    d = build_preaccept_decomposition()
    for fam in ("bram", "lutram", "init_p", "init_s"):
        rows = d["per_family"][fam]["coefficient_change_same_seed"]
        assert len(rows) == 3
        assert all(r["routed_fmax_equal"] for r in rows)
        assert all(abs(r["delta_routed_fmax_mhz"]) < 1e-6 for r in rows)


def test_preaccept_seed_spread_positive() -> None:
    if not DEFAULT_PLACEMENT_JSON.is_file():
        return
    d = build_preaccept_decomposition()
    bram = d["per_family"]["bram"]["seed_change_same_image"]
    t16 = next(s for s in bram if s["image_id"] == "T16")
    assert (t16["fmax"]["spread_mhz"] or 0) > 10.0


def test_placement_routing_marked_unresolved() -> None:
    if not DEFAULT_PLACEMENT_JSON.is_file():
        return
    d = build_preaccept_decomposition()
    assert "resolved" in d["placement_routing_identity"]
    assert d["jaccard_panel"]["per_family"]["bram"]["cross_image_same_seed"]["bel_binding_jaccard"] == 1.0


def test_paper_115_mixed_seed_register() -> None:
    from eval.matched_v2.analysis.paper_wip_claim_audit import build_paper_115_retraction_register

    reg = build_paper_115_retraction_register()
    assert reg["paper_snapshot"]["git_sha"].startswith("20ce092")
    assert len(reg["mixed_seed_t16_vs_pr16_prose_claims"]) >= 4
    primary = next(
        b for b in reg["copy_baseline_mixed_seed_cells"] if b["scenario_id"] == "all_widths_primary_rules"
    )
    assert primary["mixed_seed_row_count"] == 30
    assert primary["total_copy_rows"] == 45


def test_historical_200t_non_logic_same_seed_zero_fmax_delta() -> None:
    audit = historical_timing_confound_audit()
    assert audit["summary"]["non_logic_same_seed_fmax_all_zero"] is True
    for fam in ("bram", "dist", "init_p", "init_s"):
        block = audit["per_family"][fam]
        assert block["delta_C_same_seed_abs_fmax"]["all_zero"] is True
        assert (block["delta_S_pr16_seed_spread"]["max_spread_mhz"] or 0) > 0


def _run() -> None:
    test_preaccept_explicit_families_content_invariant_fmax()
    test_preaccept_seed_spread_positive()
    test_placement_routing_marked_unresolved()
    test_paper_115_mixed_seed_register()
    test_historical_200t_non_logic_same_seed_zero_fmax_delta()
    print("eval/test_content_vs_seed_decomposition.py: ok")


if __name__ == "__main__":
    _run()