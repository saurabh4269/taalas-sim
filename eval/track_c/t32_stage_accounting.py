#!/usr/bin/env python3
"""T32 sealed cohort stage accounting (Codex review finding 16)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.analysis import load_t32_all_sealed_receipts
from eval.track_c.sealed_cohorts import load_preregistered_t32_freeze
from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"


def build_t32_stage_accounting(receipts: Sequence[dict[str, Any]] | None = None) -> dict[str, Any]:
    receipts = list(receipts or load_t32_all_sealed_receipts())
    attempted_corners = len(receipts)
    logic_pruned = 0
    free_routes_completed = 0
    completed_routes_total = 0
    completed_routes_non_free = 0
    timing_met_non_free = 0
    timing_met_including_free = 0
    timing_miss = 0
    timing_miss_detail: dict[str, Any] | None = None

    for rec in receipts:
        style = str(rec.get("storage_style") or "").lower()
        if style == "free":
            if rec.get("route_completed"):
                free_routes_completed += 1
                completed_routes_total += 1
                if rec.get("timing_met") is not False:
                    timing_met_including_free += 1
            continue
        if not rec.get("route_completed"):
            if style == "logic_inferred":
                logic_pruned += 1
            continue
        completed_routes_total += 1
        completed_routes_non_free += 1
        if rec.get("timing_met") is False:
            timing_miss += 1
            timing_miss_detail = {
                "configuration_id": rec.get("configuration_id"),
                "read_parallelism_p": rec.get("read_parallelism_p"),
                "storage_style": style,
                "implementation_seed": (rec.get("seed") or {}).get("implementation"),
                "routed_fmax_mhz": (rec.get("resources") or {}).get("routed_fmax_mhz"),
                "fmax_label": "nextpnr_timed",
            }
        else:
            timing_met_non_free += 1
            timing_met_including_free += 1

    freeze_doc, _ = load_preregistered_t32_freeze()
    holdout = evaluate_t32_frozen_holdout(freeze_doc, receipts)
    pooled_59 = holdout.get("pooled_holdout_mae") or {}
    scored_59 = int(holdout.get("scored_count") or 0)

    # Include legal timing miss in sensitivity MAE (60 rows)
    scored_60 = list(holdout.get("evaluations") or [])
    if timing_miss_detail:
        from eval.track_c.t32_holdout import frozen_prediction_lookup, measured_row

        frozen = frozen_prediction_lookup(freeze_doc)
        rec = next(
            (
                r
                for r in receipts
                if str(r.get("configuration_id")) == str(timing_miss_detail.get("configuration_id"))
            ),
            None,
        )
        if rec:
            image = str(rec.get("image_id") or "T32")
            p = int(rec.get("read_parallelism_p") or 0)
            style = str(rec.get("storage_style") or "").lower()
            pred_row = frozen.get((image, p, style))
            if pred_row:
                obs = measured_row(rec)
                abs_err = {
                    "slice_lutx": abs(float(pred_row.get("slice_lutx") or 0) - float(obs["slice_lutx"])),
                    "routed_fmax_mhz": abs(
                        float(pred_row.get("routed_fmax_mhz") or 0) - float(obs["routed_fmax_mhz"])
                    ),
                }
                scored_60.append({"abs_error": abs_err})

    def _pool_mae(rows: list[dict[str, Any]]) -> dict[str, float] | None:
        if not rows:
            return None
        lut = [r["abs_error"]["slice_lutx"] for r in rows if "abs_error" in r]
        fmax = [r["abs_error"]["routed_fmax_mhz"] for r in rows if "abs_error" in r]
        if not lut:
            return None
        import statistics

        return {
            "n": len(lut),
            "slice_lutx_mae": round(statistics.fmean(lut), 2),
            "routed_fmax_mhz_mae": round(statistics.fmean(fmax), 3),
        }

    mae_60 = _pool_mae(scored_60)

    return {
        "label": "measured_eda",
        "cohort": "t32_clean_v1_sealed",
        "attempted_corners": attempted_corners,
        "logic_pruned_before_routing": logic_pruned,
        "completed_routes": completed_routes_total,
        "completed_routes_non_free": completed_routes_non_free,
        "routes_timing_met_including_free": timing_met_including_free,
        "routes_timing_met_non_free": timing_met_non_free,
        "routes_timing_miss_non_free": timing_miss,
        "diagnostic_free_routes": free_routes_completed,
        "primary_prediction_error_observations": scored_59,
        "timing_miss_detail": timing_miss_detail,
        "pooled_mae_59_timing_met": pooled_59,
        "pooled_mae_60_include_legal_miss": mae_60,
        "exclusion_reason_counts": holdout.get("exclusion_reason_counts"),
        "evidence_labels": {
            "counts": "measured_eda sealed receipts",
            "fmax": "nextpnr_timed OOC",
            "mae": "projected vs frozen ridge holdout",
        },
        "manuscript_replacement": (
            "Replace '90/90 nextpnr-timed receipts' with stage accounting: "
            f"{attempted_corners} attempted corners; {logic_pruned} LOGIC pruned; "
            f"{completed_routes_total} completed routes; "
            f"{timing_met_including_free} timing-met including FREE; "
            f"{scored_59} primary scored observations."
        ),
    }


def write_t32_stage_macros(doc: dict[str, Any], path: Path) -> None:
    lines = [
        "% auto-generated T32 stage counts (measured_eda / nextpnr-timed / projected MAE)",
        f"\\providecommand{{\\T32AttemptedCorners}}{{{doc['attempted_corners']}}}",
        f"\\providecommand{{\\T32LogicPruned}}{{{doc['logic_pruned_before_routing']}}}",
        f"\\providecommand{{\\T32CompletedRoutes}}{{{doc['completed_routes']}}}",
        f"\\providecommand{{\\T32CompletedRoutesNonFree}}{{{doc['completed_routes_non_free']}}}",
        f"\\providecommand{{\\T32RoutesTimingMet}}{{{doc['routes_timing_met_including_free']}}}",
        f"\\providecommand{{\\T32RoutesTimingMetNonFree}}{{{doc['routes_timing_met_non_free']}}}",
        f"\\providecommand{{\\T32RoutesTimingMiss}}{{{doc['routes_timing_miss_non_free']}}}",
        f"\\providecommand{{\\T32DiagnosticFreeRoutes}}{{{doc['diagnostic_free_routes']}}}",
        f"\\providecommand{{\\T32PrimaryScoredN}}{{{doc['primary_prediction_error_observations']}}}",
    ]
    miss = doc.get("timing_miss_detail") or {}
    if miss.get("routed_fmax_mhz") is not None:
        lines.append(f"\\providecommand{{\\T32TimingMissFmax}}{{{miss['routed_fmax_mhz']:.2f}}}")
    mae59 = doc.get("pooled_mae_59_timing_met") or {}
    if mae59:
        lines.append(f"\\providecommand{{\\T32MaeLutxN59}}{{{mae59.get('slice_lutx_mae')}}}")
        lines.append(f"\\providecommand{{\\T32MaeFmaxN59}}{{{mae59.get('routed_fmax_mhz_mae')}}}")
    mae60 = doc.get("pooled_mae_60_include_legal_miss") or {}
    if mae60:
        lines.append(f"\\providecommand{{\\T32MaeLutxN60}}{{{mae60.get('slice_lutx_mae')}}}")
        lines.append(f"\\providecommand{{\\T32MaeFmaxN60}}{{{mae60.get('routed_fmax_mhz_mae')}}}")
    lines.append("")
    path.write_text("\n".join(lines))


def write_t32_stage_table(doc: dict[str, Any], path: Path) -> None:
    lines = [
        "% auto-generated; measured_eda sealed cohort stage accounting",
        "\\begin{tabular}{@{}l r@{}}",
        "\\toprule",
        "Stage & Count \\\\",
        "\\midrule",
        f"Attempted corners & {doc['attempted_corners']} \\\\",
        f"LOGIC pruned before routing & {doc['logic_pruned_before_routing']} \\\\",
        f"Completed routes (all arms) & {doc['completed_routes']} \\\\",
        f"Routes meeting timing (incl.\\ FREE) & {doc['routes_timing_met_including_free']} \\\\",
        f"Routes meeting timing (non-FREE) & {doc['routes_timing_met_non_free']} \\\\",
        f"Legal timing miss (non-FREE) & {doc['routes_timing_miss_non_free']} \\\\",
        f"Diagnostic FREE routes & {doc['diagnostic_free_routes']} \\\\",
        f"Primary prediction-error observations & {doc['primary_prediction_error_observations']} \\\\",
        "\\bottomrule",
        "\\end{tabular}",
        "",
    ]
    path.write_text("\n".join(lines))


def write_t32_stage_accounting_bundle(*, out_dir: Path | None = None) -> dict[str, Path]:
    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_t32_stage_accounting()
    json_path = out_dir / "t32_stage_accounting.json"
    tex_table = out_dir / "table_t32_stage_accounting.tex"
    tex_macros = out_dir / "macros_t32_stage_accounting.tex"
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(json_path, doc)
    write_t32_stage_table(doc, tex_table)
    write_t32_stage_macros(doc, tex_macros)
    return {"json": json_path, "table": tex_table, "macros": tex_macros}