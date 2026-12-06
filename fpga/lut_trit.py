"""LUT6_2 INIT packing for ternary weights (32 trits per LUT).

Thin helpers shared by `fpga/gen_model.py` and artifact unit tests. Core decode
logic lives in `fpga/init_decode.py` (ADR-042).
"""

from __future__ import annotations

from fpga.init_decode import decode_lut_init

CODE_TO_TRIT = {0: 0, 1: 1, 2: -1}


def lut6_pair(trits: list[int]) -> int:
    if len(trits) != 32:
        raise ValueError(f"expected 32 trits, got {len(trits)}")
    lo = hi = 0
    for k, trit in enumerate(trits):
        if trit & 1:
            lo |= 1 << k
        if trit & 2:
            hi |= 1 << k
    return (hi << 32) | lo


def decode_lut(init: int) -> list[int]:
    return decode_lut_init(init)


def decode_lut_trits(init: int) -> list[int]:
    return [CODE_TO_TRIT[c] for c in decode_lut(init)]