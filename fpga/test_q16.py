#!/usr/bin/env python3
"""Verilator check of q16_unit against fpga.fixed."""

from __future__ import annotations

import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import dequant, div_round, isqrt_bits, mul, rsqrt_q32, shr

HERE = Path(__file__).resolve().parent
OBJ = ROOT / "runs" / "fpga" / "q16_obj"
BIN = OBJ / "q16_sim"


def build() -> None:
    OBJ.mkdir(parents=True, exist_ok=True)
    srcs = [
        HERE / "rtl" / "q16_div.sv",
        HERE / "rtl" / "q16_sqrt.sv",
        HERE / "rtl" / "q16_unit.sv",
        HERE / "sim" / "q16_harness.cpp",
    ]
    if BIN.is_file() and all(BIN.stat().st_mtime >= s.stat().st_mtime for s in srcs):
        return
    cmd = [
        "verilator", "--cc", "--exe", "--build",
        "-O3", "--x-assign", "fast", "--x-initial", "fast",
        "-Wno-fatal", "-Wno-WIDTHEXPAND", "-Wno-WIDTHTRUNC",
        "--build-jobs", "4",
        "--top-module", "q16_unit",
        "-o", "q16_sim",
        "--Mdir", str(OBJ),
        "+incdir+" + str(HERE / "rtl"),
        str(HERE / "rtl" / "q16_div.sv"),
        str(HERE / "rtl" / "q16_sqrt.sv"),
        str(HERE / "rtl" / "q16_unit.sv"),
        str(HERE / "sim" / "q16_harness.cpp"),
        "-CFLAGS", "-O3",
    ]
    subprocess.check_call(cmd)


def run(lines: list[str]) -> list[str]:
    proc = subprocess.run([str(BIN)], input="\n".join(lines) + "\n", text=True, capture_output=True, check=True)
    if proc.stderr:
        sys.stderr.write(proc.stderr)
    return [ln for ln in proc.stdout.splitlines() if ln and ln != "BYE"]


def main() -> None:
    build()
    rng = random.Random(1)
    cmds = []
    expect = []
    samples = [0, 1, -1, 65536, -65536, 127, -127, 3_000_000, -3_000_000, 2**31 - 1, -(2**31)]
    for a in samples:
        for b in (1, -1, 65536, -32768, 127, 3600, -3600):
            prod = mul(a, b)
            if -2**31 <= prod < 2**31:
                cmds.append(f"MUL {a} {b}")
                expect.append(str(prod))
            cmds.append(f"DIV {a * b} {b if b else 1}")
            expect.append(str(div_round(a * b, b if b else 1)))
    for acc, ws, am in (
        (0, 3600, 1000),
        (32512, 3612, 3_020_645),
        (-32512, 3612, 3_020_645),
        (100, -200, 50),
        (1, 1, 1),
        (-1, 65536, 65536),
    ):
        py_deq = dequant([acc], ws, am)[0]
        if -2**31 <= py_deq < 2**31:
            cmds.append(f"DEQ {acc} {ws} {am}")
            expect.append(str(py_deq))
    for v, am in ((0, 0), (100, 100), (-50, 100), (127, 127), (-128, 127), (5000, 100), (-5000, 100)):
        cmds.append(f"QUANT {v} {am}")
        from fpga.fixed import div_round as dr
        if am == 0:
            got = 0
        else:
            got = dr(v * 127, am)
            got = max(-127, min(127, got))
        expect.append(str(got))
    # inv is signed 32. Variance below the model's EPS can make 2^32/s2 overflow it.
    def rsq_line(n: int) -> None:
        inv = rsqrt_q32(n)
        if not (-(2**31) <= inv < 2**31):
            return
        root = isqrt_bits(max(n, 1)) or 1
        cmds.append(f"RSQ {n}")
        expect.append(f"{inv} {root}")

    for n in (0, 1, 2, 10, 42950, 2**40, 2**50 + 123, 8 * 10**12, 2**60 + 7):
        rsq_line(n)
    for _ in range(40):
        rsq_line(rng.randrange(1, 2**54))
        a = rng.randint(-(2**30), 2**30)
        b = rng.choice([1, -1, 3, 127, -127, 65536, -65536, 2**20])
        prod = mul(a, b)
        if -(2**31) <= prod < 2**31:
            cmds.append(f"MUL {a} {b}")
            expect.append(str(prod))
        if b != 0:
            cmds.append(f"DIV {a} {b}")
            expect.append(str(div_round(a, b)))
    cmds.append("QUIT")
    got = run(cmds)
    if len(got) != len(expect):
        raise SystemExit(f"length {len(got)} != {len(expect)}")
    bad = 0
    for i, (g, e) in enumerate(zip(got, expect)):
        if g != e:
            bad += 1
            if bad < 12:
                print("mismatch", cmds[i], "rtl", g, "py", e)
    if bad:
        raise SystemExit(f"{bad} mismatches")
    # shr spot check via mul identity
    if shr(1 << 32) != 65536:
        raise SystemExit("python shr drifted")
    print(f"q16 ok ({len(expect)} vectors)")


if __name__ == "__main__":
    main()
