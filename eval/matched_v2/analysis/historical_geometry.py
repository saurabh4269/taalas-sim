#!/usr/bin/env python3
"""Historical linear-layout geometry vs implementation-seed analysis (discovery evidence)."""

from __future__ import annotations

import statistics
from collections import defaultdict
from typing import Any, Callable, Sequence

from eval.matched_v2.analysis.population_reconciliation import ANCHOR_SEED, NON_LOGIC_FAMILIES
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL, series_metadata
from eval.track_c.geometry_invariance import _coord_bundle, _coords_match
from eval.track_c.prospective_v1 import IMPLEMENTATION_SEEDS, WIDTHS_P
from eval.track_c.seed_replication_report import ALL_SEEDS, _fmax, _load_receipt

REPLICATION_SEEDS = (7, 13, 29)
PILOT7_ATTEMPT = "pilot7_clean_v1"
T2_ATTEMPT = "t2_clean_v1"
T16_ATTEMPT = "t16_clean_v1"
ALL_FAMILIES = NON_LOGIC_FAMILIES + ("logic_inferred",)


def _packed_bram_key(coords: dict[str, Any]) -> tuple[int, int]:
    return (int(coords.get("ramb36e1") or 0), int(coords.get("ramb18e1") or 0))


def compare_matched_images(
    loader_a: Callable[[int, str, int], dict[str, Any] | None],
    loader_b: Callable[[int, str, int], dict[str, Any] | None],
    *,
    label_a: str,
    label_b: str,
    seeds: Sequence[int],
    widths: Sequence[int],
    families: Sequence[str],
) -> dict[str, Any]:
    pairs: list[dict[str, Any]] = []
    missing = 0
    by_family: dict[str, dict[str, int]] = defaultdict(
        lambda: {
            "matched": 0,
            "lutx_exact": 0,
            "ffx_exact": 0,
            "bram_exact": 0,
            "all_packed_exact": 0,
            "coordinates_exact": 0,
        }
    )
    for seed in seeds:
        for p in widths:
            for fam in families:
                a = loader_a(p, fam, seed)
                b = loader_b(p, fam, seed)
                if a is None or b is None:
                    missing += 1
                    continue
                ca = _coord_bundle(a)
                cb = _coord_bundle(b)
                lutx_eq = int(ca["slice_lutx"]) == int(cb["slice_lutx"])
                ffx_eq = int(ca["slice_ffx"]) == int(cb["slice_ffx"])
                bram_eq = _packed_bram_key(ca) == _packed_bram_key(cb)
                all_packed = lutx_eq and ffx_eq and bram_eq
                coords_exact, per = _coords_match(ca, cb)
                pairs.append(
                    {
                        "read_parallelism_p": p,
                        "storage_style": fam,
                        "implementation_seed": seed,
                        "label_a": label_a,
                        "label_b": label_b,
                        "lutx_exact": lutx_eq,
                        "ffx_exact": ffx_eq,
                        "bram_counts_exact": bram_eq,
                        "all_packed_exact": all_packed,
                        "coordinates_match_exactly": coords_exact,
                        "per_coordinate_match": per,
                        "evidence_label": "measured_eda nextpnr-timed",
                        "delta_C_routed_fmax_mhz": round(float(cb["routed_fmax_mhz"]) - float(ca["routed_fmax_mhz"]), 4),
                    }
                )
                bucket = by_family[fam]
                bucket["matched"] += 1
                bucket["lutx_exact"] += int(lutx_eq)
                bucket["ffx_exact"] += int(ffx_eq)
                bucket["bram_exact"] += int(bram_eq)
                bucket["all_packed_exact"] += int(all_packed)
                bucket["coordinates_exact"] += int(coords_exact)

    non_logic = [r for r in pairs if r["storage_style"] != "logic_inferred"]
    logic = [r for r in pairs if r["storage_style"] == "logic_inferred"]

    def _sum(rows: list[dict[str, Any]], key: str) -> int:
        return sum(1 for r in rows if r.get(key))

    return {
        "comparison": f"{label_a}_vs_{label_b}",
        "series": LINEAR_LAYOUT_HISTORICAL,
        "seeds": list(seeds),
        "widths": list(widths),
        "matched_pairs": len(pairs),
        "missing_corners": missing,
        "per_family": dict(by_family),
        "pairs": pairs,
        "non_logic_inferred": {
            "n": len(non_logic),
            "lutx_exact": _sum(non_logic, "lutx_exact"),
            "ffx_exact": _sum(non_logic, "ffx_exact"),
            "bram_exact": _sum(non_logic, "bram_exact"),
            "all_packed_exact": _sum(non_logic, "all_packed_exact"),
            "coordinates_exact": _sum(non_logic, "coordinates_match_exactly"),
        },
        "logic_inferred": {
            "n": len(logic),
            "lutx_exact": _sum(logic, "lutx_exact"),
            "ffx_exact": _sum(logic, "ffx_exact"),
            "bram_exact": _sum(logic, "bram_exact"),
            "all_packed_exact": _sum(logic, "all_packed_exact"),
            "coordinates_exact": _sum(logic, "coordinates_match_exactly"),
        },
    }


