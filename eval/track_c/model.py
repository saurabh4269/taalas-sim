#!/usr/bin/env python3
"""Grouped ridge residual model for Track C (calibration fit, blind validation)."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Literal, Sequence

import numpy as np

from eval.storage_model import (
    BITS_PER_TRIT,
    MACRO_TRITS,
    RAMB36_STORAGE_BITS,
    predict as structural_predict,
)
from eval.track_c.receipt_gate import (
    assert_pool_receipt,
    calibration_fit_eligible,
    multi_image_calibration_fit_eligible,
)

MODEL_ID = "track_c_ridge_residual_v2"
MODEL_ID_SELECTED = "track_c_ridge_residual_v2_selected"
MODEL_ID_BALANCED_SENSITIVITY = "track_c_ridge_residual_v2_selected_balanced_foldlocal"
PreprocessingMode = Literal["global", "fold_local"]
FEATURE_NAMES_V2 = (
    "log2_p",
    "log2_n_trits",
    "bits_per_bram36",
    "lut_storage_per_trit",
    "lut_storage_sites",
    "lut_read_sites",
    "ramb36_equiv",
    "read_path_depth",
    "fam_init_p",
    "fam_init_s",
    "fam_logic_inferred",
    "fam_dist",
    "fam_bram",
)
# Legacy v1 scalars unioned for forward grouped-CV over the combined candidate pool.
FEATURE_NAMES_V1_EXTRA = ("p", "n_trits")


def feature_candidate_pool() -> tuple[str, ...]:
    seen: set[str] = set()
    out: list[str] = []
    for name in (*FEATURE_NAMES_V2, *FEATURE_NAMES_V1_EXTRA):
        if name not in seen:
            seen.add(name)
            out.append(name)
    return tuple(out)


FEATURE_CANDIDATE_POOL = feature_candidate_pool()

LAMBDA_GRID = (0.0, 0.01, 0.1, 1.0, 10.0, 100.0)
RESOURCE_COORDS = ("slice_lutx", "ramb36_equiv", "slice_ffx", "routed_fmax_mhz")

STYLE_TO_STRUCTURAL: dict[str, str] = {
    "init_p": "lut_init",
    "lut": "lut_init",
    "init_s": "lut_init",
    "logic_inferred": "constant_folded",
    "logic": "constant_folded",
    "dist": "distributed_rom",
    "lutram": "distributed_rom",
    "bram": "bram",
    "const": "constant_folded",
}

FAMILY_ORDER = ("init_p", "init_s", "logic_inferred", "dist", "bram")


def _analytic_style(storage_style: str) -> str:
    key = storage_style.strip().lower()
    if key not in STYLE_TO_STRUCTURAL:
        raise ValueError(f"unknown storage_style {storage_style!r}")
    return STYLE_TO_STRUCTURAL[key]


def workload_group_id(receipt: dict[str, Any]) -> str:
    image = str(receipt.get("image_id") or "unknown")
    p = int(receipt.get("read_parallelism_p") or 0)
    return f"{image}|P{p}"


def _image_n_trits(receipt: dict[str, Any]) -> int:
    n = int(receipt.get("macro_trits") or 0)
    if n > 0:
        return n
    try:
        from fpga.p_storage.memory import image_n_trits

        return int(image_n_trits(str(receipt.get("image_id") or "")))
    except (SystemExit, ValueError):
        return int(MACRO_TRITS)


def structural_feature_dict(receipt: dict[str, Any]) -> dict[str, float]:
    style = str(receipt.get("storage_style") or "").lower()
    p = int(receipt.get("read_parallelism_p") or 1)
    n_trits = _image_n_trits(receipt)
    analytic = _analytic_style(style)
    base = structural_predict(analytic, p, n_trits=n_trits)
    useful_bits = n_trits * BITS_PER_TRIT
    ramb_equiv = max(float(base["ramb36_equiv"]), 1e-6)
    alloc_bits = ramb_equiv * float(RAMB36_STORAGE_BITS)
    bits_per_bram36 = useful_bits / max(alloc_bits, 1.0)
    lut_per_trit = float(base["lut_storage_sites"]) / max(float(n_trits), 1.0)
    fd: dict[str, float] = {
        "log2_p": math.log2(max(p, 1)),
        "log2_n_trits": math.log2(max(n_trits, 1)),
        "bits_per_bram36": float(bits_per_bram36),
        "lut_storage_per_trit": float(lut_per_trit),
        "lut_storage_sites": float(base["lut_storage_sites"]),
        "lut_read_sites": float(base["lut_read_sites"]),
        "ramb36_equiv": float(base["ramb36_equiv"]),
        "read_path_depth": float(base["read_path_depth"]),
        "p": float(p),
        "n_trits": float(n_trits),
    }
    for fam in FAMILY_ORDER:
        fd[f"fam_{fam}"] = 1.0 if style == fam else 0.0
    return fd


def structural_feature_vector(
    receipt: dict[str, Any],
    *,
    feature_names: Sequence[str] | None = None,
) -> np.ndarray:
    names = tuple(feature_names or FEATURE_NAMES_V2)
    fd = structural_feature_dict(receipt)
    return np.array([fd[n] for n in names], dtype=np.float64)


def observed_resource_vector(receipt: dict[str, Any]) -> np.ndarray:
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    lutx = float(bel.get("slice_lutx") or res.get("slice_lutx") or 0)
    r18 = bel.get("ramb18e1")
    r36 = bel.get("ramb36e1")
    ramb_eq = float(r36 or 0) + 0.5 * float(r18 or 0)
    if ramb_eq == 0:
        ramb_eq = float(res.get("ramb36_used") or 0)
    ffx = float(bel.get("slice_ffx") or res.get("slice_ff") or 0)
    fmax = float(res.get("routed_fmax_mhz") or 0)
    return np.array([lutx, ramb_eq, ffx, fmax], dtype=np.float64)


def _standardize(x: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    mu = x.mean(axis=0)
    sigma = x.std(axis=0)
    sigma = np.where(sigma < 1e-9, 1.0, sigma)
    return (x - mu) / sigma, mu, sigma


def _ridge_fit(x: np.ndarray, y: np.ndarray, lam: float) -> np.ndarray:
    n_feat = x.shape[1]
    if lam <= 0:
        aug = np.column_stack([np.ones(len(x)), x])
        coef, _, _, _ = np.linalg.lstsq(aug, y, rcond=None)
        return coef
    eye = np.eye(n_feat)
    beta = np.linalg.solve(x.T @ x + lam * eye, x.T @ y)
    intercept = float(y.mean() - x.mean(axis=0) @ beta)
    return np.concatenate([[intercept], beta])


def _ridge_predict(x: np.ndarray, coef: np.ndarray) -> np.ndarray:
    if x.ndim == 1:
        x = x.reshape(1, -1)
    intercept = coef[0]
    beta = coef[1:]
    return intercept + x @ beta


@dataclass
class TrackCPredictiveModel:
    lambda_: float
    coord_names: tuple[str, ...] = RESOURCE_COORDS
    feature_names: tuple[str, ...] = FEATURE_NAMES_V2
    feature_mu: np.ndarray = field(default_factory=lambda: np.zeros(1))
    feature_sigma: np.ndarray = field(default_factory=lambda: np.ones(1))
    coefs: dict[str, np.ndarray] = field(default_factory=dict)
    target_mu: np.ndarray = field(default_factory=lambda: np.zeros(len(RESOURCE_COORDS)))
    target_sigma: np.ndarray = field(default_factory=lambda: np.ones(len(RESOURCE_COORDS)))
    n_calibration: int = 0
    groups: list[str] = field(default_factory=list)

    def predict(self, receipt: dict[str, Any]) -> dict[str, Any]:
        x = structural_feature_vector(receipt, feature_names=self.feature_names)
        xz = (x - self.feature_mu) / self.feature_sigma
        out: dict[str, Any] = {"label": "projected", "coordinates": {}}
        for i, name in enumerate(self.coord_names):
            pred_norm = float(_ridge_predict(xz, self.coefs[name]).reshape(-1)[0])
            raw = pred_norm * float(self.target_sigma[i]) + float(self.target_mu[i])
            out["coordinates"][name] = {
                "value": raw,
                "normalized": pred_norm,
            }
        return out

    def to_dict(self) -> dict[str, Any]:
        mid = MODEL_ID
        if len(self.feature_names) < len(FEATURE_NAMES_V2):
            mid = MODEL_ID_SELECTED
        return {
            "label": "projected",
            "model_id": mid,
            "feature_names": list(self.feature_names),
            "n_features": len(self.feature_names),
            "lambda": self.lambda_,
            "coord_names": list(self.coord_names),
            "feature_mu": self.feature_mu.tolist(),
            "feature_sigma": self.feature_sigma.tolist(),
            "target_mu": self.target_mu.tolist(),
            "target_sigma": self.target_sigma.tolist(),
            "coefs": {k: v.tolist() for k, v in self.coefs.items()},
            "n_calibration": self.n_calibration,
            "groups": list(self.groups),
        }

    @classmethod
    def from_dict(cls, doc: dict[str, Any]) -> TrackCPredictiveModel:
        m = cls(
            lambda_=float(doc["lambda"]),
            coord_names=tuple(doc.get("coord_names") or RESOURCE_COORDS),
            feature_names=tuple(doc.get("feature_names") or FEATURE_NAMES_V2),
            feature_mu=np.array(doc["feature_mu"], dtype=np.float64),
            feature_sigma=np.array(doc["feature_sigma"], dtype=np.float64),
            target_mu=np.array(doc["target_mu"], dtype=np.float64),
            target_sigma=np.array(doc["target_sigma"], dtype=np.float64),
            n_calibration=int(doc.get("n_calibration") or 0),
            groups=list(doc.get("groups") or []),
        )
        m.coefs = {k: np.array(v, dtype=np.float64) for k, v in (doc.get("coefs") or {}).items()}
        return m


def assert_calibration_fit_set(receipts: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    clean: list[dict[str, Any]] = []
    for rec in receipts:
        assert_pool_receipt(rec, "calibration_fit")
        clean.append(rec)
    return clean


def assert_multi_image_calibration_fit_set(
    receipts: Sequence[dict[str, Any]],
) -> list[dict[str, Any]]:
    clean: list[dict[str, Any]] = []
    for rec in receipts:
        assert_pool_receipt(rec, "multi_image_calibration_fit")
        clean.append(rec)
    return clean


def _pool_rows_for_fit(
    receipts: Sequence[dict[str, Any]], *, pool: str
) -> list[dict[str, Any]]:
    if pool == "t2_only":
        return assert_calibration_fit_set(receipts)
    return assert_multi_image_calibration_fit_set(receipts)


def _fold_normalize(
    x_tr: np.ndarray,
    x_te: np.ndarray,
    y_tr: np.ndarray,
    y_te: np.ndarray,
) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Standardize features and targets using training-fold statistics only."""
    x_mu = x_tr.mean(axis=0)
    x_sigma = np.where(x_tr.std(axis=0) < 1e-9, 1.0, x_tr.std(axis=0))
    y_mu = y_tr.mean(axis=0)
    y_sigma = np.where(y_tr.std(axis=0) < 1e-9, 1.0, y_tr.std(axis=0))
    x_tr_z = (x_tr - x_mu) / x_sigma
    x_te_z = (x_te - x_mu) / x_sigma
    y_tr_z = (y_tr - y_mu) / y_sigma
    y_te_z = (y_te - y_mu) / y_sigma
    return x_tr_z, x_te_z, y_tr_z, y_te_z


