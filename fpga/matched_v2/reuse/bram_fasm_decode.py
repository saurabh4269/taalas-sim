#!/usr/bin/env python3
"""Decode OP packed words from parent BRAM FASM (prjxray Y0|Y1 zip + Yosys slice_init)."""

from __future__ import annotations

import copy
import json
import re
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_prjxray_map import (
    _zipped_y0_y1_bits,
    _fasm_init_keys,
    bram_tile_from_template_entries,
    linear_nine_bit_from_fasm,
    yosys_params_from_linear,
)
from fpga.matched_v2.reuse.bram_yosys_init import (
    init_params_for_ramb_cells,
    yosys_bram_init_params_from_words as yosys_bram_init_params_subprocess,
)
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_physical_decode import _yosys_init_bits_from_fasm_literal
from fpga.matched_v2.reuse.ram_post_route import (
    _linear_bits_from_words,
    _param_int,
    _ramb36_store_cells,
    read_op_words_bram,
    read_op_words_from_bram_linear,
    yosys_bram_init_params_from_words,
)
from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal
from fpga.matched_v2.reuse.decode_words import load_words_hex


def bram_tiles_for_store_blocks(
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
) -> list[str]:
    """One BRAM tile per RAMB36 u_store.mem cell (distinct tiles for dual-RAMB36 P64)."""
    from fpga.matched_v2.reuse.fasm_physical_decode import _coeff_cell_sort_key, _iter_coeff_cells
    from fpga.matched_v2.reuse.verified_update_template import _bram_fasm_keys_by_tile

    by_tile = _bram_fasm_keys_by_tile(pmap)
    cells = sorted(
        _iter_coeff_cells(parent_doc, family="bram", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    )
    if len(cells) == 2 and len(by_tile) == 2:
        from fpga.matched_v2.reuse.bram_prjxray_map import _zipped_y0_y1_bits, _fasm_init_keys
        from fpga.matched_v2.reuse.ram_post_route import _yosys_unslice_init_params

        tlist = sorted(by_tile.keys())
        cell_params = [c[2].get("parameters") or {} for c in cells]
        best: tuple[int, list[str]] = (-1, tlist)

        def _score(assign: list[str]) -> int:
            s = 0
            for tile, params in zip(assign, cell_params):
                linear = _yosys_unslice_init_params(params)
                y = _init_row_ybits_from_linear(linear, 0)
                keys = _fasm_init_keys(pmap, tile)
                zipped = _zipped_y0_y1_bits(pmap, keys, init_row=0, parity=False)
                if len(zipped) < 256:
                    continue
                f_seg = "".join(str(b) for b in zipped[0:256][::-1])
                s += sum(1 for a, b in zip(y, f_seg) if a == b)
            return s

        for perm in (tlist, [tlist[1], tlist[0]]):
            sc = _score(perm)
            if sc > best[0]:
                best = (sc, perm)
        return best[1]

    used: set[str] = set()
    tiles: list[str] = []
    for _mod, _cn, cell in cells:
        params = cell.get("parameters") or {}
        want = {
            str(k).upper()
            for k in params
            if str(k).upper().startswith("INIT")
        }

        def _overlap(t: str) -> int:
            return sum(1 for _, pn in by_tile.get(t, ()) if pn in want)

        candidates = [t for t in by_tile if t not in used] or sorted(by_tile.keys())
        tile = max(candidates, key=_overlap)
        used.add(tile)
        tiles.append(tile)
    return tiles


def bram_ramb36_loc_for_tile(
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
    tile: str,
) -> str | None:
    """RAMB36 site LOC for walking-one probes (e.g. ``RAMB36_X4Y26`` for ``BRAM_R_X51Y130``)."""
    from fpga.matched_v2.reuse.fasm_physical_decode import _coeff_cell_sort_key, _iter_coeff_cells

    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    if tile not in tiles:
        return None
    idx = tiles.index(tile)
    cells = sorted(
        _iter_coeff_cells(parent_doc, family="bram", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    )
    if idx >= len(cells):
        return None
    attrs = cells[idx][2].get("attributes") or {}
    bel = attrs.get("NEXTPNR_BEL") or attrs.get("BEL") or ""
    if not isinstance(bel, str):
        return None
    site = bel.split("/", 1)[0].strip()
    return site if site.startswith("RAMB36_") else None


def bram_read_width_a_from_doc(parent_doc: dict[str, Any] | None) -> int:
    if not parent_doc:
        return 18
    blocks = _ramb36_store_cells(parent_doc)
    if not blocks:
        return 18
    raw = (blocks[0][1] or {}).get("READ_WIDTH_A") or (blocks[0][1] or {}).get("READ_WIDTH")
    w = _param_int(raw, default=18)
    return w if w > 0 else 18


def _yosys_bits(raw: object, *, width: int = 256) -> str:
    s = str(raw).strip()
    if re.search(r"(\d+)'b", s, re.I):
        return _yosys_init_bits_from_fasm_literal(s, width=width)
    digits = ["0" if ch in "xX" else ch for ch in s if ch in "01xX"]
    if len(digits) < width:
        digits = digits + ["0"] * (width - len(digits))
    return "".join(digits[:width])


def _learn_subseq_perm(y: str, f: str) -> list[int] | None:
    """y[i] = f[perm[i]] using each f index at most once (128 INIT rows × 256 bits)."""
    used: set[int] = set()
    perm: list[int] = []
    for ch in y:
        cands = [j for j in range(len(f)) if f[j] == ch and j not in used]
        if not cands:
            return None
        perm.append(cands[0])
        used.add(cands[0])
    if len(perm) != len(y):
        return None
    return perm


def _init_row_ybits_from_linear(linear: dict[int, int], idx: int) -> str:
    """256-bit INIT_xx string in Yosys slice_init order from 9-bit lane linear."""
    byte_parts: list[str] = []
    for i in range(32):
        base = (idx * 32 + i) * 9
        byte_val = sum(int(linear.get(base + j, 0)) << j for j in range(8))
        byte_parts.append("".join(str((byte_val >> b) & 1) for b in range(8)))
    return "".join(byte_parts)[::-1]


def _initp_row_ybits_from_linear(linear: dict[int, int], pidx: int) -> str:
    bits = [
        str(int(linear.get((pidx * 256 + i) * 9 + 8, 0))) for i in range(256)
    ]
    return "".join(bits)[::-1]


def calibrate_bram_fasm_from_parent_linear(
    parent_run: Path,
    *,
    tile: str,
    parent_linear: dict[int, int],
) -> dict[str, Any]:
    """Calibrate FASM zipped segments against Yosys INIT rows from post-route linear map."""
    parent_run = parent_run.resolve()
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    keys = _fasm_init_keys(pmap, tile)
    perms: dict[str, Any] = {}
    failed: list[str] = []

    for idx in range(128):
        key = f"INIT_{idx:02X}"
        y = _init_row_ybits_from_linear(parent_linear, idx)
        fasm_row = idx // 2
        zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=False)
        if len(zipped) < 512:
            failed.append(key)
            continue
        seg_start = 0 if (idx % 2) == 0 else 256
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        perm = _learn_subseq_perm(y, f_seg)
        if perm is None:
            failed.append(key)
            continue
        perms[key] = {"perm": perm, "fasm_row": fasm_row, "seg_start": seg_start, "parity": False}

    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        y = _initp_row_ybits_from_linear(parent_linear, pidx)
        fasm_row = pidx // 2
        zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=True)
        if len(zipped) < 512:
            failed.append(key)
            continue
        seg_start = 0 if (pidx % 2) == 0 else 256
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        perm = _learn_subseq_perm(y, f_seg)
        if perm is None:
            failed.append(key)
            continue
        perms[key] = {"perm": perm, "fasm_row": fasm_row, "seg_start": seg_start, "parity": True}

    if failed:
        raise ValueError(f"BRAM FASM calibration failed for {failed[:8]}{'...' if len(failed)>8 else ''}")

    return {
        "schema": "bram_fasm_yosys_perm_v2",
        "label": "derived",
        "tile": tile,
        "n_params": len(perms),
        "perms": perms,
        "method": "parent linear INIT rows vs zipped FASM (dual-RAMB36 RW72 tile)",
    }


