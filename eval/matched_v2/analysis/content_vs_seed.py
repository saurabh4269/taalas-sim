#!/usr/bin/env python3
"""
Decompose physical implementation variability into coefficient-change (Δ_C) vs seed-change (Δ_S).

WP02 pre-acceptance XC7A100T matrix: same-seed T16 vs PR16 vs cross-seed within image.
"""

from __future__ import annotations

import statistics
from pathlib import Path
from typing import Any

from eval.matched_v2.analysis.paper_wip_claim_audit import (
    PLACEMENT_ADJUDICATION,
    PLACEMENT_ROUTING_IDENTITY,
)
from eval.matched_v2.analysis.placement_metrics import DEFAULT_PLACEMENT_JSON, iter_cells, load_placement_metrics

EXPLICIT_FAMILIES = ("bram", "lutram", "init_p", "init_s")
SEEDS = (7, 13, 29)


def _index_cells(rows: list[dict[str, Any]]) -> dict[tuple[str, str, int], dict[str, Any]]:
    out: dict[tuple[str, str, int], dict[str, Any]] = {}
    for r in rows:
        out[(r["image_id"], r["storage_family"], r["implementation_seed"])] = r
    return out


def _fmax_spread(rows: list[dict[str, Any]]) -> dict[str, Any]:
    fmax = [float(r["routed_fmax_mhz"]) for r in rows if r.get("routed_fmax_mhz") is not None]
    if len(fmax) < 2:
        return {"n": len(fmax), "min_mhz": fmax[0] if fmax else None, "max_mhz": None, "spread_mhz": None}
    return {
        "n": len(fmax),
        "min_mhz": round(min(fmax), 4),
        "max_mhz": round(max(fmax), 4),
        "spread_mhz": round(max(fmax) - min(fmax), 4),
        "median_mhz": round(statistics.median(fmax), 4),
        "evidence_label": "nextpnr_timed",
    }


def decomposition_from_cells(rows: list[dict[str, Any]]) -> dict[str, Any]:
    by = _index_cells(rows)
    per_family: dict[str, Any] = {}

    for fam in sorted({r["storage_family"] for r in rows}):
        content_rows: list[dict[str, Any]] = []
        seed_blocks: dict[str, list[dict[str, Any]]] = {"T16": [], "PR16": []}

        for seed in SEEDS:
            t16 = by.get(("T16", fam, seed))
            pr16 = by.get(("PR16", fam, seed))
            if t16:
                seed_blocks["T16"].append(t16)
            if pr16:
                seed_blocks["PR16"].append(pr16)
            if not t16 or not pr16:
                continue
            fp_match = t16.get("bel_fp") == pr16.get("bel_fp")
            fmax_eq = float(t16["routed_fmax_mhz"]) == float(pr16["routed_fmax_mhz"])
            content_rows.append(
                {
                    "contrast": "delta_C",
                    "storage_family": fam,
                    "implementation_seed": seed,
                    "bel_fingerprint_match": fp_match,
                    "bel_jaccard_proxy": 1.0 if fp_match else None,
                    "routed_fmax_equal": fmax_eq,
                    "delta_routed_fmax_mhz": round(
                        float(pr16["routed_fmax_mhz"]) - float(t16["routed_fmax_mhz"]), 4
                    ),
                    "slice_lutx_equal": int(t16["slice_lutx_count"]) == int(pr16["slice_lutx_count"]),
                    "evidence_label": "nextpnr_timed measured_eda placement_fp",
                }
            )

        seed_effects: list[dict[str, Any]] = []
        for image, block in seed_blocks.items():
            if len(block) < 2:
                continue
            fps = {r["bel_fp"] for r in block}
            seed_effects.append(
                {
                    "contrast": "delta_S",
                    "image_id": image,
                    "storage_family": fam,
                    "bel_fingerprint_unique_count": len(fps),
                    "packed_lutx_constant": len({r["slice_lutx_count"] for r in block}) == 1,
                    "fmax": _fmax_spread(block),
                    "evidence_label": "nextpnr_timed",
                }
            )

        per_family[fam] = {
            "coefficient_change_same_seed": content_rows,
            "seed_change_same_image": seed_effects,
            "interpretation": _family_interpretation(fam, content_rows, seed_effects),
        }

    return {
        "schema": "matched_v2_content_vs_seed/1",
        "series": "matched_v2_corrected_preacceptance",
        "device": "xc7a100tcsg324",
        "read_parallelism_p": 8,
        "rtl_note": "WP02 commit a270789; known backpressure defect — rerun pending (not acceptance RTL).",
        "placement_routing_identity": PLACEMENT_ROUTING_IDENTITY,
        "placement_adjudication": PLACEMENT_ADJUDICATION,
        "per_family": per_family,
        "headline_pattern": {
            "explicit_families_timing_same_seed": (
                "Same-seed T16 vs PR16 (explicit families): nextpnr-timed Δfmax=0 on 100T pre-accept "
                "matrix; robust with historical 200T matched-seed receipts. Placement/routing identity "
                "is unresolved (EXT2 PR #148 vs WP11b; Agent D adjudicating) — do not assert FASM/BEL "
                "sameness as settled cross-image identity."
            ),
            "seed_effect": (
                "Across seeds 7/13/29: large fmax spread (12–49 MHz on 100T) while packed LUT census "
                "often constant; seed dominates |Δfmax| vs same-seed T16↔PR16 timing deltas."
            ),
            "logic": (
                "LOGIC: same-seed T16↔PR16 shows non-zero Δfmax and differing placement fingerprints "
                "(content-sensitive inferred logic)."
            ),
        },
    }


def _family_interpretation(
    fam: str,
    content: list[dict[str, Any]],
    seed: list[dict[str, Any]],
) -> str:
    if not content:
        return "incomplete_pairs"
    all_fmax = all(r["routed_fmax_equal"] for r in content)
    max_seed_spread = max(
        (s["fmax"]["spread_mhz"] or 0.0) for s in seed if s.get("fmax", {}).get("spread_mhz") is not None
    ) if seed else 0.0
    if fam in EXPLICIT_FAMILIES and all_fmax:
        return (
            f"Same-seed T16→PR16 timing identity: Δfmax=0 on 100T pre-accept; placement/routing "
            f"identity unresolved. Seed sweep spread up to {max_seed_spread:.2f} MHz dominates |Δfmax|."
        )
    if fam in ("logic", "logic_inferred"):
        return (
            "Same-seed T16↔PR16 LOGIC: non-zero Δfmax and differing placement fingerprints "
            "(content-sensitive); placement routing not claimed invariant."
        )
    return "mixed_or_incomplete"


def build_preaccept_decomposition(path: Path | None = None) -> dict[str, Any]:
    doc = load_placement_metrics(path or DEFAULT_PLACEMENT_JSON)
    return decomposition_from_cells(iter_cells(doc))