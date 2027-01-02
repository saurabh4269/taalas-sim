#!/usr/bin/env python3
"""Scale EXT2 matrix: P × families × directions × seeds (incremental JSONL)."""

from __future__ import annotations

import argparse
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_feasibility import compare_pair  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import run_wp03_single  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "reuse"
MATRIX = RESULTS / "feasibility_matrix.jsonl"
STORAGE_FAMILIES = ("bram", "lutram", "init_p", "init_s")
CORE_IMAGES = ("T16", "PR16")
EXT1_EXPLORATION = (
    "train_b0_k",
    "train_b0_v",
    "train_b1_k",
    "indep_ckpt_seed_101_b0_q",
    "synth_global_hist_shuffle_b0q",
    "synth_block_repeat_b0q",
    "synth_zero_dominant_b0q",
)


def _append_row(row: dict) -> None:
    MATRIX.parent.mkdir(parents=True, exist_ok=True)
    with MATRIX.open("a") as fh:
        fh.write(json.dumps(row, sort_keys=True) + "\n")


def _run_pair(
    *,
    parent_image: str,
    donor_image: str,
    family: str,
    p: int,
    seed: int,
    run_eda: bool,
) -> dict:
    tag = f"{parent_image}_to_{donor_image}"
    out = RESULTS / "eda_matrix" / tag / f"P{p}" / f"seed{seed}" / family
    row: dict = {
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "parent_image": parent_image,
        "donor_image": donor_image,
        "family": family,
        "p": p,
        "seed": seed,
    }
    if run_eda:
        parent_dir = out
        donor_dir = out
        row["parent_route"] = run_wp03_single(
            image_id=parent_image,
            family=family,
            out_root=parent_dir,
            attempt_id=f"parent_{family}",
            p=p,
            seed=seed,
        )
        row["donor_route"] = run_wp03_single(
            image_id=donor_image,
            family=family,
            out_root=donor_dir,
            attempt_id=f"donor_{family}",
            p=p,
            seed=seed,
        )
        src = Path(row["parent_route"]["attempt_dir"])
        don = Path(row["donor_route"]["attempt_dir"])
    else:
        src = out / f"{parent_image}_OP_{family}_P{p}__seed{seed}" / f"parent_{family}"
        don = out / f"{donor_image}_OP_{family}_P{p}__seed{seed}" / f"donor_{family}"
    if src.is_dir() and don.is_dir():
        row["comparison"] = compare_pair(
            family,
            source_run=src,
            donor_run=don,
            pr16_full=row.get("donor_route") or {},
            t16_full=row.get("parent_route") or {},
            report_dir=RESULTS / "patched_matrix" / tag / f"P{p}_s{seed}" / family,
        )
    else:
        row["comparison"] = {"status": "pending_artifacts", "label": "unverified"}
    _append_row(row)
    return row


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--run-eda", action="store_true")
    ap.add_argument("--p", type=int, action="append", default=[8, 16, 32, 64])
    ap.add_argument("--seeds", default="1,7,42")
    ap.add_argument("--families", default=",".join(STORAGE_FAMILIES))
    ap.add_argument("--core-only", action="store_true")
    ap.add_argument("--large-case", action="store_true", help="P64 bram T16 seed1 only")
    args = ap.parse_args()
    seeds = [int(s) for s in args.seeds.split(",") if s.strip()]
    families = [f.strip() for f in args.families.split(",") if f.strip()]

    if args.large_case:
        row = _run_pair(
            parent_image="T16",
            donor_image="PR16",
            family="bram",
            p=64,
            seed=1,
            run_eda=args.run_eda,
        )
        print(json.dumps(row.get("comparison", {}).get("verdict_summary", row), indent=2))
        return

    pairs: list[tuple[str, str]] = [("T16", "PR16"), ("PR16", "T16")]
    if not args.core_only:
        raise SystemExit(
            "Ext1 exploration images need eval.matched_v2.populations + generator images "
            "on EXT2 (not wired in this commit). Use --core-only."
        )
    for p in args.p:
        for seed in seeds:
            for fam in families:
                for parent, donor in pairs:
                    if parent == donor:
                        continue
                    t0 = time.perf_counter()
                    row = _run_pair(
                        parent_image=parent,
                        donor_image=donor,
                        family=fam,
                        p=p,
                        seed=seed,
                        run_eda=args.run_eda,
                    )
                    cmp = row.get("comparison") or {}
                    print(
                        f"OK {parent}->{donor} P{p} s{seed} {fam} "
                        f"{cmp.get('status')} {time.perf_counter()-t0:.1f}s"
                    )


if __name__ == "__main__":
    main()