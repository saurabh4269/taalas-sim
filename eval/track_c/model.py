#!/usr/bin/env python3
"""Grouped ridge residual model for Track C (calibration fit, blind validation)."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Sequence

import numpy as np

from eval.storage_model import MACRO_TRITS, predict as structural_predict
from eval.track_c.receipt_gate import assert_pool_receipt, calibration_fit_eligible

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


def structural_feature_vector(receipt: dict[str, Any]) -> np.ndarray:
    style = str(receipt.get("storage_style") or "").lower()
    p = int(receipt.get("read_parallelism_p") or 1)
    n_trits = int(receipt.get("macro_trits") or MACRO_TRITS)
    analytic = _analytic_style(style)
    base = structural_predict(analytic, p, n_trits=n_trits)
    feats: list[float] = [
        math.log2(max(p, 1)),
        float(p),
        float(n_trits),
        float(base["lut_storage_sites"]),
        float(base["lut_read_sites"]),
        float(base["ramb36_equiv"]),
        float(base["read_path_depth"]),
    ]
    one_hot = [1.0 if style == fam else 0.0 for fam in FAMILY_ORDER]
    return np.array(feats + one_hot, dtype=np.float64)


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
    feature_mu: np.ndarray = field(default_factory=lambda: np.zeros(1))
    feature_sigma: np.ndarray = field(default_factory=lambda: np.ones(1))
    coefs: dict[str, np.ndarray] = field(default_factory=dict)
    target_mu: np.ndarray = field(default_factory=lambda: np.zeros(len(RESOURCE_COORDS)))
    target_sigma: np.ndarray = field(default_factory=lambda: np.ones(len(RESOURCE_COORDS)))
    n_calibration: int = 0
    groups: list[str] = field(default_factory=list)

    def predict(self, receipt: dict[str, Any]) -> dict[str, Any]:
        x = structural_feature_vector(receipt)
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
        return {
            "label": "projected",
            "model_id": "track_c_ridge_residual_v1",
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


def fit_predictive_model(receipts: Sequence[dict[str, Any]]) -> TrackCPredictiveModel:
    """Fit ridge residuals on calibration receipts only; raises on any leak."""
    pool = assert_calibration_fit_set(receipts)
    if len(pool) < 2:
        raise ValueError(
            f"need at least two calibration receipts for grouped CV; got {len(pool)} "
            "(pending clean calibration receipts: pilot7_clean_v1 / t2_clean_v1)"
        )

    xs = np.vstack([structural_feature_vector(r) for r in pool])
    ys = np.vstack([observed_resource_vector(r) for r in pool])
    xz, mu, sigma = _standardize(xs)
    y_mu = ys.mean(axis=0)
    y_sigma = np.where(ys.std(axis=0) < 1e-9, 1.0, ys.std(axis=0))
    yz = (ys - y_mu) / y_sigma

    groups = [workload_group_id(r) for r in pool]
    unique_groups = sorted(set(groups))

    best_lam = LAMBDA_GRID[0]
    best_mse = math.inf
    for lam in LAMBDA_GRID:
        mse_acc = 0.0
        for held in unique_groups:
            train_idx = [i for i, g in enumerate(groups) if g != held]
            test_idx = [i for i, g in enumerate(groups) if g == held]
            if not test_idx or not train_idx:
                continue
            x_tr, x_te = xz[train_idx], xz[test_idx]
            y_tr, y_te = yz[train_idx], yz[test_idx]
            pred_te = np.zeros_like(y_te)
            for c, name in enumerate(RESOURCE_COORDS):
                coef = _ridge_fit(x_tr, y_tr[:, c], lam)
                pred_te[:, c] = _ridge_predict(x_te, coef)
            mse_acc += float(np.mean((pred_te - y_te) ** 2))
        mse = mse_acc / max(len(unique_groups), 1)
        if mse < best_mse - 1e-12 or (abs(mse - best_mse) < 1e-12 and lam > best_lam):
            best_mse = mse
            best_lam = lam

    coefs: dict[str, np.ndarray] = {}
    for c, name in enumerate(RESOURCE_COORDS):
        coefs[name] = _ridge_fit(xz, yz[:, c], best_lam)

    model = TrackCPredictiveModel(
        lambda_=best_lam,
        feature_mu=mu,
        feature_sigma=sigma,
        target_mu=y_mu,
        target_sigma=y_sigma,
        coefs=coefs,
        n_calibration=len(pool),
        groups=unique_groups,
    )
    return model


def evaluate_blind(
    model: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
    *,
    blind_cohort: str = "t2_clean_v1",
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for rec in receipts:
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


def fit_eligibility_report(receipt: dict[str, Any]) -> dict[str, Any]:
    cal_ok, cal_reason = calibration_fit_eligible(receipt)
    blind_ok, blind_reason = blind_validation_eligible(receipt)
    return {
        "configuration_id": receipt.get("configuration_id"),
        "calibration_fit_ok": cal_ok,
        "calibration_fit_reason": cal_reason,
        "blind_validation_ok": blind_ok,
        "blind_validation_reason": blind_reason,
    }


def try_fit_or_pending(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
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
    model = fit_predictive_model(eligible)
    return {"status": "fitted", "eligible_count": len(eligible), "model": model.to_dict()}


def write_model_json(path: str | Path, model: TrackCPredictiveModel) -> None:
    out = Path(path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(model.to_dict(), indent=2) + "\n")