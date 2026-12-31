#!/usr/bin/env python3
"""CLI: regenerate Track C model, tables, and FCCM figures (not prospective_v1_score)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.track_c.analysis import (
    discover_all_receipts,
    load_balanced_multi_image_calibration_pool,
    load_t2_preregistered_blind_pool,
    load_calibration_pool,
    load_multi_image_calibration_pool,
    load_free_diagnostic_receipts,
    load_pilot7_clean_replication,
    load_policy_receipts,
    load_t16_calibration_fit_rows,
    load_t16_size_holdout_pool,
    load_t2_clean_replication,
    load_t2_seed7_mapper_census_pool,
    load_t32_all_sealed_receipts,
)
from eval.track_c.evaluation_membership import load_membership_docs, write_evaluation_membership
from eval.track_c.paired_family_replication import build_paired_report, markdown_report as pilot7_paired_md
from eval.track_c.paired_family_replication_report import (
    build_t16_p16_report,
    markdown_summary as t16_paired_md,
)
from eval.track_c.population_manifest import (
    assert_loo_train_t2_test_t16_invariants,
    assert_manifest_invariants,
    write_population_manifest,
)
from eval.track_c.sealed_cohorts import (
    COMMITTED_T32_FREEZE,
    first_git_commit_touching,
    load_committed_t32_freeze,
)
from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout
from eval.track_c.figures import render_publication_bundle
from eval.track_c.figures import (
    figure_matched_seed_deltas,
    figure_pareto_by_image,
    figure_storage_common_stack,
    figure_winner_margin,
)
from eval.track_c.matched_seed_report import write_matched_seed_bundle
from eval.track_c.pareto_analysis import write_pareto_bundle
from eval.track_c.mechanism import (
    crossover_regime_table,
    write_cost_decomposition_bundle,
    write_mechanism_bundle,
)
from eval.track_c.model import (
    FEATURE_NAMES_V2,
    MODEL_ID,
    MODEL_ID_SELECTED,
    TrackCPredictiveModel,
    compare_blind_models,
    evaluate_blind,
    evaluate_blind_extended,
    fit_predictive_model,
    fit_balanced_sensitivity_model,
    fit_reconciled_models,
    intercept_sensitivity_mae,
    leave_one_image_size_cv,
    try_fit_or_pending,
    write_model_json,
)
from eval.track_c.seed_variance import write_seed_variance_outputs, write_t2_seed_variance_outputs
from eval.track_c.seed_replication_report import build_report, default_seed10_corners
from eval.track_c.tables import write_matched_seed_tables, write_supplemental_tables, write_tables
from eval.track_c.logic_exclusion_sensitivity import write_logic_exclusion_bundle
from eval.track_c.geometry_invariance import write_geometry_bundle
from eval.track_c.tournament import run_tournament
from eval.functional_equivalence_coverage import write_bundle as write_func_equiv_bundle

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"


def run_all(
    *,
    results_dir: Path | None = None,
    out_dir: Path | None = None,
) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    membership_path = write_evaluation_membership(
        results_dir=results_dir, out_path=out_dir / "evaluation_membership.json"
    )
    cal = load_membership_docs(
        "multi_image_calibration", results_dir, manifest_path=membership_path
    )
    cal_balanced = load_balanced_multi_image_calibration_pool(results_dir)
    cal_t2_only = load_calibration_pool(results_dir)
    blind = load_t2_preregistered_blind_pool(results_dir)
    policy = load_policy_receipts(results_dir)
    mapper_census = load_t2_seed7_mapper_census_pool(results_dir)
    free_diag = load_free_diagnostic_receipts(results_dir)
    pilot7_rep = load_pilot7_clean_replication(results_dir)
    t2_rep = load_t2_clean_replication(results_dir)
    summary = discover_all_receipts(results_dir)

    blind_report: dict[str, Any] | None = None
    blind_compare: dict[str, Any] | None = None
    feature_selection: dict[str, Any] | None = None
    model_path = out_dir / "track_c_model.json"
    model_full_path = out_dir / "track_c_model_full_v2.json"
    min_cal = len(FEATURE_NAMES_V2) + 2
    fit_doc: dict[str, Any]
    if len(cal) >= min_cal:
        full_model, selected_model, feature_selection = fit_reconciled_models(cal)
        write_model_json(model_full_path, full_model)
        write_model_json(model_path, selected_model)
        fit_doc = {
            "status": "fitted",
            "eligible_count": len(cal),
            "model": selected_model.to_dict(),
            "model_id": MODEL_ID_SELECTED,
            "feature_selection": feature_selection,
        }
        if blind:
            blind_compare = compare_blind_models(full_model, selected_model, blind)
            blind_report = evaluate_blind_extended(selected_model, blind)
    else:
        fit_doc = try_fit_or_pending(cal, multi_image=True)
        feature_selection = fit_doc.get("feature_selection")
        if fit_doc.get("model"):
            model = TrackCPredictiveModel.from_dict(fit_doc["model"])
            write_model_json(model_path, model)
            if blind:
                blind_report = evaluate_blind(model, blind)
        else:
            model_path.write_text(json.dumps(fit_doc, indent=2) + "\n")

    t16_hold_all = load_t16_size_holdout_pool(results_dir)
    t16_loo_test = load_membership_docs(
        "loo_train_t2_test_t16", results_dir, manifest_path=membership_path
    )
    t16_hold_s7 = load_membership_docs(
        "t16_diagnostic_seed7", results_dir, manifest_path=membership_path
    )
    loo_doc = leave_one_image_size_cv(
        t2_calibration=cal_t2_only,
        t16_calibration=load_t16_calibration_fit_rows(results_dir),
        t16_blind=t16_loo_test,
        t16_blind_all_seeds=t16_hold_all,
    )
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(out_dir / "loo_image_size_cv.json", loo_doc)
    if (loo_doc.get("folds") or {}).get("train_t2_test_t16"):
        assert_loo_train_t2_test_t16_invariants(loo_doc)

    pop_manifest_path = write_population_manifest(results_dir, out_dir / "population_manifest.json")
    if len(cal) >= 64:
        assert_manifest_invariants(json.loads(pop_manifest_path.read_text()))

    from eval.track_c.size_descriptor_sensitivity import write_size_descriptor_sensitivity
    from eval.track_c.tournament_accounting import write_tournament_holdout_accounting

    size_desc_path = write_size_descriptor_sensitivity(out_dir=out_dir)
    write_tournament_holdout_accounting(out_dir=out_dir)

    policy_mapper_s7 = mapper_census or load_membership_docs(
        "t2_mapper_policy_seed7", results_dir, manifest_path=membership_path
    )
    policy_pool = policy_mapper_s7 or policy or cal
    regime_doc = (
        crossover_regime_table(policy_mapper_s7, image_id="T2", implementation_seed=7)
        if policy_mapper_s7
        else None
    )
    mech_paths: dict[str, Path] = {}
    if cal:
        mech_paths.update(write_mechanism_bundle(cal, out_dir=out_dir, cohort="t2_clean_v1"))
    if pilot7_rep:
        mech_paths.update(
            write_mechanism_bundle(pilot7_rep, out_dir=out_dir, cohort="pilot7_clean_v1")
        )

    cost_decomp_doc: dict[str, Any] | None = None
    cost_paths: dict[str, Path] = {}
    from eval.track_c.analysis import T2_PREREGISTERED_BLIND_SEEDS

    decomp_pool = policy_mapper_s7 or policy_pool or cal
    t2_three_seed_margin = [
        r
        for r in (t2_rep or [])
        if int((r.get("seed") or {}).get("implementation") or 0) in set(T2_PREREGISTERED_BLIND_SEEDS)
    ]
    if decomp_pool and free_diag:
        cost_paths = write_cost_decomposition_bundle(
            decomp_pool,
            free_diag,
            out_dir=out_dir,
            cohort="t2_seed7_policy",
            margin_receipts=t2_three_seed_margin or None,
        )
        cost_decomp_doc = json.loads(cost_paths["cost_decomposition_json"].read_text())

    table_paths = write_tables(
        calibration_receipts=cal,
        policy_receipts=policy_mapper_s7,
        blind_report=blind_report,
        blind_compare=blind_compare,
        feature_selection=feature_selection,
        out_dir=out_dir,
        regime_doc=regime_doc,
        cost_decomposition_doc=cost_decomp_doc,
    )
    fig_out = out_dir / "figures"
    fig_out.mkdir(parents=True, exist_ok=True)
    fig_paths: list[Path] = []
    if cost_decomp_doc:
        stack_path = fig_out / "track_c_storage_common_stack.png"
        margin_path = fig_out / "track_c_winner_margin.png"
        figure_storage_common_stack(cost_decomp_doc.get("stack_chart") or {}, stack_path)
        figure_winner_margin(
            cost_decomp_doc.get("winner_margin_by_image_p") or [],
            margin_path,
            image_id="T2",
            population_note=f"n={len(t2_three_seed_margin)} receipts, seeds 7/13/29",
        )
        fig_paths.extend([stack_path, margin_path])
    seed_paths = write_seed_variance_outputs(pilot7_rep, out_dir=out_dir)
    t2_seed_paths = write_t2_seed_variance_outputs(t2_rep, out_dir=out_dir)
    tournament_report = run_tournament(
        results_dir=results_dir,
        out_dir=out_dir,
        replication_receipts=pilot7_rep,
    )
    geometry_paths = write_geometry_bundle(out_dir)
    from eval.track_c.figure_geometry_content import write_geometry_content_figure
    from eval.track_c.physical_attribution_evidence import write_physical_attribution_bundle
    from eval.track_c.t32_stage_accounting import write_t32_stage_accounting_bundle
    from eval.track_c.figure_population import (
        FIGURE_POPULATION_SPECS,
        filter_receipts_for_spec,
        load_receipts_for_spec,
        write_figure_population_bundle,
    )

    phys_paths = write_physical_attribution_bundle(out_dir=out_dir)
    t32_stage_paths = write_t32_stage_accounting_bundle(out_dir=out_dir)
    geom_fig_meta = write_geometry_content_figure(out_dir=out_dir / "figures")

    t16_loo_blind_report: dict[str, Any] | None = None
    t16_mixed_blind_report: dict[str, Any] | None = None
    loo_fold = (loo_doc.get("folds") or {}).get("train_t2_test_t16")
    if loo_fold and t16_loo_test:
        t16_loo_blind_report = {
            "label": "projected",
            "blind_cohort": "loo_train_t2_test_t16",
            "n_train": loo_fold.get("n_train"),
            "n_test": loo_fold.get("n_test"),
            "by_storage_family": loo_fold.get("by_storage_family"),
            "pooled_holdout_mae": loo_fold.get("overall"),
            "evidence_label": (
                "observed=measured_eda nextpnr-timed; predicted=T2-only ridge LOO (projected)"
            ),
        }
    if fit_doc.get("model") and t16_hold_all:
        model = TrackCPredictiveModel.from_dict(fit_doc["model"])
        t16_mixed_blind_report = evaluate_blind(
            model, t16_hold_all, blind_cohort="t16_mixed_model_diagnostic"
        )
        t16_mixed_blind_report["evidence_label"] = (
            "secondary diagnostic: all implementation seeds on t16 holdout_size (43 rows when "
            "fully swept); observed=measured_eda; predicted=multi-image production ridge "
            "(15 T16 cal-width rows overlapped training; not a T2-only transfer claim)"
        )

    balanced_sensitivity: dict[str, Any] | None = None
    bal_model: TrackCPredictiveModel | None = None
    min_balanced = len(FEATURE_NAMES_V2) + 2
    if len(cal_balanced) >= min_balanced:
        bal_model, bal_sel = fit_balanced_sensitivity_model(cal_balanced)
        write_model_json(out_dir / "track_c_model_balanced_sensitivity.json", bal_model)
        bal_blind = evaluate_blind_extended(bal_model, blind) if blind else None
        bal_intercept = intercept_sensitivity_mae(bal_model, blind) if blind else None
        balanced_sensitivity = {
            "label": "projected",
            "n_calibration_rows": len(cal_balanced),
            "calibration_pool": "balanced_multi_image_seeds_7_13_29",
            "inner_cv_preprocessing": "fold_local",
            "feature_selection": bal_sel,
            "t2_blind_pooled_mae": (bal_blind or {}).get("pooled_holdout_mae"),
            "intercept_sensitivity": bal_intercept,
            "t32_posthoc_diagnostic": None,
        }

    t32_blind_report: dict[str, Any] | None = None
    t32_sealed_all = load_t32_all_sealed_receipts()
    if balanced_sensitivity and bal_model and t32_sealed_all:
        from eval.track_c.t32_holdout import evaluate_t32_model_posthoc_diagnostic

        bal_t32 = evaluate_t32_model_posthoc_diagnostic(bal_model, t32_sealed_all)
        bal_t32["evidence_label"] = (
            "post-hoc non-blind diagnostic; not committed ce734aa/ad7e0db freeze"
        )
        balanced_sensitivity["t32_posthoc_diagnostic"] = {
            "pooled_holdout_mae": bal_t32.get("pooled_holdout_mae"),
            "scored_count": bal_t32.get("scored_count"),
            "evidence_label": bal_t32.get("evidence_label"),
        }
        write_generated_json(out_dir / "balanced_model_sensitivity.json", balanced_sensitivity)
    elif balanced_sensitivity:
        write_generated_json(out_dir / "balanced_model_sensitivity.json", balanced_sensitivity)

    if t32_sealed_all:
        t32_freeze_doc, _frozen = load_committed_t32_freeze()
        t32_blind_report = evaluate_t32_frozen_holdout(t32_freeze_doc, t32_sealed_all)
        from eval.track_c.sealed_cohorts import (
            CANONICAL_T32_BUNDLE_SHA256,
            T32_FIT_ANCHOR_GIT,
            WITHDRAWN_EPHEMERAL_T32_BUNDLE_SHA256,
        )

        t32_blind_report["freeze_integrity"] = {
            "freeze_path": str(COMMITTED_T32_FREEZE.relative_to(ROOT)),
            "bundle_sha256": t32_freeze_doc.get("bundle_sha256"),
            "fit_anchor_git": T32_FIT_ANCHOR_GIT,
            "canonical_bundle_sha256": CANONICAL_T32_BUNDLE_SHA256,
            "withdrawn_ephemeral_bundle_sha256": WITHDRAWN_EPHEMERAL_T32_BUNDLE_SHA256,
            "blinding_basis": "reproducible_replay_from_ce734aa_fit_no_t32_calibration_rows",
            "first_git_commit_freeze": first_git_commit_touching(
                "paper/track_c/preregistered/tournament_predictions_t32_sealed.json"
            ),
            "first_git_commit_sealed_receipt": first_git_commit_touching(
                "sealed/t32_clean_v1/seed7"
            ),
        }

    seed10_report: dict[str, Any] | None = None
    try:
        seed10_report = build_report(default_seed10_corners())
    except SystemExit:
        seed10_report = None

    paired_t16 = build_t16_p16_report()
    paired_t16_path = out_dir / "t16_p16_paired_replication.json"
    write_generated_json(paired_t16_path, paired_t16)
    (out_dir / "t16_p16_paired_replication.md").write_text(t16_paired_md(paired_t16))
    pilot7_paired = build_paired_report()
    write_generated_json(out_dir / "pilot7_p8_paired_replication.json", pilot7_paired)

    supplemental_paths = write_supplemental_tables(
        out_dir=out_dir,
        t16_holdout_receipts=t16_hold_s7 or None,
        t16_blind_report=t16_loo_blind_report,
        t16_mixed_blind_report=t16_mixed_blind_report,
        t32_blind_report=t32_blind_report,
        seed10_report=seed10_report,
    )

    pareto_paths: dict[str, Path] = {}
    matched_paths: dict[str, Path] = {}
    pareto_doc: dict[str, Any] | None = None
    matched_doc: dict[str, Any] | None = None
    timing_pool = load_membership_docs(
        "timing_pareto_seed7", results_dir, manifest_path=membership_path
    )
    if timing_pool:
        pareto_paths = write_pareto_bundle(timing_pool, out_dir=out_dir)
        pareto_doc = json.loads(pareto_paths["pareto_json"].read_text())
        matched_paths = write_matched_seed_bundle(timing_pool, tournament_report, out_dir=out_dir)
        matched_doc = json.loads(matched_paths["matched_seed_json"].read_text())
        table_paths.update(write_matched_seed_tables(matched_doc, out_dir=out_dir))
        p2_path = fig_out / "track_c_pareto_t2.png"
        p16_path = fig_out / "track_c_pareto_t16.png"
        figure_pareto_by_image(pareto_doc, p2_path, image_id="T2")
        figure_pareto_by_image(pareto_doc, p16_path, image_id="T16")
        ms_path = fig_out / "track_c_matched_seed_init_s_bram_t16.png"
        figure_matched_seed_deltas(
            matched_doc.get("aggregates") or [],
            ms_path,
            image_id="T16",
            pair=("init_s", "bram"),
        )
        fig_paths.extend([p2_path, p16_path, ms_path])

    fig_paths = render_publication_bundle(
        cal,
        policy_mapper_s7 or policy_pool,
        out_dir=fig_out,
        regime_doc=regime_doc,
        t16_holdout=t16_hold_s7,
        t32_sealed=t32_sealed_all,
        pilot7_replication=pilot7_rep,
        blind_report=blind_report,
        t16_blind_report=t16_loo_blind_report,
        t32_blind_report=t32_blind_report,
    ) + fig_paths

    figure_runs: dict[str, list[dict[str, Any]]] = {
        "track_c_winner_margin": filter_receipts_for_spec(
            t2_rep or [],
            FIGURE_POPULATION_SPECS["track_c_winner_margin"],
        ),
    }
    try:
        figure_runs["track_c_lut_vs_p"] = load_receipts_for_spec(
            FIGURE_POPULATION_SPECS["track_c_lut_vs_p"],
            manifest_path=membership_path,
        )
        figure_runs["track_c_fmax_vs_p"] = figure_runs["track_c_lut_vs_p"]
        figure_runs["track_c_pareto"] = figure_runs["track_c_lut_vs_p"]
        figure_runs["track_c_t2_seed_fmax_variance"] = load_receipts_for_spec(
            FIGURE_POPULATION_SPECS["track_c_t2_seed_fmax_variance"],
            manifest_path=membership_path,
        )
        figure_runs["track_c_seed_fmax_variance"] = load_receipts_for_spec(
            FIGURE_POPULATION_SPECS["track_c_seed_fmax_variance"],
            manifest_path=membership_path,
        )
    except (FileNotFoundError, KeyError):
        pass
    pop_paths = write_figure_population_bundle(
        out_dir=out_dir,
        manifest_path=membership_path,
        figure_runs=figure_runs,
    )

    def _rel(p: Path) -> str:
        try:
            return str(p.relative_to(ROOT))
        except ValueError:
            return str(p)

    manifest = {
        "status": fit_doc.get("status"),
        "eligible_calibration_count": len(cal),
        "eligible_t2_calibration_count": len(cal_t2_only),
        "model_id": MODEL_ID_SELECTED if blind_compare else MODEL_ID,
        "feature_selection": feature_selection,
        "blind_model_compare": blind_compare,
        "evaluation_membership": _rel(membership_path),
        "loo_image_size_cv": loo_doc,
        "t16_loo_blind": t16_loo_blind_report,
        "t16_mixed_model_diagnostic": t16_mixed_blind_report,
        "paired_replication_t16_p16": paired_t16.get("fmax_mhz_summary"),
        "balanced_calibration_count": len(cal_balanced),
        "balanced_model_sensitivity": balanced_sensitivity,
        "blind_holdout_count": len(blind),
        "pilot7_replication_count": len(pilot7_rep),
        "t2_replication_count": len(t2_rep),
        "receipt_summary": summary,
        "blind_by_family": (blind_report or {}).get("by_storage_family"),
        "seed_variance": json.loads(seed_paths["json"].read_text()),
        "t2_seed_variance": json.loads(t2_seed_paths["json"].read_text()),
        "crossover_regime": regime_doc,
        "population_manifest": _rel(pop_manifest_path),
        "tournament": {
            "status": tournament_report.get("status"),
            "workload_group_count": tournament_report.get("workload_group_count"),
            "fit_disjoint_workload_group_count": tournament_report.get(
                "fit_disjoint_workload_group_count"
            ),
            "independent_workload_count": tournament_report.get("workload_group_count"),
            "scenario_ids": tournament_report.get("scenario_ids"),
            "mapper_beats_strongest_heuristic": tournament_report.get(
                "mapper_beats_strongest_heuristic"
            ),
            "policy_summary": tournament_report.get("policy_summary"),
            "scenarios": tournament_report.get("scenarios"),
        },
        "t16_holdout_loo_count": len(t16_loo_test),
        "t16_holdout_all_seeds_count": len(t16_hold_all),
        "t16_blind_loo_by_family": (t16_loo_blind_report or {}).get("by_storage_family"),
        "t16_mixed_model_by_family": (t16_mixed_blind_report or {}).get("by_storage_family"),
        "t32_holdout_size_count": len(t32_sealed_all),
        "t32_blind": {
            "scored_count": (t32_blind_report or {}).get("scored_count"),
            "exclusion_reason_counts": (t32_blind_report or {}).get("exclusion_reason_counts"),
            "pooled_holdout_mae": (t32_blind_report or {}).get("pooled_holdout_mae"),
            "freeze_integrity": (t32_blind_report or {}).get("freeze_integrity"),
        },
        "seed10_corners": (seed10_report or {}).get("corners_selected"),
        "outputs": {
            "model": _rel(model_path),
            "model_full_v2": _rel(model_full_path) if model_full_path.is_file() else None,
            "tables": {k: _rel(v) for k, v in table_paths.items()},
            "supplemental": {k: _rel(v) for k, v in supplemental_paths.items()},
            "figures": [_rel(p) for p in fig_paths]
            + [_rel(seed_paths["figure"]), _rel(t2_seed_paths["figure"])],
            "mechanism": {k: _rel(v) for k, v in mech_paths.items()},
            "geometry_invariance": {k: _rel(Path(v)) for k, v in geometry_paths.items()},
            "physical_attribution": {k: _rel(v) for k, v in phys_paths.items()},
            "t32_stage_accounting": {k: _rel(v) for k, v in t32_stage_paths.items()},
            "fig_geometry_content": geom_fig_meta.get("pdf"),
            "figure_populations": {k: _rel(v) for k, v in pop_paths.items()},
        },
    }
    write_logic_exclusion_bundle(out_dir)
    write_func_equiv_bundle(out_dir)

    manifest_path = out_dir / "manifest.json"
    write_generated_json(manifest_path, manifest)
    return manifest


def main() -> None:
    ap = argparse.ArgumentParser(description="Track C FCCM tables/figures/model pipeline")
    ap.add_argument("--results", type=Path, default=None, help="Receipt directory (default: results/)")
    ap.add_argument("--out", type=Path, default=None, help="Output directory under paper/track_c/generated")
    ap.add_argument("--fit-only", action="store_true", help="Fit model and exit (requires calibration pool)")
    ap.add_argument(
        "--t16-size-holdout",
        action="store_true",
        help="Blind-evaluate t16_clean_v1 holdout_size receipts (T2 calibration fit)",
    )
    args = ap.parse_args()

    if args.t16_size_holdout:
        from eval.track_c.model import fit_production_model

        cal = load_multi_image_calibration_pool(args.results)
        model, _ = fit_production_model(cal)
        out = args.out or DEFAULT_OUT
        out.mkdir(parents=True, exist_ok=True)
        write_model_json(out / "track_c_model.json", model)
        hold = load_t16_size_holdout_pool(args.results)
        if not hold:
            raise SystemExit("no t16_clean_v1 holdout_size receipts in results/")
        report = evaluate_blind(model, hold, blind_cohort="t16_clean_v1_holdout_size")
        report["evidence_label"] = (
            "observed=measured_eda nextpnr-timed; predicted=Track C ridge (projected)"
        )
        out_path = out / "t16_holdout_size_blind.json"
        out_path.write_text(json.dumps(report, indent=2) + "\n")
        print(json.dumps(report["by_storage_family"], indent=2))
        print(out_path)
        return

    if args.fit_only:
        from eval.track_c.model import fit_production_model

        cal = load_multi_image_calibration_pool(args.results)
        model, sel = fit_production_model(cal)
        out = args.out or DEFAULT_OUT
        write_model_json(out / "track_c_model.json", model)
        blind = load_t2_preregistered_blind_pool(args.results)
        if blind:
            report = evaluate_blind(model, blind)
            print(json.dumps(report["by_storage_family"], indent=2))
        print(out / "track_c_model.json")
        return

    doc = run_all(results_dir=args.results, out_dir=args.out)
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()