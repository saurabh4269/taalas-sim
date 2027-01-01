#!/usr/bin/env python3
"""Validate intervention receipts under results/matched_v2/intervention_runs/."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.intervention_validation import (
    is_intervention_receipt,
    load_intervention_manifest,
    validate_intervention_receipt,
)

ROOT = Path(__file__).resolve().parents[2]


def iter_intervention_json(root: Path) -> list[Path]:
    base = root / "results/matched_v2/intervention_runs"
    if not base.is_dir():
        return []
    skip_markers = (
        "/invalid_wp09_original_rom/",
        "/invalid_pre_fingerprint_v2/",
        "/single_slot_shadow/",
        "/fix_candidate_shadow/",
        "/init_s/rearranged_synthetic/terminal_receipt.json",
    )
    skip_names = {
        "cell_meta.json",
        "status_summary.json",
        "wp02_synthesis_manifest.json",
    }
    return sorted(
        p
        for p in base.rglob("*.json")
        if p.is_file()
        and p.name not in skip_names
        and not any(m in p.as_posix() for m in skip_markers)
    )


def main() -> int:
    ap = argparse.ArgumentParser(description="Validate WP09 intervention receipts")
    ap.add_argument("--root", type=Path, default=ROOT)
    ap.add_argument(
        "--path",
        type=Path,
        action="append",
        help="single receipt JSON (repeatable); default scans intervention_runs/",
    )
    args = ap.parse_args()
    try:
        manifest = load_intervention_manifest()
    except FileNotFoundError as e:
        print(e, file=sys.stderr)
        return 2
    paths = args.path if args.path else iter_intervention_json(args.root)
    if not paths:
        print("no intervention JSON files found", file=sys.stderr)
        return 0
    failures = 0
    for path in paths:
        try:
            doc = json.loads(path.read_text())
        except json.JSONDecodeError as e:
            print(f"{path}: invalid JSON ({e})")
            failures += 1
            continue
        if not is_intervention_receipt(doc, path):
            continue
        issues = validate_intervention_receipt(doc, path=path, manifest=manifest)
        if issues:
            failures += 1
            rel = path.relative_to(args.root) if path.is_relative_to(args.root) else path
            print(f"\n{rel}:")
            for line in issues:
                print(f"  {line}")
    if failures:
        print(f"\n{failures} intervention receipt(s) failed", file=sys.stderr)
        return 1
    print(f"ok ({len(paths)} file(s) scanned)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())