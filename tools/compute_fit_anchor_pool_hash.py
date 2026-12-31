#!/usr/bin/env python3
"""Calibration pool bytes SHA-256 (same definition as verify_t32_freeze_replay.py)."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def pool_bytes_sha256(snapshot_root: Path, *, pythonpath: Path | None = None) -> tuple[int, str]:
    results_dir = snapshot_root / "results"
    script = f"""
import hashlib, json
from pathlib import Path
from eval.track_c.analysis import load_multi_image_calibration_pool
results = Path({str(results_dir)!r})
cal = load_multi_image_calibration_pool(
    results, enforce_frozen_production_pool=False
)
pool_hasher = hashlib.sha256()
for row in sorted(cal, key=lambda r: str(r.get('_path') or '')):
    p = Path(row['_path'])
    pool_hasher.update(p.name.encode())
    pool_hasher.update(p.read_bytes())
print(json.dumps({{'n_calibration': len(cal), 'calibration_pool_bytes_sha256': pool_hasher.hexdigest()}}))
"""
    env = {**os.environ, "PYTHONPATH": str(pythonpath or snapshot_root)}
    run_cwd = pythonpath or snapshot_root
    out = subprocess.check_output([sys.executable, "-c", script], cwd=run_cwd, env=env, text=True)
    doc = json.loads(out.strip())
    return int(doc["n_calibration"]), str(doc["calibration_pool_bytes_sha256"])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "snapshot_root",
        type=Path,
        help="anon_snapshots/t32_fit_anchor_ce734aa tree (eval/, results/, …)",
    )
    args = ap.parse_args()
    n, digest = pool_bytes_sha256(args.snapshot_root)
    print(json.dumps({"n_calibration": n, "calibration_pool_bytes_sha256": digest}))


if __name__ == "__main__":
    main()