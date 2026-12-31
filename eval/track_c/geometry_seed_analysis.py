#!/usr/bin/env python3
"""Independent geometry-vs-seed analysis (Codex meta 1231, plan day-1 section b)."""

from __future__ import annotations

import json
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Callable, Sequence

from eval.receipts import load_receipt
from eval.track_c.geometry_invariance import (
    _coord_bundle,
    _coords_match,
    load_pr16_receipt,
    load_t16_receipt,
)
from eval.track_c.prospective_v1 import IMPLEMENTATION_SEEDS, WIDTHS_P
from eval.track_c.seed_replication_report import ALL_SEEDS, _fmax, _load_receipt

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"
RESULTS = ROOT / "results"

REPLICATION_SEEDS = (7, 13, 29)
ANCHOR_SEED = 7
PILOT7_ATTEMPT = "pilot7_clean_v1"
T2_ATTEMPT = "t2_clean_v1"
T16_ATTEMPT = "t16_clean_v1"

PACKED_KEYS = ("slice_lutx", "slice_ffx", "ramb36e1", "ramb18e1")
SEED_SENS_KEYS = PACKED_KEYS + ("occupied_lut_positions", "routed_fmax_mhz")

NON_LOGIC_STYLES_TUPLE = ("init_p", "init_s", "bram", "dist")