def pr16_seed_variability(loader: Callable[[int, str, int], dict[str, Any] | None]) -> dict[str, Any]:
    comparisons: list[dict[str, Any]] = []
    for alt in (13, 29):
        for p in WIDTHS_P:
            for fam in NON_LOGIC_FAMILIES:
                r7 = loader(p, fam, ANCHOR_SEED)
                ra = loader(p, fam, alt)
                if r7 is None or ra is None:
                    continue
                c7 = _coord_bundle(r7)
                ca = _coord_bundle(ra)
                occ7, occa = c7.get("occupied_lut_positions"), ca.get("occupied_lut_positions")
                d_occ = abs(int(occa) - int(occ7)) if occ7 is not None and occa is not None else None
                d_fmax = abs(float(ca["routed_fmax_mhz"]) - float(c7["routed_fmax_mhz"]))
                comparisons.append(
                    {
                        "read_parallelism_p": p,
                        "storage_style": fam,
                        "seed_anchor": ANCHOR_SEED,
                        "seed_alt": alt,
                        "packed_lutx_equal": int(c7["slice_lutx"]) == int(ca["slice_lutx"]),
                        "packed_ffx_equal": int(c7["slice_ffx"]) == int(ca["slice_ffx"]),
                        "bram_counts_equal": _packed_bram_key(c7) == _packed_bram_key(ca),
                        "occupied_lut_positions_equal": (
                            occ7 is not None and occa is not None and int(occ7) == int(occa)
                        ),
                        "routed_fmax_equal": float(c7["routed_fmax_mhz"]) == float(ca["routed_fmax_mhz"]),
                        "delta_occupied_lut_positions": d_occ,
                        "delta_routed_fmax_mhz": round(d_fmax, 4),
                        "contrast": "delta_S",
                        "evidence_label": "measured_eda nextpnr-timed",
                    }
                )

    n = len(comparisons)

    def _count(key: str) -> int:
        return sum(1 for c in comparisons if c.get(key))

    occ_deltas = [c["delta_occupied_lut_positions"] for c in comparisons if c["delta_occupied_lut_positions"] is not None]
    fmax_deltas = [c["delta_routed_fmax_mhz"] for c in comparisons]
    return {
        "series": LINEAR_LAYOUT_HISTORICAL,
        "analysis": "pr16_implementation_seed_variability",
        "image_id": "PR16",
        "comparison_count": n,
        "comparisons": comparisons,
        "summary": {
            "packed_lutx_equal": _count("packed_lutx_equal"),
            "packed_ffx_equal": _count("packed_ffx_equal"),
            "bram_counts_equal": _count("bram_counts_equal"),
            "occupied_lut_positions_equal": _count("occupied_lut_positions_equal"),
            "routed_fmax_equal": _count("routed_fmax_equal"),
            "mean_abs_delta_occupied_lut_positions": round(statistics.fmean(occ_deltas), 4) if occ_deltas else None,
            "max_abs_delta_occupied_lut_positions": max(occ_deltas) if occ_deltas else None,
            "mean_abs_delta_routed_fmax_mhz": round(statistics.fmean(fmax_deltas), 4) if fmax_deltas else None,
            "max_abs_delta_routed_fmax_mhz": round(max(fmax_deltas), 4) if fmax_deltas else None,
        },
    }


