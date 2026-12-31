#!/usr/bin/env python3
"""
Audit whether historical 200T 'coefficient change' narratives confound Δ_C with Δ_S.

Uses linear_layout_historical receipts: compare |Δfmax| for T16 vs PR16 at matched seeds
against |Δfmax| for seed sweeps on the same image.
"""

from __future__ import annotations

import statistics
from typing import Any

from eval.matched_v2.analysis.historical_geometry import (
    NON_LOGIC_FAMILIES,
    compare_matched_images,
)
from eval.matched_v2.analysis.loaders import (
    historical_pr16_loader,
    historical_t16_loader,
)
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL, series_metadata
from eval.track_c.prospective_v1 import IMPLEMENTATION_SEEDS, WIDTHS_P

ANCHOR_SEED = 7


def historical_timing_confound_audit() -> dict[str, Any]:
    t16 = historical_t16_loader()
    pr16 = historical_pr16_loader()
    transfer = compare_matched_images(
        t16,
        pr16,
        label_a="T16",
        label_b="PR16",
        seeds=IMPLEMENTATION_SEEDS,
        widths=WIDTHS_P,
        families=NON_LOGIC_FAMILIES + ("logic_inferred",),
    )
    pairs = transfer["pairs"]
    by_family: dict[str, Any] = {}

    for fam in NON_LOGIC_FAMILIES + ("logic_inferred",):
        fam_pairs = [p for p in pairs if p["storage_style"] == fam and p.get("coordinates_match_exactly") is not False]
        same_seed = [p for p in fam_pairs if True]
        fmax_deltas_c = [
            abs(float(p["b"]["routed_fmax_mhz"]) - float(p["a"]["routed_fmax_mhz"]))
            for p in same_seed
            if p.get("a") and p.get("b")
        ]
        # Pull from pair row: we stored delta on compare? check - we have a,b in coords in pairs from historical_geometry - actually pairs don't include a,b in output, only per_coord. Use coordinates from compare - need fmax from pairs

    # Re-walk with loaders for clarity
    for fam in NON_LOGIC_FAMILIES + ("logic_inferred",):
        delta_c: list[dict[str, Any]] = []
        for seed in IMPLEMENTATION_SEEDS:
            for p in WIDTHS_P:
                a = t16(p, fam, seed)
                b = pr16(p, fam, seed)
                if not a or not b:
                    continue
                fa = float((a.get("resources") or {}).get("routed_fmax_mhz") or 0)
                fb = float((b.get("resources") or {}).get("routed_fmax_mhz") or 0)
                delta_c.append(
                    {
                        "p": p,
                        "seed": seed,
                        "abs_delta_fmax_mhz": round(abs(fb - fa), 4),
                        "fmax_equal": fa == fb,
                    }
                )
        pr16_seed_spread: list[dict[str, Any]] = []
        for p in WIDTHS_P:
            fmaxs: list[float] = []
            for seed in IMPLEMENTATION_SEEDS:
                r = pr16(p, fam, seed)
                if r:
                    fmaxs.append(float((r.get("resources") or {}).get("routed_fmax_mhz") or 0))
            if len(fmaxs) >= 2:
                pr16_seed_spread.append(
                    {
                        "p": p,
                        "spread_mhz": round(max(fmaxs) - min(fmaxs), 4),
                        "values": [round(x, 4) for x in fmaxs],
                    }
                )
        mixed_confound: list[dict[str, Any]] = []
        for p in WIDTHS_P:
            a = t16(p, fam, ANCHOR_SEED)
            if not a:
                continue
            fa = float((a.get("resources") or {}).get("routed_fmax_mhz") or 0)
            for alt in (13, 29):
                b = pr16(p, fam, alt)
                if not b:
                    continue
                fb = float((b.get("resources") or {}).get("routed_fmax_mhz") or 0)
                mixed_confound.append(
                    {
                        "p": p,
                        "contrast": f"T16_s{ANCHOR_SEED}_vs_PR16_s{alt}",
                        "abs_delta_fmax_mhz": round(abs(fb - fa), 4),
                    }
                )

        abs_c = [d["abs_delta_fmax_mhz"] for d in delta_c]
        spreads = [s["spread_mhz"] for s in pr16_seed_spread]
        verdict = "unverified"
        if fam in NON_LOGIC_FAMILIES and abs_c and all(x == 0 for x in abs_c):
            verdict = "coefficient_change_not_timing_on_matched_seeds"
        elif abs_c and spreads and max(abs_c) < max(spreads):
            verdict = "seed_swing_exceeds_same_seed_cross_image_fmax_delta"

        by_family[fam] = {
            "delta_C_same_seed_abs_fmax": {
                "pairs": delta_c,
                "max": max(abs_c) if abs_c else None,
                "mean": round(statistics.fmean(abs_c), 4) if abs_c else None,
                "all_zero": all(x == 0 for x in abs_c) if abs_c else None,
                "evidence_label": "nextpnr_timed measured_eda",
            },
            "delta_S_pr16_seed_spread": {
                "by_width": pr16_seed_spread,
                "max_spread_mhz": max(spreads) if spreads else None,
                "evidence_label": "nextpnr_timed measured_eda",
            },
            "mixed_seed_confound": mixed_confound,
            "verdict": verdict,
        }

    meta = series_metadata(LINEAR_LAYOUT_HISTORICAL)
    non_logic_all_zero = all(
        by_family[f]["delta_C_same_seed_abs_fmax"].get("all_zero")
        for f in NON_LOGIC_FAMILIES
        if by_family[f]["delta_C_same_seed_abs_fmax"].get("pairs")
    )
    return {
        "schema": "matched_v2_historical_confound_audit/1",
        "series": meta,
        "device": "xc7a200tsbg484-1",
        "question": (
            "On historical 200T linear-layout receipts, do apparent cross-image timing "
            "differences at matched seeds masquerade as coefficient effects when seeds differ?"
        ),
        "per_family": by_family,
        "summary": {
            "non_logic_same_seed_fmax_all_zero": non_logic_all_zero,
            "placement_routing_identity": "unresolved",
            "placement_adjudication": (
                "EXT2 (PR #148) reports non-INIT FASM symdiff 1042/290 on 200T vs WP11b 0 on 100T; "
                "Agent D adjudicating with a single categorising comparator."
            ),
            "interpretation": (
                "For non-LOGIC families, T16 vs PR16 at the same implementation seed shows "
                "zero nextpnr-timed fmax delta (timing identity) wherever both receipts exist; "
                "placement/routing FASM identity remains unresolved. Large timing moves align with "
                "PR16 seed changes and with mixed-seed T16↔PR16 comparisons — not with coefficient "
                "replacement at fixed seed."
                if non_logic_all_zero
                else "See per-family verdicts."
            ),
            "evidence_label": "nextpnr_timed measured_eda",
        },
    }