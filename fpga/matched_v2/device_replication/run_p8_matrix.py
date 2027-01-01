#!/usr/bin/env python3
"""Dispatch WP02 matched_v2 P8 matrix on second Artix-7 device (WP03 run_single)."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

FAMILIES_DEFAULT = ("bram", "lutram", "init_p", "init_s", "logic")
IMAGES_DEFAULT = ("T16", "PR16")
SEEDS_DEFAULT = (7, 13, 29)


def run_one(
    *,
    source_sha: str,
    out_root: Path,
    image: str,
    family: str,
    seed: int,
    candidate_label: str,
) -> dict:
    attempt = f"wp11_device_{image.lower()}_{family}_s{seed}"
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.runner.cli",
            "run-single",
            "--source-sha",
            source_sha,
            "--image",
            image,
            "--family",
            family,
            "--p",
            "8",
            "--seed",
            str(seed),
            "--candidate-label",
            candidate_label,
            "--out-root",
            str(out_root),
            "--attempt-id",
            attempt,
        ],
        cwd=ROOT,
        check=False,
    )
    summary = out_root / f"{image}_OP_{family}_P8__seed{seed}" / attempt / "status_summary.json"
    row: dict = {
        "image": image,
        "family": family,
        "seed": seed,
        "exit_code": proc.returncode,
        "attempt_id": attempt,
    }
    if not summary.is_file():
        row["error"] = f"missing {summary}"
        return row
    ev = json.loads(summary.read_text())
    row["terminal_status"] = ev.get("terminal_status")
    row["candidate_label"] = ev.get("candidate_label")
    row["receipt_path"] = ev.get("receipt_path")
    row["status_summary"] = str(summary)
    row["source_sha"] = source_sha
    return row


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--source-sha", required=True)
    ap.add_argument("--out-root", type=Path, required=True)
    ap.add_argument("--candidate-label", default="pre-acceptance candidate")
    ap.add_argument("--images", nargs="+", default=list(IMAGES_DEFAULT))
    ap.add_argument("--families", nargs="+", default=list(FAMILIES_DEFAULT))
    ap.add_argument("--seeds", nargs="+", type=int, default=list(SEEDS_DEFAULT))
    args = ap.parse_args()

    rows = []
    for image in args.images:
        for family in args.families:
            for seed in args.seeds:
                print(f"=== WP11 device {image} P8 {family} seed={seed} ===", flush=True)
                rows.append(
                    run_one(
                        source_sha=args.source_sha,
                        out_root=args.out_root,
                        image=image,
                        family=family,
                        seed=seed,
                        candidate_label=args.candidate_label,
                    )
                )
    summary_path = args.out_root / "matrix_summary.json"
    summary_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.write_text(json.dumps(rows, indent=2) + "\n")
    print(json.dumps(rows, indent=2))
    ok = all(r.get("terminal_status") == "qualified" for r in rows if "error" not in r)
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())