def _grouped_cv_normalized_mse(
    xs: np.ndarray,
    ys: np.ndarray,
    groups: Sequence[str],
    lam: float,
    *,
    preprocessing: PreprocessingMode = "global",
) -> float:
    unique_groups = sorted(set(groups))
    mse_acc = 0.0
    n_folds = 0
    if preprocessing == "global":
        xz, _, _ = _standardize(xs)
        y_mu = ys.mean(axis=0)
        y_sigma = np.where(ys.std(axis=0) < 1e-9, 1.0, ys.std(axis=0))
        yz = (ys - y_mu) / y_sigma
    for held in unique_groups:
        train_idx = [i for i, g in enumerate(groups) if g != held]
        test_idx = [i for i, g in enumerate(groups) if g == held]
        if not test_idx or not train_idx:
            continue
        if preprocessing == "global":
            x_tr, x_te = xz[train_idx], xz[test_idx]
            y_tr, y_te = yz[train_idx], yz[test_idx]
        else:
            x_tr, x_te = xs[train_idx], xs[test_idx]
            y_tr, y_te = ys[train_idx], ys[test_idx]
            x_tr, x_te, y_tr, y_te = _fold_normalize(x_tr, x_te, y_tr, y_te)
        pred_te = np.zeros_like(y_te)
        for c in range(ys.shape[1]):
            coef = _ridge_fit(x_tr, y_tr[:, c], lam)
            pred_te[:, c] = _ridge_predict(x_te, coef)
        mse_acc += float(np.mean((pred_te - y_te) ** 2))
        n_folds += 1
    return mse_acc / max(n_folds, 1)