def calibrate_bram_fasm_from_parent_hex(
    parent_run: Path,
    *,
    tile: str,
    gold_words: list[int],
    p: int,
) -> dict[str, Any]:
    """
    Parent-only: for each Yosys INIT_xx / INITP_xx, map 256 bits from zipped 512-bit
    FASM (Y0|Y1 interleaved, LSB-first) using gold from packed readmemh (layer 1 oracle).
    """
    parent_run = parent_run.resolve()
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    keys = _fasm_init_keys(pmap, tile)
    gold = yosys_bram_init_params_subprocess(gold_words, p=p)
    perms: dict[str, Any] = {}
    failed: list[str] = []

    for idx in range(128):
        key = f"INIT_{idx:02X}"
        if key not in gold:
            continue
        y = _yosys_bits(gold[key], width=256)
        fasm_row = idx // 2
        zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=False)
        if len(zipped) < 512:
            failed.append(key)
            continue
        seg_start = 0 if (idx % 2) == 0 else 256
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        perm = _learn_subseq_perm(y, f_seg)
        if perm is None:
            failed.append(key)
            continue
        perms[key] = {"perm": perm, "fasm_row": fasm_row, "seg_start": seg_start, "parity": False}

    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        if key not in gold:
            continue
        y = _yosys_bits(gold[key], width=256)
        fasm_row = pidx // 2
        zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=True)
        if len(zipped) < 512:
            failed.append(key)
            continue
        seg_start = 0 if (pidx % 2) == 0 else 256
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        perm = _learn_subseq_perm(y, f_seg)
        if perm is None:
            failed.append(key)
            continue
        perms[key] = {"perm": perm, "fasm_row": fasm_row, "seg_start": seg_start, "parity": True}

    if failed:
        raise ValueError(f"BRAM FASM calibration failed for {failed[:8]}{'...' if len(failed)>8 else ''}")

    return {
        "schema": "bram_fasm_yosys_perm_v2",
        "label": "derived",
        "tile": tile,
        "n_params": len(perms),
        "perms": perms,
        "method": "parent-only zipped RAMB18_Y0|Y1 512→256 per Yosys INIT/INITP (gold=Yosys mapped RAMB36)",
    }


