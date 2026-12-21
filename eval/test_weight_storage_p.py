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
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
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
P_UNALIGNED = (8, 32, 128)  # Brief E family U
T16_DEPTH = 2048


def _ensure_slice() -> None:
    if SLICE.is_file():
        return
    SLICE.parent.mkdir(parents=True, exist_ok=True)
    pilot7 = ROOT / "fpga" / "gen" / "p_storage" / "pilot7_trits.hex"
    if pilot7.is_file():
        SLICE.write_text(pilot7.read_text())
        return
    if not WEIGHTS.is_file():
        subprocess.run(
            [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--p", "8"],
            cwd=ROOT,
            check=True,
        )
        if pilot7.is_file():
            SLICE.write_text(pilot7.read_text())
            return
        raise SystemExit("missing weights slice; run fpga/gen_model.py or emit.py")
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


def run_unit_static_check() -> None:
    script = ROOT / "fpga" / "p_storage" / "check_weight_unit_p.sh"
    if not script.is_file() or shutil.which("verilator") is None:
        return
    subprocess.run(["bash", str(script)], cwd=ROOT, check=True)


def run_b2b_burst(*, n_txn: int = 256) -> None:
    sv = [
        SIM / "weight_unit_b2b_tb.sv",
        RTL / "weight_storage_mem_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "ternary_mac_p.sv",
    ]
    _run_tb(
        "weight_unit_b2b_tb",
        sv,
        [
            f"-GP=8",
            f"-GDEPTH={DEPTH}",
            f"-GADDR_W={ADDR_W}",
            f"-GN_TXN={n_txn}",
        ],
        SIM / "weight_unit_b2b_harness.cpp",
    )


def _matched_family_build(style: str, style_ix: int, p: int = 8) -> None:
    from fpga.p_storage.emit import (
        STYLE_BRAM,
        STYLE_DIST,
        STYLE_INIT_P,
        STYLE_INIT_S,
        STYLE_LOGIC,
        ooc_verilator_defines,
    )

    gen = ROOT / "fpga" / "gen" / "p_storage"
    hdr = gen / "word_hex.svh"
    hdr.write_text(
        f'`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P{p}.hex"\n'
    )
    defs = ooc_verilator_defines(style) + [f"-GSTYLE={style_ix}", f"-GP={p}"]
    extras: list[Path] = [gen / f"weight_const_fold_P{p}.sv"]
    if style in (STYLE_INIT_P,):
        extras += [gen / f"weight_init_p_P{p}.sv", gen / f"weight_lut_read_P{p}.sv"]
    elif style == STYLE_INIT_S:
        extras += [gen / f"weight_init_s_P{p}.sv", gen / f"weight_init_s_read_P{p}.sv"]
    elif style == STYLE_LOGIC:
        extras += [gen / f"weight_logic_inferred_P{p}.sv", gen / f"weight_logic_trit_read_P{p}.sv"]
    elif style in (STYLE_DIST, STYLE_BRAM):
        pass
    else:
        raise ValueError(f"unexpected matched style {style!r}")
    sv = [
        SIM / "weight_unit_matched_families_tb.sv",
        RTL / "lut6_trit_cell.sv",
        RTL / "ternary_mac_p.sv",
        RTL / "weight_free_read_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "weight_storage_mem_p.sv",
        *extras,
    ]
    top = "weight_unit_matched_families_tb"
    mdir = OBJ / f"matched_{style}_P{p}"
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
    ]
    if "-DWEIGHT_STORAGE_USE_WORD_HEX" in defs:
        cmd.append(f"-I{gen}")
    cmd.extend(str(p) for p in sv)
    cmd.append(str(SIM / "weight_unit_matched_harness.cpp"))
    subprocess.run(cmd, cwd=ROOT, check=True)
    built = mdir / f"V{top}"
    if not built.is_file():
        built = mdir / f"V{top}.exe"
    subprocess.run([str(built)], cwd=ROOT, check=True)


