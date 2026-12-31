#!/usr/bin/env python3
"""Post-hoc sensitivity: raw N vs log2(N) size descriptor (Codex N6)."""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Sequence

import numpy as np

from eval.track_c.analysis import (
    load_blind_pool,
    load_multi_image_calibration_pool,
    load_t32_holdout_pool,
)
from eval.track_c.model import (
    RESOURCE_COORDS,
    _pick_lambda_grouped_cv,
    _pool_rows_for_fit,
    _ridge_fit,
    _ridge_predict,
    _standardize,
    observed_resource_vector,
    select_calibration_features,
    structural_feature_vector,
    workload_group_id,
)

ROOT = Path(__file__).resolve().parents[2]


def _fit_selected(
    cal: Sequence[dict[str, Any]],
    *,
    size_feature: str,
) -> tuple[tuple[str, ...], float, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    chosen, _ = select_calibration_features(cal, pool="multi_image", preprocessing="global")
    chosen_list = [
        size_feature if n in ("log2_n_trits", "n_trits") else n for n in chosen
    ]
    chosen = tuple(dict.fromkeys(chosen_list))
    rows = _pool_rows_for_fit(cal, pool="multi_image")
    groups = [workload_group_id(r) for r in rows]
    xs = np.vstack([structural_feature_vector(r, feature_names=chosen) for r in rows])
    ys = np.vstack([observed_resource_vector(r) for r in rows])
    lam = _pick_lambda_grouped_cv(xs, ys, groups, preprocessing="global")
    xz, mu, sigma = _standardize(xs)
    y_mu = ys.mean(axis=0)
    y_sigma = np.where(ys.std(axis=0) < 1e-9, 1.0, ys.std(axis=0))
    yz = (ys - y_mu) / y_sigma
    return chosen, lam, mu, sigma, y_mu, y_sigma


def _mae_on_rows(
    cal: Sequence[dict[str, Any]],
    test: Sequence[dict[str, Any]],
    *,
    size_feature: str,
) -> dict[str, float]:
    chosen, lam, mu, sigma, y_mu, y_sigma = _fit_selected(cal, size_feature=size_feature)
    rows = _pool_rows_for_fit(cal, pool="multi_image")
    xs = np.vstack([structural_feature_vector(r, feature_names=chosen) for r in rows])
    ys = np.vstack([observed_resource_vector(r) for r in rows])
    xz, _, _ = _standardize(xs)
    yz = (ys - y_mu) / y_sigma
    coefs = [_ridge_fit(xz, yz[:, c], lam) for c in range(len(RESOURCE_COORDS))]

    def predict_row(rec: dict[str, Any]) -> np.ndarray:
        x = structural_feature_vector(rec, feature_names=chosen).reshape(1, -1)
        xz_row, _, _ = _standardize(x)
        out = np.zeros(len(RESOURCE_COORDS))
        for c, coef in enumerate(coefs):
            out[c] = _ridge_predict(xz_row, coef)[0] * y_sigma[c] + y_mu[c]
        return out

    lut_err: list[float] = []
    fmax_err: list[float] = []
    for rec in test:
        pred = predict_row(rec)
        obs = observed_resource_vector(rec)
        lut_err.append(abs(float(pred[0]) - float(obs[0])))
        fmax_err.append(abs(float(pred[3]) - float(obs[3])))
    return {
        "slice_lutx_mae": float(np.mean(lut_err)) if lut_err else math.nan,
        "routed_fmax_mhz_mae": float(np.mean(fmax_err)) if fmax_err else math.nan,
        "n_test": len(test),
        "chosen_features": list(chosen),
        "size_descriptor": size_feature,
    }


def build_size_descriptor_sensitivity_report() -> dict[str, Any]:
    cal = load_multi_image_calibration_pool()
    t2_blind = load_blind_pool()
    t32 = load_t32_holdout_pool()
    t2_only_cal = [r for r in cal if str(r.get("image_id")) == "T2"]

    log2_m = _mae_on_rows(cal, t2_blind + t32, size_feature="log2_n_trits")
    raw_m = _mae_on_rows(cal, t2_blind + t32, size_feature="n_trits")
    t2_loo_log2 = _mae_on_rows(t2_only_cal, t32, size_feature="log2_n_trits")
    t2_loo_raw = _mae_on_rows(t2_only_cal, t32, size_feature="n_trits")

    return {
        "schema": "track_c_size_descriptor_sensitivity/1",
        "label": "post_hoc_projected",
        "production_calibration_rows": len(cal),
        "t2_only_calibration_rows": len(t2_only_cal),
        "descriptors": {
            "log2_n_trits": {
                "t2_width_holdout_and_t32": log2_m,
                "t2_only_fit_t32_holdout": t2_loo_log2,
            },
            "n_trits": {
                "t2_width_holdout_and_t32": raw_m,
                "t2_only_fit_t32_holdout": t2_loo_raw,
            },
        },
        "note": (
            "T2-only fit cannot distinguish N vs log2 N on two macro sizes (features collinear); "
            "report drops constant columns via select_calibration_features."
        ),
    }


def write_size_descriptor_sensitivity(out_dir: Path | None = None) -> Path:
    from eval.track_c.repo_paths import strip_abs_paths_in_obj

    doc = build_size_descriptor_sensitivity_report()
    out_dir = out_dir or (ROOT / "paper" / "track_c" / "generated")
    out_dir.mkdir(parents=True, exist_ok=True)
    path = out_dir / "size_descriptor_sensitivity.json"
    path.write_text(json.dumps(strip_abs_paths_in_obj(doc), indent=2) + "\n")
    md_lines = [
        "# Size descriptor sensitivity (post-hoc)",
        "",
        "| Descriptor | Pool | LUT MAE | fmax MAE (MHz) | n_test |",
        "|------------|------|--------:|---------------:|-------:|",
    ]
    for desc, block in doc["descriptors"].items():
        for label, row in block.items():
            md_lines.append(
                f"| `{desc}` | {label} | {row.get('slice_lutx_mae', 0):.2f} | "
                f"{row.get('routed_fmax_mhz_mae', 0):.2f} | {row.get('n_test')} |"
            )
    (out_dir / "size_descriptor_sensitivity.md").write_text("\n".join(md_lines) + "\n")
    return path