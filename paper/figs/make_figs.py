#!/usr/bin/env python3
"""Figures for paper/main.tex. Numbers are read from results/*.json.

The block diagram is the hierarchy in model/arch.py and docs/architecture.md:
four layers, seven projections, 64x32 macros, and the three signoff blocks.
It is not a micrograph.
"""

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "results"
OUT = Path(__file__).resolve().parent


def load(name):
    with open(RES / name) as f:
        return json.load(f)


def box(ax, x, y, w, h, text, fc):
    patch = FancyBboxPatch(
        (x, y),
        w,
        h,
        boxstyle="round,pad=0.012,rounding_size=0.02",
        facecolor=fc,
        edgecolor="#222222",
        linewidth=0.8,
        mutation_aspect=None,
    )
    ax.add_patch(patch)
    ax.text(
        x + w / 2,
        y + h / 2,
        text,
        ha="center",
        va="center",
        fontsize=7.2,
        color="#1a1a1a",
        linespacing=1.25,
    )


def arrow(ax, x0, y0, x1, y1):
    ax.annotate(
        "",
        xy=(x1, y1),
        xytext=(x0, y0),
        arrowprops=dict(arrowstyle="-|>", color="#333333", lw=0.8),
    )


def block_diagram(path):
    fig, ax = plt.subplots(figsize=(7.16, 3.15))
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")
    ink = "#f4f1ea"
    rom = "#d9e4f0"
    asic = "#e7f0e4"
    fpga = "#f6e6d4"

    box(ax, 0.02, 0.62, 0.22, 0.30, "4-layer character\nmodel\n128-d, 4 heads\nMLP 256", ink)
    arrow(ax, 0.24, 0.77, 0.30, 0.77)
    box(
        ax,
        0.30,
        0.62,
        0.30,
        0.30,
        "Ankhdjet masks\n655,360 weights\n320 macros, 64×32\n7 projections × 4",
        rom,
    )
    arrow(ax, 0.60, 0.77, 0.66, 0.86)
    arrow(ax, 0.60, 0.70, 0.66, 0.48)

    box(
        ax,
        0.66,
        0.70,
        0.32,
        0.26,
        "SKY130 routed layouts\ntile: mask on the die\nslice, proj_ctrl:\nROM is a port",
        asic,
    )
    box(
        ax,
        0.66,
        0.28,
        0.32,
        0.28,
        "FPGA\nECP5: LUT ROM, bitstream\nArtix-7: 32 weights / LUT6_2\nroute still open",
        fpga,
    )
    box(
        ax,
        0.02,
        0.08,
        0.58,
        0.40,
        "On the FPGA top only: Q16.16 attention,\nRMSNorm, RoPE, squared ReLU.\nTokens in, 32 logits out.\nASIC fabric is the ternary matmul.\nAttention stays in Python there.",
        ink,
    )
    fig.tight_layout(pad=0.15)
    fig.savefig(path, bbox_inches="tight")
    plt.close(fig)


def utilization(path):
    pack = load("fpga_full_pack_seqdiv.json")
    syn = load("fpga_full_shrunk_synth.json")
    ecp5 = [
        ("slice", load("fpga_slice.json")),
        ("tile", load("fpga_tile.json")),
        ("proj", load("fpga_proj.json")),
    ]

    artix_labels = [
        "SLICE_LUTX\n(packer)",
        "flip-flops\n(Yosys)",
        "RAMB36\n(Yosys)",
        "DSP48E1\n(Yosys)",
    ]
    artix_pct = [
        100.0 * pack["slice_lutx_used"] / pack["slice_lutx_avail"],
        100.0 * syn["ff"] / syn["device_ff"],
        100.0 * syn["bram36"] / syn["device_bram36"],
        100.0 * syn["dsp"] / syn["device_dsp"],
    ]
    artix_note = [
        f"{pack['slice_lutx_used']:,}/{pack['slice_lutx_avail']:,}",
        f"{syn['ff']:,}/{syn['device_ff']:,}",
        f"{syn['bram36']}/{syn['device_bram36']}",
        f"{syn['dsp']}/{syn['device_dsp']}",
    ]

    fig, axes = plt.subplots(1, 2, figsize=(7.16, 2.7), gridspec_kw={"width_ratios": [1.25, 1]})
    colors = ["#4c78a8", "#f2c14e", "#59a14f", "#e07a5f"]

    ax = axes[0]
    bars = ax.bar(range(4), artix_pct, color=colors, edgecolor="#222222", linewidth=0.4)
    ax.set_xticks(range(4), artix_labels, fontsize=7)
    ax.set_ylim(0, 118)
    ax.set_ylabel("Percent of xc7a200t", fontsize=8)
    ax.set_title("Artix-7 full model (not a routed fmax)", fontsize=8)
    ax.axhline(100, color="#888888", lw=0.4)
    for bar, pct, note in zip(bars, artix_pct, artix_note):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            bar.get_height() + 1.5,
            f"{pct:.1f}%\n{note}",
            ha="center",
            va="bottom",
            fontsize=6,
        )

    ax = axes[1]
    labels = [row["block"] for _, row in ecp5]
    pcts = [row["lut4_utilization_pct"] for _, row in ecp5]
    bars = ax.bar(range(3), pcts, color="#8d6a9f", edgecolor="#222222", linewidth=0.4)
    ax.set_xticks(range(3), labels, fontsize=8)
    ax.set_ylim(0, 118)
    ax.set_ylabel("LUT4 percent", fontsize=8)
    ax.set_title("ECP5 blocks with bitstreams", fontsize=8)
    for bar, row in zip(bars, (r for _, r in ecp5)):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            bar.get_height() + 1.5,
            f"{row['fmax_mhz']} MHz\n{row['lut4_total']:,}/{row['lut4_available']:,}",
            ha="center",
            va="bottom",
            fontsize=6,
        )

    for axis in axes:
        axis.tick_params(length=0)
        axis.spines["top"].set_visible(False)
        axis.spines["right"].set_visible(False)
    fig.tight_layout(pad=0.4)
    fig.savefig(path, bbox_inches="tight")
    plt.close(fig)


def dataflow(path):
    """One trit, three places it can live. Not a micrograph."""
    fig, ax = plt.subplots(figsize=(7.16, 2.55))
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")
    cols = [
        (0.02, "#e7f0e4", "SKY130 proj_ctrl\nROM is a port\nprecharge and bitlines\nare not in this die"),
        (0.35, "#f6e6d4", "ECP5 block\nLUT constants\nemulate the bitlines\nrow-shifted gate ROM"),
        (0.68, "#d9e4f0", "Artix-7 chip_core\nLUT6_2 row, then a mux\none signed add per clock\nQ16.16 around it"),
    ]
    for x, color, text in cols:
        box(ax, x, 0.18, 0.30, 0.64, text, color)
    ax.text(0.5, 0.08, "Same checkpoint. Three netlists. None of these boxes is a token rate.", ha="center", va="center", fontsize=8)
    fig.tight_layout(pad=0.15)
    fig.savefig(path, bbox_inches="tight")
    plt.close(fig)


def main():
    block_diagram(OUT / "block.pdf")
    utilization(OUT / "util.pdf")
    dataflow(OUT / "dataflow.pdf")


if __name__ == "__main__":
    main()
