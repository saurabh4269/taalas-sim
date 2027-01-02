#!/usr/bin/env python3
"""Validate T16 geometry_reuse_corrected reference receipts on XC7A100T."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.toolchain_parity import validate_target_toolchain_parity

STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}
SEEDS = (7, 13, 29)
PS = (8, 64)
FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")


def receipt_path(runs_root: Path, p: int, seed: int, family: str) -> Path:
    style = STYLE_MAP[family]
    return (
        runs_root
        / "T16"
        / f"P{p}"
        / f"s{seed}"
        / "T16"
        / f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"
    )


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--runs-root",
        type=Path,
        default=ROOT / "results/matched_v2/device_replication/t16_reference",
    )
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    runs_root = args.runs_root.resolve()
    out = args.out or runs_root / "bound_receipt_validation.json"

    failed = 0
    validation_cells = []
    for seed in SEEDS:
        for p in PS:
            for family in FAMILIES:
                rp = receipt_path(runs_root, p, seed, family)
                cell_id = f"T16 {family} P{p} s{seed}"
                rec_val = {"cell": cell_id, "receipt_path": str(rp)}
                issues: list[str] = []
                if not rp.is_file():
                    issues.append("missing receipt")
                else:
                    doc = json.loads(rp.read_text())
                    if doc.get("device") != "xc7a100t-csg324-1":
                        issues.append(f"device={doc.get('device')!r}")
                    if doc.get("image_id") != "T16":
                        issues.append(f"image_id={doc.get('image_id')!r}")
                    issues.extend(validate_bound_core_receipt(doc))
                    tool_dir = rp.parent
                    issues.extend(validate_target_toolchain_parity(doc, attempt_dir=tool_dir, receipt_path=rp))
                rec_val["ok"] = not issues
                rec_val["issues"] = issues
                validation_cells.append(rec_val)
                if issues:
                    failed += 1

    total = len(SEEDS) * len(PS) * len(FAMILIES)
    report = {
        "validated": total - failed,
        "failed": failed,
        "total": total,
        "runs_root": str(runs_root.relative_to(ROOT)),
        "cells": validation_cells,
    }
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"validated": report["validated"], "failed": failed, "total": total}))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())