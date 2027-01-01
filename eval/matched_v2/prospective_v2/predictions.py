#!/usr/bin/env python3
"""Seal numerical predictions (T16 copy rule) before target EDA."""

from __future__ import annotations

import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import (
    COHORT,
    IMPLEMENTATION_SEED,
    LOGIC_STYLE,
    NON_LOGIC_STYLES,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    REFERENCE_ATTEMPT,
    REFERENCE_IMAGE_ID,
    ROOT,
    SCHEMA_PREDICTIONS,
    STORAGE_STYLES,
    WIDTHS_P,
)
from eval.matched_v2.prospective_v2.images import HOLDOUT_IMAGE_SPECS as _SPECS
from eval.matched_v2.prospective_v2.receipt_io import (
    packed_triplet,
    prediction_key,
    t16_reference_receipt_path,
    triplet_dict,
)


def canonical_json(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def load_protocol(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("phase") != "protocol" or doc.get("status") != "frozen":
        raise SystemExit(f"protocol not frozen: {path}")
    return doc


def resolve_t16_triplet(root: Path, *, p: int, style: str, seed: int) -> dict[str, Any]:
    path = t16_reference_receipt_path(root, p=p, style=style, seed=seed)
    if not path.is_file() and style in NON_LOGIC_STYLES and seed != 7:
        path = t16_reference_receipt_path(root, p=p, style=style, seed=7)
    if not path.is_file():
        raise SystemExit(f"missing T16 reference {path}")
    doc = json.loads(path.read_text())
    trip = packed_triplet(doc)
    if trip is None:
        raise SystemExit(f"no packed triplet in {path}")
    return {
        "predicted": triplet_dict(trip),
        "reference_receipt": str(path.relative_to(root)),
        "reference_image_id": REFERENCE_IMAGE_ID,
        "reference_attempt": REFERENCE_ATTEMPT,
    }


def build_predictions_document(protocol: dict[str, Any]) -> dict[str, Any]:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    rows: list[dict[str, Any]] = []
    for spec in _SPECS:
        for p in WIDTHS_P:
            for style in STORAGE_STYLES:
                seed = IMPLEMENTATION_SEED
                key = prediction_key(image_id=spec.image_id, p=p, style=style, seed=seed)
                base = resolve_t16_triplet(ROOT, p=p, style=style, seed=seed)
                row: dict[str, Any] = {
                    "key": key,
                    "image_id": spec.image_id,
                    "read_parallelism_p": p,
                    "storage_style": style,
                    "implementation_seed": seed,
                    "prediction_rule": (
                        "copy_t16_packed_triplet_non_logic"
                        if style in NON_LOGIC_STYLES
                        else "t16_baseline_must_differ_logic"
                    ),
                    "predicted": base["predicted"],
                    "reference_receipt": base["reference_receipt"],
                }
                if style == LOGIC_STYLE:
                    row["h2_reference_baseline"] = base["predicted"]
                rows.append(row)

    doc: dict[str, Any] = {
        "schema": SCHEMA_PREDICTIONS,
        "phase": "predictions",
        "status": "frozen",
        "cohort": COHORT,
        "created_at_utc": now,
        "created_before_target_eda": True,
        "protocol_sha256": protocol.get("protocol_sha256"),
        "protocol_path": str(PROTOCOL_PATH.relative_to(ROOT)),
        "prediction_rows": rows,
        "row_count": len(rows),
    }
    body = dict(doc)
    body.pop("predictions_sha256", None)
    doc["predictions_sha256"] = sha256_bytes(canonical_json(body).encode())
    return doc


def write_predictions(path: Path, *, protocol_path: Path = PROTOCOL_PATH) -> dict[str, Any]:
    protocol = load_protocol(protocol_path)
    doc = build_predictions_document(protocol)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return doc