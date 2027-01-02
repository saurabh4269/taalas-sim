#!/usr/bin/env python3
"""Canonical BRAM INIT/INITP FASM as sets of (tile, BEL, feature, bit_index) ones."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any, Iterable

from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm, normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import _yosys_init_bits_from_fasm_literal

BramBit = tuple[str, str, str, int]  # tile, bel, feature_base, bit_index

INIT_LHS = re.compile(
    r"^(?P<tile>[^.]+)\.(?P<bel>RAMB18_Y[01])\.(?P<feat>INITP?_[0-9A-F]+)"
    r"(?:\[(?P<hi>\d+):(?P<lo>\d+)\]|\[(?P<single>\d+)\])?$",
    re.I,
)
WORD_WIDTH = 256


def _literal_bitstring(val: str) -> tuple[str, int]:
    s = val.strip()
    wm = re.match(r"(\d+)'[bh]", s, re.I)
    width = int(wm.group(1)) if wm else WORD_WIDTH
    bits = _yosys_init_bits_from_fasm_literal(s, width=width)
    if len(bits) < width:
        bits = bits.zfill(width)
    return bits[:width], width


def _ones_from_ranged_assignment(lhs: str, val: str) -> set[BramBit]:
    m = INIT_LHS.match(normalize_fasm_lhs(lhs))
    if not m:
        return set()
    tile = m.group("tile")
    bel = m.group("bel").upper()
    feat = m.group("feat").upper()
    if m.group("single") is not None:
        hi = lo = int(m.group("single"))
    else:
        hi = int(m.group("hi") if m.group("hi") is not None else WORD_WIDTH - 1)
        lo = int(m.group("lo") if m.group("lo") is not None else 0)
    if not val.strip():
        return {(tile, bel, feat, hi)}
    bits, _ = _literal_bitstring(val)
    span = hi - lo + 1
    if len(bits) > span:
        bits = bits[-span:]
    elif len(bits) < span:
        bits = bits.zfill(span)
    out: set[BramBit] = set()
    for i, ch in enumerate(bits):
        if ch != "1":
            continue
        bit_index = hi - i
        if lo <= bit_index <= hi:
            out.add((tile, bel, feat, bit_index))
    return out


def bram_init_ones_from_fasm(path: Path) -> set[BramBit]:
    return bram_init_ones_from_map(coefficient_map_from_fasm(path))


def bram_init_ones_from_map(cmap: dict[str, str]) -> set[BramBit]:
    out: set[BramBit] = set()
    for lhs, val in cmap.items():
        out |= _ones_from_ranged_assignment(lhs, val)
    return out


def compare_bram_init_one_sets(
    patched: set[BramBit],
    readback: set[BramBit],
) -> dict[str, Any]:
    only_p = patched - readback
    only_r = readback - patched
    return {
        "label": "measured_eda",
        "patched_ones": len(patched),
        "readback_ones": len(readback),
        "only_patched_ones": len(only_p),
        "only_readback_ones": len(only_r),
        "bit_level_diff_total": len(only_p) + len(only_r),
        "bram_target_init_readback_ok": not only_p and not only_r,
        "only_patched_sample": [list(x) for x in sorted(only_p)[:12]],
        "only_readback_sample": [list(x) for x in sorted(only_r)[:12]],
    }


def _feature_bases_on_tiles(cmap: dict[str, str], tiles: set[str]) -> set[tuple[str, str, str]]:
    bases: set[tuple[str, str, str]] = set()
    for lhs in cmap:
        m = INIT_LHS.match(normalize_fasm_lhs(lhs))
        if not m or m.group("tile") not in tiles:
            continue
        bases.add((m.group("tile"), m.group("bel").upper(), m.group("feat").upper()))
    return bases


def reconstruct_full_init_fasm(
    *,
    ones: set[BramBit],
    required_bases: Iterable[tuple[str, str, str]],
    dest: Path,
) -> dict[str, int]:
    """Build full [255:0] INIT/INITP lines from a bit-one set (zeros implied)."""
    by_base: dict[tuple[str, str, str], list[int]] = {}
    for tile, bel, feat, bit_i in ones:
        by_base.setdefault((tile, bel, feat), []).append(bit_i)
    lines: list[str] = []
    for tile, bel, feat in sorted(required_bases):
        arr = [0] * WORD_WIDTH
        for bit_i in by_base.get((tile, bel, feat), []):
            if 0 <= bit_i < WORD_WIDTH:
                arr[bit_i] = 1
        msb_first = "".join(str(arr[i]) for i in range(WORD_WIDTH - 1, -1, -1))
        lhs = f"{tile}.{bel}.{feat}[255:0]"
        lines.append(f"{lhs} = {WORD_WIDTH}'b{msb_first}")
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text("\n".join(lines) + ("\n" if lines else ""))
    return {"lines": len(lines), "bases": len(list(required_bases))}


def audit_bram_tiles_bit_level(
    *,
    patched_fasm: Path,
    readback_fasm: Path,
    store_tiles: set[str],
) -> dict[str, Any]:
    pmap = coefficient_map_from_fasm(patched_fasm)
    rmap = coefficient_map_from_fasm(readback_fasm)
    ptiles = {k: v for k, v in pmap.items() if k.split(".", 1)[0] in store_tiles}
    rtiles = {k: v for k, v in rmap.items() if k.split(".", 1)[0] in store_tiles}
    patched_ones = bram_init_ones_from_map(ptiles)
    readback_ones = bram_init_ones_from_map(rtiles)
    cmp = compare_bram_init_one_sets(patched_ones, readback_ones)
    required_bases = _feature_bases_on_tiles(pmap, store_tiles) | _feature_bases_on_tiles(
        rmap, store_tiles
    )
    cmp["required_feature_bases"] = len(required_bases)
    return {**cmp, "required_bases": required_bases}