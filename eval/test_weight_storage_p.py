#!/usr/bin/env python3
"""Verilator bit-exact check: P-wide weight storage styles at P=1, 32, 64."""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SIM = ROOT / "fpga" / "sim"
RTL = ROOT / "fpga" / "rtl"
WEIGHTS = ROOT / "fpga" / "gen" / "weights.hex"
SLICE = ROOT / "runs" / "fpga" / "weight_slice2048.hex"
OBJ = ROOT / "runs" / "fpga" / "weight_storage_p_obj"
DEPTH = 2048
ADDR_W = 11


def _ensure_slice() -> None:
    if not WEIGHTS.is_file():
        raise SystemExit("missing fpga/gen/weights.hex (run make compile)")
    SLICE.parent.mkdir(parents=True, exist_ok=True)
    if not SLICE.is_file() or SLICE.stat().st_mtime < WEIGHTS.stat().st_mtime:
        lines = WEIGHTS.read_text().splitlines()[:DEPTH]
        if len(lines) < DEPTH:
            raise SystemExit(f"weights.hex shorter than {DEPTH}")
        SLICE.write_text("\n".join(lines) + "\n")


def run_p(p: int) -> None:
    _ensure_slice()
    link = ROOT / "fpga" / "sim" / "weight_slice2048.hex"
    if not link.is_file() or link.stat().st_mtime < SLICE.stat().st_mtime:
        if link.is_symlink() or link.is_file():
            link.unlink()
        link.symlink_to(SLICE)
    OBJ.mkdir(parents=True, exist_ok=True)
    exe = OBJ / f"weight_storage_P{p}"
    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-WIDTHEXPAND",
        "-Wno-WIDTHTRUNC",
        "-DWEIGHT_STORAGE_SLICE",
        f"-GP={p}",
        f"-GDEPTH={DEPTH}",
        f"-GADDR_W={ADDR_W}",
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(OBJ / f"P{p}"),
        "--top-module",
        "weight_storage_tb",
        str(SIM / "weight_storage_tb.sv"),
        str(SIM / "weight_storage_harness.cpp"),
        str(RTL / "weight_storage_mem_p.sv"),
    ]
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = OBJ / f"P{p}" / "Vweight_storage_tb"
    if not built.is_file():
        built = OBJ / f"P{p}" / "Vweight_storage_tb.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)
    print(f"weight storage P={p} ok")


def main() -> None:
    if shutil.which("verilator") is None:
        print("skip weight_storage_p (no verilator)")
        return
    for p in (1, 32, 64):
        run_p(p)
    print("weight_storage_p all ok")


if __name__ == "__main__":
    main()