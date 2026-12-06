#!/usr/bin/env python3
"""Load and validate P-sweep pack receipts (docs/specs/p-sweep-storage.md)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
SCHEMA_VERSION = 1

STYLE_ALIASES = {
    "lut": "lut",
    "lut_init": "lut",
    "dist": "dist",
    "distributed_rom": "dist",
    "bram": "bram",
    "const": "const",
    "constant_folded": "const",
}

RECEIPT_GLOB = "p_storage_P*_*.json"

REQUIRED_TOP = (
    "schema_version",
    "experiment",
    "device",
    "macro_trits",
    "read_parallelism_p",
    "storage_style",
    "label",
    "source",
    "inputs",
    "exit_code",
    "resources",
)

REQUIRED_RESOURCES = ("slice_lutx", "slice_lutx_label")


def normalize_style(raw: str) -> str:
    key = raw.strip().lower()
    if key not in STYLE_ALIASES:
        raise ValueError(f"unknown storage_style {raw!r}")
    return STYLE_ALIASES[key]


def validate_receipt(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    """Return normalized receipt or raise ValueError."""
    missing = [k for k in REQUIRED_TOP if k not in doc]
    if missing:
        raise ValueError(f"missing keys {missing} in {path}")
    if doc["schema_version"] != SCHEMA_VERSION:
        raise ValueError(f"schema_version {doc['schema_version']} != {SCHEMA_VERSION}")
    style = normalize_style(str(doc["storage_style"]))
    res = doc["resources"]
    if not isinstance(res, dict):
        raise ValueError("resources must be an object")
    rm = [k for k in REQUIRED_RESOURCES if k not in res]
    if rm:
        raise ValueError(f"resources missing {rm}")
    p = int(doc["read_parallelism_p"])
    if p < 1:
        raise ValueError(f"read_parallelism_p must be >= 1, got {p}")
    return {
        **doc,
        "storage_style": style,
        "read_parallelism_p": p,
        "_path": str(path) if path else doc.get("source", ""),
    }


def load_receipt(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    return validate_receipt(doc, path=path)


def discover_p_sweep(directory: Path | None = None) -> list[dict[str, Any]]:
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in sorted(base.glob(RECEIPT_GLOB)):
        try:
            out.append(load_receipt(path))
        except (json.JSONDecodeError, ValueError) as exc:
            raise SystemExit(f"{path}: {exc}") from exc
    return out


def parse_receipt_name(path: Path) -> tuple[int, str] | None:
    m = re.match(r"p_storage_P(\d+)_(\w+)\.json$", path.name)
    if not m:
        return None
    return int(m.group(1)), normalize_style(m.group(2))


def measured_points(directory: Path | None = None) -> list[dict[str, Any]]:
    """Flatten receipts to plotting rows."""
    rows = []
    for rec in discover_p_sweep(directory):
        res = rec["resources"]
        if rec.get("label") == "tooling_failure":
            # A cap kill / mapping abort is not a storage data point.
            continue
        lutx = res.get("slice_lutx")
        if lutx is None:
            continue
        rows.append(
            {
                "p": rec["read_parallelism_p"],
                "style": rec["storage_style"],
                "lut_sites": int(lutx),
                "label": res.get("slice_lutx_label") or rec["label"],
                "source": rec.get("source") or rec.get("_path", ""),
                "macro_trits": rec["macro_trits"],
                "exit_code": rec.get("exit_code"),
            }
        )
    return rows