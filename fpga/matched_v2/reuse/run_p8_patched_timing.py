#!/usr/bin/env python3
"""Re-run nextpnr on INIT-patched netlists for WP03 P8 seed-7 cells."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.patched_timing import retime_patched_netlist  # noqa: E402

EDA = ROOT / "results" / "matched_v2" / "reuse" / "eda_runs_wp03"
OUT = ROOT / "results" / "matched_v2" / "reuse" / "p8_patched_timing.json"


def main() -> None:
    rows: list[dict] = []
    for fam in ("init_p", "init_s", "lutram", "bram"):
        t16 = EDA / fam / f"T16_OP_{fam}_P8__seed7" / f"ext2_t16_{fam}_s7"
        pr = EDA / fam / f"PR16_OP_{fam}_P8__seed7" / f"ext2_pr16_{fam}_s7"
        od = ROOT / "results" / "matched_v2" / "reuse" / "reviewer_wp03" / fam / "patched_timing"
        rep = retime_patched_netlist(parent_run=t16, donor_run=pr, family=fam, out_dir=od)
        rows.append(
            {
                "family": fam,
                "ok": rep.get("ok"),
                "patched_netlist_reroute_fmax_mhz": rep.get("patched_netlist_reroute_fmax_mhz"),
                "parent_full_route_fmax_mhz": rep.get("parent_full_route_fmax_mhz"),
                "patched_minus_parent_mhz": rep.get("patched_minus_parent_mhz"),
            }
        )
    OUT.write_text(json.dumps(rows, indent=2) + "\n")
    print(OUT.read_text())


if __name__ == "__main__":
    main()