def _pick_lambda_grouped_cv(
    xs: np.ndarray,
    ys: np.ndarray,
    groups: Sequence[str],
    *,
    preprocessing: PreprocessingMode = "global",
) -> float:
    best_lam = LAMBDA_GRID[0]
    best_mse = math.inf
    for lam in LAMBDA_GRID:
        mse = _grouped_cv_normalized_mse(
            xs, ys, groups, lam, preprocessing=preprocessing
        )
        if mse < best_mse - 1e-12 or (abs(mse - best_mse) < 1e-12 and lam > best_lam):
            best_mse = mse
            best_lam = lam
    return best_lam


def select_calibration_features(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
    min_features: int = 4,
    max_features: int = 8,
    preprocessing: PreprocessingMode = "global",
) -> tuple[tuple[str, ...], dict[str, Any]]:
    """Forward-select from v2+v1 candidate pool using grouped CV (calibration only)."""
    rows = _pool_rows_for_fit(receipts, pool=pool)
    groups = [workload_group_id(r) for r in rows]
    ys = np.vstack([observed_resource_vector(r) for r in rows])

    def _varying(names: Sequence[str]) -> list[str]:
        keep: list[str] = []
        for name in names:
            vals = [structural_feature_vector(r, feature_names=(name,))[0] for r in rows]
            if max(vals) - min(vals) > 1e-9:
                keep.append(name)
        return keep

    selected: list[str] = []
    remaining = _varying(FEATURE_CANDIDATE_POOL)
    cv_scores: list[dict[str, Any]] = []

    while len(selected) < max_features and remaining:
        best_name: str | None = None
        best_mse = math.inf
        for name in remaining:
            trial = tuple(selected + [name])
            xs = np.vstack([structural_feature_vector(r, feature_names=trial) for r in rows])
            lam = _pick_lambda_grouped_cv(xs, ys, groups, preprocessing=preprocessing)
            mse = _grouped_cv_normalized_mse(
                xs, ys, groups, lam, preprocessing=preprocessing
            )
            if mse < best_mse:
                best_mse = mse
                best_name = name
        if best_name is None:
            break
        if len(selected) >= min_features:
            prev_mse = cv_scores[-1]["grouped_cv_mse"] if cv_scores else math.inf
            if best_mse > prev_mse * (1.0 + 1e-4):
                break
        selected.append(best_name)
        remaining.remove(best_name)
        trial = tuple(selected)
        xs = np.vstack([structural_feature_vector(r, feature_names=trial) for r in rows])
        lam = _pick_lambda_grouped_cv(xs, ys, groups, preprocessing=preprocessing)
        cv_scores.append(
            {
                "n_features": len(selected),
                "feature_names": list(selected),
                "grouped_cv_mse": best_mse,
                "lambda": lam,
            }
        )

    if len(selected) < min_features:
        raise ValueError(f"feature selection produced {len(selected)} features (need ≥{min_features})")

    report = {
        "label": "projected",
        "method": "forward_grouped_cv",
        "inner_cv_preprocessing": preprocessing,
        "candidate_pool": list(FEATURE_CANDIDATE_POOL),
        "min_features": min_features,
        "max_features": max_features,
        "n_calibration_rows": len(rows),
        "pool": pool,
        "chosen_features": list(selected),
        "selection_trace": cv_scores,
    }
    return tuple(selected), report


