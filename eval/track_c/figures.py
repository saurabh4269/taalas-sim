#!/usr/bin/env python3
"""Publication figure templates for Track C (fixture data only)."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = Path(__file__).resolve().parent / "fixtures" / "example_sweep.json"
OUT_DIR = ROOT / "paper" / "figures" / "track_c_templates"

BANNER = "FIXTURE / EXAMPLE DATA — NOT MEASURED"


def _load_fixture(path: Path = FIXTURE) -> dict:
    return json.loads(path.read_text())


def _stamp(ax: plt.Axes, title: str) -> None:
    ax.set_title(title, fontsize=11)
    ax.text(
        0.5,
        0.5,
        BANNER,
        transform=ax.transAxes,
        fontsize=18,
        color="red",
        alpha=0.35,
        ha="center",
        va="center",
        rotation=20,
    )


def figure_lut_resources(data: dict, dest: Path) -> None:
    p_vals = data["p_values"]
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for name, series in data["series"].items():
        ax.plot(p_vals, series["lut_sites"], marker="o", label=name)
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Slice LUT sites (example)")
    ax.set_xscale("log", base=2)
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "LUT / BRAM / LUTRAM vs P (template)")
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_fmax(data: dict, dest: Path) -> None:
    p_vals = data["p_values"]
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for name, series in data["series"].items():
        ax.plot(p_vals, series["fmax_mhz"], marker="s", label=name)
    ax.axhline(100.0, color="gray", linestyle="--", linewidth=0.8, label="100 MHz target")
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Routed Fmax (MHz, example)")
    ax.set_xscale("log", base=2)
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "Fmax vs P (template)")
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_pareto(data: dict, dest: Path) -> None:
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for name, series in data["series"].items():
        ax.scatter(series["lut_sites"], series["fmax_mhz"], label=name)
        for p, x, y in zip(data["p_values"], series["lut_sites"], series["fmax_mhz"]):
            ax.annotate(f"P{p}", (x, y), fontsize=7, alpha=0.7)
    ax.set_xlabel("Slice LUT sites (example)")
    ax.set_ylabel("Routed Fmax (MHz, example)")
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "Pareto / crossover map (template)")
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def render_all(out_dir: Path | None = None) -> list[Path]:
    data = _load_fixture()
    out = out_dir or OUT_DIR
    out.mkdir(parents=True, exist_ok=True)
    paths = [
        out / "track_c_lut_vs_p_template.png",
        out / "track_c_fmax_vs_p_template.png",
        out / "track_c_pareto_template.png",
    ]
    figure_lut_resources(data, paths[0])
    figure_fmax(data, paths[1])
    figure_pareto(data, paths[2])
    return paths


def main() -> None:
    paths = render_all()
    for p in paths:
        print(p)


if __name__ == "__main__":
    main()