#!/usr/bin/env python3
"""Mapped ROM checks: LUT INIT must match weights.hex across macro/layer boundaries."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))
GEN = ROOT / "fpga" / "gen"
LUT_RE = re.compile(r"INIT\(64'h([0-9a-fA-F]{16})\)")


def lut6_pair(trits: list[int]) -> int:
    lo = hi = 0
    for k, trit in enumerate(trits):
        if trit & 1:
            lo |= 1 << k
        if trit & 2:
            hi |= 1 << k
    return (hi << 32) | lo


def load_flat_trits() -> list[int]:
    path = GEN / "weights.hex"
    if not path.is_file():
        raise SystemExit(f"missing {path}")
    flat: list[int] = []
    for ln in path.read_text().splitlines():
        ln = ln.strip()
        if not ln:
            continue
        v = int(ln, 16)
        if v > 2:
            raise SystemExit(f"bad trit code {v}")
        flat.append(v)
    if len(flat) != 655360:
        raise SystemExit(f"weight count {len(flat)}")
    return flat


def check_lut_sv(flat: list[int]) -> dict:
    path = GEN / "weight_rom_lut.sv"
    if not path.is_file():
        return {"present": False}
    text = path.read_text()
    inits = [int(m, 16) for m in LUT_RE.findall(text)]
    if not inits:
        raise SystemExit(f"no LUT INIT in {path}")
    expected: list[int] = []
    for lut in range(len(flat) // 32):
        group = flat[lut * 32 : (lut + 1) * 32]
        expected.append(lut6_pair(group))
    if len(inits) != len(expected):
        raise SystemExit(f"LUT count {len(inits)} != expected {len(expected)}")
    mism = sum(1 for a, b in zip(inits, expected) if a != b)
    zero_inits = sum(1 for x in inits if x == 0)
    nonzero_trits = sum(1 for t in flat if t != 0)
    # Sample layer boundaries: 80 macros/layer * 64 LUTs.
    boundary_macros = [0, 79, 80, 159, 240, 319]
    boundary_bad = []
    for mi in boundary_macros:
        base = mi * 64
        window = inits[base : base + 64]
        if all(x == 0 for x in window) and nonzero_trits > 0:
            boundary_bad.append(mi)
    return {
        "present": True,
        "lut_cells": len(inits),
        "mismatch_inits": mism,
        "zero_inits": zero_inits,
        "nonzero_trit_weights": nonzero_trits,
        "zero_macro_boundaries": boundary_bad,
    }


def main() -> None:
    flat = load_flat_trits()
    report = check_lut_sv(flat)
    if report.get("mismatch_inits"):
        raise SystemExit(report)
    if report.get("zero_macro_boundaries"):
        raise SystemExit(f"ROM tied empty at macro(s): {report['zero_macro_boundaries']}")
    if report.get("zero_inits", 0) == report.get("lut_cells") and report.get("nonzero_trit_weights"):
        raise SystemExit("all LUT INIT zero while weights are not")
    from fpga.stage_receipt import StageTimer, attach_artifact, new_receipt

    receipt = new_receipt("rom_integrity")
    timer = StageTimer(receipt)
    attach_artifact(receipt, "fpga/gen/weights.hex")
    attach_artifact(receipt, "fpga/gen/weight_rom_lut.sv")
    out = timer.finish(ROOT / "results" / "stage_receipts" / "rom_integrity.json", report=report)
    print("rom_integrity ok", report, "receipt", out)


if __name__ == "__main__":
    main()