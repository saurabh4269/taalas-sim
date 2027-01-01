#!/usr/bin/env python3
"""Decode OP packed words from patched BRAM coefficient FASM (RAMB18_Y0/Y1, parent-only calibration)."""

from __future__ import annotations

import copy
import json
import re
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm, normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import _yosys_init_bits_from_fasm_literal
from fpga.matched_v2.reuse.bram_yosys_init import init_params_for_ramb_cells
from fpga.matched_v2.reuse.ram_post_route import _ramb36_store_cells, read_op_words_bram
from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal


def _yosys_param_bits(raw: object, *, width: int = 256) -> str:
    s = str(raw).strip()
    if re.search(r"(\d+)'b", s, re.I):
        return _yosys_init_bits_from_fasm_literal(s, width=width)
    digits = ["0" if ch in "xX" else ch for ch in s if ch in "01xX"]
    if not digits:
        return "0" * width
    if len(digits) < width:
        digits = digits + ["0"] * (width - len(digits))
    return "".join(digits[:width])


def _fasm_bitstring(raw: str, *, width: int = 256) -> str:
    return _yosys_init_bits_from_fasm_literal(raw, width=width)


def _entry_field(ent: dict[str, Any] | Any, key: str, default: object = None) -> object:
    if isinstance(ent, dict):
        return ent.get(key, default)
    return getattr(ent, key, default)


def _collect_template_halves(
    template_entries: list[dict[str, Any]],
) -> dict[str, dict[str, str]]:
    out: dict[str, dict[str, str]] = {}
    for ent in template_entries:
        lhs = _entry_field(ent, "lhs")
        if not lhs:
            continue
        slot = _entry_field(ent, "slot") or {}
        pname = str((slot if isinstance(slot, dict) else {}).get("init_param", "")).upper()
        if not pname.startswith("INIT"):
            continue
        half = "Y0" if "RAMB18_Y0" in lhs else "Y1" if "RAMB18_Y1" in lhs else ""
        if half:
            out.setdefault(pname, {})[half] = normalize_fasm_lhs(lhs)
    return out


def _learn_injective_perm(y: str, f: str) -> list[int] | None:
    """y[i] = f[perm[i]] with no reuse of f indices."""
    used: set[int] = set()
    perm: list[int] = []
    for ch in y:
        cands = [j for j in range(len(f)) if f[j] == ch and j not in used]
        if not cands:
            return None
        perm.append(cands[0])
        used.add(cands[0])
    if "".join(f[j] for j in perm) != y:
        return None
    return perm


def calibrate_bram_yosys_perms(
    parent_run: Path,
    template_entries: list[dict[str, Any]],
) -> dict[str, Any]:
    """
    Parent-only: for each Yosys INIT_xx bitstring, learn injective pick from
    concat(RAMB18_Y0 INIT_xx, RAMB18_Y1 INIT_xx) prjxray 512-bit literals.
    """
    parent_run = parent_run.resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    blocks = _ramb36_store_cells(parent_doc)
    if not blocks:
        raise ValueError("no RAMB36 in parent routed.json")
    _, params = blocks[0]
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    halves = _collect_template_halves(template_entries)
    init_names = sorted(
        {k for k in halves if k.upper().startswith("INIT")}
    )
    perms: dict[str, list[int]] = {}
    for iname in init_names:
        pk = next((k for k in params if str(k).upper() == iname), None)
        if pk is None:
            continue
        y = _yosys_param_bits(params[pk])
        f = _fasm_bitstring(pmap[halves[iname]["Y0"]]) + _fasm_bitstring(
            pmap[halves[iname]["Y1"]]
        )
        perm = _learn_injective_perm(y, f)
        if perm is None:
            raise ValueError(f"BRAM fasm perm calibration failed for {iname}")
        perms[iname] = perm

    return {
        "schema": "bram_fasm_yosys_perm_v1",
        "label": "derived",
        "n_init_params": len(perms),
        "src_width": 512,
        "perms": perms,
        "method": "parent-only injective map RAMB18_Y0|Y1 INIT/INITP → Yosys (prjxray cascade)",
    }


