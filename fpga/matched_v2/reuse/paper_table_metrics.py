#!/usr/bin/env python3
"""Single source for FCCM Track C table rollups (supplementary, EXT2, benefit, captions)."""

from __future__ import annotations

import json
import statistics
from pathlib import Path
from typing import Any, Iterable

ROOT = Path(__file__).resolve().parents[3]
COMMITTED = ROOT / "results/matched_v2/reuse/committed"
SUPPLEMENTARY = (
    ROOT
    / "results/matched_v2/prospective_v2/score/prospective_multi_image_v2_wp02_supplementary.json"
)
PRIMARY_FROZEN = (
    ROOT
    / "results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_score_primary_frozen.json"
)

TRIPLET_KEYS = ("slice_lutx", "slice_ffx", "ramb36_equiv")

# Images already in frozen prospective v2 cohort (not "new" for extended fixed-template claim).
FROZEN_V2_IMAGE_IDS = frozenset({"MI2_B0K", "MI2_DEG_Z"})


class ReceiptSchemaError(KeyError):
    """Raised when a committed receipt row lacks a required field."""


def require_keys(obj: dict[str, Any], keys: Iterable[str], *, ctx: str) -> None:
    missing = [k for k in keys if k not in obj]
    if missing:
        raise ReceiptSchemaError(f"{ctx}: missing keys {missing}")