def t16_ten_seed_replication() -> dict[str, Any]:
    p64_rows = _paired_fmax_rows(T16_ATTEMPT, 64, "init_s", "bram")
    p16_rows = _paired_fmax_rows(T16_ATTEMPT, 16, "bram", "dist")
    seed7 = next((r for r in p64_rows if r["seed"] == 7), None)
    other = [r for r in p64_rows if r["seed"] != 7]
    return {
        "series": LINEAR_LAYOUT_HISTORICAL,
        "t16_p64_init_s_vs_bram": {
            "pairs": p64_rows,
            "seed7_delta_mhz": seed7["delta_mhz"] if seed7 else None,
            "median_delta_other_nine_seeds_mhz": round(statistics.median([r["delta_mhz"] for r in other]), 4) if other else None,
            "init_s_faster_seed_count": sum(1 for r in p64_rows if r["delta_mhz"] > 0),
            "seed_count": len(p64_rows),
            "evidence_label": "nextpnr-timed measured_eda",
        },
        "t16_p16_bram_vs_lutram": {
            "pairs": p16_rows,
            "median_delta_mhz": round(statistics.median([r["delta_mhz"] for r in p16_rows]), 4) if p16_rows else None,
            "bram_faster_seed_count": sum(1 for r in p16_rows if r["delta_mhz"] > 0),
            "seed_count": len(p16_rows),
            "evidence_label": "nextpnr-timed measured_eda",
        },
    }


def _paired_fmax_rows(attempt: str, p: int, style_a: str, style_b: str) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for seed in ALL_SEEDS:
        da = _load_receipt(attempt, p, style_a, seed)
        db = _load_receipt(attempt, p, style_b, seed)
        if da is None or db is None:
            continue
        fa, fb = _fmax(da), _fmax(db)
        rows.append(
            {
                "seed": seed,
                "fmax_a_mhz": round(fa, 4),
                "fmax_b_mhz": round(fb, 4),
                "delta_mhz": round(fa - fb, 4),
                "evidence_label": "nextpnr-timed measured_eda",
            }
        )
    return rows


def build_historical_geometry_report(
    *,
    t16_loader: Callable[[int, str, int], dict[str, Any] | None],
    pr16_loader: Callable[[int, str, int], dict[str, Any] | None],
    pilot7_loader: Callable[[int, str, int], dict[str, Any] | None],
    t2_loader: Callable[[int, str, int], dict[str, Any] | None],
) -> dict[str, Any]:
    full = compare_matched_images(
        t16_loader,
        pr16_loader,
        label_a="T16",
        label_b="PR16",
        seeds=IMPLEMENTATION_SEEDS,
        widths=WIDTHS_P,
        families=ALL_FAMILIES,
    )
    seed7 = compare_matched_images(
        t16_loader,
        pr16_loader,
        label_a="T16",
        label_b="PR16",
        seeds=(ANCHOR_SEED,),
        widths=WIDTHS_P,
        families=ALL_FAMILIES,
    )
    p7 = compare_matched_images(
        pilot7_loader,
        t2_loader,
        label_a="PILOT7",
        label_b="T2",
        seeds=REPLICATION_SEEDS,
        widths=WIDTHS_P,
        families=ALL_FAMILIES,
    )
    return {
        "schema": "matched_v2_historical_geometry/1",
        "series": series_metadata(LINEAR_LAYOUT_HISTORICAL),
        "t16_pr16_transfer": {"seeds_all_available": full, "seed_7_only": seed7},
        "pilot7_t2_transfer": {"transfer": p7},
        "pr16_seed_variability": pr16_seed_variability(pr16_loader),
        "t16_replication": t16_ten_seed_replication(),
        "caveat": series_metadata(LINEAR_LAYOUT_HISTORICAL)["caveat"],
    }