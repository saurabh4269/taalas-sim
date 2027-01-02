#!/usr/bin/env python3
"""Run prospective v2 score inside an anonymised export tree; gate on 50/50 + frozen digest."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path



def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("export_root", type=Path, help="scrubbed anonymised export directory")
    ap.add_argument("--python", default=sys.executable)
    args = ap.parse_args()
    export_root = args.export_root.resolve()
    if not export_root.is_dir():
        print(f"missing export root: {export_root}", file=sys.stderr)
        return 2

    pins_path = export_root / "tools/anon_export_frozen_pins.json"
    if not pins_path.is_file():
        print(f"missing frozen pins: {pins_path}", file=sys.stderr)
        return 2
    pins = json.loads(pins_path.read_text())
    prefix = str(pins["prospective_v2_score_sha256_prefix"])
    planned = int(pins["prospective_v2_planned_cells"])

    out = export_root / "_verify_prospective_v2_score.json"
    env = {
        **os.environ,
        "PYTHONPATH": str(export_root),
        "PYTHONHASHSEED": "0",
    }
    cmd = [
        args.python,
        "-m",
        "eval.matched_v2.prospective_v2.score",
        "--score-out",
        str(out),
    ]
    proc = subprocess.run(cmd, cwd=export_root, env=env, capture_output=True, text=True)
    if proc.returncode not in (0, 3):
        print(proc.stdout, file=sys.stderr)
        print(proc.stderr, file=sys.stderr)
        print(f"score module failed exit {proc.returncode}", file=sys.stderr)
        return proc.returncode or 1

    if not out.is_file():
        print("score output missing", file=sys.stderr)
        return 2

    doc = json.loads(out.read_text())
    valid = int(doc.get("target_receipts_valid") or 0)
    invalid = int(doc.get("target_receipts_invalid") or 0)
    gated = int(doc.get("target_receipts_gated") or 0)
    digest = hashlib.sha256(out.read_bytes()).hexdigest()

    errors: list[str] = []
    if gated != planned or valid != planned or invalid != 0:
        errors.append(
            f"expected {planned} valid / 0 invalid (gated={gated} valid={valid} invalid={invalid})"
        )
    if not digest.startswith(prefix):
        errors.append(f"score sha256 prefix {digest[:8]} != frozen {prefix}")

    if errors:
        for e in errors:
            print(e, file=sys.stderr)
        if invalid:
            for row in (doc.get("invalid_targets") or [])[:5]:
                print(f"  invalid sample: {row}", file=sys.stderr)
        return 1

    print(
        f"prospective_v2 export score ok: valid={valid} sha256={digest[:16]}… "
        f"h1={doc.get('h1_non_logic')} h2={doc.get('h2_logic')}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())