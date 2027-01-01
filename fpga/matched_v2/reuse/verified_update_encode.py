#!/usr/bin/env python3
"""Encode coefficient INIT/FASM values from logical packed words (no donor route)."""

from __future__ import annotations

import re
from typing import Any

from fpga.init_decode import _parse_init_value
from fpga.p_storage.explicit_init import init_p_leaf_init, init_s_plane_init
from fpga.p_storage.layout import coeffs_from_packed_words, word_depth
from fpga.matched_v2.reuse.ram_post_route import init_bitstring_to_int
from fpga.matched_v2.reuse.bram_yosys_init import init_params_for_ramb_cells

_INIT_P_CELL = re.compile(r"u_p(\d+)_g(\d+)\$(LUT6|LUT5)$")


def _format_fasm_literal(init_int: int, sample_value: str) -> str:
    """Preserve radix/width from the parent template line."""
    s = sample_value.strip()
    if "64'" in s and "h" in s:
        mask = (1 << 64) - 1
        return f"64'h{init_int & mask:016x}"
    if "256'" in s and "h" in s:
        mask = (1 << 256) - 1
        return f"256'h{init_int & mask:064x}"
    if "'h" in s:
        parts = s.split("'h", 1)
        prefix = parts[0] + "'h"
        nibbles = len(parts[1].replace("_", ""))
        width = max(64, nibbles * 4)
        mask = (1 << width) - 1
        return f"{width}'h{init_int & mask:0{width // 4}x}"
    if s.startswith("0b") or re.search(r"\d+'b", s, re.I):
        width = 64
        m = re.match(r"(\d+)'b", s, re.I)
        if m:
            width = int(m.group(1))
        mask = (1 << width) - 1
        return f"{width}'b{init_int & mask:0{width}b}"
    mask = (1 << 64) - 1
    return f"64'h{init_int & mask:016x}"


def _encode_lutram_slice_bits(words: list[int], *, p: int, mem_idx: int) -> str:
    depth = len(words)
    bits = ["0"] * 256
    for word_addr in range(depth):
        group = word_addr // 256
        addr = word_addr % 256
        w = words[word_addr]
        for bit in range(2 * p):
            idx = group * 32 + bit
            if idx != mem_idx:
                continue
            pos = 255 - addr
            if (w >> bit) & 1:
                bits[pos] = "1"
    return "".join(bits)


def encode_fasm_values_from_words(
    *,
    family: str,
    words: list[int],
    p: int,
    n_trits: int,
    template_entries: list[dict[str, Any]],
    parent_fasm_map: dict[str, str],
) -> dict[str, str]:
    """lhs → new prjxray FASM value string."""
    fam = family.lower()
    depth = len(words)
    out: dict[str, str] = {}
    if fam == "init_p":
        coeffs = coeffs_from_packed_words(words, p, n_trits)
        groups: dict[tuple[int, int], int] = {}
        for ent in template_entries:
            slot = ent["slot"]
            if slot.get("half") != "LUT6":
                continue
            lane, grp = int(slot["lane"]), int(slot["group"])
            groups[(lane, grp)] = init_p_leaf_init(coeffs, p, n_trits, lane, grp)
        for ent in template_entries:
            slot = ent["slot"]
            lhs = ent["lhs"]
            lane, grp = int(slot["lane"]), int(slot["group"])
            half = slot.get("half")
            merged = groups[(lane, grp)]
            if half == "LUT6":
                val = (merged >> 32) & ((1 << 32) - 1)
            elif half == "LUT5":
                val = merged & ((1 << 32) - 1)
            else:
                continue
            sample = parent_fasm_map.get(lhs, "64'h0")
            out[lhs] = _format_fasm_literal(val, sample)
        return out

    if fam == "init_s":
        coeffs = coeffs_from_packed_words(words, p, n_trits)
        planes: dict[tuple[int, int, int], int] = {}
        dw = word_depth(n_trits, p)
        for lane in range(p):
            for grp in range((dw + 63) // 64):
                for plane in (0, 1):
                    planes[(lane, grp, plane)] = init_s_plane_init(
                        coeffs, p, n_trits, lane, grp, plane
                    )
        for ent in template_entries:
            slot = ent["slot"]
            lhs = ent["lhs"]
            lane, grp, plane = int(slot["lane"]), int(slot["group"]), int(slot["plane"])
            val = planes[(lane, grp, plane)]
            sample = parent_fasm_map.get(lhs, "64'h0")
            out[lhs] = _format_fasm_literal(val, sample)
        return out

    if fam == "lutram":
        slice_bits: dict[int, str] = {}
        for ent in template_entries:
            idx = int(ent["slot"]["mem_idx"])
            if idx not in slice_bits:
                slice_bits[idx] = _encode_lutram_slice_bits(words, p=p, mem_idx=idx)
            merged = slice_bits[idx]
            plane = int(ent["slot"]["addr_plane"])
            start = (3 - plane) * 64
            chunk = int(merged[start : start + 64], 2)
            sample = parent_fasm_map.get(ent["lhs"], "64'h0")
            out[ent["lhs"]] = _format_fasm_literal(chunk, sample)
        return out

    if fam == "bram":
        cell_order = sorted({(ent["mod"], ent["cell"]) for ent in template_entries})
        by_cell: dict[tuple[str, str], dict[str, str]] = {}
        params_per_cell = init_params_for_ramb_cells(words, p=p, n_cells=max(len(cell_order), 1))
        for i, key in enumerate(cell_order):
            by_cell[key] = params_per_cell[min(i, len(params_per_cell) - 1)]
        for ent in template_entries:
            slot = ent["slot"]
            param = str(slot["init_param"])
            bits = by_cell[(ent["mod"], ent["cell"])].get(param)
            if bits is None:
                raise ValueError(f"missing bram param {param} for {ent['cell']}")
            sample = parent_fasm_map.get(ent["lhs"], "256'b0")
            w = len(bits)
            if re.search(r"(\d+)'b", sample, re.I):
                wm = re.match(r"(\d+)'b", sample, re.I)
                if wm:
                    w = int(wm.group(1))
            if "'b" in sample.lower():
                clean = "".join("0" if ch in "xX" else ch for ch in bits if ch in "01xX")
                out[ent["lhs"]] = f"{w}'b{clean}"
            else:
                val = init_bitstring_to_int(bits)
                out[ent["lhs"]] = _format_fasm_literal(val, sample)
        return out

    raise ValueError(f"verified independent encode not implemented for family {family!r}")


def apply_encoded_literals_to_parent_fasm(
    parent_fasm_lines: list[str],
    encoded: dict[str, str],
) -> tuple[list[str], int]:
    from fpga.matched_v2.reuse.fasm_coefficient import PRJXR_LINE, normalize_fasm_lhs

    writes = 0
    out_lines: list[str] = []
    for raw in parent_fasm_lines:
        line = raw.rstrip("\n")
        m = PRJXR_LINE.match(line.strip())
        if not m:
            out_lines.append(line)
            continue
        lhs = normalize_fasm_lhs(m.group(1))
        if lhs not in encoded:
            out_lines.append(line)
            continue
        new_val = encoded[lhs]
        old_val = m.group(2).strip()
        if new_val != old_val:
            writes += 1
        out_lines.append(f"{m.group(1).strip()} = {new_val}")
    return out_lines, writes