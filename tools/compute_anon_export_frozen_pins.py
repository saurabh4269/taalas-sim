#!/usr/bin/env python3
"""Recompute tools/anon_export_frozen_pins.json after scrub rules or cohort changes (maintainer)."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--export-root",
        type=Path,
        help="existing scrubbed export (default: build temp via make_anon_export.sh)",
    )
    args = ap.parse_args()
    if args.export_root:
        export_root = args.export_root.resolve()
    else:
        tmp = tempfile.mkdtemp(prefix="anon-export-pins-")
        export_root = Path(tmp) / "export"
        subprocess.check_call([str(ROOT / "tools/make_anon_export.sh"), str(export_root)], cwd=ROOT)

    env = {**os.environ, "PYTHONPATH": str(export_root), "PYTHONHASHSEED": "0"}
    out = export_root / "_pins_score.json"
    subprocess.check_call(
        [sys.executable, "-m", "eval.matched_v2.prospective_v2.score", "--score-out", str(out)],
        cwd=export_root,
        env=env,
    )
    digest = hashlib.sha256(out.read_bytes()).hexdigest()
    doc = {
        "prospective_v2_score_sha256_prefix": digest[:8],
        "prospective_v2_planned_cells": 50,
        "note": (
            "Frozen prospective_multi_image_v2 cohort at 50/50 gated targets. "
            "Prefix is SHA-256 of score JSON bytes from score module inside scrubbed export."
        ),
    }
    pins = ROOT / "tools/anon_export_frozen_pins.json"
    pins.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"wrote {pins} prefix={digest[:8]} full={digest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())