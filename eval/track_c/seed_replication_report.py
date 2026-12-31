#!/usr/bin/env python3
"""Ten-seed replication report: fmax distribution, winner stability, feasibility bound."""

from __future__ import annotations

import argparse
import json
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.matrix import TRACK_C_STORAGE_ARMS
from eval.track_c.near_crossover import BASELINE_SEEDS, Corner, default_seed10_corners

ROOT = Path(__file__).resolve().parents[2]
STYLE_TO_LABEL = {style: label for label, style in TRACK_C_STORAGE_ARMS}
ALL_SEEDS = (1, 2, 3, 5, 7, 11, 13, 17, 23, 29)


def _iqr(vals: Sequence[float]) -> float:
    if len(vals) < 4:
        return 0.0
    qs = statistics.quantiles(vals, n=4)
    return qs[2] - qs[0]


def _load_receipt(attempt: str, p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = ROOT / "results" / f"p_storage_P{p}_{style}_s{seed}_{attempt}.json"
    if not path.is_file():
        return None
    return json.loads(path.read_text())


def _fmax(doc: dict[str, Any]) -> float:
    val = (doc.get("resources") or {}).get("routed_fmax_mhz")
    if val is None:
        raise ValueError(f"missing routed_fmax_mhz on {doc.get('configuration_id')}")
    return float(val)


def _wire_overuse(doc: dict[str, Any]) -> int | None:
    res = doc.get("resources") or {}
    wo = res.get("wire_overuse")
    if wo is None:
        wo = (doc.get("route_evidence") or {}).get("wire_overuse")
    return int(wo) if wo is not None else None


def corner_distribution(corner: Corner, seeds: Sequence[int] = ALL_SEEDS) -> dict[str, Any]:
    fvals: list[float] = []
    wire: list[int] = []
    missing: list[int] = []
    for s in seeds:
        doc = _load_receipt(corner.attempt, corner.read_parallelism_p, corner.storage_style, s)
        if doc is None:
            missing.append(s)
            continue
        fvals.append(_fmax(doc))
        wo = _wire_overuse(doc)
        if wo is not None:
            wire.append(wo)
    if not fvals:
        raise SystemExit(f"no receipts for {corner.key()}")
    if wire and any(w != 0 for w in wire):
        raise SystemExit(f"wire_overuse != 0 for {corner.key()}: {wire}")
    ordered = sorted(fvals)
    return {
        "corner": corner.key(),
        "image_id": corner.image_id,
        "attempt": corner.attempt,
        "read_parallelism_p": corner.read_parallelism_p,
        "storage_style": corner.storage_style,
        "storage_label": corner.storage_label,
        "seeds_present": [s for s in seeds if s not in missing],
        "seeds_missing": missing,
        "n": len(fvals),
        "fmax_mhz_min": round(min(fvals), 2),
        "fmax_mhz_q1": round(statistics.quantiles(fvals, n=4)[0], 2) if len(fvals) >= 4 else round(min(fvals), 2),
        "fmax_mhz_median": round(statistics.median(fvals), 2),
        "fmax_mhz_q3": round(statistics.quantiles(fvals, n=4)[2], 2) if len(fvals) >= 4 else round(max(fvals), 2),
        "fmax_mhz_max": round(max(fvals), 2),
        "fmax_mhz_iqr": round(_iqr(fvals), 2),
        "fmax_mhz_mean": round(statistics.fmean(fvals), 2),
        "fmax_mhz_stdev": round(statistics.pstdev(fvals), 2) if len(fvals) > 1 else 0.0,
        "wire_overuse_max": max(wire) if wire else None,
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
    }


def winner_stability(
    attempt: str,
    p: int,
    seeds: Sequence[int] = ALL_SEEDS,
) -> dict[str, Any]:
    wins: dict[str, int] = defaultdict(int)
    used_seeds: list[int] = []
    for s in seeds:
        f_by_style: dict[str, float] = {}
        for _label, style in TRACK_C_STORAGE_ARMS:
            doc = _load_receipt(attempt, p, style, s)
            if doc is None:
                break
            f_by_style[style] = _fmax(doc)
        else:
            if len(f_by_style) != len(TRACK_C_STORAGE_ARMS):
                continue
            best_style = max(f_by_style, key=f_by_style.get)
            wins[best_style] += 1
            used_seeds.append(s)
    total = sum(wins.values()) or 1
    return {
        "attempt": attempt,
        "read_parallelism_p": p,
        "seeds_used": used_seeds,
        "seeds_require_all_families": True,
        "winner_fraction": {
            STYLE_TO_LABEL.get(st, st): round(wins[st] / total, 3) for st in sorted(wins)
        },
        "winner_count": dict(wins),
    }


def conservative_feasibility_bound(
    attempt: str,
    p: int,
    seeds: Sequence[int] = ALL_SEEDS,
) -> dict[str, Any]:
    """Per family: min routed fmax across seeds (lower envelope for timing claims)."""
    per_family: dict[str, Any] = {}
    for label, style in TRACK_C_STORAGE_ARMS:
        vals: list[float] = []
        for s in seeds:
            doc = _load_receipt(attempt, p, style, s)
            if doc is None:
                continue
            vals.append(_fmax(doc))
        if not vals:
            continue
        per_family[style] = {
            "storage_label": label,
            "feasibility_mhz_conservative": round(min(vals), 2),
            "fmax_mhz_median": round(statistics.median(vals), 2),
            "n_seeds": len(vals),
        }
    if not per_family:
        return {"attempt": attempt, "read_parallelism_p": p, "families": {}}
    leader = max(per_family.items(), key=lambda kv: kv[1]["feasibility_mhz_conservative"])
    return {
        "attempt": attempt,
        "read_parallelism_p": p,
        "families": per_family,
        "recommended_family": leader[0],
        "recommended_label": leader[1]["storage_label"],
        "conservative_lead_mhz": round(
            leader[1]["feasibility_mhz_conservative"]
            - max(
                v["feasibility_mhz_conservative"]
                for k, v in per_family.items()
                if k != leader[0]
            ),
            2,
        )
        if len(per_family) > 1
        else None,
        "note": "Conservative bound = per-family min fmax across seeds (nextpnr-timed, 100 MHz OOC).",
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
    }


def build_report(corners: Sequence[Corner], seeds: Sequence[int] = ALL_SEEDS) -> dict[str, Any]:
    corner_rows = [corner_distribution(c, seeds) for c in corners]
    widths = sorted({c.read_parallelism_p for c in corners})
    attempts = sorted({c.attempt for c in corners})
    stability = []
    feasibility = []
    for attempt in attempts:
        for p in widths:
            if any(c.attempt == attempt and c.read_parallelism_p == p for c in corners):
                stability.append(winner_stability(attempt, p, seeds))
            feasibility.append(conservative_feasibility_bound(attempt, p, seeds))
    seen_stab = {(s["attempt"], s["read_parallelism_p"]) for s in stability}
    for p in (16, 32):
        key = ("t2_clean_v1", p)
        if key in seen_stab:
            stability = [
                winner_stability("t2_clean_v1", p, BASELINE_SEEDS)
                if (s["attempt"], s["read_parallelism_p"]) == key
                else s
                for s in stability
            ]
        else:
            stability.append(winner_stability("t2_clean_v1", p, BASELINE_SEEDS))
    return {
        "schema": "seed_replication_report/1",
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "seeds": list(seeds),
        "baseline_seeds": list(BASELINE_SEEDS),
        "corners_selected": [c.key() for c in corners],
        "per_corner": corner_rows,
        "winner_stability": stability,
        "feasibility_bounds": feasibility,
    }


def markdown_table(report: dict[str, Any]) -> str:
    lines = [
        "| Cohort | P | Family | n | Min | Median | Max | IQR | σ |",
        "|--------|---|--------|---|-----|--------|-----|-----|---|",
    ]
    for row in report.get("per_corner") or []:
        lines.append(
            f"| {row['attempt']} | {row['read_parallelism_p']} | {row['storage_label']} | "
            f"{row['n']} | {row['fmax_mhz_min']:.2f} | {row['fmax_mhz_median']:.2f} | "
            f"{row['fmax_mhz_max']:.2f} | {row['fmax_mhz_iqr']:.2f} | {row['fmax_mhz_stdev']:.2f} |"
        )
    lines.append("")
    lines.append("**Winner stability (fraction of seeds, measured_eda nextpnr-timed):**")
    lines.append("")
    for stab in report.get("winner_stability") or []:
        fr = ", ".join(f"{k} {v:.0%}" for k, v in stab["winner_fraction"].items())
        n_seed = len(stab.get("seeds_used") or [])
        seed_note = (
            "3 baseline seeds 7/13/29"
            if stab.get("attempt") == "t2_clean_v1" and stab.get("read_parallelism_p") in (16, 32)
            else f"{n_seed} seeds with all five families"
        )
        lines.append(
            f"- `{stab['attempt']}` P={stab['read_parallelism_p']} "
            f"({seed_note}): {fr}"
        )
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-json", type=Path, default=ROOT / "results" / "seed_replication_report.json")
    ap.add_argument("--out-md", type=Path, default=ROOT / "results" / "seed_replication_table.md")
    args = ap.parse_args()
    corners = default_seed10_corners()
    report = build_report(corners)
    args.out_json.parent.mkdir(parents=True, exist_ok=True)
    args.out_json.write_text(json.dumps(report, indent=2) + "\n")
    args.out_md.write_text(markdown_table(report))
    print(args.out_json)
    print(args.out_md)


if __name__ == "__main__":
    main()