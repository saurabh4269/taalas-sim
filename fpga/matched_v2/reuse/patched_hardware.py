#!/usr/bin/env python3
"""Post-route primitive read model from patched nextpnr JSON (WP01 scoreboard DUT)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

from fpga.init_decode import _parse_init_value, decode_init_s_planes, decode_lut_init

_INIT_P_LUT6 = re.compile(r"u_p(\d+)_g(\d+)\$LUT6$")
_INIT_P_LUT5 = re.compile(r"u_p(\d+)_g(\d+)\$LUT5$")
_INIT_S_CELL = re.compile(r"u_s(\d+)_g(\d+)_p(\d+)$")


def _iter_top_cells(doc: dict[str, Any]):
    for mod_name, mod in (doc.get("modules") or {}).items():
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if not isinstance(cells, dict):
            continue
        for cell_name, cell in cells.items():
            if isinstance(cell, dict):
                yield str(mod_name), str(cell_name), cell


def _cell_suffix(cell_name: str) -> str:
    return cell_name.rsplit("/", 1)[-1]


def read_op_words_init_p(doc: dict[str, Any], *, p: int, depth_words: int) -> list[int]:
    halves: dict[tuple[int, int], dict[str, int]] = {}
    for _mod, cell, body in _iter_top_cells(doc):
        suf = _cell_suffix(cell)
        m6 = _INIT_P_LUT6.search(suf)
        m5 = _INIT_P_LUT5.search(suf)
        if not m6 and not m5:
            continue
        lane = int((m6 or m5).group(1))
        grp = int((m6 or m5).group(2))
        init = _parse_init_value((body.get("parameters") or {}).get("INIT"))
        if init is None:
            continue
        halves.setdefault((lane, grp), {})["LUT6" if m6 else "LUT5"] = init
    inits: dict[tuple[int, int], int] = {}
    for key, h in halves.items():
        if "LUT6" not in h or "LUT5" not in h:
            continue
        inits[key] = (int(h["LUT6"]) << 32) | int(h["LUT5"])
    words: list[int] = []
    for word_addr in range(depth_words):
        grp = word_addr >> 5
        col = word_addr & 31
        val = 0
        for lane in range(p):
            init = inits.get((lane, grp), 0)
            code = decode_lut_init(init)[col] if init else 0
            val |= (code & 3) << (2 * lane)
        words.append(val)
    return words


def read_op_words_init_s(doc: dict[str, Any], *, p: int, depth_words: int) -> list[int]:
    planes: dict[tuple[int, int], dict[int, int]] = {}
    for _mod, cell, body in _iter_top_cells(doc):
        m = _INIT_S_CELL.search(_cell_suffix(cell))
        if not m:
            continue
        lane, grp, plane = int(m.group(1)), int(m.group(2)), int(m.group(3))
        init = _parse_init_value((body.get("parameters") or {}).get("INIT"))
        if init is None:
            continue
        planes.setdefault((lane, grp), {})[plane] = init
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


def read_op_words_from_patched_routed(
    routed_json: Path,
    *,
    family: str,
    p: int,
    depth_words: int,
) -> dict[str, Any]:
    """Simulate storage reads from placed SLICE_LUTX INIT parameters in routed JSON."""
    fam = family.lower()
    doc = json.loads(routed_json.read_text())
    if fam in ("init_p", "init-p"):
        words = read_op_words_init_p(doc, p=p, depth_words=depth_words)
        return {
            "ok": True,
            "words": words,
            "method": (
                "post-route SLICE_LUTX LUT5/LUT6_2 split INIT merged to 64b; "
                "weight_init_p_read_p addressing (grp=addr>>5, col=addr[4:0])"
            ),
            "label": "simulated",
            "target": "patched_post_route_json",
        }
    if fam in ("init_s", "init-s"):
        words = read_op_words_init_s(doc, p=p, depth_words=depth_words)
        return {
            "ok": True,
            "words": words,
            "method": (
                "post-route LUT6 INIT-S plane pair per u_s{lane}_g{grp}_p{0,1}; "
                "weight_init_s_read_p addressing (grp=addr>>6, col=addr[5:0])"
            ),
            "label": "simulated",
            "target": "patched_post_route_json",
        }
    if fam == "lutram":
        return {
            "ok": False,
            "words": None,
            "simulate_blocked": True,
            "reason": (
                "lutram uses distributed-RAM SLICE_LUTX hierarchy (mem.*.slice/ADDR*) "
                "without a wired post-route read model; fasm2bels/unisim gate sim not "
                "available on this cloud VM."
            ),
            "label": "unverified",
            "target": "patched_post_route_json",
        }
    if fam == "bram":
        return {
            "ok": False,
            "words": None,
            "simulate_blocked": True,
            "reason": (
                "BRAM coefficient image is in RAMB36 INIT/INITP fields; behavioral read "
                "from patched routed JSON is not implemented (no RapidWright/fasm2bels). "
                "Use FASM INIT equality + donor gen/weight_words.hex oracle."
            ),
            "label": "unverified",
            "target": "patched_post_route_json",
        }
    return {
        "ok": False,
        "words": None,
        "simulate_blocked": True,
        "reason": f"family {family!r} not supported for post-route scoreboard",
        "label": "unverified",
    }