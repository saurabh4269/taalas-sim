#!/usr/bin/env python3
"""Parse /usr/bin/time -v logs written by run_historical_cell.sh."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any


def parse_time_verbose(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {"label": "unverified", "wall_s": None, "peak_rss_kib": None}
    text = path.read_text(errors="replace")
    out: dict[str, Any] = {"label": "measured_eda", "path": str(path)}
    m = re.search(r"Elapsed \(wall clock\) time.*?: ([0-9:]+)", text)
    if m:
        parts = [int(x) for x in m.group(1).split(":")]
        while len(parts) < 3:
            parts.insert(0, 0)
        h, mn, s = parts[-3], parts[-2], parts[-1]
        out["wall_s"] = round(h * 3600 + mn * 60 + s, 3)
    m = re.search(r"Maximum resident set size \(kbytes\): (\d+)", text)
    if m:
        out["peak_rss_kib"] = int(m.group(1))
    return out


def read_receipt_timing(receipt_path: Path) -> dict[str, Any]:
    if not receipt_path.is_file():
        return {"label": "unverified"}
    import json

    rec = json.loads(receipt_path.read_text())
    res = rec.get("resources") or {}
    return {
        "label": rec.get("label", "measured_eda"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "routed_fmax_mhz_label": res.get("routed_fmax_mhz_label", "nextpnr_timed"),
        "slice_lutx": res.get("slice_lutx"),
        "ramb36_equiv": res.get("ramb36_equiv"),
        "occupied_lut_positions": (res.get("routed_physical_bels") or {}).get("occupied_lut_positions"),
    }