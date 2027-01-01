#!/usr/bin/env python3
"""Hard post-synth utilization gates for Vivado OOC (legacy p_storage + matched_v2)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.vivado.parse_reports import VivadoUtilization, parse_utilization  # noqa: E402

# Empty macro shell after missing readmemh (historical P16 cross-check failure mode).
EMPTY_SHELL_MAX_LUT = 8
EMPTY_SHELL_MAX_FF = 16
MIN_SLICE_LUT_NONEMPTY = 32

STORAGE_TO_FAMILY = {
    "BRAM": "bram",
    "LUTRAM": "lutram",
    "LOGIC": "logic",
    "INIT-P": "init_p",
    "INIT-S": "init_s",
}


def is_empty_shell(util: VivadoUtilization) -> bool:
    ram = util.ramb36 + util.ramb18
    dist = util.distributed_ram_cells + util.lut_as_memory
    return (
        util.slice_luts <= EMPTY_SHELL_MAX_LUT
        and util.slice_ff <= EMPTY_SHELL_MAX_FF
        and ram == 0
        and dist == 0
    )


def check_utilization(util: VivadoUtilization, *, family: str) -> list[str]:
    errors: list[str] = []
    fam = family.lower().replace("-", "_")
    if fam == "lutram":
        fam = "lutram"
    if is_empty_shell(util):
        errors.append(
            f"empty_shell: slice_lut={util.slice_luts} ff={util.slice_ff} "
            f"(expected real weight datapath)"
        )
        return errors
    if util.slice_luts < MIN_SLICE_LUT_NONEMPTY:
        errors.append(f"lut_floor: slice_lut={util.slice_luts} < {MIN_SLICE_LUT_NONEMPTY}")
    if fam == "bram" and (util.ramb36 + util.ramb18) < 1:
        errors.append(
            f"bram_primitive: RAMB36+RAMB18=0 (slice_lut={util.slice_luts})"
        )
    if fam == "lutram":
        dist = util.distributed_ram_cells + util.lut_as_memory
        if dist < 1:
            errors.append(f"lutram_primitive: distributed/LUT-as-mem=0 (slice_lut={util.slice_luts})")
    return errors


def load_legacy_manifest(manifest_path: Path) -> tuple[str, int]:
    doc = json.loads(manifest_path.read_text())
    storage = str(doc.get("storage_realization") or doc.get("emit_style") or "")
    p = int(doc.get("read_parallelism_p") or doc.get("p") or 0)
    fam = STORAGE_TO_FAMILY.get(storage.upper(), storage.lower())
    return fam, p


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--synth-util", type=Path, required=True)
    ap.add_argument("--family", help="matched_v2 family (bram, lutram, logic, init_p, init_s)")
    ap.add_argument("--legacy-manifest", type=Path, help="p_storage OOC manifest JSON")
    args = ap.parse_args()

    util = parse_utilization(args.synth_util)
    if args.legacy_manifest:
        fam, _p = load_legacy_manifest(args.legacy_manifest)
    elif args.family:
        fam = args.family
    else:
        raise SystemExit("need --family or --legacy-manifest")

    errors = check_utilization(util, family=fam)
    out: dict[str, Any] = {
        "ok": not errors,
        "family": fam,
        "slice_lutx": util.slice_luts,
        "ff": util.slice_ff,
        "ramb36": util.ramb36,
        "ramb18": util.ramb18,
        "lut_as_memory": util.lut_as_memory,
        "distributed_ram_cells": util.distributed_ram_cells,
        "empty_shell": is_empty_shell(util),
        "errors": errors,
    }
    print(json.dumps(out, indent=2))
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()