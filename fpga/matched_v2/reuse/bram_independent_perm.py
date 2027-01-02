#!/usr/bin/env python3
"""Content-independent BRAM FASM↔Yosys INIT perm (one-hot FASM probes + prjxray zip)."""

from __future__ import annotations

import copy
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_decode import (
    _init_row_ybits_from_linear,
    _initp_row_ybits_from_linear,
    _learn_subseq_perm,
)
from fpga.matched_v2.reuse.bram_prjxray_map import (
    _fasm_init_keys,
    _fabric_targets_for_init_yrow,
    _fabric_targets_for_initp_yrow,
    _zipped_y0_y1_bits,
    init_yrow_bits_from_fasm,
    logical_bit_from_fasm,
)


def _zero_baseline_map(pmap: dict[str, str]) -> dict[str, str]:
    """Coefficient map with all INIT/INITP literals zero (probe baseline)."""
    import re

    out: dict[str, str] = {}
    for lhs, sample in pmap.items():
        low = str(sample).lower()
        if "'b" in low:
            m = re.search(r"(\d+)'b", low)
            width = int(m.group(1)) if m else 256
            out[lhs] = f"{width}'b0"
        else:
            out[lhs] = "0"
    return out


def _probe_depth_for_init_key(
    idx: int, *, read_width: int, depth_words: int, parity: bool
) -> int:
    """Minimum storage depth so linear_nine sees fabric words for INIT/INITP row *idx*."""
    init_string_len = 512
    if read_width == 72:
        slice_w = 64 if not parity else 8
    elif read_width == 36:
        slice_w = 32 if not parity else 4
    elif read_width == 18:
        slice_w = 16 if not parity else 2
    else:
        slice_w = max(1, read_width - (read_width // 9 if parity else 0))
    n_words_per_row = max(1, init_string_len // slice_w)
    need_fabric_words = (idx + 1) * n_words_per_row
    return min(int(depth_words), max(32, need_fabric_words + 2))


def _perm_from_onehot_fasm_probes(
    pmap: dict[str, str],
    keys: dict[tuple[int, str, bool], str],
    *,
    tile: str,
    key: str,
    depth_words: int,
    read_width: int,
    store_width: int,
) -> dict[str, Any] | None:
    """Learn perm[i] with isolated FASM bits on a zero baseline (no parent INIT)."""
    parity = key.startswith("INITP")
    if parity:
        pidx = int(key.split("_", 1)[1], 16)
        fasm_row = pidx // 2
        seg_start = 0 if (pidx % 2) == 0 else 256
        idx_for_y = pidx
    else:
        idx = int(key.split("_", 1)[1], 16)
        fasm_row = idx // 2
        seg_start = 0 if (idx % 2) == 0 else 256
        idx_for_y = idx

    zero_map = _zero_baseline_map(pmap)
    row_idx = idx_for_y
    probe_depth = _probe_depth_for_init_key(
        row_idx, read_width=read_width, depth_words=depth_words, parity=parity
    )
    addr_beg = 0
    addr_end = addr_beg + probe_depth * max(
        1, (store_width + max(1, read_width - read_width // 9) - 1) // max(1, read_width - read_width // 9)
    ) - 1
    slice_beg, slice_end = 0, read_width - 1
    if parity:
        fab_targets = _fabric_targets_for_initp_yrow(
            idx_for_y,
            depth_words=probe_depth,
            read_width=read_width,
            store_width=store_width,
            addr_beg=addr_beg,
        )
    else:
        fab_targets = _fabric_targets_for_init_yrow(
            row_idx,
            depth_words=probe_depth,
            read_width=read_width,
            store_width=store_width,
            addr_beg=addr_beg,
        )
    y_by_fabric: dict[tuple[int, int], list[int]] = {}
    for yi, (fw, fb) in enumerate(fab_targets):
        y_by_fabric.setdefault((fw, fb), []).append(yi)

    def _y_char_at(probe_map: dict[str, str], yi: int) -> str:
        fw, fb = fab_targets[yi]
        return str(
            int(
                logical_bit_from_fasm(
                    probe_map,
                    keys,
                    word=fw,
                    bit=fb,
                    read_width=read_width,
                    addr_beg=addr_beg,
                    addr_end=addr_end,
                    slice_beg=slice_beg,
                    slice_end=slice_end,
                    ramb36=True,
                )
            )
        )

    base_chars = [_y_char_at(zero_map, yi) for yi in range(256)]
    perm: list[int | None] = [None] * 256
    used_j: set[int] = set()
    for j in range(256):
        zipped = _zipped_y0_y1_bits(zero_map, keys, init_row=fasm_row, parity=parity)
        if len(zipped) < 512:
            return None
        probe_z = [0] * 512
        probe_z[seg_start + (255 - j)] = 1
        probe_map = _pmap_with_zipped_row(
            zero_map,
            keys,
            tile=tile,
            init_row=fasm_row,
            parity=parity,
            zipped=probe_z,
        )
        fasm_bit = seg_start + (255 - j)
        if read_width == 72:
            slice_w = 64 if not parity else 8
        elif read_width == 36:
            slice_w = 32 if not parity else 4
        elif read_width == 18:
            slice_w = 16 if not parity else 2
        else:
            slice_w = max(1, read_width - (read_width // 9 if parity else 0))
        num_words_per_init = max(1, 512 // slice_w)
        word_offset = fasm_bit // slice_w
        b_in_slice = fasm_bit % slice_w
        fabric_word = addr_beg + fasm_row * num_words_per_init + word_offset
        fabric_bit = b_in_slice
        flip_candidates = y_by_fabric.get((fabric_word, fabric_bit), [])
        flips = [
            yi
            for yi in flip_candidates
            if _y_char_at(probe_map, yi) != base_chars[yi]
        ]
        if len(flips) == 1:
            yi = flips[0]
            if perm[yi] is not None:
                return None
            perm[yi] = 255 - j  # routed/_f_seg_from_fasm segment index (MSB-left half [::-1])
            used_j.add(j)
        elif len(flips) > 1:
            return None
    unassigned = sorted(i for i in range(256) if perm[i] is None)
    unused_j = sorted(j for j in range(256) if j not in used_j)
    if len(unassigned) != len(unused_j):
        return None
    for yi, j in zip(unassigned, unused_j):
        perm[yi] = 255 - j
    if any(v is None for v in perm):
        return None
    return {
        "perm": [int(v) for v in perm],
        "fasm_row": fasm_row,
        "seg_start": seg_start,
        "parity": parity,
    }


def _pmap_with_zipped_row(
    pmap: dict[str, str],
    keys: dict[tuple[int, str, bool], str],
    *,
    tile: str,
    init_row: int,
    parity: bool,
    zipped: list[int],
) -> dict[str, str]:
    """Replace one RAMB36 INIT/INITP zipped row in a coefficient map."""
    del tile
    row_hex = f"{init_row:02X}"
    out = dict(pmap)
    y0 = "".join(str(zipped[i]) for i in range(0, 512, 2))
    y1 = "".join(str(zipped[i]) for i in range(1, 512, 2))
    for half, bits in ((0, y0), (1, y1)):
        lk = (half, row_hex, parity)
        if lk not in keys:
            continue
        lhs = keys[lk]
        sample = pmap.get(lhs, "256'b0")
        if "'b" in sample.lower():
            out[lhs] = f"256'b{bits[::-1]}"
        else:
            from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal

            out[lhs] = _format_fasm_literal(int(bits[::-1], 2) if bits else 0, sample)
    return out


def build_independent_bram_calibration(
    pmap: dict[str, str],
    *,
    tile: str,
    depth_words: int,
    read_width: int,
    store_width: int,
    map_source: str = "fasm_onehot_probes_prjxray_zip",
) -> dict[str, Any]:
    """Full tile calibration via one-hot FASM probes (no parent INIT / no greedy subseq)."""
    keys = _fasm_init_keys(pmap, tile)
    perms: dict[str, Any] = {}
    failed: list[str] = []
    base_map = copy.deepcopy(pmap)
    key_list = [f"INIT_{idx:02X}" for idx in range(128)] + [f"INITP_{pidx:02X}" for pidx in range(16)]

    def _one_key(key: str) -> tuple[str, dict[str, Any] | None]:
        spec = _perm_from_onehot_fasm_probes(
            base_map,
            keys,
            tile=tile,
            key=key,
            depth_words=depth_words,
            read_width=read_width,
            store_width=store_width,
        )
        return key, spec

    from concurrent.futures import ThreadPoolExecutor, as_completed

    workers = min(8, max(1, len(key_list)))
    if workers > 1:
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futs = [pool.submit(_one_key, k) for k in key_list]
            for fut in as_completed(futs):
                key, spec = fut.result()
                if spec is None:
                    failed.append(key)
                else:
                    perms[key] = spec
    else:
        for key in key_list:
            _, spec = _one_key(key)
            if spec is None:
                failed.append(key)
            else:
                perms[key] = spec
    if failed:
        raise ValueError(
            f"independent BRAM perm incomplete: {failed[:6]}{'...' if len(failed) > 6 else ''}"
        )
    return {
        "schema": "bram_fasm_yosys_perm_v2",
        "label": "independent_physical",
        "tile": tile,
        "n_params": len(perms),
        "perms": perms,
        "method": map_source,
        "read_width": read_width,
        "store_width": store_width,
        "depth_words": depth_words,
    }


def greedy_vs_analytical_perm_report(
    *,
    pmap: dict[str, str],
    tile: str,
    parent_linear: dict[int, int],
    depth_words: int,
    read_width: int,
    store_width: int,
    independent_cal: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Compare greedy _learn_subseq_perm to independent one-hot probe map."""
    keys = _fasm_init_keys(pmap, tile)
    independent = independent_cal or build_independent_bram_calibration(
        pmap,
        tile=tile,
        depth_words=depth_words,
        read_width=read_width,
        store_width=store_width,
    )
    from fpga.matched_v2.reuse.bram_fasm_decode import _calibration_for_tile

    indep_tile = _calibration_for_tile(independent, tile)
    mism_keys: list[str] = []
    greedy_fail: list[str] = []
    for idx in range(128):
        key = f"INIT_{idx:02X}"
        y = _init_row_ybits_from_linear(parent_linear, idx)
        fasm_row = idx // 2
        zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=False)
        seg_start = 0 if (idx % 2) == 0 else 256
        f_seg = "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])
        gperm = _learn_subseq_perm(y, f_seg)
        aperm = indep_tile["perms"][key]["perm"]
        if gperm is None:
            greedy_fail.append(key)
        elif gperm != aperm:
            mism_keys.append(key)
    return {
        "n_init_keys": 128,
        "greedy_fail": greedy_fail,
        "perm_mismatch_keys": mism_keys,
        "independent_method": independent["method"],
        "pass": len(mism_keys) == 0 and len(greedy_fail) == 0,
    }