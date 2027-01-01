#!/usr/bin/env python3
"""Append one Vivado cross-check failure record from a batch log."""

from __future__ import annotations

import argparse
import json
import re
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def _errors_from_log(log_path: Path) -> list[str]:
    if not log_path.is_file():
        return [f"missing log {log_path}"]
    lines = log_path.read_text(errors="replace").splitlines()
    errs = [ln.strip() for ln in lines if "ERROR:" in ln or "error:" in ln]
    return errs[-15:] if errs else ["no ERROR: lines in log"]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=ROOT / "results" / "vivado_crosscheck_failures.json")
    ap.add_argument("--log", type=Path, required=True)
    ap.add_argument("--image", required=True)
    ap.add_argument("--storage", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--directive", required=True)
    ap.add_argument("--run-dir", default="")
    args = ap.parse_args()

    entry = {
        "ts_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "image_id": args.image,
        "storage_realization": args.storage,
        "read_parallelism_p": args.p,
        "place_directive": args.directive,
        "log": str(args.log.relative_to(ROOT)) if args.log.is_relative_to(ROOT) else str(args.log),
        "run_dir": args.run_dir,
        "errors": _errors_from_log(args.log),
        "primary_error": _errors_from_log(args.log)[-1] if _errors_from_log(args.log) else None,
    }
    doc: dict = {"schema_version": "vivado_crosscheck_failure_log_v1", "entries": []}
    if args.out.is_file():
        doc = json.loads(args.out.read_text())
        doc.setdefault("entries", [])
    doc["entries"].append(entry)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")


if __name__ == "__main__":
    main()