#!/usr/bin/env python3
"""Pair dual RAMB36 BRAM tiles to u_store.mem cells by physical site order (not INIT)."""

from __future__ import annotations

import re
from typing import Any

from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_physical_decode import _coeff_cell_sort_key, _iter_coeff_cells
from fpga.matched_v2.reuse.verified_update_template import _bram_fasm_keys_by_tile
from fpga.matched_v2.reuse.ram_post_route import _ramb36_store_cells

_TILE_XY = re.compile(r"BRAM_[A-Z]+_X(\d+)Y(\d+)", re.I)


def _tile_sort_key(tile: str) -> tuple[int, int, str]:
    m = _TILE_XY.search(tile)
    if m:
        return int(m.group(1)), int(m.group(2)), tile
    return (10**9, 10**9, tile)


def bram_tiles_physical_from_parent(
    parent_doc: dict[str, Any],
    pmap: dict[str, str] | None = None,
) -> list[str]:
    """One BRAM tile per RAMB36 store cell: sorted by tilegrid (X,Y), not INIT fingerprint."""
    pmap = pmap or {}
    by_tile = _bram_fasm_keys_by_tile(pmap)
    blocks = _ramb36_store_cells(parent_doc)
    if len(blocks) < 2:
        if by_tile:
            return [sorted(by_tile.keys(), key=_tile_sort_key)[0]]
        return []

    tiles_sorted = sorted(by_tile.keys(), key=_tile_sort_key)
    cells = sorted(
        _iter_coeff_cells(parent_doc, family="bram", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    )
  # Store RAMB36 cells only
    mem_cells = [
        c for c in cells if "RAMB36" in str(c[2].get("type", "")).upper() or "mem" in c[1].lower()
    ]
    if len(mem_cells) >= 2 and len(tiles_sorted) >= 2:
        return tiles_sorted[: len(blocks)]
    return tiles_sorted[: len(blocks)]


def dual_tile_assignment_report(
    parent_doc: dict[str, Any],
    parent_run_fasm: Any,
) -> dict[str, Any]:
    """Compare content-based vs physical tile ordering."""
    from fpga.matched_v2.reuse.bram_fasm_decode import bram_tiles_for_store_blocks

    pmap = coefficient_map_from_fasm(parent_run_fasm)
    content = bram_tiles_for_store_blocks(parent_doc, pmap)
    physical = bram_tiles_physical_from_parent(parent_doc, pmap)
    return {
        "content_similarity_order": content,
        "physical_site_order": physical,
        "swapped": content != physical,
        "label": "derived",
    }