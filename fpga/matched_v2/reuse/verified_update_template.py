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


def _bram_template_entries(
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
) -> list[TemplateEntry]:
    """Map RAMB36 INIT_xx FASM literals to (mod, cell, param) from parent route only."""
    claimed: set[str] = set()
    entries: list[TemplateEntry] = []
    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family="bram", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        params = cell.get("parameters") or {}
        for param_name in sorted(params):
            if not str(param_name).upper().startswith("INIT"):
                continue
            raw = params[param_name]
            try:
                pint = init_bitstring_to_int(raw)
            except (ValueError, TypeError):
                continue
            cands = [
                lhs
                for lhs, val in pmap.items()
                if lhs not in claimed and _parse_fasm_literal(val) == pint
            ]
            if not cands:
                raise ValueError(f"no parent fasm lhs for bram {cn} {param_name}")
            lhs = sorted(cands)[0]
            claimed.add(lhs)
            slot: dict[str, Any] = {
                "family": "bram",
                "init_param": str(param_name),
            }
            entries.append(TemplateEntry(lhs=normalize_fasm_lhs(lhs), mod=mod, cell=cn, slot=slot))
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
            "lhs_map_method": "parent INIT_xx literal match (no donor)",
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