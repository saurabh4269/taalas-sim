#!/usr/bin/env python3
"""Multi-seed fmax variance for pilot7_clean_v1 (measured_eda nextpnr-timed)."""

from __future__ import annotations

import json
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.analysis import T2_PREREGISTERED_BLIND_SEEDS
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


def aggregate_seed_fmax_for_cohort(
    receipts: Sequence[dict[str, Any]],
    *,
    cohort: str,
    replication_ps: Sequence[int],
    compare_family_gap: bool = True,
) -> dict[str, Any]:
    """Per (P, family): mean/min/max fmax across implementation seeds."""
    if cohort == "pilot7_clean_v1":
        allowed_seeds = set(T2_PREREGISTERED_BLIND_SEEDS)
    elif cohort == "t2_clean_v1":
        allowed_seeds = set(T2_PREREGISTERED_BLIND_SEEDS)
    else:
        allowed_seeds = None
    buckets: dict[tuple[int, str], list[tuple[int, float]]] = defaultdict(list)
    for rec in receipts:
        p = int(rec.get("read_parallelism_p") or 0)
        if p not in replication_ps:
            continue
        style = str(rec.get("storage_style") or "").lower()
        seed = int((rec.get("seed") or {}).get("implementation") or 0)
        if allowed_seeds is not None and seed not in allowed_seeds:
            continue
        buckets[(p, style)].append((seed, _fmax_mhz(rec)))

    rows: list[dict[str, Any]] = []
    swing_by_p: dict[int, float] = {}
    gap_by_p: dict[int, float] = {}

    for p in replication_ps:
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

    seed_swing_exceeds_family_gap = False
    if compare_family_gap:
        seed_swing_exceeds_family_gap = any(
            swing_by_p.get(p, 0.0) > gap_by_p.get(p, 0.0) for p in replication_ps
        )
    return {
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "cohort": cohort,
        "replication_ps": list(replication_ps),
        "implementation_seeds": sorted(
            {
                int((r.get("seed") or {}).get("implementation") or 0)
                for r in receipts
                if int((r.get("seed") or {}).get("implementation") or 0) > 0
            }
        ),
        "rows": rows,
        "per_p_family_mean_gap_mhz": {str(k): round(v, 2) for k, v in gap_by_p.items()},
        "per_p_max_seed_swing_mhz": {str(k): round(v, 2) for k, v in swing_by_p.items()},
        "seed_swing_exceeds_family_gap": seed_swing_exceeds_family_gap,
        "note": (
            "Per (P, family): seed swing is max−min routed fmax across implementation seeds "
            "(measured_eda, nextpnr-timed). Family gap is spread of family mean fmax at fixed P."
        ),
    }


def aggregate_seed_fmax(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
    return aggregate_seed_fmax_for_cohort(
        receipts,
        cohort="pilot7_clean_v1",
        replication_ps=REPLICATION_PS,
        compare_family_gap=True,
    )


T2_REPLICATION_PS = (4, 8, 16, 32, 64)


def aggregate_t2_seed_fmax(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
    doc = aggregate_seed_fmax_for_cohort(
        receipts,
        cohort="t2_clean_v1",
        replication_ps=T2_REPLICATION_PS,
        compare_family_gap=False,
    )
    doc["implementation_seeds_note"] = (
        "Means/min/max/swing use implementation seeds 7/13/29 only (evaluation_membership "
        "seed_replication_t2_diagnostic)."
    )
    return doc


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
    if summary.get("seed_swing_exceeds_family_gap"):
        lines.append(
            "{\\footnotesize Measured\\_eda nextpnr-timed: per-family seed swing "
            "exceeds the cross-family mean fmax gap at one or more "
            "$P\\in\\{8,16,32\\}$.}"
        )
    return "\n".join(lines) + "\n"


def render_seed_variance_figure(
    summary: dict[str, Any],
    dest: Path,
    *,
    panel_ps: Sequence[int] | None = None,
) -> None:
    import matplotlib.pyplot as plt

    rows = summary.get("rows") or []
    if not rows:
        return
    panel_ps = tuple(panel_ps or summary.get("replication_ps") or REPLICATION_PS)
    n = len(panel_ps)
    fig, axes = plt.subplots(1, n, figsize=(3.5 * n, 3.6), sharey=True)
    if n == 1:
        axes = [axes]
    for ax, p in zip(axes, panel_ps):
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
        ax.set_ylabel("Routed fmax (MHz, nextpnr-timed)" if p == panel_ps[0] else "")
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


def aggregate_seed_fmax_ten_seed(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
    """PILOT7 P8 BRAM etc. over full ADR-097 seed set (secondary to 7/13/29 panel)."""
    from eval.track_c.seed_replication_report import ALL_SEEDS

    return aggregate_seed_fmax_for_cohort(
        receipts,
        cohort="pilot7_clean_v1_ten_seed",
        replication_ps=REPLICATION_PS,
        compare_family_gap=False,
    )


def write_seed_variance_outputs(
    receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path,
) -> dict[str, Path]:
    summary = aggregate_seed_fmax(receipts)
    summary["implementation_seeds_note"] = "Means/min/max/swing use seeds 7/13/29 only (Figure 3 panel)."
    summary["pilot7_p8_bram_median_mhz_three_seed"] = None
    for row in summary.get("rows") or []:
        if row.get("read_parallelism_p") == 8 and row.get("storage_style") == "bram":
            vals = [
                _fmax_mhz(rec)
                for rec in receipts
                if int(rec.get("read_parallelism_p") or 0) == 8
                and str(rec.get("storage_style") or "").lower() == "bram"
                and int((rec.get("seed") or {}).get("implementation") or 0) in set(REPLICATION_SEEDS)
            ]
            summary["pilot7_p8_bram_median_mhz_three_seed"] = (
                round(statistics.median(vals), 2) if vals else row.get("fmax_mhz_mean")
            )
    ten_seed = aggregate_seed_fmax_ten_seed(receipts)
    for row in ten_seed.get("rows") or []:
        if row.get("read_parallelism_p") == 8 and row.get("storage_style") == "bram":
            summary["pilot7_p8_bram_mean_mhz_ten_seed"] = row.get("fmax_mhz_mean")
    out_dir.mkdir(parents=True, exist_ok=True)
    paths = {
        "json": out_dir / "seed_variance_pilot7_clean_v1.json",
        "tex": out_dir / "table_seed_variance.tex",
        "figure": out_dir / "figures" / "track_c_seed_fmax_variance.png",
    }
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(paths["json"], summary)
    paths["tex"].write_text(seed_variance_tex(summary))
    render_seed_variance_figure(summary, paths["figure"], panel_ps=REPLICATION_PS)
    return paths


def write_t2_seed_variance_outputs(
    receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path,
) -> dict[str, Path]:
    summary = aggregate_t2_seed_fmax(receipts)
    out_dir.mkdir(parents=True, exist_ok=True)
    paths = {
        "json": out_dir / "seed_variance_t2_clean_v1.json",
        "tex": out_dir / "table_seed_variance_t2.tex",
        "figure": out_dir / "figures" / "track_c_t2_seed_fmax_variance.png",
    }
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(paths["json"], summary)
    paths["tex"].write_text(seed_variance_tex(summary))
    render_seed_variance_figure(summary, paths["figure"], panel_ps=T2_REPLICATION_PS)
    return paths