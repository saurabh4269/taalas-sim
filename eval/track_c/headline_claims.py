#!/usr/bin/env python3
"""Machine-readable headline claims + TeX macros for paper lint (Codex #20)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Callable

ROOT = Path(__file__).resolve().parents[2]
GEN = ROOT / "paper" / "track_c" / "generated"


def _read_json(name: str) -> dict[str, Any]:
    path = GEN / name
    if not path.is_file():
        return {}
    return json.loads(path.read_text())


def _mae(doc: dict[str, Any], *keys: str) -> float | None:
    cur: Any = doc
    for k in keys:
        if not isinstance(cur, dict):
            return None
        cur = cur.get(k)
    return float(cur) if cur is not None else None


def build_claim_manifest() -> dict[str, Any]:
    pop = _read_json("population_manifest.json")
    loo = _read_json("loo_image_size_cv.json")
    t16_sens = _read_json("t16_blind_score_sensitivity_initfix.json")
    tourn = _read_json("tournament_report.json")
    manifest = _read_json("manifest.json")
    t32_blind = manifest.get("t32_blind") or _read_json("track_c_t32_blind.json")
    size_desc = _read_json("size_descriptor_sensitivity.json")
    cv_sens = _read_json("production_cv_preprocessing_sensitivity.json")
    geom_root = _read_json("geometry_invariance.json")
    geom = geom_root.get("geometry_invariance") or geom_root

    t16_hist = (t16_sens.get("historical") or {}).get("pooled_holdout_mae") or {}
    t16_all_n = len((t16_sens.get("historical") or {}).get("evaluations") or [])
    loo_fold = (loo.get("folds") or {}).get("train_t2_test_t16") or {}
    loo_overall = loo_fold.get("overall") or {}

    claims: list[dict[str, Any]] = [
        {
            "id": "production_calibration_rows",
            "value": pop.get("pools", {}).get("production_multi_image_calibration", {}).get("count"),
            "unit": "rows",
            "evidence_class": "measured_eda",
            "source": "population_manifest.json",
            "field": "pools.production_multi_image_calibration.count",
        },
        {
            "id": "t2_blind_lut_mae",
            "value": _mae(
                manifest, "blind_model_compare", "trimmed_model", "pooled_holdout_mae", "slice_lutx_mae"
            ),
            "unit": "LUT",
            "evidence_class": "projected",
            "source": "manifest.json",
            "field": "blind_model_compare.pooled_holdout_mae.slice_lutx_mae",
        },
        {
            "id": "t2_t16_primary_lut_mae",
            "value": loo_overall.get("slice_lutx_mae"),
            "unit": "LUT",
            "evidence_class": "projected",
            "source": "loo_image_size_cv.json",
            "field": "folds.train_t2_test_t16.overall.slice_lutx_mae",
        },
        {
            "id": "t2_t16_primary_fmax_mae",
            "value": loo_overall.get("routed_fmax_mhz_mae"),
            "unit": "MHz",
            "evidence_class": "projected",
            "source": "loo_image_size_cv.json",
            "field": "folds.train_t2_test_t16.overall.routed_fmax_mhz_mae",
        },
        {
            "id": "t16_all_seed_lut_mae",
            "value": t16_hist.get("slice_lutx_mae"),
            "unit": "LUT",
            "evidence_class": "projected",
            "source": "t16_blind_score_sensitivity_initfix.json",
            "field": "historical.pooled_holdout_mae.slice_lutx_mae",
        },
        {
            "id": "t16_all_seed_fmax_mae",
            "value": t16_hist.get("routed_fmax_mhz_mae"),
            "unit": "MHz",
            "evidence_class": "projected",
            "source": "t16_blind_score_sensitivity_initfix.json",
            "field": "historical.pooled_holdout_mae.routed_fmax_mhz_mae",
        },
        {
            "id": "t16_all_seed_row_count",
            "value": t16_all_n,
            "unit": "rows",
            "evidence_class": "measured_eda",
            "source": "t16_blind_score_sensitivity_initfix.json",
            "field": "historical.evaluations.length",
        },
        {
            "id": "tournament_scorer_receipts",
            "value": tourn.get("scorer_receipt_count"),
            "unit": "receipts",
            "evidence_class": "measured_eda",
            "source": "tournament_report.json",
            "field": "scorer_receipt_count",
        },
        {
            "id": "tournament_primary_workloads",
            "value": tourn.get("primary_workload_group_count"),
            "unit": "workloads",
            "evidence_class": "measured_eda",
            "source": "tournament_report.json",
            "field": "primary_workload_group_count",
        },
        {
            "id": "geometry_nonlogic_matches",
            "value": (geom.get("non_logic_inferred") or {}).get("exact_coordinate_matches"),
            "unit": "pairs",
            "evidence_class": "measured_eda",
            "source": "geometry_invariance.json",
            "field": "matched_non_logic.exact_match_count",
        },
        {
            "id": "t32_holdout_lut_mae",
            "value": (
                (t32_blind.get("pooled_holdout_mae") or {}).get("slice_lutx_mae")
                if isinstance(t32_blind, dict)
                else None
            ),
            "unit": "LUT",
            "evidence_class": "projected",
            "source": "manifest.json",
            "field": "t32_blind.pooled_holdout_mae.slice_lutx_mae",
        },
        {
            "id": "size_descriptor_log2_t32_lut_mae",
            "value": (
                (size_desc.get("descriptors") or {})
                .get("log2_n_trits", {})
                .get("t2_only_fit_t32_holdout", {})
                .get("slice_lutx_mae")
            ),
            "unit": "LUT",
            "evidence_class": "post_hoc_projected",
            "source": "size_descriptor_sensitivity.json",
            "field": "descriptors.log2_n_trits.t2_only_fit_t32_holdout.slice_lutx_mae",
        },
        {
            "id": "size_descriptor_raw_t32_lut_mae",
            "value": (
                (size_desc.get("descriptors") or {})
                .get("n_trits", {})
                .get("t2_only_fit_t32_holdout", {})
                .get("slice_lutx_mae")
            ),
            "unit": "LUT",
            "evidence_class": "post_hoc_projected",
            "source": "size_descriptor_sensitivity.json",
            "field": "descriptors.n_trits.t2_only_fit_t32_holdout.slice_lutx_mae",
        },
        {
            "id": "negative_bram_predictions",
            "value": (tourn.get("physical_clamp_sensitivity") or {}).get(
                "negative_bram_prediction_count"
            ),
            "unit": "predictions",
            "evidence_class": "post_hoc_projected",
            "source": "tournament_report.json",
            "field": "physical_clamp_sensitivity.negative_bram_prediction_count",
        },
    ]
    return {
        "schema": "track_c_headline_claims/1",
        "claims": claims,
        "cv_preprocessing": cv_sens.get("rows"),
    }


def _tex_num(value: Any, *, decimals: int = 2) -> str:
    if value is None:
        return "---"
    if isinstance(value, int):
        return str(value)
    return f"{float(value):.{decimals}f}"


def write_headline_claims(out_dir: Path | None = None) -> Path:
    from eval.track_c.repo_paths import write_generated_json

    doc = build_claim_manifest()
    out_dir = out_dir or GEN
    manifest_path = out_dir / "headline_claims.json"
    write_generated_json(manifest_path, doc)
    macro_map: dict[str, Callable[[dict[str, Any]], str]] = {
        "TrackCProductionCalibrationRows": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "production_calibration_rows")
        ),
        "TrackCT16AllSeedRows": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "t16_all_seed_row_count")
        ),
        "TrackCT16AllSeedLUTMAE": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "t16_all_seed_lut_mae")
        ),
        "TrackCT16AllSeedFmaxMAE": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "t16_all_seed_fmax_mae")
        ),
        "TrackCTournamentScorerReceipts": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "tournament_scorer_receipts")
        ),
        "TrackCTournamentPrimaryWorkloads": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "tournament_primary_workloads")
        ),
        "TrackCGeometryNonLogicMatches": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "geometry_nonlogic_matches")
        ),
        "TrackCNegativeBramPredictions": lambda d: _tex_num(
            next(c["value"] for c in d["claims"] if c["id"] == "negative_bram_predictions")
        ),
    }
    lines = ["% generated by eval/track_c/headline_claims.py"]
    for name, fn in macro_map.items():
        lines.append(f"\\newcommand{{\\{name}}}{{{fn(doc)}}}")
    lines.append("")
    (out_dir / "macros_headline_claims.tex").write_text("\n".join(lines))
    return manifest_path


if __name__ == "__main__":
    print(write_headline_claims())