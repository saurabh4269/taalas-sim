#!/usr/bin/env python3
"""Load and validate experiment receipts (legacy v1 and taalas-experiment-v2)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"

SCHEMA_VERSION = 1  # legacy int
SCHEMA_V2 = "taalas-experiment-v2"
SCHEMA_V2_ANON = "mask-experiment-v2"
SCHEMA_V2_ALIASES = frozenset({SCHEMA_V2, SCHEMA_V2_ANON})

PARTITIONS = (
    "development",
    "calibration",
    "holdout_width",
    "holdout_content",
    "holdout_size",
    "holdout_content",
    "holdout_depth",
    "holdout_large_depth",
    "holdout_image",
    "holdout_schedule",
    "holdout_pressure",
    "holdout_system",
    "holdout_tool",
    "holdout_device",
    "holdout_model",
    "mechanism",
    "board",
    "historical",
    "exploratory",
)

STYLE_ALIASES = {
    "lut": "lut",
    "lut_init": "lut",
    "dist": "dist",
    "distributed_rom": "dist",
    "lutram": "dist",
    "bram": "bram",
    "const": "const",
    "constant_folded": "const",
    "init_p": "init_p",
    "init-p": "init_p",
    "init_s": "init_s",
    "init-s": "init_s",
    "logic_inferred": "logic_inferred",
    "logic": "logic_inferred",
    "free": "free",
}

RECEIPT_GLOB = "p_storage_P*_*.json"

REQUIRED_TOP_V1 = (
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

REQUIRED_RESOURCES_V1 = ("slice_lutx", "slice_lutx_label")

DIST_RAM_CELLS = (
    "RAM32M",
    "RAM64M",
    "RAM32X1D",
    "RAM64X1D",
    "RAM128X1D",
    "RAM256X1D",
    "RAM512X1D",
    "RAM32X1S",
    "RAM64X1S",
)
SRL_CELLS = ("SRL16E", "SRLC32E")


def normalize_style(raw: str) -> str:
    key = raw.strip().lower()
    if key not in STYLE_ALIASES:
        raise ValueError(f"unknown storage_style {raw!r}")
    return STYLE_ALIASES[key]


def is_v2(doc: dict[str, Any]) -> bool:
    return doc.get("schema_version") in SCHEMA_V2_ALIASES


def is_v1(doc: dict[str, Any]) -> bool:
    return doc.get("schema_version") == SCHEMA_VERSION


def validate_receipt_v1(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    missing = [k for k in REQUIRED_TOP_V1 if k not in doc]
    if missing:
        raise ValueError(f"missing keys {missing} in {path}")
    if not is_v1(doc):
        raise ValueError(f"not schema v1 in {path}")
    style = normalize_style(str(doc["storage_style"]))
    res = doc["resources"]
    if not isinstance(res, dict):
        raise ValueError("resources must be an object")
    rm = [k for k in REQUIRED_RESOURCES_V1 if k not in res]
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


def validate_receipt_v2(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    if not is_v2(doc):
        raise ValueError(
            f"schema_version must be one of {sorted(SCHEMA_V2_ALIASES)!r} in {path}"
        )
    required = (
        "series_id",
        "experiment_id",
        "configuration_id",
        "attempt_id",
        "partition",
        "exit_code",
        "route_completed",
        "route_legal",
        "timing_met",
        "failure_class",
        "resources",
    )
    missing = [k for k in required if k not in doc]
    if missing:
        raise ValueError(f"missing keys {missing} in {path}")
    if doc["partition"] not in PARTITIONS:
        raise ValueError(f"invalid partition {doc['partition']!r} in {path}")
    style = normalize_style(str(doc.get("storage_style") or doc.get("storage_family") or ""))
    return {**doc, "storage_style": style, "_path": str(path) if path else doc.get("source", "")}


def validate_receipt(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    if is_v2(doc):
        return validate_receipt_v2(doc, path=path)
    if is_v1(doc):
        return validate_receipt_v1(doc, path=path)
    raise ValueError(f"unsupported schema_version {doc.get('schema_version')!r} in {path}")


def load_receipt(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    return validate_receipt(doc, path=path)


def _infer_route_fields_v1(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    exit_code = int(doc.get("exit_code", 0))
    failure = doc.get("failure_class")
    routed_label = str(res.get("routed_fmax_mhz_label") or "")
    routed_fmax = res.get("routed_fmax_mhz")
    wire = res.get("wire_overuse")
    label = str(doc.get("label") or "")

    route_completed = routed_fmax is not None and "nextpnr" in routed_label
    if failure == "memory_cap":
        route_completed = False
    if label == "tooling_failure" and routed_fmax is not None and failure == "tooling_failure":
        # Legacy mis-label: legal route with timing miss recorded as tooling_failure.
        route_completed = True

    route_legal: bool | None = None
    if route_completed:
        if wire is not None:
            route_legal = int(wire) == 0
        else:
            route_legal = True

    timing_met: bool | None = None
    if route_completed and routed_fmax is not None:
        timing_met = failure not in ("timing_miss", "tooling_failure")
        if failure == "tooling_failure" and routed_fmax is not None:
            timing_met = False

    fc = failure
    if route_completed and timing_met is False and fc in (None, "tooling_failure"):
        fc = "timing_miss"
    if route_completed and timing_met is False and fc == "tooling_failure":
        fc = "timing_miss"

    return {
        "route_completed": route_completed,
        "route_legal": route_legal,
        "timing_met": timing_met if route_completed else None,
        "failure_class": fc,
        "raw_exit_code": exit_code,
    }


def migrate_v1_to_v2(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    """Upgrade a legacy p-sweep receipt to taalas-experiment-v2 view (non-destructive)."""
    v1 = validate_receipt_v1(doc, path=path)
    p = v1["read_parallelism_p"]
    style = v1["storage_style"]
    route = _infer_route_fields_v1(v1)
    res = dict(v1.get("resources") or {})
    cfg_id = f"p_sweep_ooc_P{p}_{style}"
    attempt_id = f"historical::{cfg_id}::seed1"
    if path is not None:
        attempt_id = f"historical::{path.name}::seed1"

    out: dict[str, Any] = {
        "schema_version": SCHEMA_V2,
        "series_id": "openxc7_sbg484_p_sweep_historical",
        "experiment_id": "E01",
        "configuration_id": cfg_id,
        "configuration_sha256": None,
        "image_id": "M0",
        "attempt_id": attempt_id,
        "parent_attempt_id": None,
        "partition": "historical",
        "source_partition": None,
        "fit_eligible": False,
        "clock_cohort": "OOC_100MHz",
        "seed": {"implementation": 1},
        "strategy_id": "openxc7_ooc_default",
        "storage_style": style,
        "read_parallelism_p": p,
        "macro_trits": v1.get("macro_trits"),
        "device": v1.get("device"),
        "label": v1.get("label"),
        "source": v1.get("source"),
        "inputs": v1.get("inputs"),
        "tools": v1.get("tools"),
        "exit_code": v1.get("exit_code"),
        "raw_exit_code": route["raw_exit_code"],
        "timing": v1.get("timing"),
        "route_completed": route["route_completed"],
        "route_legal": route["route_legal"],
        "timing_met": route["timing_met"],
        "failure_class": route["failure_class"],
        "board_verified": False,
        "resources": res,
        "legacy": {
            "schema_version": SCHEMA_VERSION,
            "original_label": v1.get("label"),
            "original_failure_class": v1.get("failure_class"),
        },
        "notes": v1.get("notes"),
    }
    return validate_receipt_v2(out, path=path)


def canonical_receipt(doc: dict[str, Any], *, path: Path | None = None) -> dict[str, Any]:
    if is_v2(doc):
        return validate_receipt_v2(doc, path=path)
    return migrate_v1_to_v2(doc, path=path)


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


def _storage_result_eligible(rec: dict[str, Any]) -> bool:
    canon = canonical_receipt(rec)
    fc = canon.get("failure_class")
    if fc in ("memory_cap", "mapping_failure", "tooling_failure"):
        return False
    if fc == "timing_miss" and canon.get("route_completed"):
        return True
    if canon.get("route_completed") and canon.get("route_legal"):
        return True
    if rec.get("label") == "tooling_failure":
        return False
    return rec.get("label") != "tooling_failure"


def measured_points(directory: Path | None = None) -> list[dict[str, Any]]:
    """Flatten receipts to plotting rows (legacy p-sweep)."""
    rows = []
    for rec in discover_p_sweep(directory):
        canon = canonical_receipt(rec)
        if not _storage_result_eligible(rec):
            continue
        res = rec["resources"]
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
                "route_completed": canon.get("route_completed"),
                "timing_met": canon.get("timing_met"),
                "failure_class": canon.get("failure_class"),
                "routed_fmax_mhz": res.get("routed_fmax_mhz"),
                "routed_fmax_mhz_label": res.get("routed_fmax_mhz_label"),
            }
        )
    return rows


def count_distributed_and_srl(cells: dict[str, int]) -> dict[str, Any]:
    dist = sum(int(cells.get(n, 0)) for n in DIST_RAM_CELLS)
    srl = sum(int(cells.get(n, 0)) for n in SRL_CELLS)
    return {
        "distributed_ram_cells": dist or None,
        "distributed_ram_cells_label": "measured_eda" if dist else "not_applicable",
        "srl_cells": srl or None,
        "srl_cells_label": "measured_eda" if srl else "not_applicable",
    }