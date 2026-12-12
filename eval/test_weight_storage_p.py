#!/usr/bin/env python3
"""Verilator bit-exact: P-wide weight storage + ternary MAC at P in {1,8,32,64,128}."""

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
P_VALUES = (1, 8, 32, 64, 128)


def _ensure_slice() -> None:
    if not WEIGHTS.is_file():
        raise SystemExit("missing fpga/gen/weights.hex (run fpga/gen_model.py)")
    SLICE.parent.mkdir(parents=True, exist_ok=True)
    if not SLICE.is_file() or SLICE.stat().st_mtime < WEIGHTS.stat().st_mtime:
        lines = WEIGHTS.read_text().splitlines()[:DEPTH]
        if len(lines) < DEPTH:
            raise SystemExit(f"weights.hex shorter than {DEPTH}")
        SLICE.write_text("\n".join(lines) + "\n")


def _emit_assets() -> None:
    subprocess.run(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py")],
        cwd=ROOT,
        check=True,
    )


def _link_slice() -> None:
    link = SIM / "weight_slice2048.hex"
    if not link.is_file() or link.stat().st_mtime < SLICE.stat().st_mtime:
        if link.is_symlink() or link.is_file():
            link.unlink()
        link.symlink_to(SLICE)


def _run_tb(
    top: str,
    sv_files: list[Path],
    p: int,
    harness: Path,
    extra_def: list[str] | None = None,
) -> None:
    OBJ.mkdir(parents=True, exist_ok=True)
    mdir = OBJ / f"{top}_P{p}"
    defs = ["-DWEIGHT_STORAGE_SLICE", f"-GP={p}", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"]
    if extra_def:
        defs.extend(extra_def)
    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-WIDTHEXPAND",
        "-Wno-WIDTHTRUNC",
        *defs,
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        top,
        *[str(p) for p in sv_files],
        str(harness),
    ]
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = mdir / f"V{top}"
    if not built.is_file():
        built = mdir / f"V{top}.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)


def run_read_p(p: int) -> None:
    sv = [
        SIM / "weight_storage_tb.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    _run_tb("weight_storage_tb", sv, p, SIM / "weight_storage_harness.cpp")


def run_unit_p(p: int) -> None:
    sv = [
        SIM / "weight_unit_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    _run_tb("weight_unit_tb", sv, p, SIM / "weight_unit_harness.cpp")


def run_lut_init_roundtrip() -> None:
    """Generated INIT-P must be word-packed (64 leaves at P=8), not per-lane macro replicas."""
    macro = ROOT / "fpga" / "gen" / "p_storage" / "weight_init_p_P8.sv"
    if not macro.is_file():
        raise SystemExit("missing generated INIT-P; run emit.py")
    text = macro.read_text()
    if "lut6_trit_cell" not in text or "weight_init_p_read_p" not in text:
        raise SystemExit("INIT-P file malformed")
    if text.count("lut6_trit_cell") != 64:
        raise SystemExit(f"expected 64 lut cells at P=8, got {text.count('lut6_trit_cell')}")
    if "weight_lut_macro_0" in text:
        raise SystemExit("replicated narrow-reader macro must not be emitted")


def main() -> None:
    if shutil.which("verilator") is None:
        print("skip weight_storage_p (no verilator)")
        return
    _ensure_slice()
    _link_slice()
    _emit_assets()
    run_lut_init_roundtrip()
    for p in P_VALUES:
        run_read_p(p)
        run_unit_p(p)
        print(f"weight storage P={p} ok")
    print("weight_storage_p all ok")


if __name__ == "__main__":
    main()