#!/usr/bin/env python3
"""Run EXT2 compare_pair for P64 BRAM large-case (matrix artifacts)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_feasibility import compare_pair  # noqa: E402

MATRIX = ROOT / "results/matched_v2/reuse/eda_matrix/T16_to_PR16/P64/seed1/bram"
OUT = ROOT / "results/matched_v2/reuse/p64_bram_large_case.json"


def main() -> None:
    src = MATRIX / "T16_OP_bram_P64__seed1/parent_bram"
    don = MATRIX / "PR16_OP_bram_P64__seed1/donor_bram"
    rep = ROOT / "results/matched_v2/reuse/patched_matrix/T16_to_PR16/P64_s1/bram"
    timing_log = rep / "reviewer/patched_timing/patched_nextpnr.log"
    row = compare_pair(
        "bram",
        source_run=src,
        donor_run=don,
        pr16_full={"attempt_dir": str(don)},
        t16_full={"attempt_dir": str(src)},
        report_dir=rep,
        rerun_patched_timing=not timing_log.is_file(),
    )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(row, indent=2) + "\n")
    mech = (row.get("reviewer_verification") or {}).get("fasm_t16_vs_pr16_full_route") or {}
    summary = {
        "status": row.get("status"),
        "functional_ok": row.get("functional", {}).get("functional_ok"),
        "patch_wall_s": (row.get("patch") or {}).get("patch_wall_s"),
        "pr16_full_route_s": (row.get("wall_time_compare") or {}).get("pr16_full_route_s"),
        "noninit_key_symdiff": mech.get("noninit_feature_key_symdiff_count"),
        "bel_jaccard": mech.get("bel_binding_jaccard"),
    }
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()