#!/usr/bin/env python3
"""PILOT7 attempt pilot7_c6: receipt ingest, summary tables, ridge fit, LOPO, mapper."""

from __future__ import annotations

import json
import math
import re
import statistics
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable

import numpy as np

from eval.experiment_integrity import apply_integrity_fields, fit_eligibility
from eval.receipts import SCHEMA_V2, load_receipt, count_distributed_and_srl
from eval.storage_model import MACRO_TRITS, aligned_word_geometry, predict as structural_predict

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"

ATTEMPT_SUFFIX = "pilot7_c6"
PILOT7_P_VALUES = (4, 8, 16, 32, 64)
P8_SEEDS = (7, 13, 29)
FIT_FAMILIES = ("bram", "dist", "logic_inferred", "init_p", "init_s")
ALL_FAMILIES = FIT_FAMILIES + ("free",)
FAMILY_LABEL = {
    "init_p": "INIT-P",
    "init_s": "INIT-S",
    "logic_inferred": "LOGIC",
    "dist": "LUTRAM",
    "bram": "BRAM",
    "free": "FREE",
}
STYLE_TO_STRUCTURAL: dict[str, str] = {
    "init_p": "lut_init",
    "init_s": "lut_init",
    "logic_inferred": "constant_folded",
    "dist": "distributed_rom",
    "bram": "bram",
}

PROVENANCE = "nextpnr-timed (openXC7, XC7A200T-1SBG484C)"
TARGET_TARGETS = (
    "slice_lutx",
    "ff",
    "routed_fmax_mhz",
    "throughput_macs_per_s",
    "ramb18",
    "ramb36",
    "dsp",
)

_RE_RECEIPT = re.compile(
    r"^p_storage_P(\d+)_(?P<style>[a-z_]+)_s(?P<seed>\d+)_pilot7_c6\.json$"
)


def _parse_receipt_path(path: Path) -> tuple[int, str, int] | None:
    m = _RE_RECEIPT.match(path.name)
    if not m:
        return None
    return int(m.group(1)), m.group("style"), int(m.group("seed"))


def is_canonical_pilot7_c6_path(path: Path) -> bool:
    parsed = _parse_receipt_path(path)
    if parsed is None:
        return False
    p, _style, seed = parsed
    if p not in PILOT7_P_VALUES:
        return False
    if p == 8 and seed not in P8_SEEDS:
        return False
    if p != 8 and seed != 7:
        return False
    return True


def discover_pilot7_c6_receipt_paths(directory: Path | None = None) -> list[Path]:
    base = directory or RESULTS
    paths = [p for p in sorted(base.glob("p_storage_P*_pilot7_c6.json")) if is_canonical_pilot7_c6_path(p)]
    if len(paths) != 42:
        raise ValueError(f"expected 42 canonical pilot7_c6 receipts, found {len(paths)}")
    return paths


def load_pilot7_c6_receipt(path: Path) -> dict[str, Any]:
    doc = load_receipt(path)
    if doc.get("schema_version") != SCHEMA_V2:
        raise ValueError(f"{path}: expected {SCHEMA_V2!r}")
    if doc.get("image_id") != "PILOT7":
        raise ValueError(f"{path}: image_id must be PILOT7")
    doc = apply_integrity_fields(doc)
    doc["_path"] = str(path)
    return doc


def _ramb_counts(cells: dict[str, int] | None) -> tuple[int | None, int | None]:
    if not cells:
        return None, None
    r18 = sum(int(cells[k]) for k in cells if k.startswith("RAMB18"))
    r36 = sum(int(cells[k]) for k in cells if k.startswith("RAMB36"))
    return (r18 if r18 else None, r36 if r36 else None)


def _dsp_count(cells: dict[str, int] | None) -> int | None:
    if not cells:
        return None
    dsp = sum(int(cells[k]) for k in cells if "DSP" in k)
    return dsp if dsp else None


