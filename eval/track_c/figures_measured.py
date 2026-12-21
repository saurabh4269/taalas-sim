#!/usr/bin/env python3
"""Track C figures from measured PILOT7 pilot7_c6 summary (PDF + PNG)."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "paper" / "figures"
SUMMARY_PATH = ROOT / "results" / "pilot7_c6_full_summary.json"

PROVENANCE = "nextpnr-timed (openXC7, XC7A200T-1SBG484C)"

# Okabe–Ito colorblind-safe
COLORS = {
    "init_p": "#0072B2",
    "init_s": "#E69F00",
    "logic_inferred": "#009E73",
    "dist": "#CC79A7",
    "bram": "#D55E00",
    "free": "#999999",
}
LABELS = {
    "init_p": "INIT-P",
    "init_s": "INIT-S",
    "logic_inferred": "LOGIC",
    "dist": "LUTRAM",
    "bram": "BRAM",
    "free": "FREE",
}

plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "legend.fontsize": 8,
    }
)


def _load_summary(path: Path = SUMMARY_PATH) -> dict:
    return json.loads(path.read_text())


def _series_by_family(summary: dict, *, fit_only: bool) -> dict[str, dict[str, list]]:
    """For each family, P values and metrics (P8 = mean across seeds)."""
    rows = summary["rows"]
    p_vals = sorted({int(r["P"]) for r in rows})
    families = sorted({r["family"] for r in rows if (r["fit_eligible"] or not fit_only)})
    out: dict[str, dict[str, list]] = {}
    for fam in families:
        if fit_only and fam == "free":
            continue
        lut, fmax, tp = [], [], []
        for p in p_vals:
            pts = [r for r in rows if r["family"] == fam and r["P"] == p]
            if p == 8:
                luts = [r["lut_slice_lutx"] for r in pts if r.get("lut_slice_lutx") is not None]
                fms = [r["fmax_mhz"] for r in pts if r.get("fmax_mhz") is not None]
                tps = [r["throughput_macs_per_s"] for r in pts if r.get("throughput_macs_per_s") is not None]
                lut.append(sum(luts) / len(luts) if luts else float("nan"))
                fmax.append(sum(fms) / len(fms) if fms else float("nan"))
                tp.append(sum(tps) / len(tps) if tps else float("nan"))
            else:
                r7 = next((r for r in pts if r["seed"] == 7), None)
                lut.append(r7["lut_slice_lutx"] if r7 else float("nan"))
                fmax.append(r7["fmax_mhz"] if r7 else float("nan"))
                tp.append(r7["throughput_macs_per_s"] if r7 else float("nan"))
        out[fam] = {"p": p_vals, "lut": lut, "fmax": fmax, "throughput": tp}
    return out


def _save(fig: plt.Figure, stem: str) -> list[Path]:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    paths = [OUT_DIR / f"{stem}.pdf", OUT_DIR / f"{stem}.png"]
    fig.savefig(paths[0], bbox_inches="tight")
    fig.savefig(paths[1], dpi=200, bbox_inches="tight")
    plt.close(fig)
    return paths


def figure_lut_vs_p(summary: dict) -> Path:
    series = _series_by_family(summary, fit_only=True)
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for fam, data in series.items():
        ax.plot(
            data["p"],
            data["lut"],
            marker="o",
            label=LABELS.get(fam, fam),
            color=COLORS.get(fam, "#333333"),
        )
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Slice LUTX (nextpnr util)")
    ax.set_xscale("log", base=2)
    ax.set_xticks(series[next(iter(series))]["p"])
    ax.set_xticklabels([str(p) for p in series[next(iter(series))]["p"]])
    ax.legend(loc="best", ncol=2)
    ax.set_title("Storage family LUT vs P")
    fig.text(0.5, 0.01, PROVENANCE, ha="center", fontsize=8, color="#444444")
    fig.tight_layout(rect=[0, 0.03, 1, 1])
    return _save(fig, "track_c_lut_vs_p")[0]


def figure_fmax_vs_p(summary: dict) -> Path:
    series = _series_by_family(summary, fit_only=True)
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for fam, data in series.items():
        ax.plot(
            data["p"],
            data["fmax"],
            marker="s",
            label=LABELS.get(fam, fam),
            color=COLORS.get(fam, "#333333"),
        )
    ax.axhline(100.0, color="#666666", linestyle="--", linewidth=0.8, label="100 MHz OOC target")
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Routed Fmax (MHz)")
    ax.set_xscale("log", base=2)
    ax.set_xticks(series[next(iter(series))]["p"])
    ax.set_xticklabels([str(p) for p in series[next(iter(series))]["p"]])
    ax.legend(loc="best", ncol=2)
    ax.set_title("Post-route Fmax vs P")
    fig.text(0.5, 0.01, PROVENANCE, ha="center", fontsize=8, color="#444444")
    fig.tight_layout(rect=[0, 0.03, 1, 1])
    return _save(fig, "track_c_fmax_vs_p")[0]


def figure_pareto(summary: dict) -> Path:
    series = _series_by_family(summary, fit_only=True)
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for fam, data in series.items():
        ax.scatter(
            data["lut"],
            data["fmax"],
            label=LABELS.get(fam, fam),
            color=COLORS.get(fam, "#333333"),
            s=40,
        )
        for p, x, y in zip(data["p"], data["lut"], data["fmax"]):
            ax.annotate(f"P{p}", (x, y), fontsize=7, alpha=0.75)
    ax.set_xlabel("Slice LUTX")
    ax.set_ylabel("Routed Fmax (MHz)")
    ax.legend(loc="best", ncol=2)
    ax.set_title("LUT vs Fmax (P labeled)")
    fig.text(0.5, 0.01, PROVENANCE, ha="center", fontsize=8, color="#444444")
    fig.tight_layout(rect=[0, 0.03, 1, 1])
    return _save(fig, "track_c_pareto")[0]


def render_pilot7_c6_figures(summary: dict | None = None) -> list[Path]:
    doc = summary or _load_summary()
    return [
        figure_lut_vs_p(doc),
        figure_fmax_vs_p(doc),
        figure_pareto(doc),
    ]


def main() -> None:
    paths = render_pilot7_c6_figures()
    for p in paths:
        print(p)


if __name__ == "__main__":
    main()