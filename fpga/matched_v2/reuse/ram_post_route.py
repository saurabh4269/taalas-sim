#!/usr/bin/env python3
"""Decode matched_v2 BRAM/LUTRAM coefficient words from post-route nextpnr JSON."""

from __future__ import annotations

import re
from typing import Any

_STORE_MEM_RE = re.compile(r"\.u_store\.mem\.(\d+)\.(\d+)(?:\.|$|/)")


def _parse_init_bitstring(raw: object) -> list[int]:
    s = str(raw).strip()
    return [0 if ch in "xX" else int(ch) for ch in s if ch in "01xX"]


def _yosys_init_param_bitstring(raw: object, *, width: int = 256) -> str:
    """Normalize Yosys/nextpnr INIT/INITP (may embed ``x`` parity holes) to ``width`` 0/1 chars."""
    s = str(raw).strip()
    m = re.match(r"(\d+)'[bB](.*)$", s, re.I)
    if m:
        width = int(m.group(1))
        body = m.group(2)
    else:
        body = s
    digits = ["0" if ch in "xX" else ch for ch in body if ch in "01xX"]
    if len(digits) < width:
        digits.extend(["0"] * (width - len(digits)))
    return "".join(digits[:width])


def _param_int(raw: object, *, default: int = 18) -> int:
    if raw is None:
        return default
    if isinstance(raw, int):
        return raw
    s = str(raw).strip()
    m = re.match(r"\d+'[dD](\d+)$", s)
    if m:
        return int(m.group(1))
    if s.isdigit() and set(s) <= {"0", "1"} and len(s) > 8:
        return int(s, 2)
    if s.isdigit():
        return int(s)
    m = re.match(r"(\d+)'[bB]([01_]+)$", s)
    if m:
        return int(m.group(2).replace("_", ""), 2)
    digits = [ch for ch in s if ch in "01"]
    if not digits:
        return default
    return int("".join(digits), 2)


def _bram_init_params_use_fabric_layout(params: dict[str, Any]) -> bool:
    """True when INIT literals carry Yosys ``x`` parity slots (mapped RAMB36), not closed-form slice only."""
    for key, raw in params.items():
        if not str(key).upper().startswith("INIT"):
            continue
        if re.search(r"[xX]", str(raw)):
            return True
    return False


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


def _ramb36_store_cells(doc: dict[str, Any]) -> list[tuple[str, dict[str, Any]]]:
    out: list[tuple[str, dict[str, Any]]] = []
    for _mod, cell_name, body in _iter_top_cells(doc):
        if "u_store.mem" not in cell_name:
            continue
        ctype = str(body.get("type", ""))
        if "RAMB36" not in ctype:
            continue
        params = body.get("parameters") or {}
        if not any(str(k).upper().startswith("INIT_") for k in params):
            continue
        out.append((cell_name, params))
    out.sort(key=lambda t: t[0])
    return out


def _lutram_ram256_slices(doc: dict[str, Any]) -> dict[int, str]:
    """Map mem slice index -> 256-bit INIT (ADDR3||ADDR2||ADDR1||ADDR0)."""
    pending: dict[tuple[int, str], dict[str, str]] = {}
    for _mod, cell_name, body in _iter_top_cells(doc):
        if "u_store.mem" not in cell_name or body.get("type") != "SLICE_LUTX":
            continue
        if not cell_name.endswith(("slice/ADDR0", "slice/ADDR1", "slice/ADDR2", "slice/ADDR3")):
            continue
        m = _STORE_MEM_RE.search(cell_name)
        if not m:
            continue
        idx = int(m.group(2))
        addr = cell_name.rsplit("/", 1)[-1]
        init = body.get("parameters", {}).get("INIT")
        if init is None:
            continue
        bits = "".join(str(int(c)) for c in _parse_init_bitstring(init))
        pending.setdefault((idx, cell_name.rsplit("/", 1)[0]), {})[addr] = bits
    rams: dict[int, str] = {}
    for (idx, _prefix), parts in sorted(pending.items()):
        if not all(k in parts for k in ("ADDR3", "ADDR2", "ADDR1", "ADDR0")):
            continue
        merged = parts["ADDR3"] + parts["ADDR2"] + parts["ADDR1"] + parts["ADDR0"]
        if len(merged) == 256:
            rams[idx] = merged
    return rams


