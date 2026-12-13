#!/usr/bin/env python3
"""Verilator weight storage + streaming MAC (simulated, S0 Brief C / E04 subset).

Evidence: simulated functional checks vs independent hex scoreboard.
Full E04 consecutive/random matrix: set WEIGHT_STORAGE_FULL=1 (slow).
"""

from __future__ import annotations

import os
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
P_VALUES = (1, 2, 4, 8, 16, 32, 64, 128)
ACT_VALUES = (2, 4, 8)
SEEDS = (101, 103, 107)
N_RANDOM_QUICK = 256
N_RANDOM_FULL = 10_000
N_CONSEC_FULL = 4096


def _ensure_slice() -> None:
    if SLICE.is_file():
        return
    if not WEIGHTS.is_file():
        raise SystemExit("missing weights slice; run fpga/gen_model.py or provide runs/fpga/weight_slice2048.hex")
    SLICE.parent.mkdir(parents=True, exist_ok=True)
    lines = WEIGHTS.read_text().splitlines()[:DEPTH]
    if len(lines) < DEPTH:
        raise SystemExit(f"weights.hex shorter than {DEPTH}")
    SLICE.write_text("\n".join(lines) + "\n")


def _emit_assets() -> None:
    if shutil.which("verilator") is None:
        return
    init_p = ROOT / "fpga" / "gen" / "p_storage" / "weight_init_p_P8.sv"
    if init_p.is_file():
        return
    subprocess.run(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py")],
        cwd=ROOT,
        check=True,
    )


def _link_slice() -> None:
    link = SIM / "weight_slice2048.hex"
    _ensure_slice()
    if not link.is_file() or link.stat().st_mtime < SLICE.stat().st_mtime:
        if link.is_symlink() or link.is_file():
            link.unlink()
        link.symlink_to(SLICE.resolve())


def _run_tb(
    top: str,
    sv_files: list[Path],
    defs: list[str],
    harness: Path,
) -> None:
    OBJ.mkdir(parents=True, exist_ok=True)
    tag = "_".join(d.replace("-G", "").replace("=", "_") for d in defs if d.startswith("-G"))
    mdir = OBJ / f"{top}_{tag}"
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
        *defs,
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        top,
        *[str(p) for p in sv_files],
        str(harness.resolve()),
    ]
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = mdir / f"V{top}"
    if not built.is_file():
        built = mdir / f"V{top}.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)


def run_read_p(p: int) -> None:
    sv = [SIM / "weight_storage_tb.sv", RTL / "weight_storage_mem_p.sv"]
    _run_tb(
        "weight_storage_tb",
        sv,
        [f"-GP={p}", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"],
        SIM / "weight_storage_harness.cpp",
    )


def run_smoke(p: int, act_w: int, schedule_ip: int, seed: int, n_random: int) -> None:
    sv = [
        SIM / "weight_unit_smoke_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    defs = [
        f"-GP={p}",
        f"-GDEPTH={DEPTH}",
        f"-GADDR_W={ADDR_W}",
        f"-GACT_W={act_w}",
        f"-GSCHEDULE_IP={schedule_ip}",
        f"-GSEED={seed}",
        f"-GN_RANDOM={n_random}",
    ]
    _run_tb("weight_unit_smoke_tb", sv, defs, SIM / "weight_unit_smoke_harness.cpp")


def run_defect_demo() -> None:
    sv = [
        SIM / "weight_unit_defect_tb.sv",
        SIM / "ternary_mac_misaligned.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    _run_tb(
        "weight_unit_defect_tb",
        sv,
        [f"-GP=4", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"],
        SIM / "weight_unit_defect_harness.cpp",
    )


def run_stream_full(p: int, act_w: int, schedule_ip: int, seed: int) -> None:
    sv = [
        SIM / "weight_unit_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    defs = [
        f"-GP={p}",
        f"-GDEPTH={DEPTH}",
        f"-GADDR_W={ADDR_W}",
        f"-GACT_W={act_w}",
        f"-GSCHEDULE_IP={schedule_ip}",
        f"-GN_CONSEC={N_CONSEC_FULL}",
        f"-GN_RANDOM={N_RANDOM_FULL}",
        f"-GSEED={seed}",
    ]
    _run_tb("weight_unit_tb", sv, defs, SIM / "weight_unit_harness.cpp")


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
    _link_slice()
    _emit_assets()
    run_lut_init_roundtrip()
    full = os.environ.get("WEIGHT_STORAGE_FULL", "").lower() in {"1", "true", "yes"}
    n_random = N_RANDOM_FULL if full else N_RANDOM_QUICK

    run_defect_demo()
    for p in P_VALUES:
        run_read_p(p)
    act_values = ACT_VALUES if full else (8,)
    seeds = SEEDS if full else (101,)
    for p in P_VALUES:
        for act_w in act_values:
            for seed in seeds:
                run_smoke(p, act_w, 0, seed, n_random)
                run_smoke(p, act_w, 1, seed, n_random)
        if full:
            for act_w in ACT_VALUES:
                for seed in SEEDS:
                    run_stream_full(p, act_w, 0, seed)
                    run_stream_full(p, act_w, 1, seed)
        print(f"weight storage P={p} ok (simulated)")
    print(f"weight_storage_p all ok (simulated, n_random={n_random})")


if __name__ == "__main__":
    main()