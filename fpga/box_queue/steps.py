#!/usr/bin/env python3
"""One isolated Artix run per step. One knob changes from the layer-1 baseline.

Baseline: 1 layer, 40 ns, static placer, router2, place then route.
Later steps change the layer count, or exactly one of clock, router,
placer, or delay-matrix handling. Nothing here writes runs/fpga/full.
"""

from __future__ import annotations

import json
import sys

# place-then-route keeps the placed clock. STAGE=all builds the measured
# delay matrix and routes in the same nextpnr. That is the matrix knob.
BASE = {
    "layers": 1,
    "clk_ns": "40",
    "placer": "static",
    "router": "router2",
    "stage": "place",
    "fpga_run": "boxq_L1_base",
    "mode": "slice",
    "knob": "baseline",
}


def _step(step_id, **over):
    row = dict(BASE)
    row.update(over)
    row["id"] = step_id
    if row["fpga_run"] == "full" or "runs/fpga/full" in row["fpga_run"]:
        raise SystemExit(f"{step_id} would write runs/fpga/full")
    if row["layers"] == 4:
        row["mode"] = "pnr"
    return row


STEPS = [
    _step("L1_base_place"),
    _step("L1_base_route", stage="route"),
    _step("L2_base_place", layers=2, fpga_run="boxq_L2_base", knob="layers"),
    _step("L2_base_route", layers=2, fpga_run="boxq_L2_base", stage="route", knob="layers"),
    _step("L3_base_place", layers=3, fpga_run="boxq_L3_base", knob="layers"),
    _step("L3_base_route", layers=3, fpga_run="boxq_L3_base", stage="route", knob="layers"),
    _step("L4_base_place", layers=4, fpga_run="boxq_L4_base", knob="layers"),
    _step("L4_base_route", layers=4, fpga_run="boxq_L4_base", stage="route", knob="layers"),
    _step("L1_clk11_place", clk_ns="11.111", fpga_run="boxq_L1_clk11", knob="clock"),
    _step("L1_clk11_route", clk_ns="11.111", fpga_run="boxq_L1_clk11", stage="route", knob="clock"),
    _step("L1_router1_place", router="router1", fpga_run="boxq_L1_router1", knob="router"),
    _step("L1_router1_route", router="router1", fpga_run="boxq_L1_router1", stage="route", knob="router"),
    _step("L1_heap_place", placer="heap", fpga_run="boxq_L1_heap", knob="placer"),
    _step("L1_heap_route", placer="heap", fpga_run="boxq_L1_heap", stage="route", knob="placer"),
    _step("L1_matrix_all", stage="all", fpga_run="boxq_L1_matrix", knob="delay-matrix"),
]


def by_id(step_id: str) -> dict:
    for row in STEPS:
        if row["id"] == step_id:
            return row
    raise SystemExit(f"unknown step {step_id}")


def command(row: dict) -> str:
    """Environment plus the existing xc7 wrapper. One process."""
    return (
        f"env LAYERS={row['layers']} STAGE={row['stage']} CLK_NS={row['clk_ns']} "
        f"PLACER={row['placer']} ROUTER={row['router']} FPGA_RUN={row['fpga_run']} "
        f"PN_TIMEOUT=10h NEXTPNR_DEBUG=router "
        f"fpga/run_xc7_box.sh {row['mode']}"
    )


def main() -> None:
    action = sys.argv[1] if len(sys.argv) > 1 else "list"
    if action == "list":
        for row in STEPS:
            print(f"{row['id']}\t{row['knob']}\t{command(row)}")
        return
    if action == "json":
        print(json.dumps(STEPS, indent=2))
        return
    if action == "command":
        print(command(by_id(sys.argv[2])))
        return
    raise SystemExit("use list, json, or command <id>")


if __name__ == "__main__":
    main()
