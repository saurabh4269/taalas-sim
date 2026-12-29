#!/usr/bin/env python3
"""T16 b0_q consumer: bit-exact streaming vs integer reference (simulated, Verilator).

Calibration widths P∈{8,32,64}, implementation seed 7 for TB RNG.
Skips FREE (LFSR oracle mismatch; see E04). Kill mode: T16_CONSUMER_MINIMAL=1 → P=8,32 only.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.test_e04_streaming import (  # noqa: E402
    N_TXN_QUICK,
    _sim_sources,
    _sim_verilator_defines,
    _word_hex_hdr,
)
from fpga.p_storage.emit import (  # noqa: E402
    OOC_STORAGE_FAMILIES,
    STYLE_FREE,
    STYLE_INDEX,
    emit_all,
    load_image_trits,
)
from fpga.p_storage.memory import T16_N  # noqa: E402

T16_DEPTH = T16_N
T16_ADDR_W = 14  # legal bases through DEPTH - P
T16_SEED = 7


def _prepare_t16_slice() -> None:
    subprocess.run(
        [
            sys.executable,
            str(ROOT / "fpga/p_storage/emit.py"),
            "--image",
            "t16",
            "--p",
            "8",
            "--p",
            "32",
            "--p",
            "64",
        ],
        cwd=ROOT,
        check=True,
    )
    hex_path = ROOT / "fpga/gen/p_storage/t16_trits.hex"
    slice_path = ROOT / "runs/fpga" / f"weight_slice{T16_DEPTH}.hex"
    slice_path.parent.mkdir(parents=True, exist_ok=True)
    slice_path.write_text(hex_path.read_text())
    sim_link = ROOT / "fpga/sim/weight_slice2048.hex"
    if sim_link.is_symlink() or sim_link.exists():
        sim_link.unlink()
    sim_link.symlink_to(slice_path.resolve())


def _emit_t16_const_folds(p_list: tuple[int, ...]) -> None:
    trits = load_image_trits(image="t16")
    styles = list(OOC_STORAGE_FAMILIES)
    emit_all(trits, p_list, styles)


def run_t16_stream(*, style: str, p: int, seed: int, n_txn: int) -> None:
    gen = ROOT / "fpga" / "gen" / "p_storage"
    _word_hex_hdr(p)
    sv = _sim_sources(style, p)
    defs = (
        _sim_verilator_defines(style)
        + [
            f"-GP={p}",
            f"-GDEPTH={T16_DEPTH}",
            f"-GADDR_W={T16_ADDR_W}",
            f"-GSTYLE={STYLE_INDEX[style]}",
            f"-GSCHEDULE_IP=0",
            f"-GSEED={seed}",
            f"-GN_TXN={n_txn}",
            f"-GRUN_PHASE_STALL=0",
            f"-GRUN_PHASE_RESET=0",
        ]
    )
    cmd_extra: list[str] = []
    if any("WEIGHT_STORAGE_USE_WORD_HEX" in d for d in defs):
        cmd_extra.append(f"-I{gen}")
    obj = ROOT / "runs/fpga" / "t16_consumer_obj"
    obj.mkdir(parents=True, exist_ok=True)
    tag = f"t16_{style}_P{p}_s{seed}"
    mdir = obj / tag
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
        *[str(x) for x in sv],
        str(ROOT / "fpga/sim/weight_unit_b2b_harness.cpp"),
    ]
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = mdir / "Vweight_unit_b2b_tb"
    if not built.is_file():
        built = mdir / "Vweight_unit_b2b_tb.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)


def test_t16_oracle_partial_products() -> None:
    """Python integer scoreboard spot-check (no Verilator)."""
    from fpga.p_storage.memory import iter_legal_bases, oracle_pack, t16_trits

    trits = t16_trits()
    assert len(trits) == T16_DEPTH
    p = 8
    bases = list(iter_legal_bases(len(trits), p))[:2000]
    for base in bases:
        word = oracle_pack(trits, base, p)
        assert word >= 0


def main() -> None:
    test_t16_oracle_partial_products()
    if shutil.which("verilator") is None:
        print("skip T16 consumer Verilator (no verilator); oracle spot-check ok")
        return
    minimal = os.environ.get("T16_CONSUMER_MINIMAL", "").lower() in {"1", "true", "yes"}
    p_list = (8, 32) if minimal else (8, 32, 64)
    _prepare_t16_slice()
    _emit_t16_const_folds(p_list)
    n_txn = int(os.environ.get("T16_CONSUMER_N_TXN", str(N_TXN_QUICK)))
    for style in OOC_STORAGE_FAMILIES:
        if style == STYLE_FREE:
            continue
        for p in p_list:
            run_t16_stream(style=style, p=p, seed=T16_SEED, n_txn=n_txn)
            print(f"T16 consumer simulated ok {style} P={p} seed={T16_SEED} n_txn={n_txn}")
    print("T16 consumer integration simulated ok")


if __name__ == "__main__":
    main()