def _parent_weight_words_hex(parent_run: Path) -> list[Path]:
    parent_run = Path(parent_run).resolve()
    candidates = [parent_run / "gen"]
    wt_gen = parent_run / "worktree" / ".matched_v2_gen"
    if wt_gen.is_dir():
        for sub in sorted(wt_gen.iterdir()):
            if sub.is_dir():
                candidates.append(sub)
    for base in candidates:
        gen_hex = sorted(base.glob("weight_words_P*.hex"))
        if gen_hex:
            return gen_hex
    for base in candidates:
        gen_hex = sorted(base.glob("weight_words.hex"))
        if gen_hex:
            return gen_hex
    return []


def calibrate_bram_yosys_perms(
    parent_run: Path,
    template_entries: list[dict[str, Any]],
) -> dict[str, Any]:
    """Load parent gen hex and calibrate FASM → Yosys INIT strings."""
    parent_run = Path(parent_run).resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    blocks = _ramb36_store_cells(parent_doc)
    read_width = bram_read_width_a_from_doc(parent_doc)
    if blocks:
        from fpga.matched_v2.reuse.ram_post_route import _yosys_unslice_init_params
        from fpga.matched_v2.reuse.bram_physical_pairing import bram_tiles_physical_from_parent

        dual_rw72 = len(blocks) >= 2 and read_width >= 72
        if dual_rw72:
            tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
        else:
            tile0 = bram_tile_from_template_entries(template_entries)
            if not tile0:
                phys = bram_tiles_physical_from_parent(parent_doc, pmap)
                tile0 = phys[0] if phys else ""
            tiles = [tile0] if tile0 else []
        merged_perms: dict[str, Any] = {}
        for tile, (_cn, params) in zip(tiles, blocks):
            linear = _yosys_unslice_init_params(params)
            sub = calibrate_bram_fasm_from_parent_linear(
                parent_run, tile=tile, parent_linear=linear
            )
            for key, spec in sub["perms"].items():
                lk = f"{tile}:{key}" if dual_rw72 else key
                merged_perms[lk] = (
                    {**spec, "tile": tile, "param": key} if dual_rw72 else spec
                )
        schema = (
            "bram_fasm_dual_rw72_v1"
            if dual_rw72
            else (sub.get("schema") if tiles else "bram_fasm_yosys_perm_v2")
        )
        return {
            "schema": schema,
            "label": "parent_linear_greedy_subseq",
            "tiles": tiles if dual_rw72 else None,
            "tile": tiles[0] if tiles else "",
            "n_params": len(merged_perms),
            "perms": merged_perms,
            "method": (
                "dual-tile perm from post-route INIT linear + RW72 bus merge decode"
                if dual_rw72
                else "post-route INIT linear + greedy subseq perm (no gen hex)"
            ),
        }
    gen_hex = sorted((parent_run / "gen").glob("weight_words_P*.hex"))
    if not gen_hex:
        raise ValueError("parent gen weight_words*.hex missing")
    words = load_words_hex(gen_hex[0])
    m = re.search(r"_P(\d+)", gen_hex[0].name)
    p = int(m.group(1)) if m else 8
    tile = bram_tile_from_template_entries(template_entries)
    if not tile:
        raise ValueError("template entries missing BRAM tile")
    return calibrate_bram_fasm_from_parent_hex(parent_run, tile=tile, gold_words=words, p=p)