def fit_predictive_model(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
    feature_names: Sequence[str] | None = None,
    preprocessing: PreprocessingMode = "global",
) -> TrackCPredictiveModel:
    """Fit ridge residuals on calibration receipts only; raises on any leak."""
    names = tuple(feature_names or FEATURE_NAMES_V2)
    pool_rows = _pool_rows_for_fit(receipts, pool=pool)
    if len(pool_rows) < 2:
        raise ValueError(
            f"need at least two calibration receipts for grouped CV; got {len(pool_rows)} "
            "(pending clean calibration receipts: pilot7_clean_v1 / t2_clean_v1)"
        )
    if len(names) >= len(pool_rows):
        raise ValueError(
            f"feature count {len(names)} must be strictly less than calibration rows {len(pool_rows)}"
        )

    xs = np.vstack([structural_feature_vector(r, feature_names=names) for r in pool_rows])
    ys = np.vstack([observed_resource_vector(r) for r in pool_rows])
    xz, mu, sigma = _standardize(xs)
    y_mu = ys.mean(axis=0)
    y_sigma = np.where(ys.std(axis=0) < 1e-9, 1.0, ys.std(axis=0))
    yz = (ys - y_mu) / y_sigma

    groups = [workload_group_id(r) for r in pool_rows]
    unique_groups = sorted(set(groups))
    best_lam = _pick_lambda_grouped_cv(xs, ys, groups, preprocessing=preprocessing)

    coefs: dict[str, np.ndarray] = {}
    for c, name in enumerate(RESOURCE_COORDS):
        coefs[name] = _ridge_fit(xz, yz[:, c], best_lam)

    model = TrackCPredictiveModel(
        lambda_=best_lam,
        feature_names=names,
        feature_mu=mu,
        feature_sigma=sigma,
        target_mu=y_mu,
        target_sigma=y_sigma,
        coefs=coefs,
        n_calibration=len(pool_rows),
        groups=unique_groups,
    )
    return model


