#!/usr/bin/env python3
"""Verilator functional checks for P-wide weight storage (evidence: simulated)."""

from __future__ import annotations

import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))
SIM = ROOT / "fpga" / "sim"
RTL = ROOT / "fpga" / "rtl"
WEIGHTS = ROOT / "fpga" / "gen" / "weights.hex"
SLICE = ROOT / "runs" / "fpga" / "weight_slice2048.hex"
OBJ = ROOT / "runs" / "fpga" / "weight_storage_p_obj"
DEPTH = 2048
ADDR_W = 11
P_ALIGNED = (1, 2, 4, 8, 16, 32, 64, 128)
P_UNIT = (1, 8, 32, 64, 128)
P_UNALIGNED = (8, 32, 128)
T16_DEPTH = 2048


def _synthetic_trit_lines(n: int) -> list[str]:
    return [f"{((i * 7 + (i // 5)) % 3):X}" for i in range(n)]


def _ensure_slice() -> None:
    SLICE.parent.mkdir(parents=True, exist_ok=True)
    WEIGHTS.parent.mkdir(parents=True, exist_ok=True)
    if not WEIGHTS.is_file():
        WEIGHTS.write_text("\n".join(_synthetic_trit_lines(655360)) + "\n")
    if not SLICE.is_file() or SLICE.stat().st_mtime < WEIGHTS.stat().st_mtime:
        lines = WEIGHTS.read_text().splitlines()[:DEPTH]
        if len(lines) < DEPTH:
            lines = _synthetic_trit_lines(DEPTH)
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
        *[str(pth) for pth in sv_files],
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
    extra = ["-DWEIGHT_STORAGE_LUTRAM_COMB_READ"] if p > 1 else []
    _run_tb("weight_storage_tb", sv, p, SIM / "weight_storage_harness.cpp", extra)


def run_unaligned_p(p: int) -> None:
    sv = [
        SIM / "weight_storage_unaligned_tb.sv",
        RTL / "weight_storage_unaligned.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    _run_tb("weight_storage_unaligned_tb", sv, p, SIM / "weight_storage_unaligned_harness.cpp")


def run_unit_p(p: int) -> None:
    sv = [
        SIM / "weight_unit_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    extra = ["-DWEIGHT_STORAGE_LUTRAM_COMB_READ"]
    _run_tb("weight_unit_tb", sv, p, SIM / "weight_unit_harness.cpp", extra)


def run_lut_init_roundtrip() -> None:
    macro = ROOT / "fpga" / "gen" / "p_storage" / "weight_lut_macro0.sv"
    if not macro.is_file():
        raise SystemExit("missing generated LUT macro; run emit.py")
    text = macro.read_text()
    if "lut6_trit_cell" not in text or "weight_lut_macro_0" not in text:
        raise SystemExit("LUT macro file malformed")
    if text.count("lut6_trit_cell") != 64:
        raise SystemExit(f"expected 64 lut cells, got {text.count('lut6_trit_cell')}")


class MemoryPyTests(unittest.TestCase):
    def test_t16_packing_no_padding_word(self) -> None:
        from fpga.p_storage.memory import emit_aligned_word_hex, pack_trits_to_words

        _ensure_slice()
        trits = [int(x, 16) for x in SLICE.read_text().splitlines()[:T16_DEPTH]]
        for p in (8, 32, 128):
            words = pack_trits_to_words(trits, p)
            self.assertEqual(len(words), T16_DEPTH // p)
            tmp = ROOT / "runs" / "fpga" / f"pack_test_P{p}.hex"
            meta = emit_aligned_word_hex(trits, p, tmp)
            lines = tmp.read_text().splitlines()
            self.assertEqual(len(lines), meta["n_words"])
            self.assertEqual(meta["divisible_image"], True)

    def test_oracle_matches_shift(self) -> None:
        from fpga.p_storage.memory import iter_legal_bases, oracle_pack, oracle_shift_pack

        _ensure_slice()
        trits = [int(x, 16) for x in SLICE.read_text().splitlines()[:T16_DEPTH]]
        p = 8
        for base in list(iter_legal_bases(len(trits), p))[:500]:
            self.assertEqual(oracle_pack(trits, base, p), oracle_shift_pack(trits, base, p))

    def test_pilot7_plan(self) -> None:
        from fpga.p_storage.memory import PILOT7_N, PILOT7_P, pilot7_plan

        plan = pilot7_plan()
        self.assertEqual(plan["n_trits"], PILOT7_N)
        self.assertEqual(plan["p"], PILOT7_P)
        self.assertEqual(plan["n_words"], 256)
        self.assertEqual(plan["word_width_bits"], 16)


def main() -> None:
    runner = unittest.TextTestRunner(verbosity=2)
    py_result = runner.run(unittest.defaultTestLoader.loadTestsFromTestCase(MemoryPyTests))
    if not py_result.wasSuccessful():
        raise SystemExit(1)
    if shutil.which("verilator") is None:
        print("skip weight_storage verilator (no verilator); python packing tests ok")
        return
    _ensure_slice()
    _link_slice()
    _emit_assets()
    run_lut_init_roundtrip()
    for p in P_ALIGNED:
        run_read_p(p)
        print(f"aligned storage simulated P={p} ok")
    for p in P_UNALIGNED:
        run_unaligned_p(p)
        print(f"unaligned storage simulated P={p} ok")
    for p in P_UNIT:
        run_unit_p(p)
        print(f"weight unit simulated P={p} ok")
    print("weight_storage_p all ok (simulated)")


if __name__ == "__main__":
    main()