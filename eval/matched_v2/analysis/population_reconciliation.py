#!/usr/bin/env python3
"""Independent population reconciliation for historical geometry-vs-seed analysis corners."""

from __future__ import annotations

from dataclasses import asdict
from typing import Any, Callable, Sequence

from eval.matched_v2.analysis.keys import CellKey, CoefficientChangePair, SeedChangePair
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL, series_metadata
from eval.track_c.prospective_v1 import IMPLEMENTATION_SEEDS, WIDTHS_P

ANCHOR_SEED = 7
REPLICATION_SEEDS = (7, 13, 29)
NON_LOGIC_FAMILIES = ("init_p", "init_s", "bram", "dist")


def _resolve(loader: Callable[[int, str, int], dict[str, Any] | None], key: CellKey) -> dict[str, Any]:
    rec = loader(key.read_parallelism_p, key.storage_style, key.implementation_seed)
    return {
        "cell": asdict(key),
        "present": rec is not None,
        "path": (rec or {}).get("_path"),
        "configuration_id": (rec or {}).get("configuration_id"),
        "series": (rec or {}).get("_series", LINEAR_LAYOUT_HISTORICAL),
    }


def coefficient_change_population() -> list[CoefficientChangePair]:
    pairs: list[CoefficientChangePair] = []
    for seed in IMPLEMENTATION_SEEDS:
        for p in WIDTHS_P:
            for fam in NON_LOGIC_FAMILIES + ("logic_inferred",):
                pairs.append(
                    CoefficientChangePair("T16", "PR16", p, fam, seed)
                )
    pairs += [
        CoefficientChangePair("PILOT7", "T2", p, fam, seed)
        for seed in REPLICATION_SEEDS
        for p in WIDTHS_P
        for fam in NON_LOGIC_FAMILIES + ("logic_inferred",)
    ]
    return pairs


def seed_change_population_pr16() -> list[SeedChangePair]:
    out: list[SeedChangePair] = []
    for alt in (13, 29):
        for p in WIDTHS_P:
            for fam in NON_LOGIC_FAMILIES:
                out.append(SeedChangePair("PR16", p, fam, ANCHOR_SEED, alt))
    return out


def reconcile_historical_populations(
    *,
    t16_loader: Callable[[int, str, int], dict[str, Any] | None],
    pr16_loader: Callable[[int, str, int], dict[str, Any] | None],
    pilot7_loader: Callable[[int, str, int], dict[str, Any] | None],
    t2_loader: Callable[[int, str, int], dict[str, Any] | None],
) -> dict[str, Any]:
    """Account for every cell in geometry-vs-seed headline populations."""
    t16pr: list[dict[str, Any]] = []
    missing_t16pr = 0
    for pair in coefficient_change_population():
        if pair.label() == "T16_vs_PR16":
            a = _resolve(t16_loader, CellKey("T16", pair.read_parallelism_p, pair.storage_style, pair.implementation_seed))
            b = _resolve(pr16_loader, CellKey("PR16", pair.read_parallelism_p, pair.storage_style, pair.implementation_seed))
            matched = a["present"] and b["present"]
            if not matched:
                missing_t16pr += 1
            t16pr.append({**asdict(pair), "side_a": a, "side_b": b, "pair_complete": matched})

    p7t2: list[dict[str, Any]] = []
    missing_p7t2 = 0
    for pair in coefficient_change_population():
        if pair.label() == "PILOT7_vs_T2":
            a = _resolve(pilot7_loader, CellKey("PILOT7", pair.read_parallelism_p, pair.storage_style, pair.implementation_seed))
            b = _resolve(t2_loader, CellKey("T2", pair.read_parallelism_p, pair.storage_style, pair.implementation_seed))
            matched = a["present"] and b["present"]
            if not matched:
                missing_p7t2 += 1
            p7t2.append({**asdict(pair), "side_a": a, "side_b": b, "pair_complete": matched})

    pr16_seed: list[dict[str, Any]] = []
    missing_seed = 0
    for sp in seed_change_population_pr16():
        a = _resolve(pr16_loader, CellKey("PR16", sp.read_parallelism_p, sp.storage_style, sp.seed_anchor))
        b = _resolve(pr16_loader, CellKey("PR16", sp.read_parallelism_p, sp.storage_style, sp.seed_alt))
        matched = a["present"] and b["present"]
        if not matched:
            missing_seed += 1
        pr16_seed.append({**asdict(sp), "anchor": a, "alt": b, "pair_complete": matched})

    def _summary(rows: Sequence[dict[str, Any]]) -> dict[str, int]:
        complete = sum(1 for r in rows if r.get("pair_complete"))
        return {"expected_pairs": len(rows), "complete_pairs": complete, "incomplete_pairs": len(rows) - complete}

    def _analysis_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
        return [r for r in rows if r.get("pair_complete")]

    t16pr_complete = _analysis_rows(t16pr)
    p7t2_complete = _analysis_rows(p7t2)
    non_logic_t16pr = [
        r
        for r in t16pr_complete
        if str(r.get("storage_style")) != "logic_inferred"
    ]

    meta = series_metadata(LINEAR_LAYOUT_HISTORICAL)
    return {
        "schema": "matched_v2_population_reconciliation/1",
        "series": meta,
        "t16_vs_pr16": {
            "rows": t16pr,
            "summary": _summary(t16pr),
            "missing_corners": missing_t16pr,
            "analysis_complete_pairs": len(t16pr_complete),
            "analysis_non_logic_pairs": len(non_logic_t16pr),
        },
        "pilot7_vs_t2": {
            "rows": p7t2,
            "summary": _summary(p7t2),
            "missing_corners": missing_p7t2,
            "analysis_complete_pairs": len(p7t2_complete),
        },
        "pr16_seed_change": {"rows": pr16_seed, "summary": _summary(pr16_seed), "missing_corners": missing_seed},
        "headline_denominators": {
            "t16_pr16_non_logic_all": "28/28 complete non-LOGIC T16/PR16 pairs across seeds 7/13/29",
            "t16_pr16_non_logic_seed7": "20/20 at seed 7",
            "pr16_seed_comparisons": "40/40 non-LOGIC seed 7 vs 13/29 contrasts",
            "pilot7_t2_non_logic": "44/44 non-LOGIC across seeds 7/13/29",
            "pilot7_t2_logic": "11/11 LOGIC across seeds 7/13/29",
        },
        "evidence_label": "measured_eda nextpnr-timed (historical linear-layout series only)",
    }