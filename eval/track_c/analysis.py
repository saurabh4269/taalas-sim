#!/usr/bin/env python3
"""Load taalas-experiment-v2 receipts for Track C; reject non-fit_eligible rows."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.experiment_integrity import apply_integrity_fields, fit_eligibility
from eval.receipts import SCHEMA_V2, load_receipt
from eval.track_c.matrix import frozen_matrix

ROOT = Path(__file__).resolve().parents[2]
RESULTS = ROOT / "results"


def load_receipt_strict(path: Path) -> dict[str, Any]:
    doc = load_receipt(path)
    if doc.get("schema_version") != SCHEMA_V2:
        raise ValueError(f"{path}: expected {SCHEMA_V2!r}")
    doc = apply_integrity_fields(doc)
    eligible, reason = fit_eligibility(doc)
    if not eligible:
        raise ValueError(f"{path}: fit_eligible=false ({reason})")
    return doc


def discover_track_c_receipts(directory: Path | None = None) -> list[dict[str, Any]]:
    """Return only paper-eligible v2 receipts matching the frozen matrix styles."""
    base = directory or RESULTS
    allowed = {row["configuration_id"] for row in frozen_matrix()}
    out: list[dict[str, Any]] = []
    for path in sorted(base.glob("p_storage_P*_*.json")):
        try:
            doc = load_receipt(path)
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") != SCHEMA_V2:
            continue
        cid = doc.get("configuration_id")
        if cid not in allowed:
            continue
        doc = apply_integrity_fields(doc)
        eligible, reason = fit_eligibility(doc)
        if not eligible:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def summarize_eligibility(directory: Path | None = None) -> dict[str, Any]:
    base = directory or RESULTS
    rows = []
    for path in sorted(base.glob("p_storage_P*_*.json")):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError) as exc:
            rows.append({"file": path.name, "error": str(exc)})
            continue
        eligible, reason = fit_eligibility(doc)
        rows.append(
            {
                "file": path.name,
                "configuration_id": doc.get("configuration_id"),
                "fit_eligible": eligible,
                "fit_rejection_reason": reason,
            }
        )
    return {"receipts": rows, "eligible_count": sum(1 for r in rows if r.get("fit_eligible"))}