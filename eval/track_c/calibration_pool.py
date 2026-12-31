#!/usr/bin/env python3
"""Frozen production calibration pool identity (64 rows, bytes hash)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Sequence

ROOT = Path(__file__).resolve().parents[2]

T16_CALIBRATION_WIDTHS = (8, 32, 64)
T16_CALIBRATION_IMPLEMENTATION_SEED = 7

EXPECTED_CALIBRATION_ROW_COUNT = 64
EXPECTED_CALIBRATION_POOL_BYTES_SHA256 = (
    "c3e7ef55e2d15013fe92b2b78b5b60856d0349bcec6137eb841cfe68df23b3e4"
)


def expected_calibration_pool_bytes_sha256() -> str:
    """Main-repo freeze hash, or export re-seal hash when `anon/RESEAL_MAPPING.json` is present."""
    mapping = ROOT / "anon" / "RESEAL_MAPPING.json"
    if mapping.is_file():
        doc = json.loads(mapping.read_text())
        export_h = str(doc.get("calibration_pool_bytes_sha256_export") or "").strip()
        if export_h and not export_h.startswith("("):
            return export_h
    return EXPECTED_CALIBRATION_POOL_BYTES_SHA256


def calibration_pool_bytes_sha256(rows: Sequence[dict[str, Any]]) -> str:
    """Hash committed receipt bytes in stable path order (ADR-116 / T32 freeze gate)."""
    hasher = hashlib.sha256()
    for row in sorted(rows, key=lambda r: str(r.get("_path") or "")):
        path = Path(str(row.get("_path") or ""))
        if not path.is_file():
            path = ROOT / path
        hasher.update(path.name.encode())
        hasher.update(path.read_bytes())
    return hasher.hexdigest()


def assert_frozen_calibration_pool(rows: Sequence[dict[str, Any]], *, label: str = "calibration") -> str:
    n = len(rows)
    if n != EXPECTED_CALIBRATION_ROW_COUNT:
        raise AssertionError(
            f"{label}: expected {EXPECTED_CALIBRATION_ROW_COUNT} calibration rows, got {n}"
        )
    if any(str(r.get("image_id") or "").upper() == "T32" for r in rows):
        raise AssertionError(f"{label}: T32 must not appear in multi_image calibration pool")
    pool_hash = calibration_pool_bytes_sha256(rows)
    expected_hash = expected_calibration_pool_bytes_sha256()
    if pool_hash != expected_hash:
        raise AssertionError(
            f"{label}: calibration pool bytes hash {pool_hash[:16]}… "
            f"!= frozen {expected_hash[:16]}…"
        )
    return pool_hash


def load_reference_constants() -> dict[str, Any]:
    ref = ROOT / "eval" / "track_c" / "t32_replay_reference.json"
    return json.loads(ref.read_text())