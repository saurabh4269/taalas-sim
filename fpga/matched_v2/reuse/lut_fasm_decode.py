#!/usr/bin/env python3
"""Decode LUT INIT coefficient values from prjxray FASM (parent-only lhs + pin perm)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

from fpga.init_decode import _parse_init_value, decode_init_s_planes
from fpga.p_storage.explicit_init import init_s_plane_init
from fpga.p_storage.layout import coeffs_from_packed_words, word_depth
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm, normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import _yosys_init_bits_from_fasm_literal
from fpga.matched_v2.reuse.init_p_lut_pin_perm import (
    LutPinMap,
    fasm_half_to_yosys_half,
    pin_map_from_attributes,
    yosys_half_to_fasm_half,
)
from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal

_INIT63 = re.compile(r"\.INIT\[63:0\]", re.I)
_TILE_XY = re.compile(r"_X(\d+)Y(\d+)\.")
_BEL_XY = re.compile(r"SLICE_X(\d+)Y(\d+)/")


def _yosys_init_int(cell: dict[str, Any]) -> int:
    raw = (cell.get("parameters") or {}).get("INIT")
    if raw is None:
        raise ValueError("missing INIT parameter")
    return int(_parse_init_value(raw) or 0) & ((1 << 64) - 1)


def _fasm_init_int(raw: str) -> int:
    return int(_yosys_init_bits_from_fasm_literal(raw, width=64), 2)


def _pin_map_dict(pm: LutPinMap) -> dict[str, Any]:
    return {
        "pin_to_logical": list(pm.pin_to_logical),
        "n_logical_inputs": pm.n_logical_inputs,
        "n_physical_inputs": pm.n_physical_inputs,
    }


def _pin_map_from_dict(d: dict[str, Any]) -> LutPinMap:
    return LutPinMap(
        pin_to_logical=tuple(d["pin_to_logical"]),
        n_logical_inputs=int(d["n_logical_inputs"]),
        n_physical_inputs=int(d["n_physical_inputs"]),
    )


def _candidate_init_lhs(pmap: dict[str, str]) -> list[str]:
    return [
        k
        for k in pmap
        if _INIT63.search(k) and ("SLICEM" in k.upper() or "SLICEL" in k.upper())
    ]


def _bel_tile_distance(bel: str, lhs: str) -> int:
    bm = _BEL_XY.search(bel or "")
    lm = _TILE_XY.search(lhs)
    if not bm or not lm:
        return 10_000
    bx, by = int(bm.group(1)), int(bm.group(2))
    lx, ly = int(lm.group(1)), int(lm.group(2))
    return abs(bx - lx) + abs(by - ly)


def calibrate_lut_init_lhs(
    parent_run: Path,
    template_cells: list[dict[str, Any]],
    *,
    storage_style: str,
) -> dict[str, Any]:
    """Parent-only: map each coeff LUT to FASM INIT[63:0] via nextpnr pin permutation."""
    parent_run = parent_run.resolve()
    doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    candidates = _candidate_init_lhs(pmap)
    meta: list[dict[str, Any]] = []
    for ent in template_cells:
        mod, cn = ent["mod"], ent["cell"]
        cell = doc["modules"][mod]["cells"][cn]
        yosys_int = _yosys_init_int(cell)
        bel = (cell.get("attributes") or {}).get("NEXTPNR_BEL", "")
        pm = pin_map_from_attributes(cell.get("attributes") or {})
        if pm is None:
            raise ValueError(f"no X_ORIG_PORT pin map for {cn} (bel {bel})")
        meta.append(
            {"ent": ent, "mod": mod, "cn": cn, "yosys_int": yosys_int, "bel": bel, "pin_map": pm}
        )

    edges: list[tuple[int, int, str]] = []
    for idx, row in enumerate(meta):
        pm: LutPinMap = row["pin_map"]
        want_fasm = yosys_half_to_fasm_half(row["yosys_int"], pm)
        for lhs in candidates:
            got = fasm_half_to_yosys_half(_fasm_init_int(pmap[lhs]), pm)
            if got != row["yosys_int"]:
                continue
            if yosys_half_to_fasm_half(got, pm) != want_fasm:
                continue
            edges.append((_bel_tile_distance(row["bel"], lhs), idx, normalize_fasm_lhs(lhs)))
    edges.sort(key=lambda t: t[0])

    assigned: dict[int, str] = {}
    claimed_lhs: set[str] = set()
    for _dist, idx, nl in edges:
        if idx in assigned or nl in claimed_lhs:
            continue
        assigned[idx] = nl
        claimed_lhs.add(nl)

    cells: list[dict[str, Any]] = []
    for idx, row in enumerate(meta):
        if idx not in assigned:
            raise ValueError(f"no prjxray LHS for init cell {row['cn']} (bel {row['bel']})")
        pm = row["pin_map"]
        cells.append(
            {
                "mod": row["mod"],
                "cell": row["cn"],
                "lhs": assigned[idx],
                "pin_map": _pin_map_dict(pm),
                "bel": row["bel"],
                "slot": row["ent"].get("slot") or {},
            }
        )
    return {
        "schema": "lut_fasm_init_calibration_v2",
        "label": "derived",
        "storage_style": storage_style,
        "method": "parent-only X_ORIG_PORT pin perm + FASM LHS (SLICEL|M INIT[63:0])",
        "cells": cells,
    }


def _yosys_from_fasm_ent(pmap: dict[str, str], ent: dict[str, Any]) -> int:
    lhs = ent["lhs"]
    if lhs not in pmap:
        raise ValueError(f"missing lhs {lhs} in patched fasm")
    pm = _pin_map_from_dict(ent["pin_map"])
    return fasm_half_to_yosys_half(_fasm_init_int(pmap[lhs]), pm) & ((1 << 64) - 1)


def encode_init_s_fasm_from_calibration(
    *,
    words: list[int],
    p: int,
    n_trits: int,
    calibration: dict[str, Any],
    parent_fasm_map: dict[str, str],
) -> dict[str, str]:
    """Packed OP words → prjxray FASM INIT literals (pin-perm calibrated per LUT)."""
    coeffs = coeffs_from_packed_words(words, p, n_trits)
    dw = word_depth(n_trits, p)
    planes: dict[tuple[int, int, int], int] = {}
    for lane in range(p):
        for grp in range((dw + 63) // 64):
            for plane in (0, 1):
                planes[(lane, grp, plane)] = init_s_plane_init(
                    coeffs, p, n_trits, lane, grp, plane
                )
    out: dict[str, str] = {}
    for ent in calibration["cells"]:
        lhs = ent["lhs"]
        suf = ent["cell"].rsplit("/", 1)[-1]
        m = re.search(r"u_s(\d+)_g(\d+)_p([01])", suf)
        if not m:
            continue
        lane, grp, plane = int(m.group(1)), int(m.group(2)), int(m.group(3))
        yosys_int = planes[(lane, grp, plane)]
        pm = _pin_map_from_dict(ent["pin_map"])
        fasm_int = yosys_half_to_fasm_half(yosys_int, pm)
        sample = parent_fasm_map.get(lhs, "64'h0")
        out[lhs] = _format_fasm_literal(fasm_int, sample)
    return out


def merge_calibration_lhs_into_template(
    template_entries: list[dict[str, Any]], calibration: dict[str, Any]
) -> None:
    by_cell = {(c["mod"], c["cell"]): c["lhs"] for c in calibration["cells"]}
    for ent in template_entries:
        key = (ent["mod"], ent["cell"])
        if key in by_cell:
            ent["lhs"] = by_cell[key]


def read_op_words_init_s_from_fasm(
    fasm_path: Path,
    calibration: dict[str, Any],
    *,
    p: int,
    depth_words: int,
) -> list[int]:
    pmap = coefficient_map_from_fasm(fasm_path)
    planes: dict[tuple[int, int], dict[int, int]] = {}
    for ent in calibration["cells"]:
        cn = ent["cell"]
        suf = cn.rsplit("/", 1)[-1]
        m = re.search(r"u_s(\d+)_g(\d+)_p([01])", suf)
        if not m:
            continue
        lane, grp, plane = int(m.group(1)), int(m.group(2)), int(m.group(3))
        planes.setdefault((lane, grp), {})[plane] = _yosys_from_fasm_ent(pmap, ent)
    words: list[int] = []
    for word_addr in range(depth_words):
        grp = word_addr >> 6
        col = word_addr & 63
        val = 0
        for lane in range(p):
            pl = planes.get((lane, grp), {})
            if 0 in pl and 1 in pl:
                code = decode_init_s_planes(pl[0], pl[1])[col]
            else:
                code = 0
            val |= (code & 3) << (2 * lane)
        words.append(val)
    return words


def save_calibration(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def load_calibration(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())