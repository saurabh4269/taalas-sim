#!/usr/bin/env python3
"""P8 WP03 fixtures: patched-hardware scoreboard for all four INIT-eligible families."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.reviewer_verify import run_full_reviewer_suite  # noqa: E402

FAMILIES = ("bram", "lutram", "init_p", "init_s")
P = 8
SEED = 7
BASE = ROOT / "results/matched_v2/reuse/eda_runs_wp03"


def _attempt_roots(family: str) -> tuple[Path, Path]:
    cell = f"P{P}__seed{SEED}"
    t16 = BASE / family / f"T16_OP_{family}_{cell}" / f"ext2_t16_{family}_s{SEED}"
    pr16 = BASE / family / f"PR16_OP_{family}_{cell}" / f"ext2_pr16_{family}_s{SEED}"
    return t16, pr16


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=ROOT / "results/matched_v2/reuse/reviewer_wp03_p8_scoreboard.json")
    ap.add_argument("--no-patched-timing", action="store_true")
    args = ap.parse_args()

    report: dict[str, object] = {"p": P, "seed": SEED, "families": {}, "label": "simulated"}
    all_ok = True
    for family in FAMILIES:
        parent, donor = _attempt_roots(family)
        if not (parent / "routed.json").is_file() or not (donor / "routed.json").is_file():
            report["families"][family] = {"ok": False, "error": "missing_wp03_fixture", "label": "unverified"}
            all_ok = False
            continue
        out_dir = ROOT / "results/matched_v2/reuse/reviewer_wp03" / family
        suite = run_full_reviewer_suite(
            parent_run=parent,
            donor_run=donor,
            family=family,
            p=P,
            parent_image="T16",
            donor_image="PR16",
            out_dir=out_dir,
            rerun_patched_timing=not args.no_patched_timing,
        )
        sb = suite.get("scoreboard") or {}
        fam_ok = bool(suite.get("functional_ok") and sb.get("ok") is True)
        report["families"][family] = {
            "functional_ok": suite.get("functional_ok"),
            "scoreboard_ok": sb.get("ok"),
            "simulate_blocked": sb.get("simulate_blocked"),
            "read_model": sb.get("read_model"),
            "label": "simulated" if fam_ok else "derived",
        }
        all_ok = all_ok and fam_ok
    report["all_four_scoreboard_ok"] = all_ok
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()