def run_matched_ooc_equivalence_p8() -> None:
    """All five PILOT7 weight-bearing families bit-match at every legal P=8 base."""
    from fpga.p_storage.emit import STYLE_BRAM, STYLE_DIST, STYLE_INDEX, STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC

    if not (ROOT / "fpga" / "gen" / "p_storage" / "pilot7_trits.hex").is_file():
        subprocess.run(
            [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--p", "8"],
            cwd=ROOT,
            check=True,
        )
    families = (
        (STYLE_INIT_P, STYLE_INDEX[STYLE_INIT_P]),
        (STYLE_INIT_S, STYLE_INDEX[STYLE_INIT_S]),
        (STYLE_LOGIC, STYLE_INDEX[STYLE_LOGIC]),
        (STYLE_DIST, STYLE_INDEX[STYLE_DIST]),
        (STYLE_BRAM, STYLE_INDEX[STYLE_BRAM]),
    )
    for name, ix in families:
        _matched_family_build(name, ix, 8)
        print(f"matched OOC equivalence simulated {name} P=8 ok")


def run_free_nonzero_p8() -> None:
    sv = [
        SIM / "weight_unit_free_nonzero_tb.sv",
        RTL / "ternary_mac_p.sv",
        RTL / "weight_free_read_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    _run_tb(
        "weight_unit_free_nonzero_tb",
        sv,
        ["-GP=8", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"],
        SIM / "weight_unit_free_harness.cpp",
    )


def lint_ooc_families(p: int = 8) -> None:
    from fpga.p_storage.emit import OOC_STORAGE_FAMILIES, ooc_verilator_defines, ooc_verilator_sources

    gen = ROOT / "fpga" / "gen" / "p_storage"
    hdr = gen / "word_hex.svh"
    hdr.write_text(
        f'`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P{p}.hex"\n'
    )
    OBJ.mkdir(parents=True, exist_ok=True)
    for style in OOC_STORAGE_FAMILIES:
        top = f"p_storage_{style}_P{p}"
        defs = ooc_verilator_defines(style)
        sv_files = ooc_verilator_sources(style, p)
        mdir = OBJ / f"lint_{style}_P{p}"
        cmd = [
            "verilator",
            "--lint-only",
            "-Wno-fatal",
            "-Wno-WIDTHEXPAND",
            "-Wno-WIDTHTRUNC",
            *defs,
            "-Mdir",
            str(mdir),
            "--top-module",
            top,
        ]
        if "-DWEIGHT_STORAGE_USE_WORD_HEX" in defs:
            cmd.append(f"-I{gen}")
        cmd.extend(str(pth) for pth in sv_files)
        subprocess.run(cmd, cwd=ROOT, check=True)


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


def run_unaligned_p(p: int) -> None:
    sv = [
        SIM / "weight_storage_unaligned_tb.sv",
        RTL / "weight_storage_unaligned.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    _run_tb(
        "weight_storage_unaligned_tb",
        sv,
        [f"-GP={p}", f"-GDEPTH={DEPTH}", f"-GADDR_W={ADDR_W}"],
        SIM / "weight_storage_unaligned_harness.cpp",
    )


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
        from fpga.p_storage.memory import PILOT7_N, PILOT7_P, pilot7_digest, pilot7_plan

        plan = pilot7_plan()
        self.assertEqual(plan["n_trits"], PILOT7_N)
        self.assertEqual(plan["p"], PILOT7_P)
        self.assertEqual(plan["n_words"], 256)
        self.assertEqual(plan["word_width_bits"], 16)
        self.assertEqual(plan["sha256"], pilot7_digest())
        self.assertEqual(plan["generation_seed"], 7)


def main() -> None:
    py_result = unittest.TextTestRunner(verbosity=2).run(
        unittest.defaultTestLoader.loadTestsFromTestCase(MemoryPyTests)
    )
    if not py_result.wasSuccessful():
        raise SystemExit(1)
    if shutil.which("verilator") is None:
        print("skip weight_storage verilator (no verilator); python packing tests ok")
        return
    _link_slice()
    _emit_assets()
    run_lut_init_roundtrip()
    full = os.environ.get("WEIGHT_STORAGE_FULL", "").lower() in {"1", "true", "yes"}
    n_random = N_RANDOM_FULL if full else N_RANDOM_QUICK

    run_defect_demo()
    run_unit_static_check()
    run_b2b_burst(n_txn=N_RANDOM_FULL if full else 256)
    run_matched_ooc_equivalence_p8()
    run_free_nonzero_p8()
    lint_ooc_families(8)
    for p in P_VALUES:
        run_read_p(p)
    for p in P_UNALIGNED:
        run_unaligned_p(p)
        print(f"unaligned storage simulated P={p} ok")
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