#!/usr/bin/env python3
"""Load WP11 / device-replication placement_metrics.json cells."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

CELL_KEY = re.compile(r"^(?P<image>T16|PR16)_(?P<family>[a-z_]+)_s(?P<seed>\d+)$")

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_PLACEMENT_JSON = (
    ROOT / "results/matched_v2/device_replication/runs/wp02_preaccept/placement_metrics.json"
)


def parse_cell_key(key: str) -> tuple[str, str, int] | None:
    m = CELL_KEY.match(key)
    if not m:
        return None
    return m.group("image"), m.group("family"), int(m.group("seed"))


def load_placement_metrics(path: Path | None = None) -> dict[str, Any]:
    path = path or DEFAULT_PLACEMENT_JSON
    doc = json.loads(path.read_text(encoding="utf-8"))
    doc["_path"] = str(path)
    return doc


def iter_cells(doc: dict[str, Any]) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for key, cell in (doc.get("cells") or {}).items():
        parsed = parse_cell_key(key)
        if not parsed:
            continue
        image, family, seed = parsed
        rows.append(
            {
                "cell_key": key,
                "image_id": image,
                "storage_family": family,
                "implementation_seed": seed,
                "bel_fp": cell.get("bel_fp"),
                "bel_count": cell.get("bel_count"),
                "routed_fmax_mhz": cell.get("routed_fmax_mhz"),
                "slice_lutx_count": cell.get("slice_lutx_count"),
                "lut_yosys": cell.get("lut_yosys"),
                "timing_evidence": cell.get("timing_evidence", "nextpnr_timed"),
                "status": cell.get("status"),
                "rtl_commit_note": "wp02_preaccept_a270789_backpressure_defect",
                "series": "matched_v2_corrected_preacceptance",
                "device": "xc7a100tcsg324",
                "read_parallelism_p": 8,
                "receipt": cell.get("receipt"),
                "routed_json": cell.get("routed_json"),
                "routed_fasm": cell.get("routed_fasm"),
            }
        )
    return rows