#!/usr/bin/env python3
"""Multi-seed fmax variance for pilot7_clean_v1 (measured_eda nextpnr-timed)."""

from __future__ import annotations

import json
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.matrix import TRACK_C_STORAGE_ARMS

REPLICATION_PS = (8, 16, 32)
REPLICATION_SEEDS = (7, 13, 29)
STYLE_TO_LABEL = {style: label for label, style in TRACK_C_STORAGE_ARMS if style != "free"}


def _fmax_mhz(receipt: dict[str, Any]) -> float:
    res = receipt.get("resources") or {}
    val = res.get("routed_fmax_mhz")
    if val is None:
        raise ValueError(f"missing routed_fmax_mhz on {receipt.get('configuration_id')}")
    return float(val)


def aggregate_seed_fmax(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
    """Per (P, family): mean/min/max fmax across implementation seeds."""
    buckets: dict[tuple[int, str], list[tuple[int, float]]] = defaultdict(list)
    for rec in receipts:
        p = int(rec.get("read_parallelism_p") or 0)
        if p not in REPLICATION_PS:
            continue
        style = str(rec.get("storage_style") or "").lower()
        seed = int((rec.get("seed") or {}).get("implementation") or 0)
        buckets[(p, style)].append((seed, _fmax_mhz(rec)))

    rows: list[dict[str, Any]] = []
    swing_by_p: dict[int, float] = {}
    gap_by_p: dict[int, float] = {}

    for p in REPLICATION_PS:
        family_means: list[float] = []
        max_swing = 0.0
        for style, label in STYLE_TO_LABEL.items():
            pts = sorted(buckets.get((p, style), []))
            if len(pts) < 2:
                continue
            fvals = [v for _s, v in pts]
            mean_f = statistics.fmean(fvals)
            min_f = min(fvals)
            max_f = max(fvals)
            swing = max_f - min_f
            max_swing = max(max_swing, swing)
            family_means.append(mean_f)
            rows.append(
                {
                    "read_parallelism_p": p,
                    "storage_style": style,
                    "storage_label": label,
                    "seeds": [s for s, _ in pts],
                    "fmax_mhz_mean": round(mean_f, 2),
                    "fmax_mhz_min": round(min_f, 2),
                    "fmax_mhz_max": round(max_f, 2),
                    "fmax_mhz_swing": round(swing, 2),
                    "label": "measured_eda",
                    "fmax_label": "nextpnr_timed",
                }
            )
        if family_means:
            gap_by_p[p] = max(family_means) - min(family_means)
            swing_by_p[p] = max_swing

    seed_swing_exceeds_family_gap = any(
        swing_by_p.get(p, 0.0) > gap_by_p.get(p, 0.0) for p in REPLICATION_PS
    )
    return {
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "cohort": "pilot7_clean_v1",
        "rows": rows,
        "per_p_family_mean_gap_mhz": {str(k): round(v, 2) for k, v in gap_by_p.items()},
        "per_p_max_seed_swing_mhz": {str(k): round(v, 2) for k, v in swing_by_p.items()},
        "seed_swing_exceeds_family_gap": seed_swing_exceeds_family_gap,
        "note": (
            "At each P, compares maximum per-family seed swing (max−min across seeds 7/13/29) "
            "to the spread of family mean fmax values (measured_eda, nextpnr-timed)."
        ),
    }


def seed_variance_tex(summary: dict[str, Any]) -> str:
    lines = [
        "% auto-generated; evidence: measured_eda nextpnr_timed",
        "\\begin{tabular}{@{}r l r r r r@{}}",
        "\\toprule",
        "$P$ & Family & Mean & Min & Max & Swing \\\\",
        "\\midrule",
    ]
    for row in summary.get("rows") or []:
        lines.append(
            f"{row['read_parallelism_p']} & {row['storage_label']} & "
            f"{row['fmax_mhz_mean']:.2f} & {row['fmax_mhz_min']:.2f} & "
            f"{row['fmax_mhz_max']:.2f} & {row['fmax_mhz_swing']:.2f} \\\\"
        )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    note = ""
    if summary.get("seed_swing_exceeds_family_gap"):
        note = (
            " \\\\ \\multicolumn{6}{p{0.92\\linewidth}}{\\footnotesize "
            "Measured\\_eda nextpnr-timed: per-family seed swing exceeds the "
            "cross-family mean fmax gap at one or more $P\\in\\{8,16,32\\}$.}"
        )
    return "\n".join(lines) + note + "\n"


def render_seed_variance_figure(summary: dict[str, Any], dest: Path) -> None:
    import matplotlib.pyplot as plt

    rows = summary.get("rows") or []
    if not rows:
        return
    fig, axes = plt.subplots(1, 3, figsize=(10.5, 3.6), sharey=True)
    for ax, p in zip(axes, REPLICATION_PS):
        sub = [r for r in rows if r["read_parallelism_p"] == p]
        labels = [r["storage_label"] for r in sub]
        means = [r["fmax_mhz_mean"] for r in sub]
        mins = [r["fmax_mhz_min"] for r in sub]
        maxs = [r["fmax_mhz_max"] for r in sub]
        xs = list(range(len(labels)))
        ax.bar(xs, means, color="#4c78a8", alpha=0.85, label="mean (seeds 7/13/29)")
        for i, (lo, hi) in enumerate(zip(mins, maxs)):
            ax.vlines(i, lo, hi, colors="#333333", linewidth=2)
        ax.set_xticks(xs)
        ax.set_xticklabels(labels, rotation=35, ha="right", fontsize=8)
        ax.set_title(f"P={p} (measured_eda)")
        ax.set_ylabel("Routed fmax (MHz, nextpnr-timed)" if p == REPLICATION_PS[0] else "")
    if summary.get("seed_swing_exceeds_family_gap"):
        fig.suptitle(
            "Seed swing exceeds cross-family mean gap at ≥1 width (pilot7_clean_v1)",
            fontsize=10,
            color="#8B4513",
        )
    fig.tight_layout()
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def write_seed_variance_outputs(
    receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path,
) -> dict[str, Path]:
    summary = aggregate_seed_fmax(receipts)
    out_dir.mkdir(parents=True, exist_ok=True)
    paths = {
        "json": out_dir / "seed_variance_pilot7_clean_v1.json",
        "tex": out_dir / "table_seed_variance.tex",
        "figure": out_dir / "figures" / "track_c_seed_fmax_variance.png",
    }
    paths["json"].write_text(json.dumps(summary, indent=2) + "\n")
    paths["tex"].write_text(seed_variance_tex(summary))
    render_seed_variance_figure(summary, paths["figure"])
    return paths