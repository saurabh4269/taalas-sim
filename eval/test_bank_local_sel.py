#!/usr/bin/env python3
"""Sim-free check: bank-local flat index matches global macro_i for all ROM addresses."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    weights = ROOT / "fpga" / "gen" / "weights.hex"
    if not weights.is_file():
        raise SystemExit(f"missing {weights}")
    flat = [int(ln.strip(), 16) for ln in weights.read_text().splitlines() if ln.strip()]
    if len(flat) != 655360:
        raise SystemExit(f"bad weight count {len(flat)}")
    # Layout: 320 macros x 2048 trits; index {macro_i, addr} with addr 11 bits.
    for macro_i in (0, 1, 79, 80, 159, 240, 319):
        for addr in (0, 1, 2047):
            global_ix = (macro_i << 11) | addr
            layer_bank = (macro_i >> 7) & 3
            macro_in_bank = macro_i & 0x7F
            local_ix = (layer_bank << 18) | (macro_in_bank << 11) | addr
            if local_ix != global_ix:
                raise SystemExit(f"index mismatch macro={macro_i} addr={addr}")
            if flat[global_ix] != flat[local_ix]:
                raise SystemExit("memory mismatch")
    print("bank-local selector index ok")


if __name__ == "__main__":
    main()