def fit_production_model(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
) -> tuple[TrackCPredictiveModel, dict[str, Any]]:
    """Historical production predictor (global inner-CV standardization).

    Frozen bundles and replay gates depend on this path. New training should prefer
  ``fit_production_model_standard`` (fold-local inner-CV).
    """
    chosen, report = select_calibration_features(receipts, pool=pool, preprocessing="global")
    model = fit_predictive_model(receipts, pool=pool, feature_names=chosen)
    report["selected_feature_count"] = len(chosen)
    report["model_role"] = "historical_production"
    return model, report


def fit_production_model_standard(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
) -> tuple[TrackCPredictiveModel, dict[str, Any]]:
    """Fold-local inner grouped-CV (standard for future training; projected)."""
    chosen, report = select_calibration_features(
        receipts, pool=pool, preprocessing="fold_local"
    )
    model = fit_predictive_model(
        receipts, pool=pool, feature_names=chosen, preprocessing="fold_local"
    )
    report["selected_feature_count"] = len(chosen)
    report["model_role"] = "production_standard_foldlocal_cv"
    return model, report


def fit_balanced_sensitivity_model(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
) -> tuple[TrackCPredictiveModel, dict[str, Any]]:
    """57-row balanced pool; fold-local scaling in inner grouped CV only (projected)."""
    chosen, report = select_calibration_features(
        receipts, pool=pool, preprocessing="fold_local"
    )
    model = fit_predictive_model(
        receipts, pool=pool, feature_names=chosen, preprocessing="fold_local"
    )
    report["selected_feature_count"] = len(chosen)
    report["model_role"] = "balanced_sensitivity_foldlocal_cv"
    report["model_id"] = MODEL_ID_BALANCED_SENSITIVITY
    return model, report


def intercept_sensitivity_mae(
    model: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
) -> dict[str, Any]:
    """Blind MAE with ridge intercept zeroed vs full (projected diagnostic)."""
    base = evaluate_blind_extended(model, receipts)
    zeroed = TrackCPredictiveModel.from_dict(model.to_dict())
    for name in zeroed.coefs:
        zeroed.coefs[name] = zeroed.coefs[name].copy()
        zeroed.coefs[name][0] = 0.0
    zero = evaluate_blind_extended(zeroed, receipts)
    pooled_full = base.get("pooled_holdout_mae") or {}
    pooled_zero = zero.get("pooled_holdout_mae") or {}
    return {
        "label": "projected",
        "pooled_mae_with_intercept": pooled_full,
        "pooled_mae_intercept_zeroed": pooled_zero,
        "delta_slice_lutx_mae": (
            (pooled_zero.get("slice_lutx_mae") or 0) - (pooled_full.get("slice_lutx_mae") or 0)
            if pooled_full.get("slice_lutx_mae") is not None
            else None
        ),
        "delta_routed_fmax_mhz_mae": (
            (pooled_zero.get("routed_fmax_mhz_mae") or 0)
            - (pooled_full.get("routed_fmax_mhz_mae") or 0)
            if pooled_full.get("routed_fmax_mhz_mae") is not None
            else None
        ),
    }


