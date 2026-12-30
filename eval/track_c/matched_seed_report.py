#!/usr/bin/env python3
"""Matched-seed fmax deltas and tournament recommendation-failure rollups."""

from __future__ import annotations

import json
from collections import defaultdict
from pathlib import Path
from statistics import median
from typing import Any, Sequence

from eval.track_c.model import FAMILY_ORDER
from eval.track_c.tournament import TOURNAMENT_MATCHED_SEEDS

ROOT = Path(__file__).resolve().parents[2]

PRIORITY_PAIRS: tuple[tuple[str, str], ...] = (
    ("bram", "dist"),
    ("bram", "init_s"),
    ("bram", "init_p"),
    ("init_s", "init_p"),
)


def _fmax(rec: dict[str, Any]) -> float | None:
    v = (rec.get("resources") or {}).get("routed_fmax_mhz")
    return float(v) if v is not None else None


def matched_seed_fmax_deltas(
    receipts: Sequence[dict[str, Any]],
    *,
    pairs: Sequence[tuple[str, str]] = PRIORITY_PAIRS,
    seeds: Sequence[int] | None = None,
) -> list[dict[str, Any]]:
    seed_set = set(seeds) if seeds is not None else set(TOURNAMENT_MATCHED_SEEDS)
    index: dict[tuple[str, int, int, str], dict[str, Any]] = {}
    for rec in receipts:
        style = str(rec.get("storage_style") or "").lower()
        if style not in FAMILY_ORDER:
            continue
        seed = (rec.get("seed") or {}).get("implementation")
        if seed not in seed_set:
            continue
        image = str(rec.get("image_id") or "")
        p = int(rec.get("read_parallelism_p") or 0)
        index[(image, p, int(seed), style)] = rec

    out: list[dict[str, Any]] = []
    keys = {(image, p, seed) for (image, p, seed, _) in index}
    for image, p, seed in sorted(keys):
        for fa, fb in pairs:
            ra = index.get((image, p, seed, fa))
            rb = index.get((image, p, seed, fb))
            if not ra or not rb:
                continue
            fa_mhz = _fmax(ra)
            fb_mhz = _fmax(rb)
            if fa_mhz is None or fb_mhz is None:
                continue
            out.append(
                {
                    "image_id": image,
                    "read_parallelism_p": p,
                    "seed": seed,
                    "family_a": fa,
                    "family_b": fb,
                    "fmax_a_mhz": round(fa_mhz, 2),
                    "fmax_b_mhz": round(fb_mhz, 2),
                    "delta_a_minus_b_mhz": round(fa_mhz - fb_mhz, 2),
                    "label": "measured_eda",
                    "fmax_label": "nextpnr_timed",
                }
            )
    return out


def aggregate_seed_delta_medians(rows: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    buckets: dict[tuple[str, int, str, str], list[float]] = defaultdict(list)
    for row in rows:
        buckets[
            (
                str(row["image_id"]),
                int(row["read_parallelism_p"]),
                str(row["family_a"]),
                str(row["family_b"]),
            )
        ].append(float(row["delta_a_minus_b_mhz"]))
    agg: list[dict[str, Any]] = []
    for key in sorted(buckets):
        image, p, fa, fb = key
        vals = buckets[key]
        agg.append(
            {
                "image_id": image,
                "read_parallelism_p": p,
                "family_a": fa,
                "family_b": fb,
                "n_seeds": len(vals),
                "delta_median_mhz": round(median(vals), 2),
                "delta_min_mhz": round(min(vals), 2),
                "delta_max_mhz": round(max(vals), 2),
                "label": "measured_eda",
            }
        )
    return agg


def recommendation_failure_summary(tournament_report: dict[str, Any] | None) -> dict[str, Any]:
    if not tournament_report:
        return {"label": "unverified", "policies": {}}
    baseline_id = tournament_report.get("baseline_scenario_id")
    scenarios = tournament_report.get("scenarios") or {}
    baseline = scenarios.get(baseline_id or "", {})
    summ = baseline.get("policy_summary") or tournament_report.get("policy_summary") or {}
    policies: dict[str, Any] = {}
    for name, stats in summ.items():
        policies[name] = {
            "n_workloads": stats.get("n_workloads"),
            "n_evaluable_oracle": stats.get("n_evaluable_oracle"),
            "abstentions": stats.get("abstentions"),
            "infeasible_recommendations": stats.get("infeasible_recommendations"),
            "missing_measured_recommendations": stats.get("missing_measured_recommendations"),
            "false_feasible_rate": stats.get("false_feasible_rate"),
            "median_bounded_loss": stats.get("median_bounded_loss"),
            "label": stats.get("label", "measured_eda"),
        }
    return {
        "label": "measured_eda",
        "baseline_scenario_id": baseline_id,
        "matched_implementation_seeds": tournament_report.get("honesty", {}).get(
            "matched_implementation_seeds"
        ),
        "policies": policies,
    }


def write_matched_seed_bundle(
    receipts: Sequence[dict[str, Any]],
    tournament_report: dict[str, Any] | None,
    *,
    out_dir: Path,
) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    deltas = matched_seed_fmax_deltas(receipts)
    doc = {
        "label": "measured_eda",
        "paired_deltas": deltas,
        "aggregates": aggregate_seed_delta_medians(deltas),
        "recommendation_failures": recommendation_failure_summary(tournament_report),
    }
    path = out_dir / "matched_seed_timing_report.json"
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return {"matched_seed_json": path}