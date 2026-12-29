#!/usr/bin/env python3
"""CLI: regenerate Track C model, tables, and FCCM figures."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.track_c.analysis import (
    discover_all_receipts,
    load_blind_pool,
    load_calibration_pool,
    load_pilot7_clean_replication,
    load_policy_receipts,
    load_t16_size_holdout_pool,
    load_t2_clean_replication,
)
from eval.track_c.figures import render_publication_bundle
from eval.track_c.mechanism import crossover_regime_table, write_mechanism_bundle
from eval.track_c.model import (
    FEATURE_NAMES,
    TrackCPredictiveModel,
    compare_blind_models,
    fit_full_and_trimmed_models,
    fit_predictive_model,
    try_fit_or_pending,
    write_model_json,
)
from eval.track_c.seed_variance import write_seed_variance_outputs, write_t2_seed_variance_outputs
from eval.track_c.tables import write_tables
from eval.track_c.tournament import run_tournament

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
    cal = load_calibration_pool(results_dir)
    blind = load_blind_pool(results_dir)
    policy = load_policy_receipts(results_dir)
    pilot7_rep = load_pilot7_clean_replication(results_dir)
    t2_rep = load_t2_clean_replication(results_dir)
    summary = discover_all_receipts(results_dir)

    blind_report: dict[str, Any] | None = None
    blind_compare: dict[str, Any] | None = None
    feature_selection: dict[str, Any] | None = None
    model_path = out_dir / "track_c_model.json"
    trimmed_path = out_dir / "track_c_model_trimmed.json"
    fit_doc = try_fit_or_pending(cal)
    if fit_doc.get("model") and len(cal) >= len(FEATURE_NAMES) + 2:
        full_model, trimmed_model, feature_selection = fit_full_and_trimmed_models(cal)
        write_model_json(model_path, full_model)
        write_model_json(trimmed_path, trimmed_model)
        fit_doc = {"status": "fitted", "eligible_count": len(cal), "model": full_model.to_dict()}
        if blind:
            blind_compare = compare_blind_models(full_model, trimmed_model, blind)
            from eval.track_c.model import evaluate_blind_extended

            blind_report = evaluate_blind_extended(trimmed_model, blind)
    elif fit_doc.get("model"):
        model = TrackCPredictiveModel.from_dict(fit_doc["model"])
        write_model_json(model_path, model)
        from eval.track_c.model import evaluate_blind

        if blind:
            blind_report = evaluate_blind(model, blind)
    else:
        model_path.write_text(json.dumps(fit_doc, indent=2) + "\n")

    policy_pool = policy or cal
    regime_doc = crossover_regime_table(policy_pool) if policy_pool else None
    mech_paths: dict[str, Path] = {}
    if cal:
        mech_paths.update(write_mechanism_bundle(cal, out_dir=out_dir, cohort="t2_clean_v1"))
    if pilot7_rep:
        mech_paths.update(
            write_mechanism_bundle(pilot7_rep, out_dir=out_dir, cohort="pilot7_clean_v1")
        )

    table_paths = write_tables(
        calibration_receipts=cal,
        policy_receipts=policy_pool,
        blind_report=blind_report,
        blind_compare=blind_compare,
        feature_selection=feature_selection,
        out_dir=out_dir,
        regime_doc=regime_doc,
    )
    fig_paths = render_publication_bundle(
        cal,
        policy_pool,
        out_dir=out_dir / "figures",
        regime_doc=regime_doc,
    )
    seed_paths = write_seed_variance_outputs(pilot7_rep, out_dir=out_dir)
    t2_seed_paths = write_t2_seed_variance_outputs(t2_rep, out_dir=out_dir)
    tournament_report = run_tournament(
        results_dir=results_dir,
        out_dir=out_dir,
        replication_receipts=pilot7_rep,
    )

    def _rel(p: Path) -> str:
        try:
            return str(p.relative_to(ROOT))
        except ValueError:
            return str(p)

    manifest = {
        "status": fit_doc.get("status"),
        "eligible_calibration_count": len(cal),
        "blind_holdout_count": len(blind),
        "pilot7_replication_count": len(pilot7_rep),
        "t2_replication_count": len(t2_rep),
        "receipt_summary": summary,
        "blind_by_family": (blind_report or {}).get("by_storage_family"),
        "blind_model_compare": blind_compare,
        "feature_selection": feature_selection,
        "seed_variance": json.loads(seed_paths["json"].read_text()),
        "t2_seed_variance": json.loads(t2_seed_paths["json"].read_text()),
        "crossover_regime": regime_doc,
        "tournament": {
            "status": tournament_report.get("status"),
            "independent_workload_count": tournament_report.get("independent_workload_count"),
            "scenario_ids": tournament_report.get("scenario_ids"),
            "mapper_beats_strongest_heuristic": tournament_report.get(
                "mapper_beats_strongest_heuristic"
            ),
            "policy_summary": tournament_report.get("policy_summary"),
            "scenarios": tournament_report.get("scenarios"),
        },
        "outputs": {
            "model": _rel(model_path),
            "model_trimmed": _rel(trimmed_path) if trimmed_path.is_file() else None,
            "tables": {k: _rel(v) for k, v in table_paths.items()},
            "figures": [_rel(p) for p in fig_paths]
            + [_rel(seed_paths["figure"]), _rel(t2_seed_paths["figure"])],
            "mechanism": {k: _rel(v) for k, v in mech_paths.items()},
        },
    }
    manifest_path = out_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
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
        from eval.track_c.model import evaluate_blind

        cal = load_calibration_pool(args.results)
        model = fit_predictive_model(cal)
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
        cal = load_calibration_pool(args.results)
        model = fit_predictive_model(cal)
        out = args.out or DEFAULT_OUT
        write_model_json(out / "track_c_model.json", model)
        blind = load_blind_pool(args.results)
        if blind:
            report = evaluate_blind(model, blind)
            print(json.dumps(report["by_storage_family"], indent=2))
        print(out / "track_c_model.json")
        return

    doc = run_all(results_dir=args.results, out_dir=args.out)
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()