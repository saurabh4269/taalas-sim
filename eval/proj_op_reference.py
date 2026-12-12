#!/usr/bin/env python3
"""Independent integer reference for S0 output-parallel (OP) projections.

Evidence label for results produced here: measured_software (numpy integer math).
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import N_LAYERS, PROJECTIONS
from model.reference import TinyModel

CODE_TO_TRIT = {0: 0, 1: 1, 2: -1}
TRIT_TO_CODE = {0: 0, 1: 1, -1: 2}


def macro_addr(mbase: int, gc8: bool, i: int, j: int) -> tuple[int, int]:
    ir3 = (i >> 6) & 7
    ir_gc = (ir3 << 3) if gc8 else (ir3 << 2)
    macro_i = mbase + ir_gc + ((j >> 5) & 0x1FF)
    waddr = ((i & 0x3F) << 5) | (j & 0x1F)
    return macro_i, waddr


def flat_index(macro_i: int, waddr: int) -> int:
    return (macro_i << 11) | waddr


def load_weight_mem(model: TinyModel) -> np.ndarray:
    """Flat 655360 trit codes in chip weight_mem order."""
    from fpga.gen_model import macros

    mem = np.zeros(655360, dtype=np.int8)
    for mi, (_name, ir, ic, trits) in enumerate(macros(model)):
        for r in range(64):
            for c in range(32):
                waddr = (r << 5) | c
                idx = flat_index(mi, waddr)
                code = trits[r * 32 + c]
                mem[idx] = CODE_TO_TRIT[code]
    return mem


def layer80(layer: int) -> int:
    return (layer << 6) + (layer << 4)


def projection_mbase(layer: int, which: int) -> int:
    """which indexes the seven projection stages per layer (matches chip_core stages)."""
    bases = (0, 8, 16, 24, 32, 48, 64)
    return layer80(layer) + bases[which]


def op_int32_accumulate(
    weight_mem: np.ndarray,
    mbase: int,
    gc8: bool,
    n_in: int,
    n_out: int,
    q: list[int],
    p: int,
) -> list[int]:
    if n_out % p != 0:
        raise ValueError("n_out must divide P")
    acc = [0] * n_out
    n_groups = n_out // p
    for g in range(n_groups):
        for i in range(n_in):
            act = int(q[i])
            for k in range(p):
                j = g * p + k
                macro_i, waddr = macro_addr(mbase, gc8, i, j)
                idx = flat_index(macro_i, waddr)
                trit = int(weight_mem[idx])
                if trit > 0:
                    acc[j] += act
                elif trit < 0:
                    acc[j] -= act
    return acc


def bitlinear_ref(weights: np.ndarray, x: list[int], scale: int) -> list[int]:
    """Match fpga.fixed.bitlinear integer path (pre-dequant accumulators)."""
    from fpga.fixed import bitlinear

    return bitlinear(x, weights, scale)


def all_projection_cases() -> list[dict]:
    out = []
    which_map = {
        "q": 0,
        "k": 1,
        "v": 2,
        "o": 3,
        "gate": 4,
        "up": 5,
        "down": 6,
    }
    for layer in range(N_LAYERS):
        for suffix, _path, n_in, n_out in PROJECTIONS:
            gc8 = n_in == 128 and n_out == 256
            out.append(
                {
                    "layer": layer,
                    "suffix": suffix,
                    "which": which_map[suffix],
                    "n_in": n_in,
                    "n_out": n_out,
                    "gc8": gc8,
                    "mbase": projection_mbase(layer, which_map[suffix]),
                }
            )
    return out


def checkpoint_weights(model: TinyModel, layer: int, suffix: str) -> np.ndarray:
    name = f"b{layer}_{suffix}"
    return model.W[name]


if __name__ == "__main__":
  print("proj_op_reference module; run eval/test_proj_op.py")