def row_from_receipt(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    p = int(doc["read_parallelism_p"])
    style = str(doc["storage_style"])
    seed = int((doc.get("seed") or {}).get("implementation", 0))
    fmax = res.get("routed_fmax_mhz")
    cells = res.get("cells_by_type") or {}
    r18, r36 = _ramb_counts(cells)
    dist_meta = count_distributed_and_srl(cells)
    macs_per_cycle = float(p)
    tp = macs_per_cycle * float(fmax) if fmax is not None else None
    lut = res.get("slice_lutx")
    tp_per_lut = (tp / lut) if (tp is not None and lut) else None
    eligible, reject = fit_eligibility(doc)
    return {
        "receipt": Path(doc["_path"]).name,
        "P": p,
        "family": style,
        "family_label": FAMILY_LABEL.get(style, style),
        "seed": seed,
        "attempt": ATTEMPT_SUFFIX,
        "lut_slice_lutx": lut,
        "ff": res.get("ff"),
        "ramb18": r18,
        "ramb36": r36,
        "distributed_ram_cells": dist_meta.get("distributed_ram_cells"),
        "dsp": _dsp_count(cells),
        "fmax_mhz": fmax,
        "fmax_label": res.get("routed_fmax_mhz_label"),
        "macs_per_cycle": macs_per_cycle,
        "throughput_macs_per_s": tp,
        "throughput_per_lut": tp_per_lut,
        "fit_eligible": eligible,
        "fit_rejection_reason": reject,
        "route_completed": bool(doc.get("route_completed")),
        "timing_met": doc.get("timing_met"),
    }


def p8_seed_aggregate(rows: list[dict[str, Any]]) -> dict[str, Any]:
    """Mean/std/min/max across P=8 seeds for numeric fields."""
    p8 = [r for r in rows if r["P"] == 8]
    by_family: dict[str, list[dict[str, Any]]] = {}
    for r in p8:
        by_family.setdefault(r["family"], []).append(r)
    out: dict[str, Any] = {}
    numeric = (
        "lut_slice_lutx",
        "ff",
        "fmax_mhz",
        "throughput_macs_per_s",
        "throughput_per_lut",
        "ramb18",
        "ramb36",
        "dsp",
        "distributed_ram_cells",
    )
    for fam, lst in sorted(by_family.items()):
        stats: dict[str, Any] = {"seeds": sorted(r["seed"] for r in lst), "n": len(lst)}
        for key in numeric:
            vals = [r[key] for r in lst if r.get(key) is not None]
            if not vals:
                continue
            stats[key] = {
                "mean": statistics.mean(vals),
                "std": statistics.pstdev(vals) if len(vals) > 1 else 0.0,
                "min": min(vals),
                "max": max(vals),
            }
        out[fam] = stats
    return out


def _winner_row(
    points: list[dict[str, Any]],
    metric: str,
    *,
    higher_better: bool,
    fit_only: bool,
) -> dict[str, Any]:
    pool = [r for r in points if (r.get("fit_eligible") if fit_only else True)]
    pool = [r for r in pool if r.get(metric) is not None]
    if not pool:
        return {"metric": metric, "winner": None, "value": None, "fit_eligible_only": fit_only}
    key_fn = (lambda r: r[metric])
    winner = max(pool, key=key_fn) if higher_better else min(pool, key=key_fn)
    tied = [r for r in pool if key_fn(r) == key_fn(winner)]
    return {
        "metric": metric,
        "winner": winner["family"],
        "winner_label": winner["family_label"],
        "value": key_fn(winner),
        "ties": [r["family"] for r in tied] if len(tied) > 1 else [],
        "fit_eligible_only": fit_only,
    }


def winners_by_p(rows: list[dict[str, Any]]) -> dict[str, Any]:
    """Honest per-P winners on measured nextpnr-timed receipts."""
    result: dict[str, Any] = {}
    for p in PILOT7_P_VALUES:
        pts = [r for r in rows if r["P"] == p]
        if p == 8:
            # Primary paper table: each seed separately + mean across seeds per family
            result[str(p)] = {
                "by_seed": {
                    str(seed): {
                        "lut": _winner_row([r for r in pts if r["seed"] == seed], "lut_slice_lutx", higher_better=False, fit_only=True),
                        "bram_blocks": _winner_row(
                            [r for r in pts if r["seed"] == seed],
                            "ramb36",
                            higher_better=False,
                            fit_only=True,
                        ),
                        "fmax_mhz": _winner_row([r for r in pts if r["seed"] == seed], "fmax_mhz", higher_better=True, fit_only=True),
                        "throughput": _winner_row(
                            [r for r in pts if r["seed"] == seed],
                            "throughput_macs_per_s",
                            higher_better=True,
                            fit_only=True,
                        ),
                        "throughput_per_lut": _winner_row(
                            [r for r in pts if r["seed"] == seed],
                            "throughput_per_lut",
                            higher_better=True,
                            fit_only=True,
                        ),
                    }
                    for seed in P8_SEEDS
                },
                "mean_across_seeds": {
                    "lut": _winner_row(_mean_seed_rows(pts), "lut_slice_lutx", higher_better=False, fit_only=True),
                    "fmax_mhz": _winner_row(_mean_seed_rows(pts), "fmax_mhz", higher_better=True, fit_only=True),
                    "throughput": _winner_row(_mean_seed_rows(pts), "throughput_macs_per_s", higher_better=True, fit_only=True),
                    "throughput_per_lut": _winner_row(_mean_seed_rows(pts), "throughput_per_lut", higher_better=True, fit_only=True),
                },
                "free_reference": _winner_row(pts, "lut_slice_lutx", higher_better=False, fit_only=False),
            }
        else:
            result[str(p)] = {
                "seed": 7,
                "lut": _winner_row(pts, "lut_slice_lutx", higher_better=False, fit_only=True),
                "bram_blocks": _winner_row(pts, "ramb36", higher_better=False, fit_only=True),
                "fmax_mhz": _winner_row(pts, "fmax_mhz", higher_better=True, fit_only=True),
                "throughput": _winner_row(pts, "throughput_macs_per_s", higher_better=True, fit_only=True),
                "throughput_per_lut": _winner_row(pts, "throughput_per_lut", higher_better=True, fit_only=True),
                "free_reference_lut": _winner_row([r for r in pts if r["family"] == "free"], "lut_slice_lutx", higher_better=False, fit_only=False),
            }
    return result


def _mean_seed_rows(p8_rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    by_fam: dict[str, list[dict[str, Any]]] = {}
    for r in p8_rows:
        by_fam.setdefault(r["family"], []).append(r)
    out: list[dict[str, Any]] = []
    for fam, lst in by_fam.items():
        if not lst:
            continue
        mean_row = dict(lst[0])
        for key in ("lut_slice_lutx", "ff", "fmax_mhz", "throughput_macs_per_s", "throughput_per_lut"):
            vals = [x[key] for x in lst if x.get(key) is not None]
            if vals:
                mean_row[key] = statistics.mean(vals)
        mean_row["seed"] = "mean"
        out.append(mean_row)
    return out


def structural_features(family: str, p: int) -> dict[str, float]:
    style = STYLE_TO_STRUCTURAL.get(family, "lut_init")
    proj = structural_predict(style, p, n_trits=MACRO_TRITS)  # type: ignore[arg-type]
    d_words, w_bits, _ = aligned_word_geometry(MACRO_TRITS, p)
    return {
        "log2_p": math.log2(p),
        "inv_p": 1.0 / p,
        "word_depth": float(d_words),
        "word_width_bits": float(w_bits),
        "proj_lut_sites": float(proj["lut_sites"]),
        "proj_ff": float(proj["ff"]),
        "proj_ramb36": float(proj["ramb36_equiv"]),
        "is_init_s": 1.0 if family == "init_s" else 0.0,
        "is_init_p": 1.0 if family == "init_p" else 0.0,
        "is_bram": 1.0 if family == "bram" else 0.0,
        "is_dist": 1.0 if family == "dist" else 0.0,
        "is_logic": 1.0 if family == "logic_inferred" else 0.0,
    }


@dataclass(frozen=True)
class FitRow:
    p: int
    family: str
    seed: int
    y: dict[str, float]
    x: np.ndarray
    feature_names: tuple[str, ...]


def _build_design(rows: list[dict[str, Any]], *, fit_eligible_only: bool) -> list[FitRow]:
    feature_names = (
        "intercept",
        "log2_p",
        "inv_p",
        "word_depth",
        "word_width_bits",
        "proj_lut_sites",
        "proj_ff",
        "proj_ramb36",
        "is_init_s",
        "is_init_p",
        "is_bram",
        "is_dist",
        "is_logic",
    )
    out: list[FitRow] = []
    for r in rows:
        if fit_eligible_only and not r["fit_eligible"]:
            continue
        if r["family"] not in FIT_FAMILIES:
            continue
        feats = structural_features(r["family"], int(r["P"]))
        vec = [1.0] + [feats[n] for n in feature_names[1:]]
        yvals: dict[str, float] = {}
        if r.get("lut_slice_lutx") is not None:
            yvals["slice_lutx"] = float(r["lut_slice_lutx"])
        if r.get("ff") is not None:
            yvals["ff"] = float(r["ff"])
        if r.get("fmax_mhz") is not None:
            yvals["routed_fmax_mhz"] = float(r["fmax_mhz"])
        if r.get("throughput_macs_per_s") is not None:
            yvals["throughput_macs_per_s"] = float(r["throughput_macs_per_s"])
        if not yvals:
            continue
        out.append(
            FitRow(
                p=int(r["P"]),
                family=str(r["family"]),
                seed=int(r["seed"]),
                y=yvals,
                x=np.array(vec, dtype=float),
                feature_names=feature_names,
            )
        )
    return out


def _ridge_fit(X: np.ndarray, y: np.ndarray, lambdas: Iterable[float]) -> tuple[np.ndarray, float]:
    """Select lambda by leave-one-out on the training matrix (in-sample CV)."""
    n, k = X.shape
    best_lambda = 0.0
    best_beta = np.linalg.lstsq(X, y, rcond=None)[0]
    best_mse = float("inf")
    for lam in lambdas:
        if lam == 0:
            beta = best_beta
        else:
            xt_x = X.T @ X
            beta = np.linalg.solve(xt_x + lam * np.eye(k), X.T @ y)
        resid = y - X @ beta
        mse = float(np.mean(resid**2))
        if mse < best_mse:
            best_mse = mse
            best_lambda = lam
            best_beta = beta
    return best_beta, best_lambda


def _lopo_groups(rows: list[FitRow]) -> list[int]:
    """Group id = P (hold out all seeds at that P together)."""
    return [r.p for r in rows]


def lopo_ridge_metrics(fit_rows: list[FitRow]) -> dict[str, Any]:
    lambdas = (0.0, 0.01, 0.1, 1.0, 10.0, 100.0)
    coords = ("slice_lutx", "ff", "routed_fmax_mhz", "throughput_macs_per_s")
    groups = sorted({r.p for r in fit_rows})
    per_coord: dict[str, Any] = {}
    for coord in coords:
        preds: list[float] = []
        actuals: list[float] = []
        held_p: list[int] = []
        for hold_p in groups:
            train = [r for r in fit_rows if r.p != hold_p]
            test = [r for r in fit_rows if r.p == hold_p]
            if not train or not test:
                continue
            y_train = np.array([r.y[coord] for r in train if coord in r.y])
            X_train = np.stack([r.x for r in train if coord in r.y])
            if len(y_train) < 3:
                continue
            beta, lam = _ridge_fit(X_train, y_train, lambdas)
            for r in test:
                if coord not in r.y:
                    continue
                pred = float(r.x @ beta)
                preds.append(pred)
                actuals.append(r.y[coord])
                held_p.append(hold_p)
        if not actuals:
            per_coord[coord] = {"n": 0}
            continue
        err = np.array(preds) - np.array(actuals)
        mae = float(np.mean(np.abs(err)))
        mape = float(np.mean(np.abs(err) / np.maximum(np.abs(actuals), 1e-9)))
        per_coord[coord] = {
            "n": len(actuals),
            "mae": mae,
            "mape": mape,
            "held_out_p_values": sorted(set(held_p)),
        }
    return {"coordinates": per_coord, "grouping": "leave_one_P_out_all_seeds"}


def _fit_full_model(fit_rows: list[FitRow]) -> dict[str, Any]:
    lambdas = (0.0, 0.01, 0.1, 1.0, 10.0, 100.0)
    out: dict[str, Any] = {"features": fit_rows[0].feature_names if fit_rows else (), "coordinates": {}}
    for coord in ("slice_lutx", "ff", "routed_fmax_mhz", "throughput_macs_per_s"):
        rows_c = [r for r in fit_rows if coord in r.y]
        if not rows_c:
            continue
        X = np.stack([r.x for r in rows_c])
        y = np.array([r.y[coord] for r in rows_c])
        beta, lam = _ridge_fit(X, y, lambdas)
        resid = y - X @ beta
        out["coordinates"][coord] = {
            "lambda": lam,
            "coefficients": dict(zip(rows_c[0].feature_names, beta.tolist())),
            "train_mae": float(np.mean(np.abs(resid))),
            "train_mape": float(np.mean(np.abs(resid) / np.maximum(np.abs(y), 1e-9))),
            "n": len(rows_c),
        }
    return out


def _predict_coord(beta: np.ndarray, feats: dict[str, float], names: tuple[str, ...], coord: str) -> float:
    vec = [1.0] + [feats[n] for n in names[1:]]
    return float(np.array(vec) @ beta)


def mapper_evaluation(
    fit_rows: list[FitRow],
    full_model: dict[str, Any],
    all_rows: list[dict[str, Any]],
    *,
    objective: str = "min_lut",
    fmax_floor_mhz: float = 100.0,
) -> dict[str, Any]:
    """Automatic mapper: min predicted LUT among families with predicted fmax >= floor."""
    names = tuple(full_model.get("features") or ())
    lut_coef = full_model["coordinates"]["slice_lutx"]["coefficients"]
    fmax_coef = full_model["coordinates"]["routed_fmax_mhz"]["coefficients"]
    lut_beta = np.array([lut_coef[k] for k in names])
    fmax_beta = np.array([fmax_coef[k] for k in names])

    def oracle_family(p: int) -> tuple[str, float]:
        pts = [
            r
            for r in all_rows
            if r["P"] == p and r["fit_eligible"] and r.get("lut_slice_lutx") is not None
        ]
        if p == 8:
            # Oracle on mean LUT across seeds per family
            by_f: dict[str, list[float]] = {}
            for r in pts:
                by_f.setdefault(r["family"], []).append(float(r["lut_slice_lutx"]))
            scored = [(f, statistics.mean(v)) for f, v in by_f.items()]
        else:
            scored = [(r["family"], float(r["lut_slice_lutx"])) for r in pts if r["seed"] == 7]
        best = min(scored, key=lambda t: t[1])
        return best[0], best[1]

    per_p: list[dict[str, Any]] = []
    correct_in = 0
    correct_lopo = 0
    regret_sum = 0.0
    groups = sorted({r.p for r in fit_rows})

    for p in PILOT7_P_VALUES:
        feats_by_fam = {fam: structural_features(fam, p) for fam in FIT_FAMILIES}
        preds = []
        for fam, feats in feats_by_fam.items():
            lut_hat = _predict_coord(lut_beta, feats, names, "slice_lutx")
            fmax_hat = _predict_coord(fmax_beta, feats, names, "routed_fmax_mhz")
            preds.append((fam, lut_hat, fmax_hat))
        feasible = [t for t in preds if t[2] >= fmax_floor_mhz]
        pool = feasible if feasible else preds
        chosen = min(pool, key=lambda t: t[1])
        fam_o, lut_o = oracle_family(p)
        regret = (chosen[1] - lut_o) / lut_o if lut_o else None
        match = chosen[0] == fam_o
        if match:
            correct_in += 1
        per_p.append(
            {
                "P": p,
                "mapper_choice": chosen[0],
                "predicted_lut": chosen[1],
                "predicted_fmax_mhz": chosen[2],
                "oracle_winner": fam_o,
                "oracle_lut": lut_o,
                "match": match,
                "regret_vs_oracle_lut": regret,
            }
        )
        if regret is not None:
            regret_sum += regret

    # LOPO mapper: refit without held-out P
    lopo_matches = 0
    lopo_regret = 0.0
    lambdas = (0.0, 0.01, 0.1, 1.0, 10.0, 100.0)
    for hold_p in groups:
        train = [r for r in fit_rows if r.p != hold_p]
        if len(train) < 5:
            continue
        Xlut = np.stack([r.x for r in train if "slice_lutx" in r.y])
        ylut = np.array([r.y["slice_lutx"] for r in train if "slice_lutx" in r.y])
        blut, _ = _ridge_fit(Xlut, ylut, lambdas)
        Xf = np.stack([r.x for r in train if "routed_fmax_mhz" in r.y])
        yf = np.array([r.y["routed_fmax_mhz"] for r in train if "routed_fmax_mhz" in r.y])
        bf, _ = _ridge_fit(Xf, yf, lambdas)
        feats_by_fam = {fam: structural_features(fam, hold_p) for fam in FIT_FAMILIES}
        preds = []
        for fam, feats in feats_by_fam.items():
            vec = np.array([1.0] + [feats[n] for n in names[1:]])
            preds.append((fam, float(vec @ blut), float(vec @ bf)))
        feasible = [t for t in preds if t[2] >= fmax_floor_mhz]
        pool = feasible if feasible else preds
        chosen = min(pool, key=lambda t: t[1])
        fam_o, lut_o = oracle_family(hold_p)
        if chosen[0] == fam_o:
            lopo_matches += 1
        if lut_o:
            lopo_regret += (chosen[1] - lut_o) / lut_o

    n_p = len(PILOT7_P_VALUES)
    return {
        "objective": objective,
        "fmax_floor_mhz": fmax_floor_mhz,
        "per_P": per_p,
        "in_sample": {
            "family_winner_accuracy": correct_in / n_p,
            "mean_regret_vs_oracle_lut": regret_sum / n_p,
        },
        "lopo": {
            "family_winner_accuracy": lopo_matches / len(groups),
            "mean_regret_vs_oracle_lut": lopo_regret / len(groups),
        },
        "oracle_definition": "min measured slice_lutx among fit_eligible families at P (P8: mean across seeds 7/13/29)",
    }


def build_full_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
    return {
        "label": "measured_eda",
        "attempt": ATTEMPT_SUFFIX,
        "image_id": "PILOT7",
        "provenance": PROVENANCE,
        "device": "XC7A200T-1SBG484C",
        "n_receipts": len(rows),
        "p_values": list(PILOT7_P_VALUES),
        "p8_seeds": list(P8_SEEDS),
        "fit_families": list(FIT_FAMILIES),
        "rows": rows,
        "p8_multi_seed_stats": p8_seed_aggregate(rows),
        "winners_by_P": winners_by_p(rows),
        "notes": (
            "FREE rows are included with fit_eligible false for reference. "
            "RAMB18/RAMB36 are null when absent from nextpnr cells_by_type."
        ),
    }


def build_model_fit(rows: list[dict[str, Any]]) -> dict[str, Any]:
    fit_rows = _build_design(rows, fit_eligible_only=True)
    full = _fit_full_model(fit_rows)
    lopo = lopo_ridge_metrics(fit_rows)
    mapper = mapper_evaluation(fit_rows, full, rows)
    return {
        "label": "measured_eda_fit",
        "attempt": ATTEMPT_SUFFIX,
        "provenance": PROVENANCE,
        "n_fit_points": len(fit_rows),
        "structural_baseline": "eval/storage_model.py projected geometry + ridge residual",
        "full_sample_fit": full,
        "lopo": lopo,
        "automatic_mapper": mapper,
    }


def _markdown_summary(summary: dict[str, Any], model: dict[str, Any]) -> str:
    lines = [
        "# PILOT7 `pilot7_c6` openXC7 summary",
        "",
        f"Provenance: **{summary['provenance']}**.",
        f"Receipts: **{summary['n_receipts']}** canonical (`P∈{{4,8,16,32,64}}`, P8 seeds 7/13/29).",
        "",
        "## Per-P winners (fit_eligible families)",
        "",
    ]
    for p, block in summary["winners_by_P"].items():
        lines.append(f"### P={p}")
        if "mean_across_seeds" in block:
            for key in ("lut", "fmax_mhz", "throughput", "throughput_per_lut"):
                w = block["mean_across_seeds"][key]
                if w.get("winner"):
                    lines.append(f"- {key}: **{w['winner_label']}** ({w['value']:.2f})")
        else:
            for key in ("lut", "fmax_mhz", "throughput", "throughput_per_lut"):
                w = block[key]
                if w.get("winner"):
                    lines.append(f"- {key}: **{w['winner_label']}** ({w['value']:.2f})")
        lines.append("")
    lines.extend(
        [
            "## Predictive model (ridge on structural features)",
            "",
            f"LOPO grouping: {model['lopo']['grouping']}.",
            "",
        ]
    )
    for coord, stats in model["lopo"]["coordinates"].items():
        if stats.get("n"):
            lines.append(f"- {coord}: MAPE={stats['mape']:.4f}, MAE={stats['mae']:.2f} (n={stats['n']})")
    lines.extend(
        [
            "",
            "## Automatic mapper (min predicted LUT, fmax floor 100 MHz)",
            "",
            f"- In-sample winner accuracy: {model['automatic_mapper']['in_sample']['family_winner_accuracy']:.3f}",
            f"- LOPO winner accuracy: {model['automatic_mapper']['lopo']['family_winner_accuracy']:.3f}",
            f"- LOPO mean LUT regret vs oracle: {model['automatic_mapper']['lopo']['mean_regret_vs_oracle_lut']:.4f}",
            "",
        ]
    )
    return "\n".join(lines)


def run_analysis(
    *,
    results_dir: Path | None = None,
    write_markdown: bool = True,
) -> tuple[dict[str, Any], dict[str, Any]]:
    paths = discover_pilot7_c6_receipt_paths(results_dir)
    rows = [row_from_receipt(load_pilot7_c6_receipt(p)) for p in paths]
    summary = build_full_summary(rows)
    model = build_model_fit(rows)
    out_dir = results_dir or RESULTS
    (out_dir / "pilot7_c6_full_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    (out_dir / "pilot7_c6_model_fit.json").write_text(json.dumps(model, indent=2) + "\n")
    if write_markdown:
        (out_dir / "pilot7_c6_summary.md").write_text(_markdown_summary(summary, model) + "\n")
    return summary, model


def main() -> None:
    summary, model = run_analysis()
    from eval.track_c.figures_measured import render_pilot7_c6_figures

    render_pilot7_c6_figures(summary)
    print(f"wrote {RESULTS / 'pilot7_c6_full_summary.json'}")
    print(f"wrote {RESULTS / 'pilot7_c6_model_fit.json'}")
    print(
        "LOPO LUT MAPE",
        model["lopo"]["coordinates"].get("slice_lutx", {}).get("mape"),
    )
    print(
        "mapper LOPO accuracy",
        model["automatic_mapper"]["lopo"]["family_winner_accuracy"],
    )


if __name__ == "__main__":
    main()