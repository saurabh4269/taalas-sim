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

from fpga.matched_v2.reuse.attempt_archive import (  # noqa: E402
    diagnose_attempt,
    list_archived_attempts,
    prepare_attempt_for_rerun,
)
from fpga.matched_v2.reuse.run_feasibility import compare_pair  # noqa: E402
from fpga.matched_v2.reuse.wp02_carryover import WP02_ACCEPTANCE_SHA, compare_gen_closure  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    DRY_RUN_WP02_SHA,
    SINGLE_SLOT_WP02_SHA,
    active_wp03_sha,
    attempt_dir_for,
    run_wp03_single,
)

FAMILIES = ("bram", "lutram", "init_p", "init_s")
SEEDS = (7, 13, 29)
P = 64
RESULTS = ROOT / "results/matched_v2/reuse/p64_core_matrix.jsonl"
RTL_FINGERPRINT_PATH = "fpga/matched_v2/rtl/matched_weight_unit.sv"


def _append(row: dict) -> None:
    RESULTS.parent.mkdir(parents=True, exist_ok=True)
    with RESULTS.open("a") as fh:
        fh.write(json.dumps(row, sort_keys=True) + "\n")


def _matched_unit_bytes_sha256(source_sha: str) -> str | None:
    import hashlib
    import subprocess

    proc = subprocess.run(
        ["git", "show", f"{source_sha}:{RTL_FINGERPRINT_PATH}"],
        cwd=ROOT,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0 or not proc.stdout:
        return None
    return hashlib.sha256(proc.stdout).hexdigest()


def _carryover_block(
    *,
    parent_dir: Path,
    donor_dir: Path,
    family: str,
    source_sha: str,
) -> dict:
    if source_sha[:12] != SINGLE_SLOT_WP02_SHA[:12]:
        return {"applied": False, "reason": "source_sha not single_slot_candidate"}
    parent_gen = parent_dir / "gen"
    donor_gen = donor_dir / "gen"
    parent_co = compare_gen_closure(
        measured_gen_dir=parent_gen,
        image="t16",
        family=family,
        p=P,
        acceptance_sha=WP02_ACCEPTANCE_SHA,
    )
    donor_co = compare_gen_closure(
        measured_gen_dir=donor_gen,
        image="pr16",
        family=family,
        p=P,
        acceptance_sha=WP02_ACCEPTANCE_SHA,
    )
    ok = parent_co.get("ok") and donor_co.get("ok")
    out = {
        "applied": True,
        "acceptance_sha": WP02_ACCEPTANCE_SHA,
        "parent": parent_co,
        "donor": donor_co,
        "carry_over_eligible": ok,
    }
    if ok:
        out["qualification_label"] = "matched_v2_accepted"
        out["rtl_commit"] = WP02_ACCEPTANCE_SHA
        out["source_route_sha"] = source_sha
    else:
        out["rerun_required_at"] = WP02_ACCEPTANCE_SHA
    return out


def _load_qualified_summary(attempt_dir: Path) -> dict | None:
    sp = attempt_dir / "status_summary.json"
    if not sp.is_file():
        return None
    doc = json.loads(sp.read_text())
    if doc.get("terminal_status") != "qualified":
        return None
    stages = {s["name"]: s for s in doc.get("stages", [])}
    yosys_s = stages.get("yosys", {}).get("wall_s")
    nxt_s = stages.get("nextpnr", {}).get("wall_s")
    impl_wall = float(yosys_s) + float(nxt_s) if yosys_s is not None and nxt_s is not None else None
    archives = list_archived_attempts(attempt_dir)
    attempt_index = len(archives) + 1
    return {
        "attempt_dir": str(attempt_dir),
        "terminal_status": "qualified",
        "implementation_wall_s": impl_wall,
        "implementation_wall_s_label": "measured_eda",
        "label": "measured_eda",
        "receipt_path": doc.get("receipt_path"),
        "resumed": True,
        "attempt_index": attempt_index,
        "attempt_count_so_far": attempt_index,
        "archived_attempts": archives,
    }


def _run_cell(
    *,
    family: str,
    seed: int,
    source_sha: str,
    candidate_label: str,
    run_eda: bool,
    dry_run: bool,
    resume: bool,
) -> dict:
    row: dict = {
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "matrix": "P64_core",
        "p": P,
        "seed": seed,
        "family": family,
        "source_sha": source_sha,
        "candidate_label": candidate_label,
        "matched_weight_unit_sv_sha256": _matched_unit_bytes_sha256(source_sha),
        "dry_run": dry_run,
        "timing_label": "nextpnr_timed",
        "eda_label": "measured_eda",
    }
    if not run_eda:
        row["status"] = "skipped"
        return row
    out = RESULTS.parent / "eda_matrix" / f"P64_core_sha_{source_sha[:12]}" / f"seed{seed}" / family
    parent_dir = attempt_dir_for(out, "T16", family, "parent", p=P, seed=seed)
    parent = _load_qualified_summary(parent_dir) if resume else None
    parent_archives = list_archived_attempts(parent_dir)
    if parent is None:
        prepare_attempt_for_rerun(parent_dir, reason="p64_matrix_parent_retry")
        parent_archives = list_archived_attempts(parent_dir)
        parent = run_wp03_single(
            image_id="T16",
            family=family,
            out_root=out,
            attempt_id="parent",
            p=P,
            seed=seed,
            source_sha=source_sha,
            candidate_label=f"{candidate_label} (T16 parent)",
        )
    parent_attempt_index = len(parent_archives) + 1
    parent["attempt_index"] = parent_attempt_index
    parent["attempt_count_so_far"] = parent_attempt_index
    parent["archived_attempts"] = parent_archives
    if parent.get("terminal_status") != "qualified":
        parent["failure_diagnosis"] = diagnose_attempt(parent_dir)
    row["parent_route"] = parent
    row["parent_attempt_count"] = parent_attempt_index
    if dry_run:
        row["status"] = parent.get("terminal_status")
        return row
    donor_dir = attempt_dir_for(out, "PR16", family, "donor", p=P, seed=seed)
    donor = _load_qualified_summary(donor_dir) if resume else None
    donor_archives = list_archived_attempts(donor_dir)
    if donor is None:
        prepare_attempt_for_rerun(donor_dir, reason="p64_matrix_donor_retry")
        donor_archives = list_archived_attempts(donor_dir)
        donor = run_wp03_single(
            image_id="PR16",
            family=family,
            out_root=out,
            attempt_id="donor",
            p=P,
            seed=seed,
            source_sha=source_sha,
            candidate_label=f"{candidate_label} (PR16 donor)",
        )
    donor_attempt_index = len(donor_archives) + 1
    donor["attempt_index"] = donor_attempt_index
    donor["attempt_count_so_far"] = donor_attempt_index
    donor["archived_attempts"] = donor_archives
    if donor.get("terminal_status") != "qualified":
        donor["failure_diagnosis"] = diagnose_attempt(donor_dir)
    row["donor_route"] = donor
    row["donor_attempt_count"] = donor_attempt_index
    if parent.get("terminal_status") == "qualified" and donor.get("terminal_status") == "qualified":
        src = Path(parent["attempt_dir"])
        don = Path(donor["attempt_dir"])
        report_dir = (
            RESULTS.parent
            / "patched_matrix"
            / f"P64_core_sha_{source_sha[:12]}"
            / f"seed{seed}"
            / family
        )
        try:
            row["comparison"] = compare_pair(
                family,
                source_run=src,
                donor_run=don,
                pr16_full=donor,
                t16_full=parent,
                report_dir=report_dir,
            )
            row["status"] = (row["comparison"] or {}).get("status")
            row["functional_ok"] = (row["comparison"] or {}).get("functional", {}).get("functional_ok")
        except Exception as exc:
            row["comparison"] = {"status": "compare_error", "error": str(exc)}
            row["status"] = "compare_error"
            row["functional_ok"] = False
        row["wp02_acceptance_sha"] = WP02_ACCEPTANCE_SHA
        row["carry_over"] = _carryover_block(
            parent_dir=src,
            donor_dir=don,
            family=family,
            source_sha=source_sha,
        )
        if row["carry_over"].get("carry_over_eligible"):
            row["qualification_label"] = "matched_v2_accepted"
    else:
        row["status"] = "route_incomplete"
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
    ap.add_argument("--no-resume", action="store_true", help="Re-run even when attempt_dir is already qualified")
    ap.add_argument(
        "--candidate-label",
        default=os.environ.get("P64_CANDIDATE_LABEL", "fix_candidate"),
        help="Receipt candidate_label (default: fix_candidate)",
    )
    ap.add_argument("--families", default=",".join(FAMILIES))
    ap.add_argument("--seeds", default=",".join(str(s) for s in SEEDS))
    args = ap.parse_args()

    if args.source_sha:
        os.environ["WP03_SOURCE_SHA"] = args.source_sha.strip()
    source_sha = args.source_sha.strip() or active_wp03_sha()
    if args.dry_run:
        source_sha = DRY_RUN_WP02_SHA
    elif (
        not args.source_sha.strip()
        and args.candidate_label == "fix_candidate"
        and not os.environ.get("WP03_SOURCE_SHA")
    ):
        source_sha = DRY_RUN_WP02_SHA
    elif (
        not args.source_sha.strip()
        and args.candidate_label == "single_slot_candidate"
        and not os.environ.get("WP03_SOURCE_SHA")
    ):
        source_sha = SINGLE_SLOT_WP02_SHA
    families = [f.strip() for f in args.families.split(",") if f.strip()]
    seeds = [int(s.strip()) for s in args.seeds.split(",") if s.strip()]
    if not args.source_sha and os.environ.get("WP03_SOURCE_SHA") and not args.dry_run:
        source_sha = active_wp03_sha()

    print(
        json.dumps(
            {
                "mode": "dry_run" if args.dry_run else "full_matrix",
                "source_sha": source_sha,
                "candidate_label": args.candidate_label,
                "matched_weight_unit_sv_sha256": _matched_unit_bytes_sha256(source_sha),
                "families": families,
                "seeds": seeds,
            },
            indent=2,
        )
    )

    for family in families:
        for seed in seeds:
            row = _run_cell(
                family=family,
                seed=seed,
                source_sha=source_sha,
                candidate_label=args.candidate_label,
                run_eda=not args.skip_eda,
                dry_run=args.dry_run,
                resume=not args.no_resume,
            )
            _append(row)
            print(json.dumps(row, indent=2))


if __name__ == "__main__":
    main()