def _calibration_for_tile(calibration: dict[str, Any], tile: str) -> dict[str, Any]:
    perms_in: dict[str, Any] = calibration.get("perms") or {}
    if any(":" in k for k in perms_in):
        perms = {
            k.split(":", 1)[1]: v
            for k, v in perms_in.items()
            if k.startswith(f"{tile}:")
        }
    else:
        perms = dict(perms_in)
    return {**calibration, "tile": tile, "perms": perms}


def fasm_to_ramb36_params(
    fasm_path: Path,
    calibration: dict[str, Any],
    *,
    parent_doc: dict[str, Any] | None = None,
    tile: str | None = None,
) -> dict[str, str]:
    pmap = coefficient_map_from_fasm(fasm_path)
    resolved_tile = tile or str(calibration.get("tile", ""))
    cal = _calibration_for_tile(calibration, resolved_tile) if tile else calibration
    tile_s = str(cal.get("tile", resolved_tile))
    keys = _fasm_init_keys(pmap, tile_s)
    perms: dict[str, Any] = cal["perms"]
    out: dict[str, str] = {}
    for key, spec in perms.items():
        if ":" in key:
            continue
        perm = spec["perm"]
        zipped = _zipped_y0_y1_bits(
            pmap,
            keys,
            init_row=int(spec["fasm_row"]),
            parity=bool(spec["parity"]),
        )
        seg_start = int(spec["seg_start"])
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        ybits = "".join(f_seg[j] for j in perm)
        out[key] = ybits
    if parent_doc is not None:
        blocks = _ramb36_store_cells(parent_doc)
        block_idx = 0
        if tile_s and len(blocks) > 1:
            tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
            try:
                block_idx = tiles.index(tile_s)
            except ValueError:
                block_idx = 0
        _, parent_params = blocks[block_idx]
        renamed: dict[str, str] = {}
        for k, v in out.items():
            pk = next((x for x in parent_params if str(x).upper() == k.upper()), k)
            renamed[str(pk)] = v
        out = renamed
    return out


