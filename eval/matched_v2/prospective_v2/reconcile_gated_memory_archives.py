#!/usr/bin/env python3
"""Verify 50/50 ledger keys have archive copies + audit sidecars before scoring."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import PLANNED_CELLS, ROOT
from eval.matched_v2.prospective_v2.hash_ledger import load_ledger, sha256_file
from eval.matched_v2.prospective_v2.memory_archive import load_audit, validate_memory_audit
from eval.matched_v2.prospective_v2.receipt_archive_paths import all_paths_for_cell_key


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--archive-ref",
        default="origin/cursor/prospective-v2-receipt-archive",
    )
    args = ap.parse_args()
    doc = load_ledger()
    entries = doc.get("entries", [])
    if len(entries) < PLANNED_CELLS:
        print(f"ledger {len(entries)}/{PLANNED_CELLS}", file=sys.stderr)
        return 2
    issues: list[str] = []
    report: list[dict] = []
    for row in entries:
        ck = row["cell_key"]
        cell_issues: list[str] = []
        paths = all_paths_for_cell_key(ck)
        for path in paths:
            rel = str(path.relative_to(ROOT))
            try:
                subprocess.check_call(
                    ["git", "cat-file", "-e", f"{args.archive_ref}:{rel}"],
                    cwd=ROOT,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
            except subprocess.CalledProcessError:
                local = ROOT / rel
                if not local.is_file():
                    cell_issues.append(f"missing archive path {rel}")
        rp = ROOT / row["receipt_path"]
        if rp.is_file():
            rs = sha256_file(rp)
            if rs != row.get("receipt_sha256"):
                cell_issues.append("local receipt sha256 != ledger")
            audit = load_audit(rp)
            if audit:
                cell_issues.extend(validate_memory_audit(audit))
            else:
                cell_issues.append("missing loaded_memory_audit sidecar locally")
        report.append({"cell_key": ck, "issues": cell_issues})
        issues.extend(f"{ck}: {i}" for i in cell_issues)
    out = ROOT / "results/matched_v2/prospective_v2/seals/gated_memory_archive_reconcile.json"
    out.write_text(json.dumps({"cells": report, "issue_count": len(issues)}, indent=2) + "\n")
    if issues:
        for i in issues[:40]:
            print(i, file=sys.stderr)
        if len(issues) > 40:
            print(f"... +{len(issues) - 40} more", file=sys.stderr)
        return 3
    print(f"ok {len(entries)} cells")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())