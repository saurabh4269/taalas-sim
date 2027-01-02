#!/usr/bin/env python3
"""Build and run matched_unit_tb against a generated cell directory (simulated)."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))
from eval.matched_v2.qualification.wp02_worktree import resolve_rtl_dirs  # noqa: E402

SIM = ROOT / "fpga" / "matched_v2" / "sim"
OBJ = ROOT / "runs" / "matched_v2_sim"
WP02_MATRIX_SHA = os.environ.get("WP02_MATRIX_SHA", "HEAD")

FAMILY_IX = {
    "lutram": 0,
    "bram": 1,
    "init_p": 2,
    "init_s": 3,
    "logic": 4,
}
RSP_LAT_BY_FAMILY = {
    "lutram": 12,
    "bram": 12,
    "init_p": 12,
    "init_s": 12,
    "logic": 12,
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--cell-dir", type=Path, required=True)
    ap.add_argument("--family", required=True, choices=list(FAMILY_IX))
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument(
        "--smoke",
        action="store_true",
        help="Run 32 fixed vectors (MATCHED_V2_UNIT_SMOKE) instead of exhaustive DEPTH_WORDS",
    )
    args = ap.parse_args()

    if shutil.which("verilator") is None:
        print("verilator not found", file=sys.stderr)
        return 77
    OBJ.mkdir(parents=True, exist_ok=True)

    cell = args.cell_dir.resolve()
    meta = json.loads((cell / "cell_meta.json").read_text())
    depth_words = int(meta["depth_words"])
    addr_w = int(meta["addr_w"])
    n_trits = int(meta["n_trits"])

    rtl, shared = resolve_rtl_dirs(WP02_MATRIX_SHA)
    tag = f"P{args.p}_{args.family}" + ("_smoke" if args.smoke else "")
    cid = hashlib.sha256(str(cell.resolve()).encode()).hexdigest()[:12]
    mdir = OBJ / f"{tag}_{cid}"
    defs = ["-DMATCHED_V2_SIM", "-DMATCHED_V2_USE_LOGIC_ROM"]
    inc_dirs: list[str] = []
    if args.family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
        wh = cell / "word_hex.svh"
        if not wh.is_file():
            hex_path = cell / "weight_words.hex"
            wh.write_text(
                f'`define MATCHED_V2_WORD_HEX "{hex_path.resolve()}"\n',
                encoding="utf-8",
            )
        inc_dirs.append(f"-I{cell}")
    if args.smoke:
        defs.append("-DMATCHED_V2_UNIT_SMOKE")
    # Simulation uses behavioral lut6_trit_cell / lut6_bit_plane, not Xilinx LUT6_2 cells.

    sv_files = [
        SIM / "matched_unit_tb.sv",
        rtl / "matched_weight_unit.sv",
        rtl / "matched_weight_storage.sv",
        shared / "lut6_trit_cell.sv",
        shared / "ternary_mac_p.sv",
    ]
    if args.family == "init_p":
        sv_files.append(cell / f"weight_init_p_P{args.p}.sv")
    elif args.family == "init_s":
        sv_files.append(cell / f"weight_init_s_P{args.p}.sv")
    elif args.family == "logic":
        sv_files.append(cell / f"weight_logic_inferred_P{args.p}.sv")

    verilator = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-WIDTHEXPAND",
        "-Wno-WIDTHTRUNC",
        *inc_dirs,
        *defs,
        f"-GP={args.p}",
        f"-GFAMILY={FAMILY_IX[args.family]}",
        f"-GDEPTH_WORDS={depth_words}",
        f"-GADDR_W={addr_w}",
        f"-GN_TRITS={n_trits}",
        f"-GRSP_LAT={RSP_LAT_BY_FAMILY[args.family]}",
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        "matched_unit_tb",
        *[str(p) for p in sv_files],
        str(SIM / "matched_unit_harness.cpp"),
    ]

    if mdir.is_dir():
        shutil.rmtree(mdir)
    subprocess.run(verilator, cwd=ROOT, check=True)
    built = mdir / "Vmatched_unit_tb"
    subprocess.run([str(built)], cwd=cell, check=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())