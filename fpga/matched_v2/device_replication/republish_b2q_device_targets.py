#!/usr/bin/env python3
"""Republish device-replication B2Q receipts from saved attempts (log-derived toolchain)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.publish_prospective_target_receipt import publish_one
from eval.matched_v2.prospective.toolchain_parity import nextpnr_log_device_from_doc

ATTEMPTS = ROOT / "results/matched_v2/device_replication/runs/b2q_target_100t/_attempts"
RUNS = ROOT / "results/matched_v2/device_replication/b2q_target"
SEEDS = (7, 13, 29)
PS = (8, 64)
FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempts-root", type=Path, default=ATTEMPTS)
    ap.add_argument("--runs-root", type=Path, default=RUNS)
    args = ap.parse_args()
    failed = 0
    for seed in SEEDS:
        for p in PS:
            for family in FAMILIES:
                attempt_id = f"geometry_reuse_corrected_v1_P{p}_{family}_s{seed}"
                run_dir = args.attempts_root / f"B2Q_OP_{family}_P{p}__seed{seed}" / attempt_id
                if not (run_dir / "nextpnr.log").is_file():
                    print(f"rerun needed (no log): {run_dir}", file=sys.stderr)
                    failed += 1
                    continue
                try:
                    publish_one(
                        attempt_root=args.attempts_root,
                        attempt_id=attempt_id,
                        image="B2Q",
                        family=family,
                        p=p,
                        seed=seed,
                        runs_root=args.runs_root,
                    )
                except SystemExit as exc:
                    print(f"fail {family} P{p} s{seed}: {exc}", file=sys.stderr)
                    failed += 1
    attested = 0
    for rec in args.runs_root.rglob("p_storage_*_geometry_reuse_corrected_v1.json"):
        doc = json.loads(rec.read_text())
        if nextpnr_log_device_from_doc(doc) == "xc7a100tcsg324":
            attested += 1
    print(json.dumps({"republish_failed": failed, "attested": attested, "total": 30}))
    return 1 if failed or attested != 30 else 0


if __name__ == "__main__":
    raise SystemExit(main())