def read_op_words_bram_from_fasm(
    fasm_path: Path,
    *,
    calibration: dict[str, Any] | None = None,
    parent_doc: dict[str, Any] | None = None,
    template_entries: list[dict[str, Any]] | None = None,
    depth_words: int,
    p: int,
    tile: str | None = None,
) -> list[int]:
    pmap = coefficient_map_from_fasm(fasm_path)
    entries = template_entries or []
    read_width = bram_read_width_a_from_doc(parent_doc)
    blocks = _ramb36_store_cells(parent_doc) if parent_doc else []
    if len(blocks) >= 2 and read_width >= 72 and parent_doc is not None:
        from fpga.matched_v2.reuse.ram_post_route import (
            _read_op_words_dual_ramb36_rw72,
            _yosys_unslice_init_params,
        )

        cal = calibration or {}
        if cal.get("schema") == "bram_fasm_dual_rw72_v1" and cal.get("tiles"):
            tiles = list(cal["tiles"])
        else:
            tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
        linears: list[dict[int, int]] = []
        for idx, t in enumerate(tiles):
            params = fasm_to_ramb36_params(
                fasm_path,
                cal,
                parent_doc=parent_doc,
                tile=t,
            )
            if not params:
                linear = linear_nine_bit_from_fasm(
                    pmap,
                    t,
                    depth_words=depth_words,
                    read_width=read_width,
                    store_width=2 * p,
                )
            else:
                _, block_params = blocks[idx]
                renamed = {}
                for k, v in params.items():
                    pk = next(
                        (x for x in block_params if str(x).upper() == str(k).upper()),
                        k,
                    )
                    renamed[str(pk)] = v
                linear = _yosys_unslice_init_params(renamed)
            linears.append(linear)
        return _read_op_words_dual_ramb36_rw72(
            linears, depth_words=depth_words, p=p
        )
    resolved_tile = (
        tile
        or str(calibration.get("tile") if calibration else "")
        or bram_tile_from_template_entries(entries)
    )
    if not resolved_tile:
        for lhs in pmap:
            if "BRAM_" in lhs:
                resolved_tile = lhs.split(".", 1)[0]
                break
    if not resolved_tile:
        raise ValueError("BRAM tile not found in FASM")
    linear = linear_nine_bit_from_fasm(
        pmap,
        resolved_tile,
        depth_words=depth_words,
        read_width=read_width,
        store_width=2 * p,
    )
    return read_op_words_from_bram_linear(
        linear,
        depth_words=depth_words,
        p=p,
        fabric_layout=True,
        read_width=read_width,
    )


def read_op_words_bram_primitive_from_fasm(
    fasm_path: Path,
    *,
    parent_doc: dict[str, Any] | None = None,
    template_entries: list[dict[str, Any]] | None = None,
    depth_words: int,
    p: int,
    tile: str | None = None,
    segment_perm_calibration: dict[str, Any] | None = None,
) -> list[int]:
    """Decode packed OP words from FASM via prjxray INIT/INITP zip (no routed.json merge).

    For dual RAMB36 RW72 (P64), RAMB36 segments are permuted on the fabric; pass the hash-pinned
    adjudicated segment permutation as ``segment_perm_calibration`` (not learned on the fly).
    Single-tile P8 uses direct ``linear_nine_bit_from_fasm`` when no calibration is supplied.
    """
    pmap = coefficient_map_from_fasm(fasm_path)
    entries = template_entries or []
    read_width = bram_read_width_a_from_doc(parent_doc)
    blocks = _ramb36_store_cells(parent_doc) if parent_doc else []
    if (
        segment_perm_calibration
        and len(blocks) >= 2
        and read_width >= 72
        and parent_doc is not None
    ):
        return read_op_words_bram_from_fasm(
            fasm_path,
            calibration=segment_perm_calibration,
            parent_doc=parent_doc,
            template_entries=template_entries,
            depth_words=depth_words,
            p=p,
            tile=tile,
        )
    if len(blocks) >= 2 and read_width >= 72 and parent_doc is not None:
        from fpga.matched_v2.reuse.ram_post_route import _read_op_words_dual_ramb36_rw72

        tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
        linears = [
            linear_nine_bit_from_fasm(
                pmap,
                t,
                depth_words=depth_words,
                read_width=read_width,
                store_width=2 * p,
            )
            for t in tiles
        ]
        return _read_op_words_dual_ramb36_rw72(linears, depth_words=depth_words, p=p)
    resolved_tile = (
        tile
        or bram_tile_from_template_entries(entries)
        or next((lhs.split(".", 1)[0] for lhs in pmap if "BRAM_" in lhs), "")
    )
    if not resolved_tile:
        raise ValueError("BRAM tile not found in FASM")
    linear = linear_nine_bit_from_fasm(
        pmap,
        resolved_tile,
        depth_words=depth_words,
        read_width=read_width,
        store_width=2 * p,
    )
    return read_op_words_from_bram_linear(
        linear,
        depth_words=depth_words,
        p=p,
        fabric_layout=True,
        read_width=read_width,
    )


