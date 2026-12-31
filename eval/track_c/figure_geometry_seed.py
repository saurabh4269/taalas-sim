#!/usr/bin/env python3
"""Main figure: PR16 packed counts stable vs occupancy/fmax under seed change."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import matplotlib.pyplot as plt
import numpy as np

# Colorblind-safe (IBM)
CB = ("#648fff", "#785ef0", "#dc267f", "#fe6100", "#ffb000")

IEEE_COL_WIDTH_IN = 3.5
FIG_HEIGHT_IN = 4.2


def render_geometry_seed_figure(doc: dict[str, Any], dest: Path) -> dict[str, Any]:
    sv = doc["pr16_seed_variability"]["summary"]
    comps = doc["pr16_seed_variability"]["comparisons"]
    n = doc["pr16_seed_variability"]["comparison_count"]
    fmax_deltas = [c["delta_routed_fmax_mhz"] for c in comps]
    occ_deltas = [c["delta_occupied_lut_positions"] for c in comps if c["delta_occupied_lut_positions"] is not None]

    fig, axes = plt.subplots(2, 1, figsize=(IEEE_COL_WIDTH_IN, FIG_HEIGHT_IN), height_ratios=[1.0, 1.35])

    # Panel A: equality counts across 40 PR16 seed-change comparisons
    ax = axes[0]
    labels = ["Packed\nLUTX", "Packed\nFFX", "BRAM\ncounts", "Occ.\nLUT pos.", "nextpnr\nfmax"]
    equal = [
        sv["packed_lutx_equal"],
        sv["packed_ffx_equal"],
        sv["bram_counts_equal"],
        sv["occupied_lut_positions_equal"],
        sv["routed_fmax_equal"],
    ]
    xs = np.arange(len(labels))
    ax.bar(xs - 0.2, equal, width=0.38, color=CB[0], label="Equal")
    ax.bar(xs + 0.2, [n - e for e in equal], width=0.38, color=CB[2], label="Differ")
    ax.set_xticks(xs)
    ax.set_xticklabels(labels, fontsize=8)
    ax.set_ylabel("Comparisons (of {})".format(n))
    ax.set_ylim(0, n + 4)
    ax.set_title("(a) PR16: seed 7 vs 13/29 (non-LOGIC)", fontsize=9)
    for i, e in enumerate(equal):
        ax.text(i - 0.2, e + 0.5, str(e), ha="center", fontsize=7)
        ax.text(i + 0.2, n - e + 0.5, str(n - e), ha="center", fontsize=7)
    ax.legend(fontsize=7, loc="upper right")

    # Panel B: |Δfmax| and |Δocc| per comparison
    ax = axes[1]
    order = sorted(range(len(fmax_deltas)), key=lambda i: fmax_deltas[i])
    ax.scatter(
        list(range(len(fmax_deltas))),
        [fmax_deltas[i] for i in order],
        s=28,
        c=CB[4],
        label="|Δ fmax| (MHz, nextpnr-timed)",
        zorder=3,
    )
    ax.axhline(
        sv["mean_abs_delta_routed_fmax_mhz"],
        color=CB[4],
        linestyle="--",
        linewidth=1,
        label=f"mean |Δfmax| = {sv['mean_abs_delta_routed_fmax_mhz']:.2f} MHz",
    )
    ax2 = ax.twinx()
    if occ_deltas and len(occ_deltas) == len(fmax_deltas):
        ax2.scatter(
            list(range(len(occ_deltas))),
            [occ_deltas[i] for i in order],
            s=22,
            facecolors="none",
            edgecolors=CB[1],
            label="|Δ occ. LUT| (post-place)",
        )
        ax2.set_ylabel("Occ. LUT Δ (measured EDA)", fontsize=8, color=CB[1])
        ax2.tick_params(axis="y", labelcolor=CB[1])
    ax.set_xlabel("Comparison index (sorted by |Δfmax|)")
    ax.set_ylabel("MHz", fontsize=8)
    ax.set_title("(b) Physical occupancy and timing move under seed alone", fontsize=9)
    lines1, lab1 = ax.get_legend_handles_labels()
    lines2, lab2 = ax2.get_legend_handles_labels()
    ax.legend(lines1 + lines2, lab1 + lab2, fontsize=6, loc="upper left")

    t16 = doc["t16_pr16_transfer"]["seeds_all_available"]["non_logic_inferred"]
    p7 = doc["pilot7_t2_transfer"]["transfer"]["non_logic_inferred"]
    series = (doc.get("series") or {}).get("series_id", "linear_layout_historical")
    fig.text(
        0.02,
        0.01,
        f"Series: {series} (linear coefficient packing; not S0 OP schedule). "
        f"T16→PR16 non-LOGIC coord. match {t16['coordinates_exact']}/{t16['n']}; "
        f"PILOT7→T2 {p7['coordinates_exact']}/{p7['n']}. "
        "Discovery evidence; functional equivalence under separate verification.",
        fontsize=6,
        color="#444444",
    )
    fig.tight_layout(rect=(0, 0.04, 1, 1))
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(dest, format="pdf", bbox_inches="tight")
    png = dest.with_suffix(".png")
    fig.savefig(png, dpi=200, bbox_inches="tight")
    plt.close(fig)
    return {
        "pdf": str(dest),
        "png": str(png),
        "evidence_label": "measured_eda nextpnr-timed / post-place occupancy",
        "n_comparisons": n,
    }