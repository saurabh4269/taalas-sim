#!/usr/bin/env python3
"""Regenerate paper figures from results/*.json and storage model output.

Run via: make paper-figs  (or python3 paper/figs/paper_pipeline.py)

Every plotted point carries an evidence label; marker shape follows
paper/figs/evidence_styles.py so projected curves cannot pass as measured.
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

RES = ROOT / "results"
OUT = Path(__file__).resolve().parent

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

from eval.receipts import discover_p_sweep, measured_points
from eval.storage_model import P_SWEEP, build_document

from evidence_styles import apply_scatter
from make_figs import block_diagram, dataflow, utilization


def load(name: str) -> dict:
    return json.loads((RES / name).read_text())


def crossover_figure(path: Path) -> None:
    n_trits = 2048
    p_values = [p for p in P_SWEEP if p <= 128]
    doc = build_document(n_trits=n_trits, p_values=tuple(p_values))
    macro = doc["macro_tile_lut_vs_bram"]

    fig, ax = plt.subplots(figsize=(7.16, 3.2))
    for style, color_hint in (
        ("lut_init", "#4c78a8"),
        ("bram", "#59a14f"),
        ("distributed_rom", "#8d6a9f"),
        ("constant_folded", "#e07a5f"),
    ):
        xs = []
        ys = []
        for p in p_values:
            row = next(
                r
                for r in doc["predictions"]
                if r["storage_style"] == style and r["read_parallelism_p"] == p
            )
            xs.append(p)
            ys.append(row["lut_sites"])
        ax.plot(
            xs,
            ys,
            linestyle=":",
            color=color_hint,
            marker="^",
            markerfacecolor="none",
            label=f"{style} (projected model)",
            zorder=2,
        )

    measured = measured_points(RES)
    by_key: dict[tuple[int, str], dict] = {}
    for row in measured:
        by_key[(row["p"], row["style"])] = row
    for (p, style), row in sorted(by_key.items()):
        apply_scatter(
            ax,
            [p],
            [row["lut_sites"]],
            row["label"],
            s=55,
        )
        ax.annotate(
            style,
            (p, row["lut_sites"]),
            fontsize=6,
            textcoords="offset points",
            xytext=(3, 3),
        )

    fsx = macro.get("first_sign_change_lut_minus_bram")
    if fsx is not None:
        ax.axvline(fsx, color="#888888", linestyle="--", linewidth=0.8, zorder=1)
        ax.text(
            fsx,
            ax.get_ylim()[1] * 0.95,
            f"first sign change P={fsx}",
            fontsize=7,
            ha="center",
            va="top",
            rotation=90,
        )
    elif macro.get("dominance_bram_lut_sites_lower") and not macro.get(
        "dominance_lut_init_lut_sites_lower"
    ):
        ax.text(
            0.02,
            0.98,
            "projected: BRAM LUT-site total lower at all swept P (no sign change)",
            transform=ax.transAxes,
            fontsize=6,
            va="top",
            ha="left",
        )

    ax.set_xlabel("Read parallelism P (trits/cycle)")
    ax.set_ylabel("Projected LUT sites (INIT leaves + read mux + control)")
    ax.set_title(
        "Fig. A: projected LUT-site model vs P; overlays are packed SLICE_LUTX cells (lut arm not LUT6_2)"
    )
    ax.set_xscale("log", base=2)
    ax.legend(fontsize=6, loc="upper left")
    fig.tight_layout(pad=0.35)
    fig.savefig(path, bbox_inches="tight")
    plt.close(fig)


def scaling_figure(path: Path) -> None:
    doc = load("scaling.json")
    fig, axes = plt.subplots(1, 2, figsize=(7.4, 3.1))

    ecp5 = doc["nextpnr_ecp5"]["points"]
    fit = doc["nextpnr_ecp5"]["runtime_fit_vs_lut4"]
    xs = [row["lut4"] for row in ecp5]
    ys = [row["nextpnr_wall_s"] for row in ecp5]
    apply_scatter(axes[0], xs, ys, "measured", s=45)
    for row in ecp5:
        axes[0].annotate(
            row["block"],
            (row["lut4"], row["nextpnr_wall_s"]),
            fontsize=8,
            textcoords="offset points",
            xytext=(4, 4),
        )
    if fit:
        grid = [min(xs) * (max(xs) / min(xs)) ** (i / 20) for i in range(21)]
        axes[0].plot(
            grid,
            [
                math.exp(fit["intercept_ln"] + fit["slope_log_y_vs_log_x"] * math.log(x))
                for x in grid
            ],
            color="0.4",
            linestyle=":",
            label="descriptive fit",
        )
    axes[0].set_xscale("log")
    axes[0].set_yscale("log")
    axes[0].set_xlabel("LUT4")
    axes[0].set_ylabel("nextpnr seconds")
    axes[0].set_title("ECP5 0.8, three blocks", fontsize=9)
    axes[0].legend(fontsize=7)

    ax = axes[1]
    for row, style in zip(doc["nextpnr_xilinx"]["points"], ("o", "s")):
        iters = [p["iter"] for p in row["router_overuse"]]
        over = [p["overused"] for p in row["router_overuse"]]
        n = row["layers"]
        ax.plot(
            iters,
            over,
            marker=style,
            label=f"{n} layer" if n == 1 else f"{n} layers",
        )
    ax.set_xlabel("router iteration")
    ax.set_ylabel("overused wires")
    ax.set_title("Xilinx static runs (measured counters)", fontsize=9)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def val_training_figures() -> None:
    curves = RES / "training_curves.json"
    if not curves.is_file():
        return
    data = json.loads(curves.read_text())

    def series(key: str, field: str) -> tuple[list[int], list[float]]:
        pts = data[key]["val_points"]
        return [p["step"] for p in pts], [p[field] for p in pts]

    for field, fname, ylab in (
        ("val_loss", "val_loss.pdf", "Validation cross-entropy"),
        ("perplexity", "val_perplexity.pdf", "Validation perplexity"),
    ):
        fig, ax = plt.subplots(figsize=(6, 3.5))
        for name, label in (("fp", "FP baseline"), ("ternary", "BitNet b1.58")):
            xs, ys = series(name, field)
            ax.plot(xs, ys, label=label, linestyle="-", marker="o", markersize=3)
        ax.set_xlabel("Training step")
        ax.set_ylabel(ylab)
        ax.legend()
        ax.set_title(f"{ylab} (measured training run)")
        fig.tight_layout()
        fig.savefig(OUT / fname)
        plt.close(fig)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    block_diagram(OUT / "block.pdf")
    dataflow(OUT / "dataflow.pdf")
    utilization(OUT / "util.pdf")
    crossover_figure(OUT / "crossover.pdf")
    scaling_path = RES / "scaling.pdf"
    if (RES / "scaling.json").is_file():
        scaling_figure(scaling_path)
        if scaling_path.is_file():
            import shutil

            shutil.copy(scaling_path, OUT / "scaling.pdf")
    val_training_figures()
    # Manifest for paper build
    manifest = {
        "label": "generated",
        "figures": [
            "block.pdf",
            "dataflow.pdf",
            "util.pdf",
            "crossover.pdf",
            "scaling.pdf",
            "val_loss.pdf",
            "val_perplexity.pdf",
        ],
        "measured_receipts": len(discover_p_sweep(RES)),
        "storage_model": str(RES / "storage_model.json"),
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print("paper-figs wrote", OUT)


if __name__ == "__main__":
    main()