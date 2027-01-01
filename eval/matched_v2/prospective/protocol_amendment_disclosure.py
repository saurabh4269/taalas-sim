#!/usr/bin/env python3
"""Load disclosure fields from frozen prospective protocol amendments."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import prediction_key

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_AMENDMENT_051500 = (
    ROOT
    / "results/matched_v2/prospective/seals"
    / "geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T051500Z.json"
)


def pre_amendment_exploratory_keys(
    amendment_path: Path = DEFAULT_AMENDMENT_051500,
) -> tuple[set[str], list[dict[str, Any]]]:
    """Return prediction keys excluded from confirmatory H1/H2 cohort scoring."""
    if not amendment_path.is_file():
        raise FileNotFoundError(amendment_path)
    body = json.loads(amendment_path.read_text())
    disclosure = body.get("disclosure_required") or {}
    cells = disclosure.get("pre_amendment_target_cells") or []
    keys: set[str] = set()
    records: list[dict[str, Any]] = []
    for cell in cells:
        image = str(cell.get("image_id", "B2Q"))
        p = int(cell["read_parallelism_p"])
        style = str(cell["storage_style"])
        seed = int(cell["implementation_seed"])
        key = prediction_key(p=p, style=style, seed=seed)
        keys.add(key)
        records.append(
            {
                "key": key,
                "image_id": image,
                "read_parallelism_p": p,
                "storage_style": style,
                "implementation_seed": seed,
                "observation_kind": cell.get("observation_kind"),
                "published_receipt": cell.get("published_receipt"),
                "amendment_path": str(amendment_path.relative_to(ROOT)),
                "amendment_created_at_utc": body.get("created_at_utc"),
            }
        )
    return keys, records


def matches_pre_amendment_cell(doc: dict[str, Any], amendment_cell: dict[str, Any]) -> bool:
    seed = int((doc.get("seed") or {})["implementation"])
    p = int(doc.get("read_parallelism_p") or doc.get("p"))
    return (
        doc.get("image_id") == amendment_cell.get("image_id")
        and p == int(amendment_cell["read_parallelism_p"])
        and str(doc.get("storage_style")) == str(amendment_cell["storage_style"])
        and seed == int(amendment_cell["implementation_seed"])
    )