def _linear_set_bus72(linear: dict[int, int], lane_base: int, bus: int) -> None:
    bus &= (1 << 72) - 1
    for li in range(8):
        lv = 0
        for b in range(8):
            if (bus >> (9 * li + b)) & 1:
                lv |= 1 << b
        if (bus >> (9 * li + 8)) & 1:
            lv |= 1 << 8
        for j in range(9):
            linear[(lane_base + li) * 9 + j] = (lv >> j) & 1


def _dual_rw72_buses_from_word(word: int) -> tuple[int, int]:
    mask64 = (1 << 64) - 1
    mask56 = (1 << 56) - 1
    lo = int(word) & mask64
    hi = (int(word) >> 64) & mask64
    b0 = lo | ((hi & 0xFF) << 64)
    b1 = (hi >> 8) & mask56
    return b0, b1


def _fabric_linear_dual_rw72_from_words(
    words: list[int],
    *,
    p: int,
    parent_linears: list[dict[int, int]],
) -> list[dict[int, int]]:
    mask = (1 << (2 * p)) - 1
    out = [dict(pl) for pl in parent_linears]
    lanes_per_read = 8
    for w, raw in enumerate(words):
        b0, b1 = _dual_rw72_buses_from_word(int(raw) & mask)
        _linear_set_bus72(out[0], w * lanes_per_read, b0)
        _linear_set_bus72(out[1], w * lanes_per_read, b1)
    return out


def _fasm_params_from_pmap(
    pmap: dict[str, str],
    calibration: dict[str, Any],
    *,
    tile: str,
) -> dict[str, str]:
    cal = _calibration_for_tile(calibration, tile)
    keys = _fasm_init_keys(pmap, tile)
    perms: dict[str, Any] = cal["perms"]
    out: dict[str, str] = {}
    for key, spec in perms.items():
        if ":" in key:
            continue
        perm = spec["perm"]
        zipped = _zipped_y0_y1_bits(
            pmap,
            keys,
            init_row=int(spec["fasm_row"]),
            parity=bool(spec["parity"]),
        )
        seg_start = int(spec["seg_start"])
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        ybits = "".join(f_seg[j] for j in perm)
        out[key] = ybits
    return out


def _encode_bram_tile_writes(
    *,
    tile: str,
    linear_t: dict[int, int],
    calibration: dict[str, Any],
    parent_fasm_map: dict[str, str],
) -> dict[str, str]:
    cal = _calibration_for_tile(calibration, tile)
    target = yosys_params_from_linear(linear_t)
    keys = _fasm_init_keys(parent_fasm_map, tile)
    perms: dict[str, Any] = cal["perms"]
    out: dict[str, str] = {}
    seg_updates: dict[tuple[int, bool, int], str] = {}
    for key, spec in perms.items():
        if ":" in key or key not in target:
            continue
        ybits = _yosys_bits(target[key], width=256)
        perm = spec["perm"]
        inv = [0] * len(perm)
        for i, j in enumerate(perm):
            inv[j] = i
        fchars = [ybits[inv[j]] for j in range(256)]
        tup = (int(spec["fasm_row"]), bool(spec["parity"]), int(spec["seg_start"]))
        seg_updates[tup] = "".join(fchars)

    row_groups: dict[tuple[int, bool], list[int]] = {}
    for fasm_row, parity, _ in seg_updates:
        row_groups.setdefault((fasm_row, parity), [])
    for fasm_row, parity in row_groups:
        zipped = _zipped_y0_y1_bits(parent_fasm_map, keys, init_row=fasm_row, parity=parity)
        if len(zipped) < 512:
            zipped = [0] * 512
        else:
            zipped = list(zipped)
        for seg_start in (0, 256):
            new_seg = seg_updates.get((fasm_row, parity, seg_start))
            if new_seg is None:
                continue
            for j, ch in enumerate(new_seg):
                zipped[seg_start + (255 - j)] = int(ch)
        y0 = "".join(str(zipped[i]) for i in range(0, 512, 2))
        y1 = "".join(str(zipped[i]) for i in range(1, 512, 2))
        for half, bits in ((0, y0), (1, y1)):
            row_hex = f"{fasm_row:02X}"
            lk = (half, row_hex, parity)
            if lk not in keys:
                continue
            lhs = keys[lk]
            sample = parent_fasm_map[lhs]
            w = 256
            if "'b" in sample.lower():
                out[lhs] = f"{w}'b{bits[::-1]}"
            else:
                out[lhs] = _format_fasm_literal(int(bits[::-1], 2) if bits else 0, sample)
    return out


