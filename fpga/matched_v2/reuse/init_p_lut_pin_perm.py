#!/usr/bin/env python3
"""Per-LUT INIT remapping via nextpnr X_ORIG_PORT pin permutation (template-only)."""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any

from fpga.init_decode import _parse_init_value

_ORIG_PIN_RE = re.compile(r"^X_ORIG_PORT_A([1-6])$", re.I)
_LOGICAL_I_RE = re.compile(r"^I([0-5])$", re.I)


@dataclass(frozen=True)
class LutPinMap:
    """Physical BEL pin A# → logical index (0..5) or constant tie."""

    pin_to_logical: tuple[int | None, ...]  # index 0 unused; slots 1..6
    n_logical_inputs: int
    n_physical_inputs: int


def pin_map_from_attributes(attrs: dict[str, Any]) -> LutPinMap | None:
    """Parse nextpnr ``X_ORIG_PORT_A*`` on a routed ``SLICE_LUTX`` cell."""
    slot: list[int | None] = [None] * 7
    max_li = -1
    n_phys = 0
    for key, raw in (attrs or {}).items():
        m = _ORIG_PIN_RE.match(str(key))
        if not m:
            continue
        pin = int(m.group(1))
        val = str(raw).strip()
        mi = _LOGICAL_I_RE.match(val)
        if mi:
            li = int(mi.group(1))
            slot[pin] = li
            max_li = max(max_li, li)
            n_phys = max(n_phys, pin)
        elif val in {"1'b0", "1'h0", "0", "GND", "VCC", "1'b1", "1'h1", "1"}:
            slot[pin] = -1 if val in {"1'b0", "1'h0", "0", "GND"} else -2
            n_phys = max(n_phys, pin)
        else:
            return None
    if n_phys < 1 or max_li < 0:
        return None
    n_log = max_li + 1
    return LutPinMap(
        pin_to_logical=tuple(slot),
        n_logical_inputs=n_log,
        n_physical_inputs=n_phys,
    )


def _permute_table(
    yosys_init: int,
    pin_map: LutPinMap,
    *,
    out_bits: int,
) -> int:
    """Map Yosys logical INIT to fabric pin order for ``out_bits`` truth table entries."""
    n_in = 1 << pin_map.n_logical_inputs
    yosys_init &= (1 << n_in) - 1
    out = 0
    n_phys = pin_map.n_physical_inputs
    for p_addr in range(1 << out_bits):
        l_addr = 0
        valid = True
        for pin in range(1, n_phys + 1):
            pl = pin_map.pin_to_logical[pin]
            p_bit = (p_addr >> (pin - 1)) & 1
            if pl is None:
                valid = False
                break
            if pl == -1:
                if p_bit:
                    valid = False
                    break
                continue
            if pl == -2:
                if not p_bit:
                    valid = False
                    break
                continue
            l_addr |= p_bit << pl
        if not valid or l_addr >= n_in:
            continue
        if (yosys_init >> l_addr) & 1:
            out |= 1 << p_addr
    return out


def yosys_half_to_fasm_half(yosys_init: int, pin_map: LutPinMap) -> int:
    """32-bit half (O5 or upper O6 table fragment) after pin permutation."""
    return _permute_table(yosys_init, pin_map, out_bits=pin_map.n_physical_inputs)


def fasm_half_to_yosys_half(fasm_init: int, pin_map: LutPinMap) -> int:
    """Inverse of ``yosys_half_to_fasm_half`` for one 32-bit table."""
    n_in = 1 << pin_map.n_logical_inputs
    n_phys = pin_map.n_physical_inputs
    fasm_init &= (1 << (1 << n_phys)) - 1
    out = 0
    for l_addr in range(n_in):
        p_addr = 0
        valid = True
        for pin in range(1, n_phys + 1):
            pl = pin_map.pin_to_logical[pin]
            if pl is None or pl < 0:
                valid = False
                break
            bit = (l_addr >> pl) & 1
            p_addr |= bit << (pin - 1)
        if not valid:
            continue
        if (fasm_init >> p_addr) & 1:
            out |= 1 << l_addr
    return out


def merged_fasm_from_halves(
    *,
    yosys_lut6_init: int,
    yosys_lut5_init: int,
    pin_map_lut6: LutPinMap,
    pin_map_lut5: LutPinMap,
) -> int:
    hi = yosys_half_to_fasm_half(yosys_lut6_init, pin_map_lut6)
    lo = yosys_half_to_fasm_half(yosys_lut5_init, pin_map_lut5)
    return ((hi & ((1 << 32) - 1)) << 32) | (lo & ((1 << 32) - 1))


def merged_yosys_from_fasm(
    fasm_init: int,
    *,
    pin_map_lut6: LutPinMap,
    pin_map_lut5: LutPinMap,
) -> tuple[int, int]:
    """Split 64-bit FASM merge back to Yosys logical half INIT integers."""
    lo = fasm_init & ((1 << 32) - 1)
    hi = (fasm_init >> 32) & ((1 << 32) - 1)
    y5 = fasm_half_to_yosys_half(lo, pin_map_lut5)
    y6 = fasm_half_to_yosys_half(hi, pin_map_lut6)
    return y6, y5


def init_from_cell_parameters(cell: dict[str, Any]) -> int | None:
    return _parse_init_value((cell.get("parameters") or {}).get("INIT"))