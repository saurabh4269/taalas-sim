#!/usr/bin/env python3
"""Figure population manifest regression (Codex review finding 11)."""

from __future__ import annotations

from pathlib import Path

from eval.track_c.analysis import load_t2_clean_replication, load_t2_seed7_mapper_census_pool
from eval.track_c.evaluation_membership import write_evaluation_membership
from eval.track_c.figure_population import (
    FIGURE_POPULATION_SPECS,
    assert_figure_population,
    filter_receipts_for_spec,
    write_figure_population_bundle,
)
from eval.track_c.figures import _series_from_receipts
from eval.track_c.seed_variance import aggregate_t2_seed_fmax

ROOT = Path(__file__).resolve().parents[1]


def test_t2_mapper_series_uses_seed7_executed_widths() -> None:
    manifest = write_evaluation_membership()
    pool = load_t2_seed7_mapper_census_pool()
    spec = FIGURE_POPULATION_SPECS["track_c_lut_vs_p"]
    filtered = filter_receipts_for_spec(pool, spec)
    assert len(filtered) == 25
    series = _series_from_receipts(
        filtered,
        image_id="T2",
        implementation_seed=7,
        widths=spec.widths,
    )
    assert series is not None
    assert series["p_values"] == [4, 8, 16, 32, 64]
    assert_figure_population("track_c_lut_vs_p", filtered, manifest_path=manifest)


def test_t2_seed_variance_three_seed_means() -> None:
    t2 = load_t2_clean_replication()
    spec = FIGURE_POPULATION_SPECS["track_c_t2_seed_fmax_variance"]
    filtered = filter_receipts_for_spec(t2, spec)
    summary = aggregate_t2_seed_fmax(filtered)
    rows = { (r["read_parallelism_p"], r["storage_style"]): r for r in summary["rows"] }
    assert rows[(16, "bram")]["fmax_mhz_mean"] == 206.21
    assert rows[(32, "bram")]["fmax_mhz_mean"] == 168.48
    seeds_used = set()
    for r in summary["rows"]:
        seeds_used.update(r.get("seeds") or [])
    assert seeds_used <= {7, 13, 29}


def test_figure_population_bundle_writes_macros(tmp_path: Path) -> None:
    import tempfile

    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "out"
        manifest = write_evaluation_membership()
        paths = write_figure_population_bundle(out_dir=out, manifest_path=manifest)
        assert paths["tex"].is_file()
        text = paths["tex"].read_text()
        assert "\\FigPoptrack_c_lut_vs_pN" in text.replace("-", "_") or "FigPoptrack_c_lut_vs_p" in text


def test_t32_stage_accounting_counts() -> None:
    from eval.track_c.t32_stage_accounting import build_t32_stage_accounting

    doc = build_t32_stage_accounting()
    assert doc["attempted_corners"] == 90
    assert doc["logic_pruned_before_routing"] == 15
    assert doc["completed_routes"] == 75
    assert doc["routes_timing_met_including_free"] == 74
    assert doc["primary_prediction_error_observations"] == 59


def _run() -> None:
    test_t2_mapper_series_uses_seed7_executed_widths()
    test_t2_seed_variance_three_seed_means()
    test_t32_stage_accounting_counts()
    print("eval/test_figure_populations.py: ok")


if __name__ == "__main__":
    _run()