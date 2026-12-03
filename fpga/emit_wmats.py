#!/usr/bin/env python3
"""Write the 64x32 .wmat chunks gen_model.py checks, from the trained checkpoint.

Does not need torch or Ankhdjet's emit_design_bundle (that path is `make compile`).
"""
from __future__ import annotations
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import N_LAYERS, PROJECTIONS
from model.reference import TinyModel

CHAR = {1: "+", -1: "-", 0: "0"}
OUT = ROOT / "runs" / "tiny" / "bundle"


def main() -> None:
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    n = 0
    for layer in range(N_LAYERS):
        for suffix, _path, n_in, n_out in PROJECTIONS:
            name = f"b{layer}_{suffix}"
            W = model.W[name]
            gr, gc = n_in // 64, n_out // 32
            dest = OUT / name
            dest.mkdir(parents=True, exist_ok=True)
            for ir in range(gr):
                for ic in range(gc):
                    lines = [
                        "".join(CHAR[int(W[ir * 64 + r, ic * 32 + c])] for c in range(32))
                        for r in range(64)
                    ]
                    (dest / f"r{ir}_c{ic}.wmat").write_text("\n".join(lines) + "\n")
                    n += 1
    if n != 320:
        raise SystemExit(f"expected 320 macros, wrote {n}")
    print(f"wrote {n} wmat files under {OUT}")


if __name__ == "__main__":
    main()
