#!/usr/bin/env python3
"""Score committed ce734aa-replay T32 freeze against sealed measured_eda receipts."""

from __future__ import annotations

import json
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

import numpy as np

from eval.track_c.model import TrackCPredictiveModel, _mae_summary
from eval.track_c.receipt_gate import is_t32_clean_v1
from eval.track_c.tournament import measured_row

COORDS = ("slice_lutx", "routed_fmax_mhz")


def frozen_prediction_lookup(
    freeze_doc: dict[str, Any],
) -> dict[tuple[str, int, str], dict[str, Any]]:
    out: dict[tuple[str, int, str], dict[str, Any]] = {}
    for row in freeze_doc.get("predictions") or []:
        key = (
            str(row.get("image_id") or ""),
            int(row.get("read_parallelism_p") or 0),
            str(row.get("storage_style") or "").lower(),
        )
        out[key] = row
    return out


def _exclusion_reason(
    receipt: dict[str, Any],
    *,
    enforce_datapath_gate: bool = False,
) -> str | None:
    style = str(receipt.get("storage_style") or "").lower()
    if style == "free":
        return "free_diagnostic_excluded"
    if not receipt.get("route_completed"):
        if style == "logic_inferred":
            return "logic_inferred_datapath_pruned"
        return "route_incomplete"
    if receipt.get("timing_met") is False:
        return "timing_miss"
    if enforce_datapath_gate:
        from eval.track_c.datapath_uniform_scoring import t32_holdout_datapath_extra

        extra = t32_holdout_datapath_extra(receipt)
        if extra:
            return extra
    return None


def evaluate_t32_frozen_holdout(
    freeze_doc: dict[str, Any],
    receipts: Sequence[dict[str, Any]],
    *,
    blind_cohort: str = "t32_clean_v1_holdout_size",
    enforce_datapath_gate: bool = False,
) -> dict[str, Any]:
    """MAE on routed timing_met rows; exclusions reported separately (not silently dropped)."""
    frozen = frozen_prediction_lookup(freeze_doc)
    scored: list[dict[str, Any]] = []
    exclusions: list[dict[str, Any]] = []

    for rec in receipts:
        if not is_t32_clean_v1(rec):
            continue
        reason = _exclusion_reason(rec, enforce_datapath_gate=enforce_datapath_gate)
        entry = {
            "configuration_id": rec.get("configuration_id"),
            "read_parallelism_p": rec.get("read_parallelism_p"),
            "storage_style": rec.get("storage_style"),
            "implementation_seed": int((rec.get("seed") or {}).get("implementation") or 0),
            "path": rec.get("_path"),
        }
        if reason:
            entry["exclusion_reason"] = reason
            exclusions.append(entry)
            continue

        image = str(rec.get("image_id") or "T32")
        p = int(rec.get("read_parallelism_p") or 0)
        style = str(rec.get("storage_style") or "").lower()
        pred_row = frozen.get((image, p, style))
        if not pred_row:
            entry["exclusion_reason"] = "missing_frozen_prediction"
            exclusions.append(entry)
            continue

        obs = measured_row(rec)
        errors: dict[str, float] = {}
        abs_errors: dict[str, float] = {}
        for name in COORDS:
            pred_v = float(pred_row.get(name) or 0.0)
            obs_v = float(obs.get(name) or 0.0)
            errors[name] = pred_v - obs_v
            abs_errors[name] = abs(errors[name])
        scored.append(
            {
                **entry,
                "observed": {n: float(obs[n]) for n in COORDS},
                "predicted": {n: float(pred_row.get(n) or 0.0) for n in COORDS},
                "error": errors,
                "abs_error": abs_errors,
            }
        )

    by_family: dict[str, list[dict[str, Any]]] = defaultdict(list)
    by_p: dict[int, list[dict[str, Any]]] = defaultdict(list)
    by_family_p: dict[tuple[str, int], list[dict[str, Any]]] = defaultdict(list)
    for row in scored:
        fam = str(row.get("storage_style") or "unknown")
        p = int(row.get("read_parallelism_p") or 0)
        by_family[fam].append(row)
        by_p[p].append(row)
        by_family_p[(fam, p)].append(row)

    def _family_mae(rows: list[dict[str, Any]]) -> dict[str, Any]:
        if not rows:
            return {"n": 0}
        lut = [r["abs_error"]["slice_lutx"] for r in rows]
        fmax = [r["abs_error"]["routed_fmax_mhz"] for r in rows]
        return {
            "n": len(rows),
            "slice_lutx_mae": float(np.mean(lut)),
            "routed_fmax_mhz_mae": float(np.mean(fmax)),
        }

    family_summary = {fam: _family_mae(rlist) for fam, rlist in sorted(by_family.items())}
    by_p_summary = {str(p): _family_mae(rlist) for p, rlist in sorted(by_p.items())}
    by_family_p_summary = {
        f"{fam}_P{p}": _family_mae(rlist) for (fam, p), rlist in sorted(by_family_p.items())
    }

    ex_counts: dict[str, int] = defaultdict(int)
    for row in exclusions:
        ex_counts[str(row.get("exclusion_reason") or "unknown")] += 1

    return {
        "label": "projected",
        "blind_cohort": blind_cohort,
        "freeze_bundle_sha256": freeze_doc.get("bundle_sha256"),
        "freeze_model_digest_sha256": freeze_doc.get("model_digest_sha256"),
        "evidence_label": (
            "observed=measured_eda nextpnr-timed; predicted=ce734aa-replay v2_selected freeze"
        ),
        "receipt_count_total": len([r for r in receipts if is_t32_clean_v1(r)]),
        "scored_count": len(scored),
        "exclusion_count": len(exclusions),
        "exclusion_reason_counts": dict(sorted(ex_counts.items())),
        "exclusions": exclusions,
        "evaluations": scored,
        "by_storage_family": family_summary,
        "by_read_parallelism_p": by_p_summary,
        "by_family_and_p": by_family_p_summary,
        "pooled_holdout_mae": _mae_summary(scored) if scored else None,
    }


def evaluate_t32_model_posthoc_diagnostic(
    model: TrackCPredictiveModel,
    receipts: Sequence[dict[str, Any]],
) -> dict[str, Any]:
    """Score a non-frozen model on T32 (post-hoc; not replay-verified blind)."""
    scored: list[dict[str, Any]] = []
    exclusions: list[dict[str, Any]] = []
    for rec in receipts:
        if not is_t32_clean_v1(rec):
            continue
        reason = _exclusion_reason(rec)
        entry = {
            "configuration_id": rec.get("configuration_id"),
            "read_parallelism_p": rec.get("read_parallelism_p"),
            "storage_style": rec.get("storage_style"),
        }
        if reason:
            entry["exclusion_reason"] = reason
            exclusions.append(entry)
            continue
        obs = measured_row(rec)
        pred_doc = model.predict(rec)
        errors = {}
        abs_errors = {}
        for name in COORDS:
            pred_v = float(pred_doc["coordinates"][name]["value"])
            obs_v = float(obs.get(name) or 0.0)
            errors[name] = pred_v - obs_v
            abs_errors[name] = abs(errors[name])
        scored.append({**entry, "abs_error": abs_errors})

    ex_counts: dict[str, int] = defaultdict(int)
    for row in exclusions:
        ex_counts[str(row.get("exclusion_reason") or "unknown")] += 1
    return {
        "label": "projected",
        "blind_cohort": "t32_posthoc_model_diagnostic",
        "scored_count": len(scored),
        "exclusion_reason_counts": dict(sorted(ex_counts.items())),
        "pooled_holdout_mae": _mae_summary(scored) if scored else None,
    }