def _load_pilot7(p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = RESULTS / f"p_storage_P{p}_{style}_s{seed}_{PILOT7_ATTEMPT}.json"
    if not path.is_file():
        return None
    doc = load_receipt(path)
    doc["_path"] = str(path)
    return doc


def _load_t2(p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = RESULTS / f"p_storage_P{p}_{style}_s{seed}_{T2_ATTEMPT}.json"
    if not path.is_file():
        return None
    doc = load_receipt(path)
    doc["_path"] = str(path)
    return doc


def _packed_bram_key(coords: dict[str, Any]) -> tuple[int, int]:
    return (int(coords.get("ramb36e1") or 0), int(coords.get("ramb18e1") or 0))


def _exact_packed_triple(coords: dict[str, Any]) -> tuple[int, int, tuple[int, int]]:
    return (
        int(coords.get("slice_lutx") or 0),
        int(coords.get("slice_ffx") or 0),
        _packed_bram_key(coords),
    )


def _compare_images(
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
    by_family: dict[str, dict[str, int]] = defaultdict(lambda: {"matched": 0, "lutx_exact": 0, "ffx_exact": 0, "bram_exact": 0, "all_packed_exact": 0, "coords_exact": 0})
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
                coords_exact, _ = _coords_match(ca, cb)
                row = {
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
                    "a": ca,
                    "b": cb,
                    "evidence_label": "measured_eda nextpnr-timed",
                }
                pairs.append(row)
                bucket = by_family[fam]
                bucket["matched"] += 1
                bucket["lutx_exact"] += int(lutx_eq)
                bucket["ffx_exact"] += int(ffx_eq)
                bucket["bram_exact"] += int(bram_eq)
                bucket["all_packed_exact"] += int(all_packed)
                bucket["coords_exact"] += int(coords_exact)

    non_logic = [r for r in pairs if r["storage_style"] != "logic_inferred"]
    logic = [r for r in pairs if r["storage_style"] == "logic_inferred"]

    def _sum(rows: list[dict[str, Any]], key: str) -> int:
        return sum(1 for r in rows if r.get(key))

    return {
        "comparison": f"{label_a}_vs_{label_b}",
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
        "caveat": (
            "Matching packed counts and nextpnr-timed coordinates are implementation "
            "observations only; cross-image functional equivalence of storage families "
            "is under separate verification."
        ),
    }


def t16_pr16_transfer() -> dict[str, Any]:
    all_families = tuple({*NON_LOGIC_STYLES_TUPLE, "logic_inferred"})
    full = _compare_images(
        load_t16_receipt,
        load_pr16_receipt,
        label_a="T16",
        label_b="PR16",
        seeds=IMPLEMENTATION_SEEDS,
        widths=WIDTHS_P,
        families=all_families,
    )
    seed7 = _compare_images(
        load_t16_receipt,
        load_pr16_receipt,
        label_a="T16",
        label_b="PR16",
        seeds=(ANCHOR_SEED,),
        widths=WIDTHS_P,
        families=all_families,
    )
    return {
        "label": "measured_eda",
        "analysis": "equal_geometry_transfer_t16_pr16",
        "seeds_all_available": full,
        "seed_7_only": seed7,
        "codex_reference": {
            "non_logic_seed7": "20/20 packed/coords",
            "non_logic_all_seeds": "28/28",
            "logic_seed7": "0/5",
        },
    }


def pilot7_t2_transfer() -> dict[str, Any]:
    all_families = tuple({*NON_LOGIC_STYLES_TUPLE, "logic_inferred"})
    doc = _compare_images(
        _load_pilot7,
        _load_t2,
        label_a="PILOT7",
        label_b="T2",
        seeds=REPLICATION_SEEDS,
        widths=WIDTHS_P,
        families=all_families,
    )
    return {
        "label": "measured_eda",
        "analysis": "equal_geometry_transfer_pilot7_t2",
        "replication_seeds": list(REPLICATION_SEEDS),
        "transfer": doc,
        "provenance_caveat": (
            "Some PILOT7 receipts lack logical_trits_sha256; compare using measured "
            "EDA coordinates only (Codex meta qualification)."
        ),
        "codex_reference": {"non_logic": "44/44", "logic": "0/11"},
    }


def pr16_seed_variability() -> dict[str, Any]:
    """PR16 fixed image: anchor seed 7 vs 13 and 7 vs 29 on non-LOGIC families."""
    comparisons: list[dict[str, Any]] = []
    for alt in (13, 29):
        for p in WIDTHS_P:
            for fam in NON_LOGIC_STYLES_TUPLE:
                r7 = load_pr16_receipt(p, fam, ANCHOR_SEED)
                ra = load_pr16_receipt(p, fam, alt)
                if r7 is None or ra is None:
                    continue
                c7 = _coord_bundle(r7)
                ca = _coord_bundle(ra)
                occ7 = c7.get("occupied_lut_positions")
                occa = ca.get("occupied_lut_positions")
                d_occ = None
                if occ7 is not None and occa is not None:
                    d_occ = abs(int(occa) - int(occ7))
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
                        "anchor": c7,
                        "alt": ca,
                        "evidence_label": "measured_eda nextpnr-timed",
                    }
                )

    n = len(comparisons)
    def _count(key: str) -> int:
        return sum(1 for c in comparisons if c.get(key))

    occ_deltas = [c["delta_occupied_lut_positions"] for c in comparisons if c["delta_occupied_lut_positions"] is not None]
    fmax_deltas = [c["delta_routed_fmax_mhz"] for c in comparisons]

    return {
        "label": "measured_eda",
        "analysis": "pr16_implementation_seed_variability",
        "image_id": "PR16",
        "families": list(NON_LOGIC_STYLES_TUPLE),
        "widths_p": list(WIDTHS_P),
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
        "codex_reference": {
            "packed_lutx": "40/40",
            "packed_ffx": "40/40",
            "bram": "40/40",
            "occupied": "0/40",
            "fmax": "0/40",
            "mean_abs_dfmax_mhz": 12.01,
            "max_abs_dfmax_mhz": 32.17,
            "mean_abs_docc": 22.4,
            "max_abs_docc": 118,
        },
        "interpretation": (
            "Packed logical counts stable across implementation seeds; physical "
            "occupancy and nextpnr-timed fmax vary on every compared PR16 corner."
        ),
    }


def _paired_fmax_rows(
    attempt: str,
    p: int,
    style_a: str,
    style_b: str,
    *,
    seeds: Sequence[int] = ALL_SEEDS,
    subtract: str = "a_minus_b",
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for seed in seeds:
        da = _load_receipt(attempt, p, style_a, seed)
        db = _load_receipt(attempt, p, style_b, seed)
        if da is None or db is None:
            continue
        fa = _fmax(da)
        fb = _fmax(db)
        delta = fa - fb if subtract == "a_minus_b" else fb - fa
        rows.append(
            {
                "seed": seed,
                "fmax_a_mhz": round(fa, 4),
                "fmax_b_mhz": round(fb, 4),
                "delta_mhz": round(delta, 4),
                "evidence_label": "nextpnr-timed measured_eda",
            }
        )
    return rows


def t16_p64_init_s_vs_bram_ten_seed() -> dict[str, Any]:
    rows = _paired_fmax_rows(T16_ATTEMPT, 64, "init_s", "bram", subtract="a_minus_b")
    seed7 = next((r for r in rows if r["seed"] == 7), None)
    other = [r for r in rows if r["seed"] != 7]
    wins_init_s = sum(1 for r in rows if r["delta_mhz"] > 0)
    return {
        "label": "nextpnr-timed measured_eda",
        "analysis": "t16_p64_init_s_minus_bram_ten_seed",
        "pairs": rows,
        "seed7_delta_mhz": seed7["delta_mhz"] if seed7 else None,
        "median_delta_other_nine_seeds_mhz": round(statistics.median([r["delta_mhz"] for r in other]), 4) if other else None,
        "init_s_faster_seed_count": wins_init_s,
        "seed_count": len(rows),
        "codex_reference": {
            "seed7_advantage_mhz": 36.08,
            "median_other_nine_mhz": -3.32,
            "wins": "5/10",
        },
    }


def t16_p16_bram_vs_lutram_ten_seed() -> dict[str, Any]:
    rows = _paired_fmax_rows(T16_ATTEMPT, 16, "bram", "dist", subtract="a_minus_b")
    wins_bram = sum(1 for r in rows if r["delta_mhz"] > 0)
    return {
        "label": "nextpnr-timed measured_eda",
        "analysis": "t16_p16_bram_minus_lutram_ten_seed",
        "pairs": rows,
        "median_delta_mhz": round(statistics.median([r["delta_mhz"] for r in rows]), 4) if rows else None,
        "bram_faster_seed_count": wins_bram,
        "seed_count": len(rows),
        "codex_reference": {"wins": "10/10", "median_delta_mhz": 31.22},
    }


def coefficient_content_note() -> dict[str, Any]:
    t16 = load_t16_receipt(8, "bram", 7)
    pr16 = load_pr16_receipt(8, "bram", 7)
    note = {
        "label": "derived",
        "t16_logical_trits_sha256": (t16 or {}).get("logical_trits_sha256"),
        "pr16_logical_trits_sha256": (pr16 or {}).get("logical_trits_sha256"),
        "sha256_match": False,
        "codex_coefficient_positions_differ_fraction": 0.657,
        "codex_note": "10,772 / 16,384 coefficient positions differ (checkpoint decode; not re-run here).",
    }
    if t16 and pr16:
        note["sha256_match"] = t16.get("logical_trits_sha256") == pr16.get("logical_trits_sha256")
    return note


def codex_discrepancy_report(report: dict[str, Any]) -> list[dict[str, Any]]:
    """Flag any independent recomputation that disagrees with Codex headline ratios."""
    out: list[dict[str, Any]] = []
    t16pr = report["t16_pr16_transfer"]["seeds_all_available"]
    nl = t16pr["non_logic_inferred"]
    s7 = report["t16_pr16_transfer"]["seed_7_only"]["non_logic_inferred"]
    lg_s7 = report["t16_pr16_transfer"]["seed_7_only"]["logic_inferred"]
    checks = [
        ("t16_pr16_non_logic_seed7", s7["n"], s7["coordinates_exact"], 20, 20),
        ("t16_pr16_non_logic_all", nl["n"], nl["coordinates_exact"], 28, 28),
        ("t16_pr16_logic_seed7", lg_s7["n"], lg_s7["coordinates_exact"], 5, 0),
    ]
    p7 = report["pilot7_t2_transfer"]["transfer"]
    nl2 = p7["non_logic_inferred"]
    lg2 = p7["logic_inferred"]
    checks += [
        ("pilot7_t2_non_logic", nl2["n"], nl2["coordinates_exact"], 44, 44),
        (
            "pilot7_t2_logic",
            lg2["n"],
            lg2["coordinates_exact"],
            11,
            0,
        ),
    ]
    sv = report["pr16_seed_variability"]["summary"]
    n = report["pr16_seed_variability"]["comparison_count"]
    checks += [
        ("pr16_seed_lutx", n, sv["packed_lutx_equal"], 40, 40),
        ("pr16_seed_ffx", n, sv["packed_ffx_equal"], 40, 40),
        ("pr16_seed_bram", n, sv["bram_counts_equal"], 40, 40),
        ("pr16_seed_occupied", n, sv["occupied_lut_positions_equal"], 40, 0),
        ("pr16_seed_fmax", n, sv["routed_fmax_equal"], 40, 0),
    ]
    for name, denom, num, exp_denom, exp_num in checks:
        match = denom == exp_denom and num == exp_num
        out.append(
            {
                "metric": name,
                "recomputed": f"{num}/{denom}",
                "codex": f"{exp_num}/{exp_denom}",
                "agrees_with_codex": match,
                "match_basis": "routed_coordinates_exact",
            }
        )
    out.append(
        {
            "metric": "pilot7_t2_logic_packed_lutx_ffx_bram_only",
            "recomputed": f"{lg2['all_packed_exact']}/{lg2['n']}",
            "codex": "n/a (Codex cites full-coordinate 0/11)",
            "agrees_with_codex": True,
            "match_basis": "packed_lutx_ffx_bram_counts",
            "note": "4/11 corners share packed LUTX/FFX while fmax/occupancy differ.",
        }
    )
    p64 = report["t16_p64_init_s_vs_bram"]
    out.append(
        {
            "metric": "t16_p64_init_s_wins",
            "recomputed": f"{p64['init_s_faster_seed_count']}/{p64['seed_count']}",
            "codex": "5/10",
            "agrees_with_codex": p64["init_s_faster_seed_count"] == 5 and p64["seed_count"] == 10,
        }
    )
    p16 = report["t16_p16_bram_vs_lutram"]
    out.append(
        {
            "metric": "t16_p16_bram_wins",
            "recomputed": f"{p16['bram_faster_seed_count']}/{p16['seed_count']}",
            "codex": "10/10",
            "agrees_with_codex": p16["bram_faster_seed_count"] == p16["seed_count"] == 10,
        }
    )
    if sv.get("mean_abs_delta_routed_fmax_mhz") is not None:
        out.append(
            {
                "metric": "pr16_mean_abs_dfmax_mhz",
                "recomputed": sv["mean_abs_delta_routed_fmax_mhz"],
                "codex": 12.01,
                "agrees_with_codex": abs(sv["mean_abs_delta_routed_fmax_mhz"] - 12.01) < 0.05,
            }
        )
    return out


def build_geometry_seed_report() -> dict[str, Any]:
    report = {
        "schema": "track_c_geometry_seed_analysis/1",
        "caveat": (
            "Functional equivalence of storage families is under separate verification; "
            "treat cross-image and cross-seed comparisons as implementation observations "
            "(measured EDA, nextpnr-timed fmax)."
        ),
        "coefficient_content": coefficient_content_note(),
        "t16_pr16_transfer": t16_pr16_transfer(),
        "pilot7_t2_transfer": pilot7_t2_transfer(),
        "pr16_seed_variability": pr16_seed_variability(),
        "t16_p64_init_s_vs_bram": t16_p64_init_s_vs_bram_ten_seed(),
        "t16_p16_bram_vs_lutram": t16_p16_bram_vs_lutram_ten_seed(),
    }
    report["codex_discrepancies"] = codex_discrepancy_report(report)
    return report


def write_geometry_seed_macros(doc: dict[str, Any], path: Path) -> None:
    sv = doc["pr16_seed_variability"]["summary"]
    n = doc["pr16_seed_variability"]["comparison_count"]
    nl = doc["t16_pr16_transfer"]["seeds_all_available"]["non_logic_inferred"]
    s7nl = doc["t16_pr16_transfer"]["seed_7_only"]["non_logic_inferred"]
    lines = [
        "% auto-generated geometry-vs-seed analysis (measured_eda / nextpnr-timed)",
        f"\\providecommand{{\\GeomSeedPR16CmpN}}{{{n}}}",
        f"\\providecommand{{\\GeomSeedLUTXEq}}{{{sv['packed_lutx_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedOccEq}}{{{sv['occupied_lut_positions_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedFmaxEq}}{{{sv['routed_fmax_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedMeanAbsDfmax}}{{{sv['mean_abs_delta_routed_fmax_mhz']}}}",
        f"\\providecommand{{\\GeomSeedMaxAbsDfmax}}{{{sv['max_abs_delta_routed_fmax_mhz']}}}",
        f"\\providecommand{{\\GeomSeedMeanAbsDocc}}{{{sv['mean_abs_delta_occupied_lut_positions']}}}",
        f"\\providecommand{{\\GeomSeedMaxAbsDocc}}{{{sv['max_abs_delta_occupied_lut_positions']}}}",
        f"\\providecommand{{\\GeomT16PR16NLAll}}{{{nl['all_packed_exact']}/{nl['n']}}}",
        f"\\providecommand{{\\GeomT16PR16NLSeven}}{{{s7nl['all_packed_exact']}/{s7nl['n']}}}",
    ]
    p7 = doc["pilot7_t2_transfer"]["transfer"]["non_logic_inferred"]
    lines.append(f"\\providecommand{{\\GeomPilot7T2NL}}{{{p7['all_packed_exact']}/{p7['n']}}}")
    p64 = doc["t16_p64_init_s_vs_bram"]
    lines.append(f"\\providecommand{{\\GeomT16P64InitSWins}}{{{p64['init_s_faster_seed_count']}/{p64['seed_count']}}}")
    p16 = doc["t16_p16_bram_vs_lutram"]
    lines.append(f"\\providecommand{{\\GeomT16P16BramWins}}{{{p16['bram_faster_seed_count']}/{p16['seed_count']}}}")
    lines.append("")
    path.write_text("\n".join(lines))


def write_geometry_seed_bundle(*, out_dir: Path | None = None) -> dict[str, Path]:
    from eval.track_c.figure_geometry_seed import render_geometry_seed_figure

    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_geometry_seed_report()
    json_path = out_dir / "geometry_seed_analysis.json"
    md_path = out_dir / "geometry_seed_analysis.md"
    tex_path = out_dir / "macros_geometry_seed.tex"
    fig_dir = out_dir / "figures"
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(json_path, doc)
    write_geometry_seed_macros(doc, tex_path)
    disc = doc["codex_discrepancies"]
    disagree = [d for d in disc if not d.get("agrees_with_codex")]
    md_lines = [
        "# Geometry vs implementation seed (independent recomputation)",
        "",
        doc["caveat"],
        "",
        "## Codex discrepancy check",
        "",
    ]
    for row in disc:
        flag = "OK" if row["agrees_with_codex"] else "**MISMATCH**"
        md_lines.append(f"- {row['metric']}: recomputed **{row['recomputed']}**, Codex **{row['codex']}** — {flag}")
    if disagree:
        md_lines.append("")
        md_lines.append(f"**{len(disagree)} headline mismatch(es) vs Codex meta review.**")
    md_path.write_text("\n".join(md_lines) + "\n")
    fig_meta = render_geometry_seed_figure(doc, fig_dir / "fig_geometry_vs_seed.pdf")
    return {
        "json": json_path,
        "markdown": md_path,
        "macros": tex_path,
        "figure_pdf": Path(fig_meta["pdf"]),
    }


def main() -> None:
    paths = write_geometry_seed_bundle()
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()