def _read_lutram_bit(ram_bits: str, addr: int) -> int:
    pos = 255 - (addr % 256)
    return int(ram_bits[pos])


def read_op_words_lutram(
    doc: dict[str, Any],
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    """Yosys RAM256X1S bank: idx = group*32 + lane_bit, word = group*256 + addr."""
    rams = _lutram_ram256_slices(doc)
    if len(rams) < 16:
        raise ValueError(f"expected >=16 distributed RAM256 slices, got {len(rams)}")
    mask = (1 << (2 * p)) - 1
    words = [0] * depth_words
    for word_addr in range(depth_words):
        group = word_addr // 256
        addr = word_addr % 256
        val = 0
        for bit in range(2 * p):
            idx = group * 32 + bit
            ram = rams.get(idx)
            if ram is None:
                continue
            val |= _read_lutram_bit(ram, addr) << bit
        words[word_addr] = val & mask
    return words


def _yosys_unslice_init_params(params: dict[str, Any]) -> dict[int, int]:
    """Inverse Yosys slice_init + slice_initp (xilinx/brams_defs.vh)."""
    linear: dict[int, int] = {}
    for idx in range(128):
        key = f"INIT_{idx:02X}"
        if key not in params:
            continue
        sb = [int(ch) for ch in _yosys_init_param_bitstring(params[key], width=256)]
        sb = sb[::-1]
        for i in range(32):
            byte_bits = sb[i * 8 : (i + 1) * 8]
            byte_val = sum(int(byte_bits[j]) << j for j in range(8))
            base = (idx * 32 + i) * 9
            for j in range(8):
                linear[base + j] = (byte_val >> j) & 1
    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        if key not in params:
            continue
        pb = [int(ch) for ch in _yosys_init_param_bitstring(params[key], width=256)]
        pb = pb[::-1]
        for i in range(min(256, len(pb))):
            linear[(pidx * 256 + i) * 9 + 8] = int(pb[i])
    return linear


def _ival_inv_36(x: int) -> int:
    x &= (1 << 36) - 1
    out = 0
    for i in range(4):
        for b in range(8):
            out |= ((x >> (9 * i + b)) & 1) << (8 * i + b)
    return out


def _ival_inv_72(x: int) -> int:
    x &= (1 << 72) - 1
    out = 0
    for i in range(8):
        for b in range(8):
            out |= ((x >> (9 * i + b)) & 1) << (8 * i + b)
    return out


def _ival_bus_from_lanes(linear: dict[int, int], lane_base: int, *, lanes_per_read: int) -> int:
    x = 0
    for li in range(lanes_per_read):
        lane = _nine_bit(linear, lane_base + li)
        for b in range(8):
            x |= ((lane >> b) & 1) << (9 * li + b)
        x |= ((lane >> 8) & 1) << (9 * li + 8)
    return x


def _ival_inv_18(x: int) -> int:
    """Inverse of brams_defs.vh ival(width==18) on 18-bit packed word."""
    x &= (1 << 18) - 1
    return (
        (x & 0xFF)
        | (((x >> 8) & 0xFF) << 9)
        | (((x >> 16) & 1) << 8)
        | (((x >> 17) & 1) << 17)
    )


def _nine_bit(linear: dict[int, int], k: int) -> int:
    return sum(int(linear.get(k * 9 + j, 0)) << j for j in range(9))


def _ival_pack_18(val: int) -> int:
    """Forward ival(width==18) packing — inverse of _ival_inv_18."""
    val &= (1 << 18) - 1
    x = 0
    for i in range(8):
        x |= ((val >> i) & 1) << i
    x |= ((val >> 8) & 1) << 16
    for i in range(8):
        x |= ((val >> (9 + i)) & 1) << (8 + i)
    x |= ((val >> 17) & 1) << 17
    return x


def _linear_bits_from_words(words: list[int], *, p: int) -> dict[int, int]:
    mask = (1 << (2 * p)) - 1
    linear: dict[int, int] = {}
    for w, raw in enumerate(words):
        packed = _ival_pack_18(int(raw) & mask)
        lo = packed & 0x1FF
        hi = (packed >> 9) & 0x1FF
        for j in range(9):
            linear[9 * (w * 2) + j] = (lo >> j) & 1
            linear[9 * (w * 2 + 1) + j] = (hi >> j) & 1
    return linear


def _yosys_slice_init_params(linear: dict[int, int]) -> dict[str, str]:
    """Yosys slice_init INIT_xx bitstrings from linear 9-bit lanes (inverse of _yosys_unslice)."""
    out: dict[str, str] = {}
    for idx in range(128):
        key = f"INIT_{idx:02X}"
        byte_parts: list[str] = []
        for i in range(32):
            base = (idx * 32 + i) * 9
            byte_val = sum(int(linear.get(base + j, 0)) << j for j in range(8))
            byte_parts.append("".join(str((byte_val >> j) & 1) for j in range(8)))
        sb = "".join(byte_parts)[::-1]
        out[key] = sb
    return out


def _yosys_slice_initp_params(linear: dict[int, int]) -> dict[str, str]:
    out: dict[str, str] = {}
    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        bits = [
            str(int(linear.get((pidx * 256 + i) * 9 + 8, 0))) for i in range(256)
        ]
        out[key] = "".join(bits)[::-1]
    return out


def yosys_bram_init_params_from_words(words: list[int], *, p: int) -> dict[str, str]:
    """INIT_xx / INITP_xx bitstrings for one RAMB36 block (Yosys brams_defs layout)."""
    linear = _linear_bits_from_words(words, p=p)
    params = _yosys_slice_init_params(linear)
    params.update(_yosys_slice_initp_params(linear))
    return params


def init_bitstring_to_int(bits: object) -> int:
    """Numeric value of a Yosys or FASM INIT bitstring (MSB-first concat of 0/1)."""
    digits = [0 if ch in "xX" else int(ch) for ch in str(bits).strip() if ch in "01xX"]
    if not digits:
        return 0
    return int("".join(str(d) for d in digits), 2)


def read_op_words_from_bram_linear(
    linear: dict[int, int],
    *,
    depth_words: int,
    p: int,
    fabric_layout: bool = True,
    read_width: int = 18,
) -> list[int]:
    """Decode packed words from a 9-bit-lane linear map (BRAM init.mem layout)."""
    from fpga.matched_v2.reuse.bram_prjxray_map import _data_bits_per_read

    mask = (1 << (2 * p)) - 1
    store_width = 2 * p
    bits_per_read = _data_bits_per_read(read_width)
    lanes_per_read = max(1, read_width // 9)
    out: list[int] = []
    for w in range(depth_words):
        if fabric_layout and read_width == 18:
            x = (_nine_bit(linear, w * 2 + 1) << 9) | _nine_bit(linear, w * 2)
            val = x
        elif fabric_layout:
            val = 0
            n_sub = (store_width + bits_per_read - 1) // bits_per_read
            for sub in range(n_sub):
                lane_base = (w + sub) * lanes_per_read
                bus = _ival_bus_from_lanes(linear, lane_base, lanes_per_read=lanes_per_read)
                if read_width == 72:
                    # INIT lanes are the ival output bus; store is the 64 data bits in LSB positions.
                    chunk = bus & ((1 << bits_per_read) - 1)
                elif read_width == 36:
                    chunk = _ival_inv_36(bus)
                else:
                    chunk = bus & ((1 << bits_per_read) - 1)
                val |= (chunk & ((1 << bits_per_read) - 1)) << (bits_per_read * sub)
        else:
            x = (_nine_bit(linear, w * 2 + 1) << 9) | _nine_bit(linear, w * 2)
            val = _ival_inv_18(x)
        out.append(val & mask)
    return out


def _read_op_words_dual_ramb36_rw72(
    linears: list[dict[int, int]],
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    """Yosys dual RAMB36 SDP READ_WIDTH_A=72 → one 2P packed word per index (measured mapping)."""
    if len(linears) != 2:
        raise ValueError(f"expected 2 RAMB36 linears, got {len(linears)}")
    mask64 = (1 << 64) - 1
    mask56 = (1 << 56) - 1
    full_mask = (1 << (2 * p)) - 1
    lanes_per_read = 8
    out: list[int] = []
    for w in range(depth_words):
        lane_base = w * lanes_per_read
        b0 = _ival_bus_from_lanes(linears[0], lane_base, lanes_per_read=lanes_per_read)
        b1 = _ival_bus_from_lanes(linears[1], lane_base, lanes_per_read=lanes_per_read)
        lo = int(b0) & mask64
        hi = (((int(b1) & mask56) << 8) | ((int(b0) >> 64) & 0xFF)) & mask64
        out.append((lo | (hi << 64)) & full_mask)
    return out


def _read_op_words_bram_parallel_ramb36(
    blocks: list[tuple[str, dict[str, Any]]],
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    """Two RAMB36 at READ_WIDTH 72 on the same word index (matched_storage_bram_p P64)."""
    read_width = _param_int(blocks[0][1].get("READ_WIDTH_A"), default=72)
    linears: list[dict[int, int]] = []
    for _name, params in blocks:
        linears.append(_yosys_unslice_init_params(params))
    if read_width >= 72 and len(linears) == 2:
        return _read_op_words_dual_ramb36_rw72(
            linears, depth_words=depth_words, p=p
        )
    n_blocks = len(blocks)
    half_p = max(1, p // n_blocks)
    half_mask = (1 << (2 * half_p)) - 1
    partials: list[list[int]] = []
    for _name, params in blocks:
        fabric_layout = _bram_init_params_use_fabric_layout(params)
        rw = _param_int(params.get("READ_WIDTH_A"), default=read_width)
        linear = _yosys_unslice_init_params(params)
        partials.append(
            read_op_words_from_bram_linear(
                linear,
                depth_words=depth_words,
                p=half_p,
                fabric_layout=fabric_layout,
                read_width=rw,
            )
        )
    out: list[int] = []
    mask = (1 << (2 * p)) - 1
    for i in range(depth_words):
        val = 0
        for bi, part in enumerate(partials):
            val |= (int(part[i]) & half_mask) << (2 * half_p * bi)
        out.append(val & mask)
    return out


def read_op_words_bram(
    doc: dict[str, Any],
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    """Decode RAMB36E1 INIT/INIT_* (Yosys slice_init + 18-bit read port)."""
    blocks = _ramb36_store_cells(doc)
    if not blocks:
        raise ValueError("no RAMB36 u_store.mem cells in routed JSON")
    read_width = _param_int(blocks[0][1].get("READ_WIDTH_A"), default=18)
    if len(blocks) >= 2 and read_width >= 72:
        return _read_op_words_bram_parallel_ramb36(
            blocks, depth_words=depth_words, p=p
        )
    word_bits = 2 * p
    mask = (1 << word_bits) - 1
    words_per_block = depth_words // len(blocks)
    if words_per_block * len(blocks) != depth_words:
        words_per_block = depth_words if len(blocks) == 1 else depth_words // len(blocks)
    out: list[int] = []
    for _name, params in blocks:
        fabric_layout = _bram_init_params_use_fabric_layout(params)
        rw = _param_int(params.get("READ_WIDTH_A"), default=18)
        linear = _yosys_unslice_init_params(params)
        block_words = read_op_words_from_bram_linear(
            linear,
            depth_words=words_per_block,
            p=p,
            fabric_layout=fabric_layout,
            read_width=rw,
        )
        out.extend(block_words)
    return out[:depth_words]


def read_op_words_storage(
    doc: dict[str, Any],
    *,
    family: str,
    depth_words: int,
    p: int,
) -> list[int]:
    fam = family.lower()
    if fam == "lutram":
        return read_op_words_lutram(doc, depth_words=depth_words, p=p)
    if fam == "bram":
        return read_op_words_bram(doc, depth_words=depth_words, p=p)
    raise ValueError(f"family {family!r}")