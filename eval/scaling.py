#!/usr/bin/env python3
"""What the open tools did as the design grew, from results/ only.

A 2-layer FPGA slice was not run. nextpnr-xilinx's 1-layer and 4-layer
jobs both hit the same 10 h cap while sharing the box, so their wall
time is not a function of size. This script records that and does not
draw a line through it.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"


def _load(name: str) -> dict:
    return json.loads((RESULTS / name).read_text())


def _wall_seconds(text: str) -> float:
    """'9:36.81' or '0:04.58'. Hours are not used in these three rows."""
    left, sec = text.split(":")
    return int(left) * 60 + float(sec)


def _loglog(xs: list[float], ys: list[float]) -> dict:
    n = len(xs)
    lx = [math.log(x) for x in xs]
    ly = [math.log(y) for y in ys]
    mx = sum(lx) / n
    my = sum(ly) / n
    sxx = sum((a - mx) ** 2 for a in lx)
    sxy = sum((a - mx) * (b - my) for a, b in zip(lx, ly))
    slope = sxy / sxx
    intercept = my - slope * mx
    pred = [math.exp(intercept + slope * a) for a in lx]
    rel = [p / y - 1.0 for p, y in zip(pred, ys)]
    return {
        "n": n,
        "slope_log_y_vs_log_x": slope,
        "intercept_ln": intercept,
        "max_abs_relative_residual": max(abs(r) for r in rel),
        "label": "descriptive least squares on the points below",
    }


def build() -> dict:
    one = _load("fpga_slice1_static_10h.json")
    four = _load("fpga_full_static_10h.json")
    if one["layers"] != 1 or four["layers"] != 4:
        raise SystemExit("xilinx layer labels changed")
    if one["stop_reason"] != "wall-clock cap" or four["stop_reason"] != "wall-clock cap":
        raise SystemExit("xilinx rows are no longer both censored")

    ecp5 = []
    for name, block in (
        ("fpga_tile.json", "tile"),
        ("fpga_slice.json", "slice"),
        ("fpga_proj.json", "proj"),
    ):
        doc = _load(name)
        ecp5.append({
            "block": block,
            "source": f"results/{name}",
            "tool": "nextpnr-ecp5 0.8",
            "device": doc["device"],
            "lut4": doc["lut4_total"],
            "nextpnr_wall_s": _wall_seconds(doc["nextpnr_wall"]),
            "nextpnr_peak_rss_kb": int(doc["nextpnr_peak_rss_kb"]),
            "fmax_mhz": doc["fmax_mhz"],
            "finished": True,
            "layers": None,
            "note": "One controller block, not a 1/2/4-layer slice of chip_top_fpga.",
        })
    luts = [row["lut4"] for row in ecp5]
    walls = [row["nextpnr_wall_s"] for row in ecp5]
    rss = [row["nextpnr_peak_rss_kb"] for row in ecp5]

    proj3 = _load("physical_proj.json")
    proj1 = _load("physical_proj_proj1.json")
    proj3r = _load("physical_proj_proj3r.json")
    synth = _load("physical_proj_synth.json")

    return {
        "two_layer_slice": "not run",
        "nextpnr_xilinx": {
            "tool": "nextpnr-xilinx 1.0.0",
            "placer": "static",
            "router": "router2",
            "clock_period_ns": 11.111,
            "points": [
                {
                    "layers": 1,
                    "macros": 80,
                    "source": "results/fpga_slice1_static_10h.json",
                    "wall": "censored at 10 h",
                    "peak_rss_kb": None,
                    "placement": one["placement"],
                    "preroute_fmax_mhz": one["preroute_fmax_mhz"],
                    "router_overuse": one["router_overuse"],
                    "concurrent_with_the_other_row": True,
                    "swap_in_use_gb": one["swap_in_use_gb"],
                },
                {
                    "layers": 4,
                    "macros": 320,
                    "source": "results/fpga_full_static_10h.json",
                    "wall": "censored at 10 h",
                    "peak_rss_kb": None,
                    "placement": four["placement"],
                    "preroute_fmax_mhz": four["preroute_fmax_mhz"],
                    "router_overuse": four["router_overuse"],
                    "concurrent_with_the_other_row": True,
                    "swap_in_use_gb": four["swap_in_use_gb"],
                },
            ],
            "runtime_fit": None,
            "memory_fit": None,
            "congestion_fit": None,
            "why_no_fit": (
                "Layer 2 was not run. Both measured walls are the same 10 h "
                "cap, and the two jobs shared a 15 GB box with 5 GB of swap, "
                "so RSS is not separable. Overuse was logged at iterations "
                "6-8 for 1 layer and 1-3 for 4 layers. Those are not the same "
                "point on a route, so they are not a slope versus size."
            ),
        },
        "nextpnr_ecp5": {
            "points": ecp5,
            "runtime_fit_vs_lut4": _loglog(luts, walls),
            "memory_fit_vs_lut4": _loglog(luts, rss),
            "congestion_fit": None,
            "why_congestion_unfitted": (
                "These three routes finished. The JSON files do not record "
                "overused wires. fmax falls from the tile to the projection, "
                "and that is timing, not a congestion count."
            ),
            "confounded_by_device": (
                "tile and slice are the 25k part (24,288 LUT4). proj is the "
                "45k part (43,848 LUT4). The largest point changed parts."
            ),
            "not_a_layer_sweep": True,
        },
        "openroad": {
            "layer_sweep": "not run",
            "tile_and_slice_wall": "not recorded",
            "points": [
                {
                    "design": "proj_ctrl Yosys",
                    "source": "results/physical_proj_synth.json",
                    "cells_after_abc": synth["cell_count"],
                    "wall": synth["wall_clock"],
                    "peak_rss_kb": synth["maximum_resident_set_size_kbytes"],
                    "label": "measured",
                },
                {
                    "design": "proj1",
                    "source": "results/physical_proj_proj1.json",
                    "wall": proj1["runtime"]["librelane_wall_clock"],
                    "peak_rss_kb": proj1["runtime"]["librelane_maximum_resident_set_size_kbytes"],
                    "stdcells": proj1["cells"].get("design__instance__count__stdcell"),
                    "label": "measured",
                    "note": "Same controller as proj3, tighter die, failed setup.",
                },
                {
                    "design": "proj3",
                    "source": "results/physical_proj.json",
                    "wall": proj3["runtime"]["librelane_wall_clock"],
                    "peak_rss_kb": proj3["runtime"]["librelane_maximum_resident_set_size_kbytes"],
                    "label": "measured",
                },
                {
                    "design": "proj3r",
                    "source": "results/physical_proj_proj3r.json",
                    "wall": proj3r["runtime"]["librelane_wall_clock"],
                    "peak_rss_kb": proj3r["runtime"]["librelane_maximum_resident_set_size_kbytes"],
                    "stdcells": proj3r["cells"]["design__instance__count__stdcell"],
                    "label": "measured_resume",
                    "note": "Resume from RepairDesignPostGRT, not a fresh place.",
                },
                {
                    "design": "proj2",
                    "source": "docs/asic-flow.md",
                    "wall": "25:03",
                    "peak_rss": "13.88 GB",
                    "label": "oom_killed",
                    "note": "Recorded in docs/asic-flow.md as 13.88 GB, then killed. Not a larger model. No JSON of its own.",
                },
            ],
            "runtime_fit": None,
            "memory_fit": None,
            "congestion_fit": None,
            "why_no_fit": (
                "Tile and slice_ctrl have no recorded wall time. The proj "
                "rows are one controller with different floorplans, not 1, 2, "
                "and 4 layers. proj3r's RSS is a resume. No routed congestion "
                "count was saved against design size."
            ),
        },
        "slice2_commands": {
            "do_not_launch_beside_the_full_model": True,
            "place_first": (
                "CLK_NS is applied when the XDC is written. STAGE=route does "
                "not read that XDC. The clock in the placed JSON is the one "
                "from STAGE=place. A route-only line with CLK_NS=40 does not "
                "retarget a placement made at 11.111 ns, and it refuses to "
                "start if runs/fpga/slice2/chip_placed.json is missing."
            ),
            "worktree": [
                "git worktree add /workspace/taalas-research/slice2 main",
                "cd /workspace/taalas-research/slice2",
            ],
            "place": "LAYERS=2 STAGE=place CLK_NS=40 PLACER=static fpga/run_xc7_box.sh slice",
            "route": "LAYERS=2 STAGE=route CLK_NS=40 ROUTER=router1 fpga/run_xc7_box.sh slice",
            "router1": "untried on this design",
        },
    }


def write_plot(doc: dict, path: Path) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    ecp5 = doc["nextpnr_ecp5"]["points"]
    fit = doc["nextpnr_ecp5"]["runtime_fit_vs_lut4"]
    fig, axes = plt.subplots(1, 2, figsize=(7.4, 3.1))
    xs = [row["lut4"] for row in ecp5]
    ys = [row["nextpnr_wall_s"] for row in ecp5]
    axes[0].scatter(xs, ys, color="black", zorder=3)
    for row in ecp5:
        axes[0].annotate(row["block"], (row["lut4"], row["nextpnr_wall_s"]), fontsize=8,
                         textcoords="offset points", xytext=(4, 4))
    grid = [min(xs) * (max(xs) / min(xs)) ** (i / 20) for i in range(21)]
    axes[0].plot(
        grid,
        [math.exp(fit["intercept_ln"] + fit["slope_log_y_vs_log_x"] * math.log(x)) for x in grid],
        color="0.4",
    )
    axes[0].set_xscale("log")
    axes[0].set_yscale("log")
    axes[0].set_xlabel("LUT4")
    axes[0].set_ylabel("nextpnr seconds")
    axes[0].set_title("ECP5 0.8, three blocks", fontsize=9)

    ax = axes[1]
    for row, style in zip(doc["nextpnr_xilinx"]["points"], ("o", "s")):
        iters = [p["iter"] for p in row["router_overuse"]]
        over = [p["overused"] for p in row["router_overuse"]]
        n = row["layers"]
        ax.plot(iters, over, marker=style, label=f"{n} layer" if n == 1 else f"{n} layers")
    ax.set_xlabel("router iteration")
    ax.set_ylabel("overused wires")
    ax.set_title("Xilinx, different iterations", fontsize=9)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def main() -> None:
    doc = build()
    out = RESULTS / "scaling.json"
    out.write_text(json.dumps(doc, indent=2) + "\n")
    plot = RESULTS / "scaling.pdf"
    write_plot(doc, plot)
    fit = doc["nextpnr_ecp5"]["runtime_fit_vs_lut4"]
    print(
        f"xilinx fit: {doc['nextpnr_xilinx']['runtime_fit']}; "
        f"ecp5 wall slope {fit['slope_log_y_vs_log_x']:.3f}; "
        f"2-layer: {doc['two_layer_slice']}"
    )
    print(f"wrote {out}")
    print(f"wrote {plot}")


if __name__ == "__main__":
    main()
