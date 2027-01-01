#!/usr/bin/env python3
"""Validate all bound matrix receipts with validate_bound_core_receipt."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import eval.matched_v2.prospective.source_closure as source_closure
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--matrix-root", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    summary = json.loads((args.matrix_root / "matrix_summary.json").read_text())
    rows = []
    failed = 0
    for row in summary:
        rp = row.get("receipt_path")
        rec = {"cell": f"{row['image']} {row['family']} s{row['seed']}", "receipt_path": rp}
        if not rp or not Path(rp).is_file():
            rec["ok"] = False
            rec["issues"] = ["missing receipt"]
            failed += 1
        else:
            doc = json.loads(Path(rp).read_text())
            issues = validate_bound_core_receipt(doc)
            rec["ok"] = not issues
            rec["issues"] = issues
            if issues:
                failed += 1
        rows.append(rec)
    report = {
        "validated": len(summary) - failed,
        "failed": failed,
        "total": len(summary),
        "validator_module": str(Path(source_closure.__file__).resolve()),
        "validate_bound_core_receipt": "eval.matched_v2.prospective.source_closure.validate_bound_core_receipt",
        "cells": rows,
    }
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"validated": report["validated"], "failed": failed, "total": len(summary)}))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())