def fit_reconciled_models(
    receipts: Sequence[dict[str, Any]],
    *,
    pool: str = "multi_image",
) -> tuple[TrackCPredictiveModel, TrackCPredictiveModel, dict[str, Any]]:
    full = fit_predictive_model(receipts, pool=pool, feature_names=FEATURE_NAMES_V2)
    selected, report = fit_production_model(receipts, pool=pool)
    report["full_feature_count"] = len(FEATURE_NAMES_V2)
    return full, selected, report


def _blind_summary_rows(rows: list[dict[str, Any]]) -> dict[str, Any]:
    by_family: dict[str, list[dict[str, Any]]] = {}
    for row in rows:
        fam = str(row.get("storage_style") or "unknown")
        by_family.setdefault(fam, []).append(row)

    family_summary: dict[str, Any] = {}
    for fam, fam_rows in sorted(by_family.items()):
        fmax_err = [r["error"]["routed_fmax_mhz"] for r in fam_rows]
        lut_err = [r["error"]["slice_lutx"] for r in fam_rows]
        family_summary[fam] = {
            "n": len(fam_rows),
            "slice_lutx_mae": float(np.mean(np.abs(lut_err))) if lut_err else None,
            "routed_fmax_mhz_mae": float(np.mean(np.abs(fmax_err))) if fmax_err else None,
        }
    return family_summary


