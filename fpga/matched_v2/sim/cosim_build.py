#!/usr/bin/env python3
"""Build cosim_cli Verilator binary for one (P, family, ADDR_W, DEPTH_WORDS)."""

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
OBJ = ROOT / "runs" / "matched_v2_cosim"
WP02_MATRIX_SHA = os.environ.get("WP02_MATRIX_SHA", "HEAD")

FAMILY_IX = {"lutram": 0, "bram": 1, "init_p": 2, "init_s": 3, "logic": 4}


def build(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    addr_w: int | None = None,
    depth_words: int | None = None,
) -> Path:
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    depth_words = depth_words or int(meta["depth_words"])
    addr_w = addr_w or int(meta["addr_w"])
    rtl, shared = resolve_rtl_dirs(WP02_MATRIX_SHA)
    tag = f"P{p}_{family}_aw{addr_w}_d{depth_words}"
    if family in ("bram", "lutram"):
        cid = hashlib.sha256(str(cell_dir.resolve()).encode()).hexdigest()[:12]
        mdir = OBJ / f"{tag}_{cid}"
    else:
        mdir = OBJ / tag
    defs = ["-DMATCHED_V2_SIM", "-DMATCHED_V2_USE_LOGIC_ROM"]
    inc_dirs: list[str] = []
    if family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
        inc_dirs.append(f"-I{cell_dir.resolve()}")
    sv = [
        SIM / "matched_cosim_top.sv",
        rtl / "matched_weight_unit.sv",
        rtl / "matched_weight_storage.sv",
        shared / "lut6_trit_cell.sv",
        shared / "ternary_mac_p.sv",
    ]
    if family == "init_p":
        sv.append(cell_dir / f"weight_init_p_P{p}.sv")
    elif family == "init_s":
        sv.append(cell_dir / f"weight_init_s_P{p}.sv")
    elif family == "logic":
        sv.append(cell_dir / f"weight_logic_inferred_P{p}.sv")
    cmd = [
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
        f"-GP={p}",
        f"-GFAMILY={FAMILY_IX[family]}",
        f"-GDEPTH_WORDS={depth_words}",
        f"-GADDR_W={addr_w}",
        f"-GN_TRITS={meta['n_trits']}",
        "-CFLAGS",
        f"-std=c++17 -DMATCHED_COSIM_P={p}",
        "-Mdir",
        str(mdir),
        "--top-module",
        "matched_cosim_top",
        *[f"-I{d}" for d in inc_dirs],
        *[str(Path(x).resolve()) for x in sv],
        str((SIM / "cosim_cli.cpp").resolve()),
    ]
    mdir.mkdir(parents=True, exist_ok=True)
    subprocess.run(cmd, cwd=ROOT, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
    exe = mdir / "Vmatched_cosim_top"
    if not exe.is_file():
        raise SystemExit(f"cosim build missing {exe}")
    return exe


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--cell-dir", type=Path, required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    args = ap.parse_args()
    if shutil.which("verilator") is None:
        print("verilator missing", file=sys.stderr)
        return 77
    exe = build(cell_dir=args.cell_dir.resolve(), family=args.family, p=args.p)
    print(exe)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())