#!/usr/bin/env python3
"""Headline Track C conclusions with vs without LOGIC families (Codex C6/C7)."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any, Sequence

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.track_c.analysis import (
    load_policy_receipts,
    load_t16_size_holdout_pool,
    load_t2_clean_replication,
)
from eval.track_c.mechanism import crossover_regime_table
from eval.track_c.analysis import load_t32_all_sealed_receipts
from eval.track_c.sealed_cohorts import load_committed_t32_freeze
from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout
from eval.track_c.tournament import (
    POLICIES,
    SELECT_FAMILIES,
    TOURNAMENT_MATCHED_SEEDS,
    aggregate_measured_by_family,
    baseline_scenario,
    freeze_mapper_predictions,
    load_t32_holdout_pool,
    load_tournament_holdout_pool,
    score_tournament_scenario,
    seed_swing_table,
    workload_key,
)


def _is_logic(rec: dict[str, Any]) -> bool:
    return str(rec.get("storage_style") or "").lower() in ("logic_inferred", "logic")


def _fmax_winner_at_p(
    measured: dict[tuple[str, int, str], dict[str, Any]],
    *,
    image_id: str,
    p: int,
) -> dict[str, Any] | None:
    candidates: dict[str, float] = {}
    for (img, pp, style), row in measured.items():
        if img.upper() != image_id.upper() or pp != p:
            continue
        if style == "free":
            continue
        fmax = float(row.get("routed_fmax_mhz_conservative") or row.get("routed_fmax_mhz") or 0)
        if fmax <= 0:
            continue
        candidates[style] = fmax
    if not candidates:
        return None
    winner = max(candidates, key=lambda s: candidates[s])
    return {"winner": winner, "fmax_mhz": candidates[winner], "candidates": candidates}


def _fmax_ranking_sensitivity(
    t2: Sequence[dict[str, Any]],
    t16: Sequence[dict[str, Any]],
) -> dict[str, Any]:
    changes: list[dict[str, Any]] = []
    summary: dict[str, Any] = {"T2": {}, "T16": {}}
    for image_id, pool in (("T2", t2), ("T16", t16)):
        if image_id == "T16":
            pool = [
                r
                for r in pool
                if int((r.get("seed") or {}).get("implementation") or 0) == 7
            ]
            full_m = aggregate_measured_by_family(pool, matched_seeds_only=False)
            nl_m = aggregate_measured_by_family(
                [r for r in pool if not _is_logic(r)],
                matched_seeds_only=False,
            )
        else:
            full_m = aggregate_measured_by_family(pool, matched_seeds_only=True)
            nl_m = aggregate_measured_by_family(
                [r for r in pool if not _is_logic(r)],
                matched_seeds_only=True,
            )
        ps = sorted({int(r.get("read_parallelism_p") or 0) for r in pool})
        bram_wins_all = 0
        bram_wins_no_logic = 0
        compared = 0
        for p in ps:
            with_logic = _fmax_winner_at_p(full_m, image_id=image_id, p=p)
            without = _fmax_winner_at_p(nl_m, image_id=image_id, p=p)
            if not with_logic or not without:
                continue
            compared += 1
            if with_logic["winner"] == "bram":
                bram_wins_all += 1
            if without["winner"] == "bram":
                bram_wins_no_logic += 1
            if with_logic["winner"] != without["winner"]:
                changes.append(
                    {
                        "image_id": image_id,
                        "p": p,
                        "winner_with_logic": with_logic["winner"],
                        "winner_without_logic": without["winner"],
                        "fmax_with": with_logic["candidates"],
                        "fmax_without": without["candidates"],
                    }
                )
        summary[image_id] = {
            "widths_compared": compared,
            "bram_fmax_winner_count_with_logic": bram_wins_all,
            "bram_fmax_winner_count_without_logic": bram_wins_no_logic,
            "bram_default_claim_holds": compared > 0 and bram_wins_all == compared and bram_wins_no_logic == compared,
        }
    return {
        "fmax_winner_changes": changes,
        "bram_highest_fmax_by_image": summary,
        "note": (
            "Per (image,P) winner = argmax conservative min routed fmax across tournament "
            "matched seeds per family (same aggregation as blind tournament measured table)."
        ),
    }


def _df_max_policy_sensitivity(receipts: Sequence[dict[str, Any]]) -> dict[str, Any]:
    full = crossover_regime_table(list(receipts))
    filtered = crossover_regime_table([r for r in receipts if not _is_logic(r)])
    baseline_full = full.get("scenarios", {}).get("baseline", [])
    baseline_nl = filtered.get("scenarios", {}).get("baseline", [])
    changes: list[dict[str, Any]] = []
    bram_all_full = 0
    bram_all_nl = 0
    for row_f, row_n in zip(baseline_full, baseline_nl):
        p = row_f.get("read_parallelism_p")
        w_f = row_f.get("winner")
        w_n = row_n.get("winner")
        if w_f == "bram":
            bram_all_full += 1
        if w_n == "bram":
            bram_all_nl += 1
        if w_f != w_n:
            changes.append(
                {
                    "p": p,
                    "df_max_winner_with_logic": w_f,
                    "df_max_winner_without_logic": w_n,
                }
            )
    return {
        "crossover_events_with_logic": full.get("crossover_events"),
        "crossover_events_without_logic": filtered.get("crossover_events"),
        "df_max_winner_changes": changes,
        "bram_df_max_winner_widths_with_logic": bram_all_full,
        "bram_df_max_winner_widths_without_logic": bram_all_nl,
        "cohort": "policy_receipts_cal_or_blind",
    }


def _tournament_sensitivity(results_dir: Path) -> dict[str, Any]:
    from eval.track_c.analysis import load_multi_image_calibration_pool
    from eval.track_c.model import fit_production_model
    from eval.track_c.sealed_cohorts import load_sealed_manifest

    calibration = load_multi_image_calibration_pool(results_dir)
    holdout_full = load_tournament_holdout_pool(results_dir)
    holdout_nl = [r for r in holdout_full if not _is_logic(r)]
    t32_receipts = load_t32_holdout_pool(results_dir)
    t32_nl = [r for r in t32_receipts if not _is_logic(r)]
    replication = load_t2_clean_replication(results_dir)
    swing_by_p = seed_swing_table(replication)

    if len(calibration) < 2:
        return {"status": "pending_calibration"}

    model, _ = fit_production_model(calibration)
    t32_manifest = load_sealed_manifest("t32_clean_v1")
    t32_freeze_doc, t32_frozen_map = load_committed_t32_freeze()

    def _run_variant(
        holdout: list[dict[str, Any]],
        t32: list[dict[str, Any]],
        label: str,
    ) -> dict[str, Any]:
        measured = aggregate_measured_by_family(holdout + t32)
        holdout_triples = [
            (
                str(r.get("image_id")),
                int(r.get("read_parallelism_p") or 0),
                int(r.get("macro_trits") or 0),
            )
            for r in holdout
        ]
        _freeze_doc, frozen_map = freeze_mapper_predictions(
            model, holdout_triples, cohort=f"measured_holdout_{label}"
        )
        for key, row in t32_frozen_map.items():
            frozen_map[key] = row
        workloads: dict[str, dict[str, Any]] = {}
        for rec in holdout + t32:
            wk = workload_key(rec)
            workloads.setdefault(
                wk,
                {
                    "image_id": rec.get("image_id"),
                    "read_parallelism_p": rec.get("read_parallelism_p"),
                    "macro_trits": int(rec.get("macro_trits") or 32768),
                    "partition": rec.get("partition"),
                },
            )
        baseline = baseline_scenario()
        scen = score_tournament_scenario(
            workloads=workloads,
            measured=measured,
            frozen_map=frozen_map,
            scenario=baseline,
            swing_by_p=swing_by_p,
            holdout_nonempty=bool(holdout or t32),
        )
        mapper = scen["policy_summary"]["mapper_calibrated"]
        best_heuristic = scen.get("strongest_heuristic_by_median_bounded_loss")
        best_stats = (
            (scen.get("policy_summary") or {}).get(best_heuristic or "", {}) if best_heuristic else {}
        )
        return {
            "workload_count": len(workloads),
            "mapper_median_bounded_loss": mapper.get("median_bounded_loss"),
            "mapper_infeasible_recommendations": mapper.get("infeasible_recommendations"),
            "mapper_missing_measured": mapper.get("missing_measured_recommendations"),
            "strongest_heuristic": best_heuristic,
            "strongest_heuristic_median_bounded_loss": best_stats.get("median_bounded_loss"),
            "mapper_beats_strongest": scen.get("mapper_beats_strongest_heuristic"),
        }

    with_logic = _run_variant(holdout_full, t32_receipts, "with_logic")
    without_logic = _run_variant(holdout_nl, t32_nl, "no_logic")

    return {
        "baseline_scenario": baseline_scenario().scenario_id,
        "with_logic_measured_families": list(SELECT_FAMILIES),
        "without_logic_note": (
            "LOGIC arms removed from holdout receipts and from measured aggregation; "
            "mapper may still predict logic_inferred — missing rows count as infeasible."
        ),
        "with_logic": with_logic,
        "without_logic": without_logic,
        "t32_freeze_bundle": t32_freeze_doc.get("bundle_sha256"),
        "sealed_manifest_present": bool(t32_manifest),
    }


def build_logic_exclusion_report(results_dir: Path | None = None) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    freeze_doc, _ = load_committed_t32_freeze()
    t32_all = load_t32_all_sealed_receipts()
    t16 = load_t16_size_holdout_pool(results_dir)
    t2 = load_t2_clean_replication(results_dir)
    policy = load_policy_receipts(results_dir)

    t32_mae = evaluate_t32_frozen_holdout(freeze_doc, t32_all)

    return {
        "label": "measured_eda",
        "t32_cohort_counts": {
            "receipts_total": 90,
            "logic_inferred_attempts": 15,
            "logic_datapath_pruned": 15,
            "logic_per_seed": 5,
            "logic_p_widths": 5,
            "seeds": list(TOURNAMENT_MATCHED_SEEDS),
            "scored_timing_met_rows_excluding_logic": 59,
        },
        "t32_holdout_mae_note": (
            "Frozen blind MAE uses 59 timing-met rows; all 15 LOGIC attempts are already "
            "excluded as datapath_pruned — MAE table is not sensitive to dropping LOGIC."
        ),
        "t32_exclusion_reason_counts": t32_mae.get("exclusion_reason_counts"),
        "fmax_ranking_sensitivity": _fmax_ranking_sensitivity(t2, t16),
        "df_max_policy_sensitivity": _df_max_policy_sensitivity(policy),
        "tournament_bounded_loss_sensitivity": _tournament_sensitivity(results_dir),
        "policies_compared": list(POLICIES.keys()),
    }


def write_logic_exclusion_bundle(out_dir: Path | None = None) -> Path:
    out_dir = out_dir or (ROOT / "paper" / "track_c" / "generated")
    out_dir.mkdir(parents=True, exist_ok=True)
    report = build_logic_exclusion_report()
    from eval.track_c.repo_paths import write_generated_json

    path = out_dir / "logic_exclusion_sensitivity.json"
    write_generated_json(path, report)
    results_copy = ROOT / "results" / "logic_exclusion_sensitivity.json"
    write_generated_json(results_copy, report)
    _write_tex_table(report, out_dir / "table_logic_exclusion_sensitivity.tex")
    return path


def _write_tex_table(report: dict[str, Any], path: Path) -> None:
    fmax = report.get("fmax_ranking_sensitivity") or {}
    df = report.get("df_max_policy_sensitivity") or {}
    tourn = report.get("tournament_bounded_loss_sensitivity") or {}

    def _bram_line(img: str) -> str:
        s = (fmax.get("bram_highest_fmax_by_image") or {}).get(img) or {}
        return (
            f"{s.get('bram_fmax_winner_count_with_logic', '—')}/"
            f"{s.get('widths_compared', '—')} vs "
            f"{s.get('bram_fmax_winner_count_without_logic', '—')}/"
            f"{s.get('widths_compared', '—')}"
        )

    tw = (tourn.get("with_logic") or {}) if tourn.get("status") != "pending_calibration" else {}
    tn = (tourn.get("without_logic") or {}) if tourn else {}

    lines = [
        "% generated by eval/track_c/logic_exclusion_sensitivity.py",
        "\\begin{tabular}{@{}p{0.52\\linewidth}rr@{}}",
        "\\toprule",
        "Metric & With LOGIC & Without LOGIC \\\\",
        "\\midrule",
        f"T2 BRAM highest-$f_{{\\max}}$ widths & \\multicolumn{{2}}{{c}}{{{_bram_line('T2')}}} \\\\",
        f"T16 BRAM highest-$f_{{\\max}}$ widths & \\multicolumn{{2}}{{c}}{{{_bram_line('T16')}}} \\\\",
        f"Policy $DF_{{\\max}}$ BRAM winner widths & "
        f"{df.get('bram_df_max_winner_widths_with_logic', '—')} & "
        f"{df.get('bram_df_max_winner_widths_without_logic', '—')} \\\\",
        f"Mapper median bounded loss (12 wl) & "
        f"{tw.get('mapper_median_bounded_loss', '—')} & "
        f"{tn.get('mapper_median_bounded_loss', '—')} \\\\",
        f"Mapper infeasible picks & "
        f"{tw.get('mapper_infeasible_recommendations', '—')} & "
        f"{tn.get('mapper_infeasible_recommendations', '—')} \\\\",
        "\\bottomrule",
        "\\end{tabular}",
        "",
    ]
    path.write_text("\n".join(lines))


if __name__ == "__main__":
    print(write_logic_exclusion_bundle())