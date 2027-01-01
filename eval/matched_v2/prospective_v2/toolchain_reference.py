"""ADR-130 reference pins for v2 when full 30/30 T16 core tree is not present."""

from __future__ import annotations

import json
from functools import lru_cache
from pathlib import Path

from eval.matched_v2.prospective.toolchain_parity import (
    REFERENCE_CORE_ROOT,
    REQUIRED_CHIPDB_NAME_200T,
    SCORED_200T_B2Q_PROFILE,
    XDC_REPO_REL,
    _chipdb,
    _file_sha,
    _resolved,
)
from eval.matched_v2.prospective_v2.constants import ROOT


@lru_cache(maxsize=1)
def load_v2_toolchain_reference() -> dict:
    """Union chipdb/XDC pins from any bound matched_v2 core receipt (200T profile)."""
    candidates = sorted(REFERENCE_CORE_ROOT.rglob("p_storage_*.json"))
    chip_paths: set[str] = set()
    chip_shas: set[str] = set()
    xdc_shas: set[str] = set()
    used = 0
    for path in candidates:
        try:
            doc = json.loads(path.read_text())
        except (OSError, json.JSONDecodeError):
            continue
        rs = _resolved(doc)
        if not rs:
            continue
        cp, cs = _chipdb(rs)
        xs = _file_sha(rs, XDC_REPO_REL)
        if not cp or not cs or not xs:
            continue
        if not cp.endswith(REQUIRED_CHIPDB_NAME_200T):
            continue
        if cs != SCORED_200T_B2Q_PROFILE["chipdb_sha256"]:
            continue
        chip_paths.add(cp)
        chip_shas.add(cs)
        xdc_shas.add(xs)
        used += 1
    if not chip_paths or len(xdc_shas) != 1:
        raise SystemExit(
            f"v2 toolchain reference: no bound core receipt with 200T chipdb+xdc under {REFERENCE_CORE_ROOT}"
        )
    return {
        **SCORED_200T_B2Q_PROFILE,
        "chipdb_path": next(iter(chip_paths)),
        "chipdb_sha256": next(iter(chip_shas)),
        "xdc_repo_rel": XDC_REPO_REL,
        "xdc_sha256": next(iter(xdc_shas)),
        "reference_receipt_count": used,
        "openxc7_package": "sbg484_p_sweep",
        "reference_kind": "matched_v2_core_subset",
    }