def _load(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def normalize_storage_family(family: str) -> str:
    if family in ("dist", "lutram"):
        return "lutram"
    return family


def supplementary_wp02_exact_counts(supp: dict[str, Any] | None = None) -> dict[str, tuple[int, int]]:
    """Per-family (num, den) exact triplet matches vs wp02_matched_t16_triplet (50 rows)."""
    doc = supp if supp is not None else _load(SUPPLEMENTARY)
    require_keys(doc, ("rows",), ctx="supplementary")
    counts: dict[str, tuple[int, int]] = {}
    for row in doc.get("rows") or []:
        require_keys(row, ("storage_style", "observed_wp02_holdout"), ctx="supplementary row")
        style = row["storage_style"]
        obs = row.get("observed_wp02_holdout") or {}
        ref = row.get("wp02_matched_t16_triplet")
        if ref is None:
            raise ReceiptSchemaError(
                f"supplementary row missing wp02_matched_t16_triplet (storage_style={style})"
            )
        match = all(obs.get(k) == ref.get(k) for k in TRIPLET_KEYS)
        if style == "logic_inferred":
            match = not match
        num, den = counts.get(style, (0, 0))
        counts[style] = (num + (1 if match else 0), den + 1)
    return counts


def supplementary_display_order() -> list[tuple[str, str]]:
    return [
        ("dist", "dist_lutram"),
        ("init_s", "init_s"),
        ("init_p", "init_p"),
        ("bram", "bram"),
        ("logic_inferred", "logic_inferred"),
    ]


def extended_deduped_rows(ext: dict[str, Any]) -> dict[tuple[str, str, int], dict[str, Any]]:
    """Distinct (image, normalized family, P) cases; dist/lutram alias collapses to lutram."""
    require_keys(ext, ("rows",), ctx="extended fixed-template")
    out: dict[tuple[str, str, int], dict[str, Any]] = {}
    for row in ext.get("rows") or []:
        require_keys(row, ("target_image", "family", "p"), ctx="extended row")
        key = (row["target_image"], normalize_storage_family(row["family"]), int(row["p"]))
        prev = out.get(key)
        if prev is None:
            out[key] = row
            continue
        # Prefer explicit lutram row over dist alias when both exist.
        if prev.get("family") == "dist" and row.get("family") == "lutram":
            out[key] = row
    return out


def extended_rollup(ext: dict[str, Any] | None = None) -> dict[str, Any]:
    doc = ext if ext is not None else _load(COMMITTED / "verified_extended_fixed_template_update.json")
    deduped = extended_deduped_rows(doc)
    rows = list(deduped.values())
    distinct = len(rows)
    decode_zero = 0
    composite_pass = 0
    bram_inapplicable = 0
    func_sim_skipped_raw = 0
    for row in doc.get("rows") or []:
        fsim = (row.get("steps") or {}).get("functional_sim") or {}
        if fsim.get("skipped"):
            func_sim_skipped_raw += 1
    for row in rows:
        steps = row.get("steps") or {}
        dec = steps.get("independent_decode") or {}
        if dec.get("trit_mismatch_16384", 1) == 0:
            decode_zero += 1
        if row.get("overall_pass"):
            composite_pass += 1
        swap = steps.get("negative_control_swapped_site") or {}
        if not swap:
            neg = row.get("negative_controls") or {}
            swap = neg.get("neg_swapped_patch_sites") or {}
        if swap.get("not_applicable") or (
            swap.get("verdict") == "negative_control_not_applicable_degenerate_image"
        ):
            bram_inapplicable += 1
    raw = len(doc.get("rows") or [])
    images = list(doc.get("target_images") or [])
    new_images = [img for img in images if img not in FROZEN_V2_IMAGE_IDS]
    return {
        "raw_executions": raw,
        "distinct_cases": distinct,
        "decode_zero": decode_zero,
        "composite_pass": composite_pass,
        "bram_swap_inapplicable": bram_inapplicable,
        "functional_sim_skipped": func_sim_skipped_raw,
        "target_images": images,
        "new_images": new_images,
        "new_image_count": len(new_images),
    }


def extended_per_image_stats(ext: dict[str, Any]) -> list[dict[str, Any]]:
    """One rollup row per target image using deduped cells."""
    deduped = extended_deduped_rows(ext)
    by_image: dict[str, list[dict[str, Any]]] = {}
    for (_img, _fam, _p), row in deduped.items():
        by_image.setdefault(row["target_image"], []).append(row)
    stats: list[dict[str, Any]] = []
    for image in ext.get("target_images") or sorted(by_image):
        subset = by_image.get(image) or []
        n = len(subset)
        passed = sum(1 for r in subset if r.get("overall_pass"))
        decode_ok = all(
            (r.get("steps") or {}).get("independent_decode", {}).get("trit_mismatch_16384", 1)
            == 0
            for r in subset
        )
        noninit_ok = all(
            (r.get("steps") or {}).get("physical_patch", {}).get("noninit_symdiff", 1) == 0
            for r in subset
        )
        note = ""
        if image == "MI2_DEG_Z":
            bram_rows = [r for r in subset if normalize_storage_family(r.get("family", "")) == "bram"]
            if any(not r.get("overall_pass") for r in bram_rows):
                note = "bram swap n/a"
        stats.append(
            {
                "image": image,
                "cells": n,
                "passed": passed,
                "decode_ok": decode_ok,
                "noninit_ok": noninit_ok,
                "note": note,
            }
        )
    return stats


def median_iqr(samples: list[float]) -> tuple[float, float]:
    if not samples:
        return 0.0, 0.0
    s = sorted(float(x) for x in samples)
    med = statistics.median(s)
    if len(s) < 4:
        iqr = max(s) - min(s)
    else:
        qs = statistics.quantiles(s, n=4)
        iqr = qs[2] - qs[0]

    def rnd(v: float) -> float:
        if v >= 10:
            return round(v, 1)
        if v < 1:
            return round(v, 2)
        return round(v, 1)

    return rnd(med), rnd(iqr)


def incremental_lutram_medians(incr: dict[str, Any] | None = None) -> dict[int, dict[str, Any]]:
    doc = incr if incr is not None else _load(COMMITTED / "incremental_benefit_measure.json")
    require_keys(doc, ("rows",), ctx="incremental_benefit")
    out: dict[int, dict[str, Any]] = {}
    for row in doc.get("rows") or []:
        if row.get("family") != "lutram":
            continue
        require_keys(row, ("p", "full_target_rebuild", "incremental_update"), ctx="lutram benefit row")
        p = int(row["p"])
        full_s = (row.get("full_target_rebuild") or {}).get("outer_wall", {}).get("samples_s") or []
        inc_s = (row.get("incremental_update") or {}).get("outer_wall", {}).get("samples_s") or []
        f_med, f_iqr = median_iqr(full_s)
        i_med, i_iqr = median_iqr(inc_s)
        cold = float((row.get("cold_template_creation") or {}).get("outer_wall_s", 0))
        rb = (row.get("full_target_rebuild") or {}).get("peak_rss", {}).get("mean_peak_rss_gib", 0)
        inc_r = (row.get("incremental_update") or {}).get("peak_rss", {}).get("mean_peak_rss_gib", 0)
        out[p] = {
            "full_median": f_med,
            "full_iqr": f_iqr,
            "incr_median": i_med,
            "incr_iqr": i_iqr,
            "cold_template_s": round(cold, 1),
            "rebuild_rss_gib": round(float(rb), 2),
            "incr_rss_gib": round(float(inc_r), 2),
        }
    if set(out) != {8, 64}:
        raise ReceiptSchemaError(f"incremental lutram medians: expected P=8 and P=64, got {sorted(out)}")
    return out


def primary_frozen_h1_h2(primary: dict[str, Any] | None = None) -> dict[str, Any]:
    doc = primary if primary is not None else _load(PRIMARY_FROZEN)
    return {
        "h1_exact": (doc["h1_non_logic"]["exact_matches"], doc["h1_non_logic"]["count"]),
        "h1_boundary": (
            doc["h1_boundary_degenerate"]["exact_matches"],
            doc["h1_boundary_degenerate"]["count"],
        ),
        "h2_differ": (doc["h2_logic"]["any_difference"], doc["h2_logic"]["count"]),
    }


def render_computed_snippets_tex() -> str:
    """LaTeX macros shared by abstract, captions, and section prose."""
    supp_counts = supplementary_wp02_exact_counts()
    ext = extended_rollup()
    medians = incremental_lutram_medians()
    primary = primary_frozen_h1_h2()

    def frac(style: str) -> str:
        num, den = supp_counts.get(style, (0, 0))
        return f"\\textbf{{{num}}}/\\textbf{{{den}}}"

    lines = [
        "% generated by fpga.matched_v2.reuse.paper_table_metrics — do not edit",
        f"\\newcommand{{\\TrackCSuppDistExact}}{{{frac('dist')}}}",
        f"\\newcommand{{\\TrackCSuppInitSExact}}{{{frac('init_s')}}}",
        f"\\newcommand{{\\TrackCSuppInitPExact}}{{{frac('init_p')}}}",
        f"\\newcommand{{\\TrackCSuppBramExact}}{{{frac('bram')}}}",
        f"\\newcommand{{\\TrackCSuppLogicExact}}{{{frac('logic_inferred')}}}",
        f"\\newcommand{{\\TrackCExtDistinct}}{{{ext['distinct_cases']}}}",
        f"\\newcommand{{\\TrackCExtDecodeZero}}{{{ext['decode_zero']}}}",
        f"\\newcommand{{\\TrackCExtComposite}}{{{ext['composite_pass']}}}",
        f"\\newcommand{{\\TrackCExtNewImages}}{{{ext['new_image_count']}}}",
        f"\\newcommand{{\\TrackCPrimaryHOne}}{{{primary['h1_exact'][0]}/{primary['h1_exact'][1]}}}",
        f"\\newcommand{{\\TrackCPrimaryHTwo}}{{{primary['h2_differ'][0]}/{primary['h2_differ'][1]}}}",
        f"\\newcommand{{\\TrackCLutramFullMedPeight}}{{{medians[8]['full_median']}}}",
        f"\\newcommand{{\\TrackCLutramIncrMedPeight}}{{{medians[8]['incr_median']}}}",
        f"\\newcommand{{\\TrackCLutramFullMedPsixtyfour}}{{{medians[64]['full_median']}}}",
        f"\\newcommand{{\\TrackCLutramIncrMedPsixtyfour}}{{{medians[64]['incr_median']}}}",
        f"\\newcommand{{\\TrackCLutramColdPeight}}{{{medians[8]['cold_template_s']}}}",
        f"\\newcommand{{\\TrackCLutramColdPsixtyfour}}{{{medians[64]['cold_template_s']}}}",
        "",
    ]
    return "\n".join(lines)


def write_computed_snippets(out_dir: Path | None = None) -> Path:
    out = (out_dir or ROOT / "paper/track_c/generated") / "track_c_computed_snippets.tex"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(render_computed_snippets_tex())
    return out