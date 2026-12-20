#!/usr/bin/env python3
"""Verilator: proj_op_engine P in {1,8,16,32} vs software OP reference (simulated)."""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.proj_op_reference import op_int32_accumulate, projection_mbase, load_weight_mem
from fpga.fixed import quant
from model.reference import TinyModel

SIM = ROOT / "fpga" / "sim"
RTL = ROOT / "fpga" / "rtl"
GEN = ROOT / "fpga" / "gen"
OBJ = ROOT / "runs" / "fpga" / "proj_op_sim_obj"


def _have_verilator() -> bool:
    from shutil import which

    return which("verilator") is not None


def _verilator(p: int, n_in: int, n_out: int, gc8: int, mbase: int, qv: list[int]) -> list[int]:
    OBJ.mkdir(parents=True, exist_ok=True)
    mdir = OBJ / f"P{p}_{n_in}x{n_out}"
    binary = mdir / "proj_op_sim"
    defs = [
        f"-GP={p}",
        f"-GN_IN={n_in}",
        f"-GN_OUT={n_out}",
        f"-GMAX_IO={max(n_in, n_out)}",
    ]
    srcs = [
        RTL / "proj_layer_store.sv",
        RTL / "proj_op_engine.sv",
        RTL / "weight_rom_mem.sv",  # weight_rom for P==1 serial read
        RTL / "weight_storage_mem_p.sv",
        SIM / "proj_op_tb.sv",
        SIM / "proj_op_harness.cpp",
    ]
    if not binary.is_file():
        cmd = [
            "verilator",
            "--cc",
            "--exe",
            "--build",
            "--timing",
            "-O3",
            "--x-assign",
            "fast",
            "-Wno-fatal",
            "-Wno-BLKLOOPINIT",
            "-Wno-MULTIDRIVEN",
            "-Wno-WIDTHEXPAND",
            "-Wno-WIDTHTRUNC",
            "--build-jobs",
            "4",
            "--top-module",
            "proj_op_tb",
            "-o",
            "proj_op_sim",
            "--Mdir",
            str(mdir),
            "+incdir+"
            + str(RTL),
            "+incdir+"
            + str(GEN),
            *defs,
            *(str(s) for s in srcs),
            "-CFLAGS",
            "-O3",
        ]
        subprocess.check_call(cmd)

    qfile = mdir / "qmem.hex"
    qfile.write_text("\n".join(f"{(x & 0xFF):02x}" for x in qv[:n_in]) + "\n")
    proc = subprocess.run(
        [
            str(binary),
            f"+qfile={qfile}",
            f"+MBASE={mbase}",
            f"+GC8={gc8}",
        ],
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        raise SystemExit(proc.stdout + proc.stderr)
    accs = []
    for ln in proc.stdout.splitlines():
        m = re.match(r"ACC (\d+) (-?\d+)", ln)
        if m:
            accs.append(int(m.group(2)))
    if len(accs) != n_out:
        raise SystemExit(f"expected {n_out} acc lines, got {len(accs)}")
    return accs


def test_basis_vector_row_alignment_p8() -> None:
    """Catch 1-cycle trit skew: input rows 0, 1, and last at P=8, every acc bit-exact."""
    if not _have_verilator():
        print(
            "test_basis_vector_row_alignment_p8 skip: verilator not installed "
            "(simulated path unverified here)"
        )
        return
    if not (GEN / "weights_init.svh").is_file():
        subprocess.check_call([sys.executable, str(ROOT / "fpga" / "gen_model.py")], cwd=ROOT)
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    wmem = load_weight_mem(model)
    # down: n_in=256 with P=8 runs multiple output groups; row 1 catches i vs i-1 trit skew.
    layer, suffix, n_in, n_out, gc8 = 0, "down", 256, 128, False
    mbase = projection_mbase(layer, 6)
    p = 8
    assert n_out % p == 0
    row_idxs = (0, 1, n_in - 1)
    watch_out = (0, 1, n_out - 1)
    for i_row in row_idxs:
        qv = [0] * n_in
        qv[i_row] = 127
        expect = op_int32_accumulate(wmem, mbase, gc8, n_in, n_out, qv, p)
        got = _verilator(p, n_in, n_out, int(gc8), mbase, qv)
        if got != expect:
            for j in watch_out:
                if got[j] != expect[j]:
                    raise AssertionError(
                        f"basis P={p} input_row={i_row} output_col={j} "
                        f"rtl={got[j]} expect={expect[j]}"
                    )
            raise AssertionError(
                f"basis P={p} input_row={i_row} "
                f"first mismatch col={next(k for k,(a,b) in enumerate(zip(got,expect)) if a!=b)}"
            )


def test_verilator_shapes() -> None:
    if not _have_verilator():
        print("test_proj_op_sim skip: verilator not installed (simulated path unverified here)")
        return
    if not (GEN / "weights_init.svh").is_file():
        subprocess.check_call([sys.executable, str(ROOT / "fpga" / "gen_model.py")], cwd=ROOT)
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    wmem = load_weight_mem(model)
    shapes = [
        (0, "q", 128, 128, False),
        (0, "gate", 128, 256, True),
        (0, "down", 256, 128, False),
    ]
    for layer, suffix, n_in, n_out, gc8 in shapes:
        x = [((i % 127) or 1) for i in range(n_in)]
        qv, _ = quant(x)
        which = {"q": 0, "k": 1, "v": 2, "o": 3, "gate": 4, "up": 5, "down": 6}[suffix]
        mbase = projection_mbase(layer, which)
        expect = op_int32_accumulate(wmem, mbase, gc8, n_in, n_out, qv, 1)
        for p in (1, 8, 16, 32):
            expect_p = op_int32_accumulate(wmem, mbase, gc8, n_in, n_out, qv, p)
            assert expect_p == expect
            got = _verilator(p, n_in, n_out, int(gc8), mbase, qv)
            if got != expect:
                raise AssertionError(f"sim mismatch {suffix} P={p}")


def main() -> None:
    test_basis_vector_row_alignment_p8()
    test_verilator_shapes()
    print("test_proj_op_sim ok (simulated)")


if __name__ == "__main__":
    main()