def leave_one_image_size_cv(
    *,
    t2_calibration: Sequence[dict[str, Any]],
    t16_calibration: Sequence[dict[str, Any]],
    t16_blind: Sequence[dict[str, Any]],
    t16_blind_all_seeds: Sequence[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    """Honest size extrapolation: train one image cohort, evaluate on the other."""
    folds: dict[str, Any] = {}
    min_rows = 12  # enough rows for forward selection well below n

    if t2_calibration and t16_blind and len(t2_calibration) >= min_rows:
        t2_train = list(t2_calibration)
        for rec in t2_train:
            iid = str(rec.get("image_id") or "").upper()
            if iid != "T2":
                raise ValueError(
                    f"train_t2_test_t16: fit pool must be T2-only, got image_id={rec.get('image_id')!r}"
                )
        t16_in_fit = sum(1 for rec in t2_train if str(rec.get("image_id") or "").upper() == "T16")
        if t16_in_fit != 0:
            raise ValueError(f"train_t2_test_t16: expected zero T16 rows in fit, got {t16_in_fit}")
        m_t2, sel_t2 = fit_production_model(t2_train, pool="t2_only")
        rep_t16 = evaluate_blind(m_t2, t16_blind, blind_cohort="loo_train_t2_test_t16")
        folds["train_t2_test_t16"] = {
            "n_train": len(t2_train),
            "n_test": len(t16_blind),
            "fit_t16_row_count": 0,
            "lambda": m_t2.lambda_,
            "selected_features": list(m_t2.feature_names),
            "feature_selection": sel_t2,
            "by_storage_family": rep_t16["by_storage_family"],
            "overall": _aggregate_mae(rep_t16["evaluations"]),
        }

    if t16_calibration and t2_calibration and len(t16_calibration) >= min_rows:
        t16_train = list(t16_calibration)
        m_t16, sel_t16 = fit_production_model(t16_train, pool="multi_image")
        rep_t2 = evaluate_blind(
            m_t16,
            t2_calibration,
            blind_cohort="loo_train_t16_test_t2",
            require_blind_partition=False,
        )
        folds["train_t16_cal_test_t2_cal"] = {
            "n_train": len(t16_train),
            "n_test": len(t2_calibration),
            "lambda": m_t16.lambda_,
            "selected_features": list(m_t16.feature_names),
            "feature_selection": sel_t16,
            "by_storage_family": rep_t2["by_storage_family"],
            "overall": _aggregate_mae(rep_t2["evaluations"]),
            "note": "T16 train rows are calibration-width holdout_size receipts only.",
        }

    diag: dict[str, Any] = {}
    if t16_blind_all_seeds and t2_calibration and len(t2_calibration) >= min_rows:
        m_prod, _sel = fit_production_model(t2_calibration, pool="t2_only")
        mixed = evaluate_blind(m_prod, t16_blind_all_seeds, blind_cohort="t16_mixed_t2_train_diagnostic")
        diag["t2_train_only_eval_on_all_t16_holdout_seeds"] = {
            "n_test": len(t16_blind_all_seeds),
            "note": "Includes replication seeds beyond 7/13/29; not the preregistered LOO test.",
            "by_storage_family": mixed.get("by_storage_family"),
            "overall": _aggregate_mae(mixed.get("evaluations") or []),
        }
    if folds:
        folds["train_t2_test_t16"]["evidence"] = (
            "projected LOO: T2-only ridge; T16 holdout_size implementation seed 7 (25 rows)."
        )
    out: dict[str, Any] = {"label": "projected", "folds": folds}
    if diag:
        out["diagnostics"] = diag
    return out


def _aggregate_mae(evaluations: Sequence[dict[str, Any]]) -> dict[str, float | None]:
    if not evaluations:
        return {}
    keys = ("slice_lutx", "ramb36_equiv", "slice_ffx", "routed_fmax_mhz")
    out: dict[str, float | None] = {}
    for k in keys:
        vals = [abs(float(e["abs_error"][k])) for e in evaluations]
        out[f"{k}_mae"] = float(np.mean(vals)) if vals else None
    return out


def evaluate_blind(
    model: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
    *,
    blind_cohort: str = "t2_clean_v1",
    require_blind_partition: bool = True,
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for rec in receipts:
        if require_blind_partition:
            assert_pool_receipt(rec, "blind_validation", require_fit_eligible=False)
        obs = observed_resource_vector(rec)
        pred_doc = model.predict(rec)
        pred = np.array(
            [pred_doc["coordinates"][n]["value"] for n in model.coord_names],
            dtype=np.float64,
        )
        err = pred - obs
        rows.append(
            {
                "configuration_id": rec.get("configuration_id"),
                "partition": rec.get("partition"),
                "storage_style": rec.get("storage_style"),
                "read_parallelism_p": rec.get("read_parallelism_p"),
                "implementation_seed": int((rec.get("seed") or {}).get("implementation") or 0),
                "observed": {n: float(obs[i]) for i, n in enumerate(model.coord_names)},
                "predicted": {n: float(pred[i]) for i, n in enumerate(model.coord_names)},
                "error": {n: float(err[i]) for i, n in enumerate(model.coord_names)},
                "abs_error": {n: float(abs(err[i])) for i, n in enumerate(model.coord_names)},
            }
        )
    by_family: dict[str, list[dict[str, Any]]] = {}
    for row in rows:
        fam = str(row.get("storage_style") or "unknown")
        by_family.setdefault(fam, []).append(row)

    family_summary: dict[str, Any] = {}
    for fam, fam_rows in sorted(by_family.items()):
        lut_err = [r["error"]["slice_lutx"] for r in fam_rows]
        ff_err = [r["error"]["slice_ffx"] for r in fam_rows]
        bram_err = [r["error"]["ramb36_equiv"] for r in fam_rows]
        fmax_err = [r["error"]["routed_fmax_mhz"] for r in fam_rows]
        family_summary[fam] = {
            "n": len(fam_rows),
            "slice_lutx_mae": float(np.mean(np.abs(lut_err))) if lut_err else None,
            "slice_lutx_rmse": float(np.sqrt(np.mean(np.square(lut_err)))) if lut_err else None,
            "slice_ffx_mae": float(np.mean(np.abs(ff_err))) if ff_err else None,
            "ramb36_equiv_mae": float(np.mean(np.abs(bram_err))) if bram_err else None,
            "routed_fmax_mhz_mae": float(np.mean(np.abs(fmax_err))) if fmax_err else None,
            "routed_fmax_mhz_rmse": float(np.sqrt(np.mean(np.square(fmax_err)))) if fmax_err else None,
        }

    return {
        "label": "projected",
        "blind_cohort": blind_cohort,
        "evaluations": rows,
        "by_storage_family": family_summary,
    }


def _mae_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
    if not rows:
        return {"n": 0, "slice_lutx_mae": None, "routed_fmax_mhz_mae": None}
    lut = [r["abs_error"]["slice_lutx"] for r in rows]
    fmax = [r["abs_error"]["routed_fmax_mhz"] for r in rows]
    return {
        "n": len(rows),
        "slice_lutx_mae": float(np.mean(lut)),
        "routed_fmax_mhz_mae": float(np.mean(fmax)),
    }


def evaluate_blind_extended(
    model: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
) -> dict[str, Any]:
    base = evaluate_blind(model, receipts)
    rows = base["evaluations"]
    by_seed: dict[str, list[dict[str, Any]]] = {}
    for row in rows:
        seed = str(int(row.get("implementation_seed") or 0))
        by_seed.setdefault(seed, []).append(row)
    per_seed_summary = {seed: _mae_summary(rlist) for seed, rlist in sorted(by_seed.items())}
    pooled = _mae_summary(rows)
    base["by_implementation_seed"] = per_seed_summary
    base["pooled_holdout_mae"] = pooled
    base["model_feature_count"] = len(model.feature_names)
    base["model_feature_names"] = list(model.feature_names)
    return base


def compare_blind_models(
    full: TrackCPredictiveModel,
    trimmed: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
) -> dict[str, Any]:
    full_report = evaluate_blind_extended(full, receipts)
    trim_report = evaluate_blind_extended(trimmed, receipts)
    return {
        "label": "projected",
        "blind_cohort": "t2_clean_v1",
        "holdout_partition": "holdout_width",
        "holdout_p": [4, 16],
        "full_model": {
            "feature_count": len(full.feature_names),
            "feature_names": list(full.feature_names),
            "lambda": full.lambda_,
            "by_storage_family": full_report["by_storage_family"],
            "pooled_holdout_mae": full_report["pooled_holdout_mae"],
            "by_implementation_seed": full_report["by_implementation_seed"],
        },
        "trimmed_model": {
            "feature_count": len(trimmed.feature_names),
            "feature_names": list(trimmed.feature_names),
            "lambda": trimmed.lambda_,
            "by_storage_family": trim_report["by_storage_family"],
            "pooled_holdout_mae": trim_report["pooled_holdout_mae"],
            "by_implementation_seed": trim_report["by_implementation_seed"],
        },
    }


def fit_eligibility_report(receipt: dict[str, Any]) -> dict[str, Any]:
    from eval.track_c.receipt_gate import blind_validation_eligible

    cal_ok, cal_reason = calibration_fit_eligible(receipt)
    blind_ok, blind_reason = blind_validation_eligible(receipt)
    return {
        "configuration_id": receipt.get("configuration_id"),
        "calibration_fit_ok": cal_ok,
        "calibration_fit_reason": cal_reason,
        "blind_validation_ok": blind_ok,
        "blind_validation_reason": blind_reason,
    }


def try_fit_or_pending(receipts: Sequence[dict[str, Any]], *, multi_image: bool = True) -> dict[str, Any]:
    if multi_image:
        eligible = [r for r in receipts if multi_image_calibration_fit_eligible(r)[0]]
    else:
        eligible = [r for r in receipts if calibration_fit_eligible(r)[0]]
    if len(eligible) < 2:
        return {
            "status": "pending_clean_calibration_receipts",
            "eligible_count": len(eligible),
            "message": (
                "No committed calibration cohort with post-ADR-081 physical census "
                "(pilot7_clean_v1 / t2_clean_v1 pending)."
            ),
            "model": None,
        }
    pool_kind = "multi_image" if multi_image else "t2_only"
    min_rows = len(FEATURE_NAMES_V2) + 2
    if len(eligible) >= min_rows:
        model, feature_selection = fit_production_model(
            eligible, pool=pool_kind if multi_image else "t2_only"
        )
        return {
            "status": "fitted",
            "eligible_count": len(eligible),
            "model": model.to_dict(),
            "feature_selection": feature_selection,
        }
    model = fit_predictive_model(eligible, pool=pool_kind)
    return {"status": "fitted", "eligible_count": len(eligible), "model": model.to_dict()}


def write_model_json(path: str | Path, model: TrackCPredictiveModel) -> None:
    out = Path(path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(model.to_dict(), indent=2) + "\n")