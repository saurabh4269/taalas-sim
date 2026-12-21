#!/usr/bin/env python3
"""Aggregate PILOT7 P=8 OOC receipts into results/pilot7_p8_ooc_summary.json."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.explicit_init import (  # noqa: E402
    expected_init_p_leaves,
    expected_init_s_leaves,
)
from eval.experiment_integrity import annotate_pilot7_invalid_receipt  # noqa: E402
from fpga.p_storage.layout import word_depth  # noqa: E402
from fpga.p_storage.memory import PILOT7_P  # noqa: E402

FAMILIES = (
    ("INIT-P", "init_p"),
    ("INIT-S", "init_s"),
    ("LOGIC", "logic_inferred"),
    ("LUTRAM", "dist"),
    ("BRAM", "bram"),
    ("FREE", "free"),
)
MACRO_TRITS = 2048


def _status(
    doc: dict,
    style: str,
    weight_leaves: int | None,
    lut_cells: int | None,
    *,
    p: int,
) -> tuple[str, str | None]:
    if not doc.get("synth_completed"):
        return "failed", doc.get("failure_class") or "synthesis_failure"
    if style in ("init_p", "init_s"):
        dw = word_depth(MACRO_TRITS, p)
        exp = (
            expected_init_s_leaves(p, dw)
            if style == "init_s"
            else expected_init_p_leaves(p, dw)
        )
        leaves = weight_leaves if weight_leaves is not None else (lut_cells or 0)
        if leaves < exp // 2:
            return "failed", "mapping_failure"
        if weight_leaves is not None and weight_leaves != exp:
            return "failed", doc.get("failure_class") or "datapath_pruned"
    if not doc.get("route_completed"):
        return "failed", doc.get("failure_class") or "routing_failure"
    routed = doc.get("resources", {}).get("routed_fmax_mhz")
    if routed is None:
        return "pre_route_estimate", doc.get("failure_class")
    label = "nextpnr_routed"
    if doc.get("timing_met") is False:
        label = "nextpnr_routed_timing_miss"
    return label, doc.get("failure_class")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--p", type=int, default=PILOT7_P)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--attempt", default="pilot7_c6")
    ap.add_argument(
        "--out",
        type=Path,
        default=None,
        help="default results/pilot7_p{P}_ooc_summary.json",
    )
    args = ap.parse_args()
    out = args.out or (ROOT / "results" / f"pilot7_p{args.p}_ooc_summary.json")

    rows: list[dict] = []
    for label, style in FAMILIES:
        path = ROOT / "results" / f"p_storage_P{args.p}_{style}_s{args.seed}_{args.attempt}.json"
        if not path.is_file():
            raise SystemExit(f"missing receipt {path}")
        doc = annotate_pilot7_invalid_receipt(json.loads(path.read_text()))
        res = doc.get("resources") or {}
        cells = res.get("cells_by_type") or {}
        lutram = sum(cells.get(c, 0) for c in (
            "RAM32M", "RAM64M", "RAM32X1D", "RAM64X1D", "RAM128X1D",
            "RAM256X1D", "RAM512X1D", "RAM32X1S", "RAM64X1S",
        ))
        weight_leaves = res.get("weight_init_leaves")
        status, fc = _status(
            doc, style, weight_leaves, res.get("lut_cells_yosys"), p=args.p
        )
        routed_f = res.get("routed_fmax_mhz")
        fmax_disp = f"{routed_f:.2f} MHz (nextpnr_routed)" if routed_f and status.startswith("nextpnr") else "—"
        leaf = weight_leaves
        if leaf is None and style == "init_p":
            leaf = res.get("lut6_2")
        rows.append(
            {
                "family": label,
                "storage_style": style,
                "init_leaf_cells": leaf,
                "lut6_total": cells.get("LUT6"),
                "lut6_2_total": cells.get("LUT6_2"),
                "lut_cells_yosys": res.get("lut_cells_yosys"),
                "ff": res.get("ff"),
                "lutram_cells": lutram or res.get("distributed_ram_cells"),
                "bram36_equiv": res.get("ramb36_equiv"),
                "dsp48": cells.get("DSP48E1", 0),
                "fmax_mhz": routed_f,
                "fmax_label": fmax_disp,
                "route_legal": doc.get("route_legal"),
                "timing_met": doc.get("timing_met"),
                "status": status,
                "failure_class": fc,
                "receipt": str(path.relative_to(ROOT)),
                "fit_eligible": doc.get("fit_eligible"),
                "fit_rejection_reason": doc.get("fit_rejection_reason"),
                "diagnostic_only": doc.get("diagnostic_only", False),
            }
        )

    summary = {
        "pilot_id": "PILOT7",
        "read_parallelism_p": args.p,
        "macro_trits": MACRO_TRITS,
        "image_id": "PILOT7",
        "partition": "development",
        "implementation_seed": args.seed,
        "attempt": args.attempt,
        "device": "xc7a200t-sbg484-1",
        "clock_mhz_target": 100.0,
        "families": rows,
    }
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(summary, indent=2) + "\n")
    print(out)


if __name__ == "__main__":
    main()