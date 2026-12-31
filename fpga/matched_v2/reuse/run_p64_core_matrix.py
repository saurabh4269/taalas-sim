#!/usr/bin/env python3
"""P64 core matrix: 4 storage families × seeds 7/13/29 (T16↔PR16), pinned to WP03/WP02 SHA."""

from __future__ import annotations

import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_feasibility import compare_pair  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import DRY_RUN_WP02_SHA, active_wp03_sha, run_wp03_single  # noqa: E402

FAMILIES = ("bram", "lutram", "init_p", "init_s")
SEEDS = (7, 13, 29)
P = 64
RESULTS = ROOT / "results/matched_v2/reuse/p64_core_matrix.jsonl"


def _append(row: dict) -> None:
    RESULTS.parent.mkdir(parents=True, exist_ok=True)
    with RESULTS.open("a") as fh:
        fh.write(json.dumps(row, sort_keys=True) + "\n")


def _run_cell(
    *,
    family: str,
    seed: int,
    source_sha: str,
    run_eda: bool,
    dry_run: bool,
) -> dict:
    row: dict = {
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "matrix": "P64_core",
        "p": P,
        "seed": seed,
        "family": family,
        "source_sha": source_sha,
        "dry_run": dry_run,
        "timing_label": "nextpnr_timed",
        "eda_label": "measured_eda",
    }
    if not run_eda:
        row["status"] = "skipped"
        return row
    out = RESULTS.parent / "eda_matrix" / f"P64_core_sha_{source_sha[:12]}" / f"seed{seed}" / family
    parent = run_wp03_single(
        image_id="T16",
        family=family,
        out_root=out,
        attempt_id="parent",
        p=P,
        seed=seed,
        source_sha=source_sha,
        candidate_label="P64 core matrix (T16 parent)",
    )
    row["parent_route"] = parent
    if dry_run:
        row["status"] = parent.get("terminal_status")
        row["simulated_label"] = "measured_eda"
        return row
    donor = run_wp03_single(
        image_id="PR16",
        family=family,
        out_root=out,
        attempt_id="donor",
        p=P,
        seed=seed,
        source_sha=source_sha,
        candidate_label="P64 core matrix (PR16 donor)",
    )
    row["donor_route"] = donor
    if parent.get("terminal_status") == "qualified" and donor.get("terminal_status") == "qualified":
        src = Path(parent["attempt_dir"])
        don = Path(donor["attempt_dir"])
        row["comparison"] = compare_pair(
            parent_run=src,
            donor_run=don,
            parent_image="T16",
            donor_image="PR16",
            family=family,
            run_patch=True,
        )
    return row


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--source-sha",
        default="",
        help="WP02/WP03 git SHA for runner worktree (default: WP03_SOURCE_SHA env or fda3e11)",
    )
    ap.add_argument(
        "--dry-run",
        action="store_true",
        help=f"One T16 route per family at P64 seed 7 using dry-run SHA ({DRY_RUN_WP02_SHA}…)",
    )
    ap.add_argument("--skip-eda", action="store_true")
    ap.add_argument("--families", default=",".join(FAMILIES))
    ap.add_argument("--seeds", default=",".join(str(s) for s in SEEDS))
    args = ap.parse_args()

    if args.source_sha:
        os.environ["WP03_SOURCE_SHA"] = args.source_sha.strip()
    source_sha = args.source_sha.strip() or active_wp03_sha()
    if args.dry_run:
        source_sha = DRY_RUN_WP02_SHA
        families = [f.strip() for f in args.families.split(",") if f.strip()]
        seeds = [7]
        print(json.dumps({"mode": "dry_run", "source_sha": source_sha, "families": families}, indent=2))
    else:
        families = [f.strip() for f in args.families.split(",") if f.strip()]
        seeds = [int(s.strip()) for s in args.seeds.split(",") if s.strip()]

    for family in families:
        for seed in seeds:
            row = _run_cell(
                family=family,
                seed=seed,
                source_sha=source_sha,
                run_eda=not args.skip_eda,
                dry_run=args.dry_run,
            )
            _append(row)
            print(json.dumps(row, indent=2))


if __name__ == "__main__":
    main()