def _fabric_linear_from_words(
    words: list[int],
    *,
    p: int,
    parent_linear: dict[int, int],
) -> dict[int, int]:
    """Packed OP words → fabric 9-bit lane linear (parity lanes copied from parent)."""
    mask = (1 << (2 * p)) - 1
    linear = dict(parent_linear)
    for w, raw in enumerate(words):
        x = int(raw) & mask
        for j in range(9):
            linear[(w * 2) * 9 + j] = (x >> j) & 1
            linear[(w * 2 + 1) * 9 + j] = (x >> (9 + j)) & 1
    return linear


def encode_bram_fasm_from_calibration(
    *,
    words: list[int],
    p: int,
    calibration: dict[str, Any],
    parent_fasm_map: dict[str, str],
    template_entries: list[dict[str, Any]],
) -> dict[str, str]:
    """Packed words → FASM INIT/INITP writes (inverse calibration on zipped segments)."""
    from fpga.matched_v2.reuse.ram_post_route import _yosys_unslice_init_params

    if calibration.get("schema") == "bram_fasm_dual_rw72_v1" and calibration.get("tiles"):
        tiles = list(calibration["tiles"])
        parent_linears = []
        for tile in tiles:
            params = _fasm_params_from_pmap(parent_fasm_map, calibration, tile=tile)
            parent_linears.append(_yosys_unslice_init_params(params))
        patched = _fabric_linear_dual_rw72_from_words(
            words, p=p, parent_linears=parent_linears
        )
        out: dict[str, str] = {}
        for tile, linear_t in zip(tiles, patched):
            out.update(
                _encode_bram_tile_writes(
                    tile=tile,
                    linear_t=linear_t,
                    calibration=calibration,
                    parent_fasm_map=parent_fasm_map,
                )
            )
        return out

    tile = str(calibration.get("tile") or bram_tile_from_template_entries(template_entries))
    parent_linear = linear_nine_bit_from_fasm(
        parent_fasm_map, tile, depth_words=len(words), store_width=2 * p
    )
    linear_t = _fabric_linear_from_words(words, p=p, parent_linear=parent_linear)
    return _encode_bram_tile_writes(
        tile=tile,
        linear_t=linear_t,
        calibration=calibration,
        parent_fasm_map=parent_fasm_map,
    )


def template_selfcheck_mismatches(
    parent_run: Path,
    template_entries: list[dict[str, Any]],
    *,
    calibration: dict[str, Any] | None = None,
    words: list[int] | None = None,
    p: int | None = None,
) -> tuple[int, dict[str, Any]]:
    parent_run = Path(parent_run).resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    if words is None:
        gen_dir = parent_run / "gen"
        gen_hex = sorted(gen_dir.glob("weight_words_P*.hex"))
        if not gen_hex and (gen_dir / "weight_words.hex").is_file():
            gen_hex = [gen_dir / "weight_words.hex"]
        if not gen_hex:
            gen_hex = sorted((parent_run / "worktree").glob(".matched_v2_gen/*/weight_words_P*.hex"))
        if not gen_hex:
            gen_hex = sorted((parent_run / "worktree").glob(".matched_v2_gen/*/weight_words.hex"))
        if not gen_hex:
            raise FileNotFoundError(f"no weight_words hex under {gen_dir} or worktree/.matched_v2_gen")
        words = load_words_hex(gen_hex[0])
        m = re.search(r"_P(\d+)", gen_hex[0].name)
        p = int(m.group(1)) if m else 8
    elif p is None:
        p = 8
    cal = calibration or calibrate_bram_yosys_perms(parent_run, template_entries)
    decoded = read_op_words_bram_from_fasm(
        parent_run / "routed.fasm",
        calibration=cal,
        parent_doc=parent_doc,
        template_entries=template_entries,
        depth_words=len(words),
        p=p,
    )
    from fpga.matched_v2.reuse.decode_words import trit_mismatch_words

    mm = trit_mismatch_words(decoded, words, p=p, depth=len(words))
    return mm, cal


def save_calibration(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def load_calibration(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())