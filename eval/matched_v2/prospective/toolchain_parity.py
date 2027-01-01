#!/usr/bin/env python3
"""Require B2Q target receipts to match WP03 T16 reference chipdb + XDC pins."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
REFERENCE_CORE_ROOT = ROOT / "results/matched_v2/core"
REFERENCE_IMAGE = "T16"
XDC_REPO_REL = "fpga/constraints/p_storage_ooc.xdc"
REQUIRED_CHIPDB_NAME = "xc7a200tsbg484.bin"
FORBIDDEN_CHIPDB_MARKERS = ("xc7a200tfbg676", "chipdb-xc7a200t.bin", "fbg676")

_CACHED_REFERENCE: dict[str, Any] | None = None


def _resolved(doc: dict[str, Any]) -> dict[str, Any]:
    rs = doc.get("resolved_sources")
    if isinstance(rs, dict):
        return rs
    inputs = doc.get("inputs") or {}
    rs2 = inputs.get("resolved_sources")
    return rs2 if isinstance(rs2, dict) else {}


def _file_sha(rs: dict[str, Any], rel_path: str) -> str | None:
    for row in rs.get("files") or []:
        if row.get("path") == rel_path and row.get("present", True):
            return row.get("sha256")
    return None


def _chipdb(rs: dict[str, Any]) -> tuple[str | None, str | None]:
    chip = (rs.get("tools") or {}).get("chipdb") or {}
    return chip.get("path"), chip.get("sha256")


def load_reference_toolchain_pins(
    core_root: Path | None = None,
    *,
    expected_count: int = 30,
) -> dict[str, Any]:
    """Aggregate chipdb + XDC SHA from all bound T16 reference receipts."""
    global _CACHED_REFERENCE
    if _CACHED_REFERENCE is not None and core_root is None:
        return dict(_CACHED_REFERENCE)

    root = core_root or REFERENCE_CORE_ROOT
    paths = sorted(root.glob(f"**/{REFERENCE_IMAGE}/p_storage_*.json"))
    if len(paths) != expected_count:
        raise SystemExit(
            f"expected {expected_count} T16 reference receipts under {root}, found {len(paths)}"
        )
    chip_paths: set[str] = set()
    chip_shas: set[str] = set()
    xdc_shas: set[str] = set()
    for path in paths:
        doc = json.loads(path.read_text())
        rs = _resolved(doc)
        cp, cs = _chipdb(rs)
        xs = _file_sha(rs, XDC_REPO_REL)
        if not cp or not cs or not xs:
            raise SystemExit(f"reference receipt missing chipdb or XDC pins: {path}")
        chip_paths.add(cp)
        chip_shas.add(cs)
        xdc_shas.add(xs)
    if len(chip_paths) != 1 or len(chip_shas) != 1 or len(xdc_shas) != 1:
        raise SystemExit(
            f"T16 reference toolchain not uniform: chip_paths={chip_paths} xdc={xdc_shas}"
        )
    chip_path = next(iter(chip_paths))
    if not chip_path.endswith(REQUIRED_CHIPDB_NAME):
        raise SystemExit(f"reference chipdb path must end with {REQUIRED_CHIPDB_NAME}: {chip_path}")
    ref = {
        "chipdb_path": chip_path,
        "chipdb_sha256": next(iter(chip_shas)),
        "xdc_repo_rel": XDC_REPO_REL,
        "xdc_sha256": next(iter(xdc_shas)),
        "reference_receipt_count": len(paths),
        "openxc7_package": "sbg484_p_sweep",
    }
    if core_root is None:
        _CACHED_REFERENCE = ref
    return ref


def validate_target_toolchain_parity(
    doc: dict[str, Any],
    reference: dict[str, Any] | None = None,
) -> list[str]:
    """Return issues when B2Q target resolved_sources differ from T16 reference pins."""
    ref = reference or load_reference_toolchain_pins()
    issues: list[str] = []
    rs = _resolved(doc)
    if not rs:
        return ["missing resolved_sources"]
    cp, cs = _chipdb(rs)
    if not cp or not cs:
        issues.append("missing resolved_sources.tools.chipdb path or sha256")
    else:
        for marker in FORBIDDEN_CHIPDB_MARKERS:
            if marker in cp:
                issues.append(f"forbidden chipdb path contains {marker!r}")
        if not cp.endswith(REQUIRED_CHIPDB_NAME):
            issues.append(f"chipdb path must end with {REQUIRED_CHIPDB_NAME}")
        if cp != ref["chipdb_path"]:
            issues.append("chipdb path != T16 reference path")
        if cs != ref["chipdb_sha256"]:
            issues.append(f"chipdb sha256 {cs} != reference {ref['chipdb_sha256']}")
    xs = _file_sha(rs, XDC_REPO_REL)
    if not xs:
        issues.append(f"missing {XDC_REPO_REL} sha256 in resolved_sources.files")
    elif xs != ref["xdc_sha256"]:
        issues.append(f"{XDC_REPO_REL} sha256 {xs} != reference {ref['xdc_sha256']}")
    return issues