#!/usr/bin/env python3
"""Persist parent-only coefficient site template (no donor route)."""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Any

from fpga.init_decode import _parse_init_value
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm, normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import (
    _coeff_cell_sort_key,
    _iter_coeff_cells,
    _parse_fasm_literal,
    build_lhs_to_cell_map,
)
from fpga.matched_v2.reuse.ram_post_route import init_bitstring_to_int

_INIT_P_CELL = re.compile(r"u_p(\d+)_g(\d+)\$(LUT6|LUT5)$")
_INIT_S_CELL = re.compile(r"u_s(\d+)_g(\d+)_p([01])")
_LUTRAM_ADDR = re.compile(r"slice/ADDR([0-3])$")
_STORE_MEM = re.compile(r"\.u_store\.mem\.\d+\.(\d+)")


@dataclass
class TemplateEntry:
    lhs: str
    mod: str
    cell: str
    slot: dict[str, Any]


def _lhs_for_cell_init(
    pmap: dict[str, str],
    *,
    init_int: int,
    claimed: set[str],
) -> str | None:
    cands = [
        lhs
        for lhs, val in pmap.items()
        if lhs not in claimed and _parse_fasm_literal(val) == init_int
    ]
    if len(cands) == 1:
        return cands[0]
    if len(cands) > 1:
        return sorted(cands)[0]
    return None


def extract_template_cells_only(parent_run: Path, *, family: str) -> dict[str, Any]:
    """Coefficient (mod, cell) sites without prjxray LHS (INIT-P Yosys INIT ≠ FASM literals)."""
    parent_run = parent_run.resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    entries: list[TemplateEntry] = []
    fam = family.lower()
    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family=family, init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        if _parse_init_value((cell.get("parameters") or {}).get("INIT")) is None:
            continue
        slot: dict[str, Any] = {"family": fam}
        suf = cn.rsplit("/", 1)[-1]
        m = _INIT_P_CELL.search(suf)
        if m:
            slot.update(lane=int(m.group(1)), group=int(m.group(2)), half=m.group(3))
        ms = _INIT_S_CELL.search(suf)
        if ms:
            slot.update(lane=int(ms.group(1)), group=int(ms.group(2)), plane=int(ms.group(3)))
        entries.append(TemplateEntry(lhs="", mod=mod, cell=cn, slot=slot))

    return {
        "schema": "matched_v2_verified_update_template_v1",
        "label": "measured_eda",
        "family": family,
        "parent_run": str(parent_run),
        "n_coeff_sites": len(entries),
        "lhs_map_deferred": fam in ("init_p", "init_s"),
        "entries": [asdict(e) for e in entries],
    }


_BRAM_FASM_PARAM = re.compile(r"\.(INITP?_[0-9A-F]+)", re.I)


def _bram_fasm_keys_by_tile(pmap: dict[str, str]) -> dict[str, list[tuple[str, str]]]:
    """TILE → [(lhs, INIT_xx|INITP_xx), …] preserving RAMB18_Y0/Y1 duplicates."""
    by_tile: dict[str, list[tuple[str, str]]] = {}
    for lhs in sorted(pmap):
        if "INIT" not in lhs.upper():
            continue
        m = _BRAM_FASM_PARAM.search(lhs)
        if not m:
            continue
        tile = lhs.split(".", 1)[0]
        pname = m.group(1).upper()
        by_tile.setdefault(tile, []).append((normalize_fasm_lhs(lhs), pname))
    return by_tile


