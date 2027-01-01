#!/usr/bin/env python3
"""BEL-site and FASM placement comparisons from nextpnr routed artifacts."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

from fpga.p_storage.physical_census import BEL_ATTR_KEYS, _iter_routed_cells

INIT_FASM = re.compile(r"\.INIT\[|\.RAMB(18|36)|\.RAMD.*\.INIT|\.CFGM", re.IGNORECASE)
PIP_LINE = re.compile(r"^INT_[LR]_", re.IGNORECASE)


def bel_set_from_routed_json(path: Path) -> set[str]:
    design = json.loads(path.read_text(encoding="utf-8", errors="replace"))
    out: set[str] = set()
    for _name, cell in _iter_routed_cells(design):
        attrs = cell.get("attributes") or {}
        for key in BEL_ATTR_KEYS:
            raw = attrs.get(key)
            if raw is None:
                continue
            if isinstance(raw, dict) and "value" in raw:
                raw = raw["value"]
            bel = str(raw).strip()
            if bel:
                out.add(bel)
                break
    return out


def jaccard(a: set[str], b: set[str]) -> float | None:
    if not a and not b:
        return 1.0
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


def fasm_feature_keys(path: Path) -> tuple[set[str], set[str]]:
    """Return (init_features, non_init_features) as FASM feature paths before '='."""
    init_k: set[str] = set()
    non_init_k: set[str] = set()
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        key = line.split("=", 1)[0].strip() if "=" in line else line
        if not key:
            continue
        if INIT_FASM.search(key) or ".INIT" in key.upper():
            init_k.add(key)
        else:
            non_init_k.add(key)
    return init_k, non_init_k


def non_init_fasm_symdiff_count(path_a: Path, path_b: Path) -> int:
    _, a = fasm_feature_keys(path_a)
    _, b = fasm_feature_keys(path_b)
    return len(a ^ b)


def routed_json_placement_fingerprint(path: Path) -> str:
    """Hash of sorted BEL set (placement topology, not INIT)."""
    bels = sorted(bel_set_from_routed_json(path))
    return hashlib.sha256("\n".join(bels).encode()).hexdigest()[:16]


def attempt_dir_from_receipt(receipt_path: Path) -> Path:
    return receipt_path.parent.parent


def load_paths(receipt_path: Path) -> tuple[Path, Path]:
    ad = attempt_dir_from_receipt(receipt_path)
    return ad / "routed.json", ad / "routed.fasm"


def pip_set_from_fasm(path: Path) -> set[str]:
    """Activated interconnect (PIP) features: INT_L/INT_R tile lines in routed FASM."""
    out: set[str] = set()
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        key = line.split("=", 1)[0].strip()
        if PIP_LINE.match(key):
            out.add(key)
    return out