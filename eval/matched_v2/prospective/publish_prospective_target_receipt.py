#!/usr/bin/env python3
"""Copy a bound B2Q attempt receipt into the prospective runs tree."""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

ROOT = Path(__file__).resolve().parents[3]
STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}


def find_receipt(attempt_root: Path, attempt_id: str) -> Path:
    for cell_dir in attempt_root.iterdir():
        if not cell_dir.is_dir():
            continue
        att = cell_dir / attempt_id
        if not att.is_dir():
            continue
        pub = att / "receipt_publish"
        if not pub.is_dir():
            continue
        jsons = sorted(pub.glob("p_storage_*.json"))
        if jsons:
            return jsons[-1]
    raise SystemExit(f"no receipt under {attempt_root} for attempt_id={attempt_id!r}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-root", type=Path, required=True)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--image", default="B2Q")
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--runs-root", type=Path, default=ROOT / "results/matched_v2/prospective/runs")
    args = ap.parse_args()

    src = find_receipt(args.attempt_root.resolve(), args.attempt_id)
    doc = json.loads(src.read_text())
    issues = validate_bound_core_receipt(doc)
    if issues:
        for i in issues:
            print(i, file=sys.stderr)
        return 4

    style = STYLE_MAP[args.family]
    rel_dir = (
        args.runs_root
        / args.image
        / f"P{args.p}"
        / f"s{args.seed}"
        / "B2Q"
    )
    rel_dir.mkdir(parents=True, exist_ok=True)
    dest = rel_dir / src.name.replace("matched_v2", "geometry_reuse_corrected_v1")
    if dest.name == src.name:
        dest = rel_dir / src.name.replace(
            f"_s{args.seed}.json",
            f"_s{args.seed}_geometry_reuse_corrected_v1.json",
        )
    shutil.copy2(src, dest)
    print(str(dest.relative_to(ROOT)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())