#!/usr/bin/env python3
"""Import bound T16 core receipts from family PR tips into results/matched_v2/core/."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

ROOT = Path(__file__).resolve().parents[3]

FAMILY_SOURCES: dict[str, str] = {
    "logic": "50a83c06ce71660de2955f8d814387e1c00eb51b",
    "init_p": "59e8083390a572328b07f6c3b40c2cd6a98e01da",
    "init_s": "1cae7664bafdde41327b472e1120841555ca0d8b",
    "lutram": "490aefcb6c11e2cbda076ac05939249fe4da45b7",
    "bram": "4bfb0eb88c506e997f6ff6df58bf60a0d3c80311",
}


def list_receipt_paths(ref: str, family: str) -> list[str]:
    base = f"results/matched_v2/core/{family}/"
    out = subprocess.check_output(
        ["git", "ls-tree", "-r", "--name-only", ref, "--", base],
        text=True,
        cwd=ROOT,
    )
    paths = []
    for line in out.splitlines():
        if "/T16/p_storage_" not in line or "_shadow" in line:
            continue
        if "/P8/" not in line and "/P64/" not in line:
            continue
        paths.append(line)
    return sorted(paths)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    failures: list[str] = []
    imported = 0
    for family, sha in FAMILY_SOURCES.items():
        paths = list_receipt_paths(sha, family)
        if len(paths) != 6:
            failures.append(f"{family}: expected 6 receipts at {sha[:8]}, found {len(paths)}")
            continue
        for rel in paths:
            raw = subprocess.check_output(["git", "show", f"{sha}:{rel}"], text=True, cwd=ROOT)
            doc = json.loads(raw)
            issues = validate_bound_core_receipt(doc)
            if issues:
                failures.append(f"{rel}@{sha[:8]}: {issues}")
                continue
            dest = ROOT / rel
            if not args.dry_run:
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_text(json.dumps(doc, indent=2) + "\n")
            imported += 1
    print(f"validated/imported {imported} receipts")
    if failures:
        for f in failures:
            print(f"FAIL {f}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())