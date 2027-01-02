#!/usr/bin/env python3
"""Map Xilinx 7-series BRAM INIT/INITP FASM literals to Yosys RAMB36 parameters (prjxray bit order)."""

from __future__ import annotations

import re
from typing import Any

from fpga.matched_v2.reuse.fasm_coefficient import normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import _yosys_init_bits_from_fasm_literal
from fpga.matched_v2.reuse.ram_post_route import _parse_init_bitstring, _yosys_slice_init_params


def _fasm_init_keys(pmap: dict[str, str], tile: str) -> dict[tuple[int, str, bool], str]:
    """Map (y01, init_row, initp) -> normalized lhs."""
    out: dict[tuple[int, str, bool], str] = {}
    prefix = tile.upper() + "."
    for lhs in pmap:
        if not lhs.upper().startswith(prefix):
            continue
        m = re.search(r"\.RAMB18_Y([01])\.(INITP?_[0-9A-F]+)", lhs, re.I)
        if not m:
            continue
        y = int(m.group(1))
        pname = m.group(2).upper()
        initp = "INITP" in pname
        row = pname.split("_", 1)[1]
        out[(y, row, initp)] = normalize_fasm_lhs(lhs)
    return out


def _half_bits_lsb0(pmap: dict[str, str], lhs: str, *, width: int = 256) -> list[int]:
    """FASM INIT/INITP: MSB-left literal → bit list with index 0 = LSB (BYU / prjxray-bram-patch)."""
    raw = pmap[lhs]
    msb_first = _yosys_init_bits_from_fasm_literal(raw, width=width)
  # prjxray strings are verilog [255:0] MSB on left in literal
    return [int(ch) for ch in msb_first[::-1]]


def _zipped_y0_y1_bits(
    pmap: dict[str, str],
    keys: dict[tuple[int, str, bool], str],
    *,
    init_row: int,
    parity: bool,
) -> list[int]:
    """512-bit INIT/INITP per RAMB36 (zip Y0 then Y1 per The_Algorithm.md step 3)."""
    row_hex = f"{init_row:02X}"
    y0k = (0, row_hex, parity)
    y1k = (1, row_hex, parity)
    if y0k not in keys or y1k not in keys:
        return []
    y0 = _half_bits_lsb0(pmap, keys[y0k])
    y1 = _half_bits_lsb0(pmap, keys[y1k])
    if len(y0) < 256 or len(y1) < 256:
        return []
    out: list[int] = []
    for i in range(256):
        out.append(y0[i])
        out.append(y1[i])
    return out


