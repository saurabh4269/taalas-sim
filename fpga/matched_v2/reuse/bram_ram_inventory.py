#!/usr/bin/env python3
"""nextpnr-aligned RAMB18/RAMB36 counts from routed.fasm or nextpnr.log."""

from __future__ import annotations

import re
from pathlib import Path


def ramb_inventory_from_nextpnr_log(log_path: Path) -> dict[str, int] | None:
    if not log_path.is_file():
        return None
    text = log_path.read_text(errors="replace")
    m18 = re.search(r"RAMB18E1:\s+(\d+)/", text)
    m36 = re.search(r"RAMB36E1:\s+(\d+)/", text)
    if not m18 or not m36:
        return None
    return {"RAMB18E1": int(m18.group(1)), "RAMB36E1": int(m36.group(1))}


def ramb_inventory_from_fasm(fasm_path: Path) -> dict[str, int]:
    """Match nextpnr primitive use: paired Y0+Y1 → RAMB36; lone half → RAMB18."""
    text = fasm_path.read_text()
    tiles: dict[str, set[str]] = {}
    for m in re.finditer(
        r"(BRAM_[LR]_X\d+Y\d+)\.RAMB18_Y([01])\.IN_USE",
        text,
    ):
        tiles.setdefault(m.group(1), set()).add(m.group(2))
    ramb36 = sum(1 for halves in tiles.values() if "0" in halves and "1" in halves)
    ramb18 = 0
    for halves in tiles.values():
        if "0" in halves and "1" in halves:
            continue
        if "0" in halves:
            ramb18 += 1
        if "1" in halves:
            ramb18 += 1
    return {"RAMB18E1": ramb18, "RAMB36E1": ramb36}


def ramb_inventory_for_run(run_dir: Path) -> dict[str, Any]:
    log_inv = ramb_inventory_from_nextpnr_log(run_dir / "nextpnr.log")
    fasm_inv = (
        ramb_inventory_from_fasm(run_dir / "routed.fasm")
        if (run_dir / "routed.fasm").is_file()
        else {}
    )
    return {
        "nextpnr_log": log_inv,
        "routed_fasm": fasm_inv,
        "reported": log_inv if log_inv is not None else fasm_inv,
    }