#!/usr/bin/env python3
"""Sim-free integer reference for P-wide partial sums over one macro (2048 trits)."""

from __future__ import annotations

import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SLICE = ROOT / "runs" / "fpga" / "weight_slice2048.hex"
CODE_TO_TRIT = {0: 0, 1: 1, 2: -1}
P_VALUES = (1, 8, 32, 64, 128)


def load_trits() -> list[int]:
    if not SLICE.is_file():
        weights = ROOT / "fpga" / "gen" / "weights.hex"
        if not weights.is_file():
            raise SystemExit("missing weights; run gen_model.py")
        lines = weights.read_text().splitlines()[:2048]
        SLICE.parent.mkdir(parents=True, exist_ok=True)
        SLICE.write_text("\n".join(lines) + "\n")
    codes = [int(ln.strip(), 16) & 3 for ln in SLICE.read_text().splitlines() if ln.strip()]
    if len(codes) != 2048:
        raise SystemExit(f"slice length {len(codes)}")
    return [CODE_TO_TRIT[c] for c in codes]


def partial_sum(trits: list[int], base: int, p: int, acts: list[int]) -> int:
    return sum(trits[base + k] * acts[k] for k in range(p))


def main() -> None:
    trits = load_trits()
    rng = random.Random(0xACE1)
    for p in P_VALUES:
        for _ in range(200):
            base = rng.randrange(0, 2048 - p + 1)
            acts = [rng.randint(-127, 127) for _ in range(p)]
            expect = partial_sum(trits, base, p, acts)
            assert expect == sum(
                CODE_TO_TRIT[int(SLICE.read_text().splitlines()[base + k].strip(), 16) & 3]
                * acts[k]
                for k in range(p)
            )
        # Full-layer tiled sum at this P.
        acts_full = [(i % 127) or 1 for i in range(2048)]
        direct = sum(t * a for t, a in zip(trits, acts_full))
        tiled = 0
        for base in range(0, 2048, p):
            chunk_acts = acts_full[base : base + p]
            tiled += partial_sum(trits, base, p, chunk_acts)
        if tiled != direct:
            raise SystemExit(f"P={p} tiled {tiled} != direct {direct}")
    print("p_storage_reference ok")


if __name__ == "__main__":
    main()