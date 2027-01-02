#!/usr/bin/env python3
"""Structural fingerprint of a Yosys/nextpnr JSON netlist excluding coefficient INIT fields."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.eligibility import is_content_parameter


def _cell_sort_key(mod: str, cell: str) -> tuple[str, str]:
    return (mod, cell)


def _scrub_parameters(params: dict[str, Any]) -> dict[str, str]:
    out: dict[str, str] = {}
    for k, v in sorted(params.items()):
        if is_content_parameter(str(k)):
            continue
        out[str(k)] = json.dumps(v, sort_keys=True)
    return out


def _scrub_connections(conns: dict[str, Any]) -> dict[str, str]:
    return {k: json.dumps(v, sort_keys=True) for k, v in sorted(conns.items())}


# Matched_v2: coefficient image changes sometimes retime u_unit hookups; storage
# subsystems remain the reuse target for EXT2.
CROSS_IMAGE_EXCLUDE_CELLS: tuple[str, ...] = ("u_unit",)


def structural_entries(
    doc: dict[str, Any],
    *,
    exclude_cells: tuple[str, ...] = (),
) -> list[str]:
    lines: list[str] = []
    for mod_name, mod in sorted((doc.get("modules") or {}).items()):
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if isinstance(cells, list):
            continue
        for cell_name, cell in sorted(cells.items()):
            if not isinstance(cell, dict):
                continue
            if cell_name in exclude_cells:
                continue
            ctype = str(cell.get("type", ""))
            params = cell.get("parameters") or cell.get("attributes") or {}
            if not isinstance(params, dict):
                params = {}
            conns = cell.get("connections") or cell.get("port_directions") or {}
            if not isinstance(conns, dict):
                conns = {}
            # Placement attributes (BEL) are intentionally excluded: EXT2 matches
            # logical instances between synthesis and routed parents.
            payload = {
                "mod": mod_name,
                "cell": cell_name,
                "type": ctype,
                "params": _scrub_parameters(params),
                "conns": _scrub_connections(conns),
            }
            lines.append(json.dumps(payload, sort_keys=True))
    return lines


def structural_fingerprint(
    doc: dict[str, Any],
    *,
    exclude_cells: tuple[str, ...] = (),
) -> str:
    h = hashlib.sha256()
    for line in structural_entries(doc, exclude_cells=exclude_cells):
        h.update(line.encode())
        h.update(b"\n")
    return h.hexdigest()


def fingerprints_match(
    path_a: Path,
    path_b: Path,
    *,
    exclude_cells: tuple[str, ...] = (),
) -> tuple[bool, str, str]:
    da = json.loads(path_a.read_text())
    db = json.loads(path_b.read_text())
    fa = structural_fingerprint(da, exclude_cells=exclude_cells)
    fb = structural_fingerprint(db, exclude_cells=exclude_cells)
    return fa == fb, fa, fb


def load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())