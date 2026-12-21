#!/usr/bin/env python3
"""E04 independent streaming correctness (simulated, Verilator).

Cycle-accurate II=1 scoreboard via `weight_unit_b2b_tb` / `weight_unit_ii1_directed_tb`.
Golden partial products computed in-SV from the same trit image as the DUT.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.test_weight_storage_p import (  # noqa: E402
    ADDR_W,
    DEPTH,
    OBJ,
    RTL,
    SIM,
    _emit_assets,
    _ensure_slice,
    _link_slice,
    _run_tb,
)
from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_FREE,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    STYLE_LUT,
)

E04_P = (4, 8, 16, 32, 64)
E04_SEEDS = (101, 103, 107)
N_TXN_QUICK = 256
N_TXN_FULL = 4096


def _sim_verilator_defines(style: str) -> list[str]:
    """Verilator sim defines: behavioral storage in `weight_storage_mem_p` (no OOC gen netlists)."""
    defs = ["-DWEIGHT_STORAGE_SLICE"]
    if style == STYLE_DIST:
        defs.extend(["-DWEIGHT_STORAGE_USE_WORD_HEX", "-DWEIGHT_STORAGE_LUTRAM_COMB_READ"])
    elif style == STYLE_BRAM:
        defs.extend(["-DWEIGHT_STORAGE_USE_WORD_HEX", "-DWEIGHT_STORAGE_FORCE_BLOCK_RAM"])
    return defs


def _sim_sources(style: str, p: int) -> list[Path]:
    gen = ROOT / "fpga" / "gen" / "p_storage"
    base = [
        SIM / "weight_unit_b2b_tb.sv",
        RTL / "lut6_trit_cell.sv",
        RTL / "ternary_mac_p.sv",
        RTL / "weight_free_read_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "weight_storage_mem_p.sv",
        gen / f"weight_const_fold_P{p}.sv",
    ]
    if style == STYLE_FREE:
        return base
    if style in (STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC, STYLE_DIST, STYLE_BRAM):
        return base
    raise ValueError(style)


def _word_hex_hdr(p: int) -> None:
    gen = ROOT / "fpga" / "gen" / "p_storage"
    (gen / "word_hex.svh").write_text(
        f'`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P{p}.hex"\n'
    )


def run_e04_stream(
    *,
    style: str,
    style_ix: int,
    p: int,
    schedule_ip: int,
    seed: int,
    n_txn: int,
    full: bool,
) -> None:
    gen = ROOT / "fpga" / "gen" / "p_storage"
    if not (gen / f"weight_const_fold_P{p}.sv").is_file():
        subprocess.run(
            [sys.executable, str(ROOT / "fpga/p_storage/emit.py"), "--p", str(p)],
            cwd=ROOT,
            check=True,
        )
    _word_hex_hdr(p)
    sv = _sim_sources(style, p)
    defs = (
        _sim_verilator_defines(style)
        + [
            f"-GP={p}",
            f"-GDEPTH={DEPTH}",
            f"-GADDR_W={ADDR_W}",
            f"-GSTYLE={style_ix}",
            f"-GSCHEDULE_IP={schedule_ip}",
            f"-GSEED={seed}",
            f"-GN_TXN={n_txn}",
            f"-GRUN_PHASE_STALL={1 if full else 0}",
            f"-GRUN_PHASE_RESET={1 if full else 0}",
        ]
    )
    gen = ROOT / "fpga" / "gen" / "p_storage"
    cmd_extra: list[str] = []
    if any("WEIGHT_STORAGE_USE_WORD_HEX" in d for d in defs):
        cmd_extra.append(f"-I{gen}")
    OBJ.mkdir(parents=True, exist_ok=True)
    tag = "_".join(d.replace("-G", "").replace("=", "_") for d in defs if d.startswith("-G"))
    mdir = OBJ / f"e04_{style}_P{p}_{tag}"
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
        *cmd_extra,
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        "weight_unit_b2b_tb",
        *[str(p) for p in sv],
        str(SIM / "weight_unit_b2b_harness.cpp"),
    ]
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = mdir / "Vweight_unit_b2b_tb"
    if not built.is_file():
        built = mdir / "Vweight_unit_b2b_tb.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)


def run_directed_ii1(p: int = 8) -> None:
    sv = [
        SIM / "weight_unit_ii1_directed_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    _run_tb(
        "weight_unit_ii1_directed_tb",
        sv,
        [f"-GP={p}", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"],
        SIM / "weight_unit_ii1_directed_harness.cpp",
    )


def main() -> None:
    if shutil.which("verilator") is None:
        print("skip E04 streaming (no verilator)")
        return
    _ensure_slice()
    _link_slice()
    _emit_assets()
    full = os.environ.get("WEIGHT_STORAGE_FULL", "").lower() in {"1", "true", "yes"}
    n_txn = N_TXN_FULL if full else N_TXN_QUICK
    seeds = E04_SEEDS if full else (101,)

    from fpga.p_storage.emit import OOC_STORAGE_FAMILIES, STYLE_INDEX

    for style in OOC_STORAGE_FAMILIES:
        if style == STYLE_FREE:
            # LFSR storage: PILOT7 mem oracle is wrong; dedicated FREE closure is separate from PILOT7 MAC stream.
            continue
        for p in E04_P:
            for sched in (0, 1):
                for seed in seeds:
                    run_e04_stream(
                        style=style,
                        style_ix=STYLE_INDEX[style],
                        p=p,
                        schedule_ip=sched,
                        seed=seed,
                        n_txn=n_txn,
                        full=full,
                    )
            print(f"E04 simulated ok {style} P={p} n_txn={n_txn}")
    run_directed_ii1(8)
    print("E04 streaming matrix ok (simulated)")


if __name__ == "__main__":
    main()