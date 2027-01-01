#!/usr/bin/env python3
"""Legacy donor-FASM coefficient patch vs template independent encode (same image/P/seed)."""

from __future__ import annotations

import time
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients


def time_legacy_donor_fasm_patch(
    *,
    parent_run: Path,
    donor_fasm: Path,
    dest: Path,
) -> dict[str, Any]:
    """EXT2-style patch: copy all coefficient lines from donor routed.fasm onto parent."""
    t0 = time.perf_counter()
    rep = patch_parent_fasm_from_donor_coefficients(
        parent_run / "routed.fasm",
        donor_fasm,
        dest,
    )
    wall = time.perf_counter() - t0
    return {
        "label": "measured",
        "wall_s": round(wall, 4),
        "patched_init_feature_writes": int(rep.get("patched_init_feature_writes") or 0),
        "keys_requiring_edit": int(rep.get("keys_requiring_edit") or 0),
        "target_coefficient_readback_ok": bool(rep.get("target_coefficient_readback_ok")),
        "method": "legacy patch_parent_fasm_from_donor_coefficients(T16 parent, B2Q-equivalent donor fasm)",
        "patched_fasm": str(dest),
    }