def logical_bit_from_fasm(
    pmap: dict[str, str],
    keys: dict[tuple[int, str, bool], str],
    *,
    word: int,
    bit: int,
    read_width: int,
    addr_beg: int,
    addr_end: int,
    slice_beg: int,
    slice_end: int,
    ramb36: bool = True,
) -> int:
    """init.mem[word][bit] from FASM (bitMapping.py / BYU bram-patch, zipped Y0|Y1)."""
    if word < addr_beg or word > addr_end or bit < slice_beg or bit > slice_end:
        return 0
    if read_width == 72:
        init_slice_w, initp_slice_w = 64, 8
    elif read_width == 36:
        init_slice_w, initp_slice_w = 32, 4
    elif read_width == 18:
        init_slice_w, initp_slice_w = 16, 2
    elif read_width == 9:
        init_slice_w, initp_slice_w = 8, 1
    else:
        init_slice_w, initp_slice_w = read_width, 0

    if bit - slice_beg < init_slice_w:
        sliceinitwidth = init_slice_w
        parity = False
    else:
        sliceinitwidth = initp_slice_w
        parity = True

    init_string_len = 512 if ramb36 else 256
    num_words_per_init = init_string_len // sliceinitwidth
    init_row = int((word - addr_beg) // num_words_per_init)
    assert init_row <= 0x3F
    word_offset = int(word % num_words_per_init)
    if parity:
        b_in_slice = bit - slice_beg - init_slice_w
    else:
        b_in_slice = bit - slice_beg
    fasm_bit = word_offset * sliceinitwidth + b_in_slice

    if ramb36:
        combined = _zipped_y0_y1_bits(pmap, keys, init_row=init_row, parity=parity)
        if fasm_bit < 0 or fasm_bit >= len(combined):
            return 0
        return combined[fasm_bit]

    row_hex = f"{init_row:02X}"
    k = (0, row_hex, parity)
    if k not in keys:
        return 0
    half = _half_bits_lsb0(pmap, keys[k])
    if fasm_bit < 0 or fasm_bit >= len(half):
        return 0
    return half[fasm_bit]


def _ival_pos_for_store_bit(d: int, *, read_width: int = 18) -> int:
    """Store data bit index → MDD ival bit index (skips parity slots every 9 bits)."""
    if read_width == 18:
        return d if d < 8 else d + 1
    if read_width in (36, 72):
        group = d // 8
        return group * 9 + (d % 8)
    return d


def _data_bits_per_read(read_width: int) -> int:
    if read_width == 18:
        return 16
    if read_width == 36:
        return 32
    if read_width == 72:
        return 64
    return max(1, read_width - read_width // 9)


def _parity_bit_positions(read_width: int) -> list[int]:
    if read_width == 18:
        return [16, 17]
    return [i * 9 + 8 for i in range(read_width // 9)]


def _fabric_targets_for_init_yrow(
    yrow_idx: int,
    *,
    depth_words: int,
    read_width: int,
    store_width: int,
    addr_beg: int = 0,
) -> list[tuple[int, int]]:
    """For INIT_xx row *yrow_idx*, map each of 256 Yosys bits → (fabric_word, read_bit)."""
    addr_end = addr_beg + depth_words * max(1, (store_width + _data_bits_per_read(read_width) - 1) // _data_bits_per_read(read_width)) - 1
    slice_beg, slice_end = 0, read_width - 1
    want_lin: dict[int, int] = {
        (yrow_idx * 32 + i) * 9 + j: i * 8 + j for i in range(32) for j in range(8)
    }
    inv: dict[int, tuple[int, int]] = {}
    if read_width == 18:
        for w in range(depth_words):
            word = addr_beg + w
            for d in range(store_width):
                ipos = _ival_pos_for_store_bit(d, read_width=read_width)
                lane = w * 2 + ipos // 9
                j = ipos % 9
                li = lane * 9 + j
                if li in want_lin and want_lin[li] not in inv:
                    inv[want_lin[li]] = (word, d)
            for parity_bit in (16, 17):
                ipos = parity_bit
                lane = w * 2 + ipos // 9
                j = ipos % 9
                li = lane * 9 + j
                if li in want_lin and want_lin[li] not in inv:
                    inv[want_lin[li]] = (word, parity_bit)
    else:
        bits_per_read = _data_bits_per_read(read_width)
        lanes_per_read = read_width // 9
        for w in range(depth_words):
            word = addr_beg + w
            for d in range(store_width):
                sub = d // bits_per_read
                d_sub = d % bits_per_read
                fabric_word = word + sub
                bit_in_read = _ival_pos_for_store_bit(d_sub, read_width=read_width)
                lane_base = fabric_word * lanes_per_read
                lane = lane_base + bit_in_read // 9
                j = bit_in_read % 9
                li = lane * 9 + j
                if li in want_lin and want_lin[li] not in inv:
                    inv[want_lin[li]] = (fabric_word, bit_in_read)
            for sub in range((store_width + bits_per_read - 1) // bits_per_read):
                fabric_word = word + sub
                lane_base = fabric_word * lanes_per_read
                for li in range(lanes_per_read):
                    lin_idx = (lane_base + li) * 9 + 8
                    if lin_idx in want_lin and want_lin[lin_idx] not in inv:
                        inv[want_lin[lin_idx]] = (
                            fabric_word,
                            sub * bits_per_read + (li + 1) * 9 - 1,
                        )
    del addr_end, slice_beg, slice_end  # depth bounds checked in logical_bit_from_fasm
    return [inv.get(yi, (0, 0)) for yi in range(256)]


def _fabric_targets_for_initp_yrow(
    pidx: int,
    *,
    depth_words: int,
    read_width: int,
    store_width: int,
    addr_beg: int = 0,
) -> list[tuple[int, int]]:
    """INITP_xx: 256 Yosys parity bits → (fabric_word, read_bit)."""
    want_lin: dict[int, int] = {(pidx * 256 + i) * 9 + 8: i for i in range(256)}
    inv: dict[int, tuple[int, int]] = {}
    if read_width == 18:
        for w in range(depth_words):
            word = addr_beg + w
            for ipos, rb in ((8, 16), (17, 17)):
                lane = w * 2 + ipos // 9
                li = lane * 9 + 8
                if li in want_lin and want_lin[li] not in inv:
                    inv[want_lin[li]] = (word, rb)
    else:
        bits_per_read = _data_bits_per_read(read_width)
        lanes_per_read = read_width // 9
        for w in range(depth_words):
            word = addr_beg + w
            for sub in range((store_width + bits_per_read - 1) // bits_per_read):
                fabric_word = word + sub
                lane_base = fabric_word * lanes_per_read
                for li in range(lanes_per_read):
                    lin_idx = (lane_base + li) * 9 + 8
                    if lin_idx in want_lin and want_lin[lin_idx] not in inv:
                        inv[want_lin[lin_idx]] = (
                            fabric_word,
                            sub * bits_per_read + (li + 1) * 9 - 1,
                        )
    return [inv.get(i, (0, 0)) for i in range(256)]


def init_yrow_bits_from_fasm(
    pmap: dict[str, str],
    keys: dict[tuple[int, str, bool], str],
    *,
    tile: str,
    yrow_idx: int,
    depth_words: int,
    read_width: int,
    store_width: int,
    parity: bool,
    pidx: int = 0,
) -> str:
    """256-bit INIT/INITP row without building the full linear map."""
    addr_beg = 0
    addr_end = addr_beg + depth_words * max(
        1, (store_width + _data_bits_per_read(read_width) - 1) // _data_bits_per_read(read_width)
    ) - 1
    slice_beg, slice_end = 0, read_width - 1

    if parity:
        targets = _fabric_targets_for_initp_yrow(
            pidx,
            depth_words=depth_words,
            read_width=read_width,
            store_width=store_width,
            addr_beg=addr_beg,
        )
        bits = []
        for fw, fb in targets:
            bits.append(
                str(
                    int(
                        logical_bit_from_fasm(
                            pmap,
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
            )
        return "".join(bits)[::-1]

    targets = _fabric_targets_for_init_yrow(
        yrow_idx,
        depth_words=depth_words,
        read_width=read_width,
        store_width=store_width,
        addr_beg=addr_beg,
    )
    byte_parts: list[str] = []
    for i in range(32):
        byte_val = 0
        for j in range(8):
            fw, fb = targets[i * 8 + j]
            b = logical_bit_from_fasm(
                pmap,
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
            byte_val |= int(b) << j
        byte_parts.append("".join(str((byte_val >> b) & 1) for b in range(8)))
    return "".join(byte_parts)[::-1]


def linear_nine_bit_from_fasm(
    pmap: dict[str, str],
    tile: str,
    *,
    depth_words: int,
    read_width: int = 18,
    store_width: int = 16,
    addr_beg: int = 0,
) -> dict[int, int]:
    """Build Yosys INIT[] 9-bit lane linear index → bit (slice_init / slice_initp layout)."""
    keys = _fasm_init_keys(pmap, tile)
    bits_per_read = _data_bits_per_read(read_width)
    n_sub = max(1, (store_width + bits_per_read - 1) // bits_per_read)
    # fabric_word can reach addr_beg + depth_words - 1 + (n_sub - 1) (e.g. RW=72, store=128)
    addr_end = addr_beg + depth_words * n_sub - 1
    slice_beg = 0
    slice_end = read_width - 1

    def _get(word: int, b: int) -> int:
        return logical_bit_from_fasm(
            pmap,
            keys,
            word=word,
            bit=b,
            read_width=read_width,
            addr_beg=addr_beg,
            addr_end=addr_end,
            slice_beg=slice_beg,
            slice_end=slice_end,
            ramb36=True,
        )

    linear: dict[int, int] = {}
    if read_width == 18:
        for w in range(depth_words):
            word = addr_beg + w
            for d in range(store_width):
                ipos = _ival_pos_for_store_bit(d, read_width=read_width)
                lane = w * 2 + ipos // 9
                j = ipos % 9
                linear[lane * 9 + j] = _get(word, d)
            linear[(w * 2) * 9 + 8] = _get(word, 16)
            linear[(w * 2 + 1) * 9 + 8] = _get(word, 17)
        return linear

    bits_per_read = _data_bits_per_read(read_width)
    lanes_per_read = read_width // 9
    for w in range(depth_words):
        word = addr_beg + w
        for d in range(store_width):
            sub = d // bits_per_read
            d_sub = d % bits_per_read
            fabric_word = word + sub
            bit_in_read = _ival_pos_for_store_bit(d_sub, read_width=read_width)
            lane_base = fabric_word * lanes_per_read
            lane = lane_base + bit_in_read // 9
            j = bit_in_read % 9
            linear[lane * 9 + j] = _get(fabric_word, bit_in_read)
        for sub in range((store_width + bits_per_read - 1) // bits_per_read):
            fabric_word = word + sub
            lane_base = fabric_word * lanes_per_read
            for li in range(lanes_per_read):
                linear[(lane_base + li) * 9 + 8] = _get(
                    fabric_word, sub * bits_per_read + (li + 1) * 9 - 1
                )
    return linear


def yosys_params_from_linear(linear: dict[int, int]) -> dict[str, str]:
    """INIT_xx + INITP_xx strings matching Yosys brams_defs slice_init / slice_initp."""
    out = _yosys_slice_init_params(linear)
    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        bits: list[str] = []
        for i in range(256):
            bits.append(str(int(linear.get((pidx * 256 + i) * 9 + 8, 0))))
        # slice_initp[i] assembles [255:0] with i=0 → LSB in verilog loop → reverse for JSON string
        sb = "".join(bits)
        out[key] = sb[::-1]
    return out


def yosys_params_from_fasm_tile(
    pmap: dict[str, str],
    tile: str,
    *,
    depth_words: int,
    read_width: int = 18,
    store_width: int = 16,
) -> dict[str, str]:
    linear = linear_nine_bit_from_fasm(
        pmap,
        tile,
        depth_words=depth_words,
        read_width=read_width,
        store_width=store_width,
    )
    return yosys_params_from_linear(linear)


def bram_tile_from_template_entries(
    template_entries: list[dict[str, Any]],
) -> str | None:
    for ent in template_entries:
        lhs = ent.get("lhs") if isinstance(ent, dict) else getattr(ent, "lhs", None)
        if lhs and "BRAM_" in lhs:
            return str(lhs).split(".", 1)[0]
    return None