def fasm_to_ramb36_params(
    fasm_path: Path,
    template_entries: list[dict[str, Any]],
    calibration: dict[str, Any],
    parent_doc: dict[str, Any],
) -> dict[str, str]:
    pmap = coefficient_map_from_fasm(fasm_path)
    halves = _collect_template_halves(template_entries)
    perms: dict[str, list[int]] = calibration["perms"]
    _, parent_params = _ramb36_store_cells(parent_doc)[0]
    out: dict[str, str] = {}
    for iname, perm in sorted(perms.items()):
        h = halves.get(iname)
        if not h:
            continue
        f = _fasm_bitstring(pmap[h["Y0"]]) + _fasm_bitstring(pmap[h["Y1"]])
        ybits = "".join(f[j] for j in perm)
        pk = next((k for k in parent_params if str(k).upper() == iname), iname)
        out[str(pk)] = _yosys_param_bits(ybits, width=256)
    return out


def _yosys_to_fasm_halves(
    ybits: str, perm: list[int], *, parent_fconcat: str
) -> tuple[str, str]:
    """Inverse perm pick; preserve prjxray bits outside the calibration image."""
    if len(parent_fconcat) < 512:
        parent_fconcat = parent_fconcat.zfill(512)
    fchars = list(parent_fconcat[:512])
    for i, j in enumerate(perm):
        fchars[j] = ybits[i]
    y0 = "".join(fchars[:256])
    y1 = "".join(fchars[256:512])
    return y0, y1


def encode_bram_fasm_from_calibration(
    *,
    words: list[int],
    p: int,
    template_entries: list[dict[str, Any]],
    calibration: dict[str, Any],
    parent_fasm_map: dict[str, str],
) -> dict[str, str]:
    """Packed words → prjxray RAMB18_Y0/Y1 INIT literals (inverse parent perm calibration)."""
    cell_order = sorted({(ent["mod"], ent["cell"]) for ent in template_entries})
    params_per_cell = init_params_for_ramb_cells(words, p=p, n_cells=max(len(cell_order), 1))
    by_cell: dict[tuple[str, str], dict[str, str]] = {}
    for i, key in enumerate(cell_order):
        by_cell[key] = params_per_cell[min(i, len(params_per_cell) - 1)]
    halves = _collect_template_halves(template_entries)
    perms: dict[str, list[int]] = calibration["perms"]
    parent_map = dict(parent_fasm_map)
    out: dict[str, str] = {}
    for iname, perm in perms.items():
        h = halves.get(iname)
        if not h:
            continue
        bits = None
        for key in cell_order:
            bits = by_cell[key].get(iname)
            if bits:
                break
        if bits is None:
            continue
        ybits = _yosys_param_bits(bits, width=256)
        f_parent = _fasm_bitstring(parent_map[h["Y0"]]) + _fasm_bitstring(parent_map[h["Y1"]])
        y0, y1 = _yosys_to_fasm_halves(ybits, perm, parent_fconcat=f_parent)
        for half_key, half_bits in (("Y0", y0), ("Y1", y1)):
            lhs = h.get(half_key)
            if not lhs:
                continue
            sample = parent_fasm_map.get(lhs, "256'b0")
            w = 256
            m = re.search(r"(\d+)'b", sample, re.I)
            if m:
                w = int(m.group(1))
            if "'b" in sample.lower():
                out[lhs] = f"{w}'b{half_bits}"
            else:
                out[lhs] = _format_fasm_literal(int(half_bits, 2), sample)
    return out


def read_op_words_bram_from_fasm(
    fasm_path: Path,
    *,
    template_entries: list[dict[str, Any]],
    calibration: dict[str, Any],
    parent_doc: dict[str, Any],
    depth_words: int,
    p: int,
) -> list[int]:
    params = fasm_to_ramb36_params(fasm_path, template_entries, calibration, parent_doc)
    perm_upper = {str(x).upper() for x in (calibration.get("perms") or {})}
    doc = copy.deepcopy(parent_doc)
    for mod in doc.get("modules", {}).values():
        if not isinstance(mod, dict):
            continue
        for cn, cell in (mod.get("cells") or {}).items():
            if "u_store.mem" not in cn or "RAMB36" not in str(cell.get("type", "")):
                continue
            merged = dict(cell.get("parameters") or {})
            merged.update(params)
            cell["parameters"] = merged
            words1 = read_op_words_bram(doc, depth_words=depth_words, p=p)
            closure = init_params_for_ramb_cells(words1, p=p, n_cells=1)[0]
            for k, v in closure.items():
                if str(k).upper() not in perm_upper:
                    merged[str(k)] = v
            merged.update(params)
            cell["parameters"] = merged
            return read_op_words_bram(doc, depth_words=depth_words, p=p)
    raise ValueError("RAMB36 u_store.mem not found in parent doc")


def save_calibration(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def load_calibration(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())