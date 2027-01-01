#!/usr/bin/env python3
"""Summarize bound rerun for the 23 non-T16-P8/P64 matched_v2_accepted LOGIC cells."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

sys.path.insert(0, str(ROOT / "scripts"))
from publish_bound_core_receipt import flat_path_for

CELLS: list[dict] = []
for image in ("PR16",):
    for p in (8, 32, 64):
        for seed in (7, 13, 29):
            CELLS.append(
                {
                    "kind": "core",
                    "image": image,
                    "p": p,
                    "seed": seed,
                    "attempt_id": f"bound_{image.lower()}_p{p}_s{seed}",
                }
            )
for seed in (7, 13, 29):
    CELLS.append(
        {
            "kind": "core",
            "image": "T16",
            "p": 32,
            "seed": seed,
            "attempt_id": f"bound_t16_p32_s{seed}",
        }
    )
for seed in (1, 2, 3, 5, 7, 11, 13, 17, 23, 29):
    CELLS.append(
        {
            "kind": "wp08",
            "image": "T16",
            "p": 16,
            "seed": seed,
            "attempt_id": f"bound_t16_p16_s{seed}",
        }
    )
CELLS.append(
    {
        "kind": "wp09_intervention",
        "image": "T16",
        "p": 8,
        "seed": 7,
        "attempt_id": "bound_intervention_s7",
    }
)


def attempt_dir_for(cell: dict) -> Path:
    p, seed, image, kind = cell["p"], cell["seed"], cell["image"], cell["kind"]
    aid = cell["attempt_id"]
    if kind == "wp08":
        return ROOT / f"results/matched_v2/replication/P{p}/logic/s{seed}/{image}/T16_OP_logic_P{p}__seed{seed}" / aid
    if kind == "wp09_intervention":
        return ROOT / f"results/matched_v2/intervention_runs/logic/T16_OP_logic_P{p}__seed{seed}" / aid
    return ROOT / f"results/matched_v2/core/logic/P{p}/s{seed}/{image}/{image}_OP_logic_P{p}__seed{seed}" / aid


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", type=Path, default=None)
    args = ap.parse_args()
    rows = []
    for cell in CELLS:
        flat = flat_path_for(
            kind=cell["kind"],
            image=cell["image"],
            p=cell["p"],
            seed=cell["seed"],
            family="logic",
        )
        issues = []
        if flat.is_file():
            issues = validate_bound_core_receipt(json.loads(flat.read_text()))
        row = {
            **cell,
            "flat_receipt": str(flat.relative_to(ROOT)) if flat.is_file() else None,
            "validate_issues": issues,
            "on_hold": False,
            "ok": flat.is_file() and not issues,
            "attempt_path": str(attempt_dir_for(cell).relative_to(ROOT)),
        }
        if cell["kind"] == "wp09_intervention" and flat.is_file():
            doc = json.loads(flat.read_text())
            int_issues = []
            try:
                from eval.matched_v2.intervention_validation import (
                    load_intervention_manifest,
                    validate_intervention_receipt,
                )

                int_issues = validate_intervention_receipt(
                    doc, path=flat, manifest=load_intervention_manifest()
                )
            except Exception as exc:  # noqa: BLE001
                int_issues = [str(exc)]
            row["intervention_validate_issues"] = int_issues
            row["ok"] = row["ok"] and not int_issues
        if (attempt_dir_for(cell) / "publish_blocked.json").is_file():
            row["publish_blocked"] = json.loads(
                (attempt_dir_for(cell) / "publish_blocked.json").read_text()
            )
        rows.append(row)
    out = {
        "campaign": "bound_logic_remaining_wp02",
        "wp02_acceptance_sha": "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
        "qualified": sum(1 for r in rows if r["ok"]),
        "total": len(rows),
        "cells": rows,
    }
    text = json.dumps(out, indent=2) + "\n"
    if args.write:
        args.write.parent.mkdir(parents=True, exist_ok=True)
        args.write.write_text(text)
    print(text)
    return 0 if out["qualified"] == out["total"] else 1


if __name__ == "__main__":
    raise SystemExit(main())