def _bram_template_entries(
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
) -> list[TemplateEntry]:
    """Map RAMB36 INIT/INITP FASM features to (mod, cell, param) by prjxray name (not Yosys literal)."""
    by_tile = _bram_fasm_keys_by_tile(pmap)
    if not by_tile:
        raise ValueError("no RAMB coefficient FASM keys in parent routed.fasm")
    cells = sorted(
        _iter_coeff_cells(parent_doc, family="bram", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    )
    entries: list[TemplateEntry] = []
    claimed_lhs: set[str] = set()
    if len(cells) == 2 and len(by_tile) == 2:
        from fpga.matched_v2.reuse.bram_fasm_decode import (
            _init_row_ybits_from_linear,
            bram_tiles_for_store_blocks,
        )

        tile_order = bram_tiles_for_store_blocks(parent_doc, pmap)
        cell_by_name = {c[1]: (c[0], c[1], c[2]) for c in cells}
        ordered_cells = []
        for _mod, cn, _cell in cells:
            ordered_cells.append(cell_by_name[cn])
        # Re-order cells to match tile_order from INIT row 0 fingerprint
        from fpga.matched_v2.reuse.ram_post_route import _ramb36_store_cells

        blocks = _ramb36_store_cells(parent_doc)
        scored: list[tuple[int, tuple[str, str, dict]]] = []
        for (_mod, cn, cell), (_n, params) in zip(cells, blocks):
            from fpga.matched_v2.reuse.ram_post_route import _yosys_unslice_init_params

            linear = _yosys_unslice_init_params(params)
            y = _init_row_ybits_from_linear(linear, 0)
            for ti, tile in enumerate(tile_order):
                from fpga.matched_v2.reuse.bram_prjxray_map import (
                    _fasm_init_keys,
                    _zipped_y0_y1_bits,
                )

                keys = _fasm_init_keys(pmap, tile)
                zipped = _zipped_y0_y1_bits(pmap, keys, init_row=0, parity=False)
                if len(zipped) < 256:
                    continue
                f_seg = "".join(str(b) for b in zipped[0:256][::-1])
                sc = sum(1 for a, b in zip(y, f_seg) if a == b)
                scored.append((sc, (tile, cn, cell)))
        scored.sort(key=lambda t: -t[0])
        used_cells: set[str] = set()
        mapping: dict[str, str] = {}
        for _sc, (tile, cn, _cell) in scored:
            if tile in mapping or cn in used_cells:
                continue
            mapping[tile] = cn
            used_cells.add(cn)
        cells = [cell_by_name[mapping[t]] for t in tile_order if t in mapping]

    used_tiles: set[str] = set()
    for mod, cn, cell in cells:
        params = cell.get("parameters") or {}
        param_by_upper = {
            str(k).upper(): str(k)
            for k in params
            if str(k).upper().startswith("INIT")
        }
        want = set(param_by_upper)

        def _tile_overlap(t: str) -> int:
            return sum(1 for _, pn in by_tile[t] if pn in want)

        candidates = [t for t in by_tile if t not in used_tiles] or list(by_tile.keys())
        tile = max(candidates, key=_tile_overlap)
        used_tiles.add(tile)
        fasm_for_tile = by_tile[tile]
        if len(cells) == 1:
            alt = [t for t, pairs in by_tile.items() if _tile_overlap(t) >= len(pairs) - 2]
            if alt:
                tile = max(alt, key=_tile_overlap)
                fasm_for_tile = by_tile[tile]
        for lhs, pname_upper in fasm_for_tile:
            if lhs in claimed_lhs:
                continue
            if pname_upper not in param_by_upper:
                continue
            claimed_lhs.add(lhs)
            entries.append(
                TemplateEntry(
                    lhs=lhs,
                    mod=mod,
                    cell=cn,
                    slot={"family": "bram", "init_param": param_by_upper[pname_upper]},
                )
            )
    if not entries:
        raise ValueError("no parent fasm lhs for bram (RAMB18 split vs RAMB36 json)")
    return entries


def extract_template(parent_run: Path, *, family: str) -> dict[str, Any]:
    """Build durable lhs→(mod,cell) map from bound parent only."""
    parent_run = parent_run.resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    claimed: set[str] = set()
    entries: list[TemplateEntry] = []
    fam = family.lower()
    if fam == "bram":
        entries = _bram_template_entries(parent_doc, pmap)
        return {
            "schema": "matched_v2_verified_update_template_v1",
            "label": "measured_eda",
            "family": family,
            "parent_run": str(parent_run),
            "n_coeff_sites": len(entries),
            "lhs_map_method": "parent RAMB tile INIT_xx/INITP_xx feature name (no donor)",
            "entries": [asdict(e) for e in entries],
        }
    if fam == "lutram":
        lhs_map = build_lhs_to_cell_map(
            parent_routed=parent_run / "routed.json",
            donor_routed=parent_run / "routed.json",
            donor_fasm=parent_run / "routed.fasm",
            parent_fasm=parent_run / "routed.fasm",
            family=fam,
        )
        cell_by_key = {
            (mod, cn): cell
            for mod, cn, cell in _iter_coeff_cells(parent_doc, family=fam, init_p_lut6_only=False)
        }
        for lhs, (mod, cn) in sorted(lhs_map.items()):
            cell = cell_by_key.get((mod, cn))
            if cell is None:
                continue
            slot: dict[str, Any] = {"family": fam}
            sm = _STORE_MEM.search(cn)
            am = re.search(r"slice/ADDR([0-3])", cn)
            if sm and am:
                slot.update(mem_idx=int(sm.group(1)), addr_plane=int(am.group(1)))
            entries.append(TemplateEntry(lhs=normalize_fasm_lhs(lhs), mod=mod, cell=cn, slot=slot))
        return {
            "schema": "matched_v2_verified_update_template_v1",
            "label": "measured_eda",
            "family": family,
            "parent_run": str(parent_run),
            "n_coeff_sites": len(entries),
            "lhs_map_method": "build_lhs_to_cell_map(parent_only)",
            "entries": [asdict(e) for e in entries],
        }

    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family=family, init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        init = _parse_init_value((cell.get("parameters") or {}).get("INIT"))
        if init is None:
            continue
        lhs = _lhs_for_cell_init(pmap, init_int=init, claimed=claimed)
        if lhs is None:
            raise ValueError(f"no parent fasm lhs for init cell {cn}")
        claimed.add(normalize_fasm_lhs(lhs))
        slot: dict[str, Any] = {"family": fam}
        suf = cn.rsplit("/", 1)[-1]
        m = _INIT_P_CELL.search(suf)
        if m:
            slot.update(lane=int(m.group(1)), group=int(m.group(2)), half=m.group(3))
        ms = _INIT_S_CELL.search(suf)
        if ms:
            slot.update(lane=int(ms.group(1)), group=int(ms.group(2)), plane=int(ms.group(3)))
        if fam == "lutram":
            sm = _STORE_MEM.search(cn)
            am = re.search(r"slice/ADDR([0-3])", cn)
            if sm and am:
                slot.update(mem_idx=int(sm.group(1)), addr_plane=int(am.group(1)))
        entries.append(TemplateEntry(lhs=normalize_fasm_lhs(lhs), mod=mod, cell=cn, slot=slot))

    return {
        "schema": "matched_v2_verified_update_template_v1",
        "label": "measured_eda",
        "family": family,
        "parent_run": str(parent_run),
        "n_coeff_sites": len(entries),
        "entries": [asdict(e) for e in entries],
    }


def save_template(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def load_template(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())