#!/usr/bin/env python3
"""Phase-2 scorer: frozen prospective_v1 predictions vs blind EDA receipts."""

from __future__ import annotations

import argparse
import json
import random
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

from eval.experiment_integrity import apply_integrity_fields
from eval.receipts import load_receipt
from eval.track_c.analysis import _iter_receipt_paths
from eval.track_c.model import _mae_summary
from eval.track_c.prospective_v1 import (
    ATTEMPT_TAG,
    IMAGE_ID,
    IMPLEMENTATION_SEEDS,
    LOGICAL_TRITS_SHA256,
    N_TRITS,
    OUT_DIR,
    STORAGE_FAMILIES,
    WIDTHS_P,
    sha256_file,
)
from eval.track_c.tournament import (
    SELECT_FAMILIES,
    TournamentScenario,
    _regret,
    _tie_pick,
    baseline_scenario,
    df_max_for_scenario,
    measured_feasible_scenario,
    measured_row,
)

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_RESULTS = ROOT / "results"
DEFAULT_OUT_JSON = ROOT / "paper" / "track_c" / "generated" / "prospective_v1_score.json"
DEFAULT_OUT_MD = ROOT / "paper" / "track_c" / "generated" / "prospective_v1_score.md"

EXPECTED_PROSPECTIVE_BUNDLE_SHA256 = (
    "ecb0b0c2a186140239bbf895648177d86b97c4c1c95d2a1f9d5d634dfffe3744"
)
FREEZE_ANCHOR_COMMIT_PREFIX = "3d6c1c3"

COORDS = ("slice_lutx", "routed_fmax_mhz")
BOOTSTRAP_REPS = 10_000


class ProspectiveFreezeError(RuntimeError):
    """Frozen preregistered bundle failed verification."""


def _read_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def verify_frozen_bundle(
    prereg_dir: Path | None = None,
    *,
    expected_bundle_sha256: str = EXPECTED_PROSPECTIVE_BUNDLE_SHA256,
) -> dict[str, Any]:
    """Refuse scoring if any committed prospective_v1 artifact byte changed."""
    out = prereg_dir or OUT_DIR
    required = (
        "manifest.json",
        "predictions_production.json",
        "predictions_balanced_sensitivity.json",
        "mapper_choices.json",
        "SHA256SUMS.json",
    )
    for name in required:
        if not (out / name).is_file():
            raise ProspectiveFreezeError(f"missing frozen artifact: {out / name}")

    sums = _read_json(out / "SHA256SUMS.json")
    bundle = str(sums.get("prospective_bundle_sha256") or "")
    if bundle != expected_bundle_sha256:
        raise ProspectiveFreezeError(
            f"prospective_bundle_sha256 mismatch: got {bundle[:16]}…, "
            f"expected {expected_bundle_sha256[:16]}…"
        )

    for name, expected in (sums.get("files") or {}).items():
        if name == "SHA256SUMS.json":
            continue
        actual = sha256_file(out / name)
        if actual != expected:
            raise ProspectiveFreezeError(
                f"SHA256 mismatch for {name}: {actual[:16]}… != {expected[:16]}…"
            )

    manifest = _read_json(out / "manifest.json")
    if manifest.get("status") != "frozen":
        raise ProspectiveFreezeError("manifest status is not frozen")

    return {
        "prospective_bundle_sha256": bundle,
        "freeze_anchor_commit_prefix": FREEZE_ANCHOR_COMMIT_PREFIX,
        "manifest_git_head": manifest.get("git_head"),
        "logical_trits_sha256": manifest.get("logical_trits_sha256"),
    }


def load_frozen_artifacts(prereg_dir: Path | None = None) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any]]:
    verify_frozen_bundle(prereg_dir)
    out = prereg_dir or OUT_DIR
    manifest = _read_json(out / "manifest.json")
    production = _read_json(out / "predictions_production.json")
    mapper = _read_json(out / "mapper_choices.json")
    return manifest, production, mapper


def _logical_trits_sha256(receipt: dict[str, Any]) -> str:
    inputs = receipt.get("inputs") or {}
    return str(
        inputs.get("logical_trits_sha256")
        or receipt.get("logical_trits_sha256")
        or ""
    )


def _implementation_seed(receipt: dict[str, Any]) -> int:
    return int((receipt.get("seed") or {}).get("implementation") or 0)


def _wire_overuse(receipt: dict[str, Any]) -> int | None:
    res = receipt.get("resources") or {}
    wo = res.get("wire_overuse")
    if wo is None:
        wo = (receipt.get("route_evidence") or {}).get("wire_overuse")
    try:
        return int(wo) if wo is not None else None
    except (TypeError, ValueError):
        return None


def _attempt_tag_blob(receipt: dict[str, Any]) -> str:
    return " ".join(
        str(receipt.get(k) or "")
        for k in ("_path", "attempt_id", "source", "configuration_id")
    )


def is_prospective_v1_cohort_receipt(
    receipt: dict[str, Any],
    *,
    logical_trits_sha256: str = LOGICAL_TRITS_SHA256,
) -> bool:
    if str(receipt.get("image_id") or "").upper() != IMAGE_ID:
        return False
    if ATTEMPT_TAG not in _attempt_tag_blob(receipt) and receipt.get("attempt_tag") != ATTEMPT_TAG:
        return False
    digest = _logical_trits_sha256(receipt)
    if digest and digest != logical_trits_sha256:
        return False
    p = int(receipt.get("read_parallelism_p") or 0)
    if p not in WIDTHS_P:
        return False
    seed = _implementation_seed(receipt)
    if seed and seed not in IMPLEMENTATION_SEEDS:
        return False
    style = str(receipt.get("storage_style") or "").lower()
    if style not in STORAGE_FAMILIES and style != "free":
        return False
    return True


def load_prospective_receipts(
    results_dir: Path | None = None,
    *,
    logical_trits_sha256: str = LOGICAL_TRITS_SHA256,
) -> list[dict[str, Any]]:
    base = results_dir or DEFAULT_RESULTS
    if not base.is_dir():
        return []
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError, OSError):
            continue
        doc["_path"] = str(path)
        if is_prospective_v1_cohort_receipt(doc, logical_trits_sha256=logical_trits_sha256):
            out.append(doc)
    return out


def frozen_prediction_lookup(
    freeze_doc: dict[str, Any],
    *,
    include_seed: bool = False,
) -> dict[tuple[Any, ...], dict[str, Any]]:
    table: dict[tuple[Any, ...], dict[str, Any]] = {}
    for row in freeze_doc.get("predictions") or []:
        key: tuple[Any, ...]
        if include_seed:
            key = (
                str(row.get("image_id") or ""),
                int(row.get("read_parallelism_p") or 0),
                str(row.get("storage_style") or "").lower(),
                int(row.get("implementation_seed") or 0),
            )
        else:
            key = (
                str(row.get("image_id") or ""),
                int(row.get("read_parallelism_p") or 0),
                str(row.get("storage_style") or "").lower(),
            )
        table[key] = row
    return table


def mapper_cell_lookup(mapper_doc: dict[str, Any]) -> dict[tuple[int, int], dict[str, Any]]:
    out: dict[tuple[int, int], dict[str, Any]] = {}
    for cell in mapper_doc.get("cells") or []:
        p = int(cell.get("read_parallelism_p") or 0)
        seed = int(cell.get("implementation_seed") or 0)
        out[(p, seed)] = cell
    return out


def _primary_scoring_exclusion(receipt: dict[str, Any]) -> str | None:
    style = str(receipt.get("storage_style") or "").lower()
    if style == "free":
        return "free_diagnostic_excluded"
    if style not in SELECT_FAMILIES:
        return "storage_family_out_of_grid"
    if not receipt.get("route_completed"):
        if style == "logic_inferred":
            return "logic_inferred_datapath_pruned"
        return "route_incomplete"
    wo = _wire_overuse(receipt)
    if wo is not None and wo != 0:
        return "wire_overuse_nonzero"
    res = receipt.get("resources") or {}
    if res.get("datapath_gate_ok") is False:
        return "datapath_gate_failed"
    if res.get("init_gate_ok") is False:
        return "init_gate_failed"
    if receipt.get("timing_met") is False:
        return "timing_miss"
    digest = _logical_trits_sha256(receipt)
    if digest and digest != LOGICAL_TRITS_SHA256:
        return "logical_trits_mismatch"
    if ATTEMPT_TAG not in _attempt_tag_blob(receipt) and receipt.get("attempt_tag") != ATTEMPT_TAG:
        return "attempt_tag_mismatch"
    return None


def _predicted_winner_at_p(
    frozen_by_family: dict[tuple[str, int, str], dict[str, Any]],
    *,
    image_id: str,
    p: int,
    scenario: TournamentScenario,
) -> str | None:
    pool: list[tuple[str, float]] = []
    for fam in SELECT_FAMILIES:
        row = frozen_by_family.get((image_id, p, fam))
        if not row:
            continue
        pool.append((fam, df_max_for_scenario(row, scenario)))
    return _tie_pick(pool) if pool else None


def _measured_winner_at_workload(
    measured_by_family: dict[str, dict[str, Any]],
    *,
    scenario: TournamentScenario,
) -> tuple[str | None, float | None]:
    pool: list[tuple[str, float]] = []
    for fam, row in measured_by_family.items():
        if not measured_feasible_scenario(row, scenario):
            continue
        pool.append((fam, df_max_for_scenario(row, scenario)))
    if not pool:
        return None, None
    winner = _tie_pick(pool)
    oracle_df = min(df for _f, df in pool)
    return winner, oracle_df


def bootstrap_mean_ci(
    values: Sequence[float],
    *,
    reps: int = BOOTSTRAP_REPS,
    alpha: float = 0.05,
    seed: int = 0,
) -> dict[str, Any]:
    vals = [float(v) for v in values]
    n = len(vals)
    if n == 0:
        return {"n": 0, "mean": None, "ci95_low": None, "ci95_high": None, "bootstrap_reps": reps}
    if n == 1:
        return {
            "n": 1,
            "mean": vals[0],
            "ci95_low": vals[0],
            "ci95_high": vals[0],
            "bootstrap_reps": reps,
            "method": "bootstrap_percentile_mean",
        }
    rng = random.Random(seed)
    samples: list[float] = []
    for _ in range(reps):
        draw = [vals[rng.randrange(n)] for _ in range(n)]
        samples.append(statistics.fmean(draw))
    samples.sort()
    lo = samples[int((alpha / 2) * reps)]
    hi = samples[int((1 - alpha / 2) * reps) - 1]
    return {
        "n": n,
        "mean": float(statistics.fmean(vals)),
        "ci95_low": float(lo),
        "ci95_high": float(hi),
        "bootstrap_reps": reps,
        "method": "bootstrap_percentile_mean",
    }


def evaluate_prospective_v1(
    receipts: Sequence[dict[str, Any]],
    *,
    manifest: dict[str, Any],
    production: dict[str, Any],
    mapper: dict[str, Any],
    scenario: TournamentScenario | None = None,
) -> dict[str, Any]:
    scenario = scenario or baseline_scenario()
    frozen_full = frozen_prediction_lookup(production, include_seed=True)
    frozen_by_family = frozen_prediction_lookup(production, include_seed=False)
    mapper_cells = mapper_cell_lookup(mapper)

    cohort_rows = list(receipts)
    scored: list[dict[str, Any]] = []
    exclusions: list[dict[str, Any]] = []

    by_workload: dict[tuple[int, int], dict[str, dict[str, Any]]] = defaultdict(dict)

    for rec in cohort_rows:
        p = int(rec.get("read_parallelism_p") or 0)
        seed = _implementation_seed(rec)
        style = str(rec.get("storage_style") or "").lower()
        entry = {
            "configuration_id": rec.get("configuration_id"),
            "read_parallelism_p": p,
            "storage_style": style,
            "implementation_seed": seed,
            "path": rec.get("_path"),
            "timing_met": rec.get("timing_met"),
            "route_completed": rec.get("route_completed"),
        }
        reason = _primary_scoring_exclusion(rec)
        if reason:
            entry["exclusion_reason"] = reason
            exclusions.append(entry)
            continue

        pred_row = frozen_full.get((IMAGE_ID, p, style, seed))
        if not pred_row:
            pred_row = frozen_by_family.get((IMAGE_ID, p, style))
        if not pred_row:
            entry["exclusion_reason"] = "missing_frozen_prediction"
            exclusions.append(entry)
            continue

        obs = measured_row(rec)
        errors: dict[str, float] = {}
        abs_errors: dict[str, float] = {}
        for name in COORDS:
            pred_v = float(pred_row.get(name) or 0.0)
            obs_v = float(obs.get(name) or 0.0)
            errors[name] = pred_v - obs_v
            abs_errors[name] = abs(errors[name])
        row = {
            **entry,
            "observed": {n: float(obs[n]) for n in COORDS},
            "predicted": {n: float(pred_row.get(n) or 0.0) for n in COORDS},
            "error": errors,
            "abs_error": abs_errors,
        }
        scored.append(row)
        by_workload[(p, seed)][style] = obs

    ex_counts: dict[str, int] = defaultdict(int)
    for row in exclusions:
        ex_counts[str(row.get("exclusion_reason") or "unknown")] += 1

    timing_miss_count = ex_counts.get("timing_miss", 0)
    route_failure_count = (
        ex_counts.get("route_incomplete", 0)
        + ex_counts.get("logic_inferred_datapath_pruned", 0)
    )

    by_family: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in scored:
        by_family[str(row.get("storage_style") or "")].append(row)

    family_mae = {
        fam: _mae_summary(rows) for fam, rows in sorted(by_family.items()) if rows
    }

    lut_ci = bootstrap_mean_ci([r["abs_error"]["slice_lutx"] for r in scored])
    fmax_ci = bootstrap_mean_ci([r["abs_error"]["routed_fmax_mhz"] for r in scored])

    winner_rows: list[dict[str, Any]] = []
    winner_by_predicted: dict[str, dict[str, int]] = defaultdict(lambda: {"n": 0, "agree": 0})
    bounded_losses: list[float] = []

    for p in WIDTHS_P:
        for seed in IMPLEMENTATION_SEEDS:
            pred_w = _predicted_winner_at_p(
                frozen_by_family, image_id=IMAGE_ID, p=p, scenario=scenario
            )
            measured_map = by_workload.get((p, seed), {})
            meas_w, oracle_df = _measured_winner_at_workload(measured_map, scenario=scenario)
            agree = pred_w is not None and meas_w is not None and pred_w == meas_w
            wrow = {
                "read_parallelism_p": p,
                "implementation_seed": seed,
                "predicted_winner": pred_w,
                "measured_winner": meas_w,
                "winner_agrees": agree,
                "families_observed": len(measured_map),
            }
            winner_rows.append(wrow)
            if pred_w:
                winner_by_predicted[pred_w]["n"] += 1
                if agree:
                    winner_by_predicted[pred_w]["agree"] += 1

            cell = mapper_cells.get((p, seed))
            mapper_choice = None
            if cell:
                pol = (cell.get("policies") or {}).get("mapper_calibrated") or {}
                mapper_choice = pol.get("choice")
            mrow = measured_map.get(str(mapper_choice or ""))
            if oracle_df is None:
                bounded_losses.append(1.0)
            elif not mapper_choice or not mrow:
                bounded_losses.append(1.0)
            elif not measured_feasible_scenario(mrow, scenario):
                bounded_losses.append(1.0)
            else:
                chosen_df = df_max_for_scenario(mrow, scenario)
                reg = _regret(chosen_df, oracle_df)
                bounded_losses.append(1.0 if reg is None else min(1.0, float(reg)))

    evaluable_winners = [w for w in winner_rows if w["measured_winner"]]
    winner_agreement_rate = (
        sum(1 for w in evaluable_winners if w["winner_agrees"]) / len(evaluable_winners)
        if evaluable_winners
        else None
    )

    per_family_winner = {
        fam: {
            "n_workloads_with_predicted_winner": stats["n"],
            "n_agree": stats["agree"],
            "agreement_rate": (stats["agree"] / stats["n"]) if stats["n"] else None,
        }
        for fam, stats in sorted(winner_by_predicted.items())
    }

    bounded_ci = bootstrap_mean_ci(bounded_losses) if bounded_losses else bootstrap_mean_ci([])

    expected_cells = len(WIDTHS_P) * len(STORAGE_FAMILIES) * len(IMPLEMENTATION_SEEDS)

    return {
        "schema": "taalas-prospective-v1-score/1",
        "phase": 2,
        "cohort": "prospective_v1",
        "image_id": IMAGE_ID,
        "macro_trits": N_TRITS,
        "freeze_anchor_commit_prefix": FREEZE_ANCHOR_COMMIT_PREFIX,
        "prospective_bundle_sha256": EXPECTED_PROSPECTIVE_BUNDLE_SHA256,
        "production_bundle_sha256": production.get("bundle_sha256"),
        "mapper_bundle_sha256": mapper.get("bundle_sha256"),
        "scenario": {
            "scenario_id": scenario.scenario_id,
            "target_mhz": scenario.target_mhz,
            "bram_preconsumed_fraction": scenario.bram_preconsumed_fraction,
        },
        "evidence_label": (
            "observed=measured_eda nextpnr-timed; predicted=frozen production seal"
        ),
        "cohort_receipt_count": len(cohort_rows),
        "expected_grid_cells": expected_cells,
        "scored_count": len(scored),
        "exclusion_count": len(exclusions),
        "exclusion_reason_counts": dict(sorted(ex_counts.items())),
        "timing_miss_count": timing_miss_count,
        "route_failure_count": route_failure_count,
        "exclusions": exclusions,
        "evaluations": scored,
        "pooled_holdout_mae": _mae_summary(scored) if scored else None,
        "bootstrap_ci": {
            "slice_lutx_mae": lut_ci,
            "routed_fmax_mhz_mae": fmax_ci,
        },
        "by_storage_family_mae": family_mae,
        "winner_agreement": {
            "pooled_rate": winner_agreement_rate,
            "n_evaluable_workloads": len(evaluable_winners),
            "by_predicted_family": per_family_winner,
            "workloads": winner_rows,
        },
        "mapper_calibrated_bounded_regret": {
            "n_workloads": len(bounded_losses),
            "mean_bounded_loss": bounded_ci["mean"],
            "bootstrap_ci95": {
                "low": bounded_ci["ci95_low"],
                "high": bounded_ci["ci95_high"],
            },
            "median_bounded_loss": (
                float(statistics.median(bounded_losses)) if bounded_losses else None
            ),
            "bounded_loss_values": bounded_losses,
        },
        "manifest_exclusion_rules": manifest.get("exclusion_rules"),
    }


def render_markdown(report: dict[str, Any]) -> str:
    mae = report.get("pooled_holdout_mae") or {}
    lut_ci = (report.get("bootstrap_ci") or {}).get("slice_lutx_mae") or {}
    fmax_ci = (report.get("bootstrap_ci") or {}).get("routed_fmax_mhz_mae") or {}
    reg = report.get("mapper_calibrated_bounded_regret") or {}
    win = report.get("winner_agreement") or {}

    lines = [
        "# Track C prospective_v1 phase-2 score",
        "",
        f"- Bundle `prospective_bundle_sha256`: `{report.get('prospective_bundle_sha256')}`",
        f"- Anchor commit prefix: `{report.get('freeze_anchor_commit_prefix')}`",
        f"- Cohort receipts: **{report.get('cohort_receipt_count')}** "
        f"(expected grid **{report.get('expected_grid_cells')}**)",
        f"- Primary MAE rows (timing_met, routed): **{report.get('scored_count')}**",
        f"- Exclusions (reported, not dropped silently): **{report.get('exclusion_count')}**",
        f"- Timing misses: **{report.get('timing_miss_count')}**",
        f"- Route failures: **{report.get('route_failure_count')}**",
        "",
        "## Pooled MAE (primary)",
        "",
        f"- LUT `slice_lutx` MAE: **{mae.get('slice_lutx_mae')}** "
        f"(95% bootstrap CI [{lut_ci.get('ci95_low')}, {lut_ci.get('ci95_high')}])",
        f"- Routed fmax MAE (MHz): **{mae.get('routed_fmax_mhz_mae')}** "
        f"(95% bootstrap CI [{fmax_ci.get('ci95_low')}, {fmax_ci.get('ci95_high')}])",
        "",
        "## Per-family MAE",
        "",
        "| Family | n | LUT MAE | fmax MAE |",
        "|--------|---:|--------:|---------:|",
    ]
    for fam, row in sorted((report.get("by_storage_family_mae") or {}).items()):
        lines.append(
            f"| {fam} | {row.get('n')} | {row.get('slice_lutx_mae')} | "
            f"{row.get('routed_fmax_mhz_mae')} |"
        )

    lines.extend(
        [
            "",
            "## Winner agreement (predicted vs measured $DF_{\\max}$ oracle)",
            "",
            f"- Pooled agreement: **{win.get('pooled_rate')}** "
            f"over **{win.get('n_evaluable_workloads')}** workloads",
            "",
            "| Predicted winner family | n | agree | rate |",
            "|-------------------------|--:|------:|-----:|",
        ]
    )
    by_pf = win.get("by_predicted_family") or {}
    for fam, row in sorted(by_pf.items()):
        lines.append(
            f"| {fam} | {row.get('n_workloads_with_predicted_winner')} | "
            f"{row.get('n_agree')} | {row.get('agreement_rate')} |"
        )

    bci = reg.get("bootstrap_ci95") or {}
    lines.extend(
        [
            "",
            "## Mapper calibrated bounded regret",
            "",
            f"- Mean bounded loss: **{reg.get('mean_bounded_loss')}** "
            f"(95% bootstrap CI [{bci.get('low')}, {bci.get('high')}])",
            f"- Median bounded loss: **{reg.get('median_bounded_loss')}**",
            "",
            "## Exclusion reasons",
            "",
        ]
    )
    for reason, count in sorted((report.get("exclusion_reason_counts") or {}).items()):
        lines.append(f"- `{reason}`: **{count}**")
    lines.append("")
    return "\n".join(lines)


def run_score(
    *,
    results_dir: Path | None = None,
    prereg_dir: Path | None = None,
    out_json: Path | None = None,
    out_md: Path | None = None,
) -> dict[str, Any]:
    manifest, production, mapper = load_frozen_artifacts(prereg_dir)
    receipts = load_prospective_receipts(results_dir)
    report = evaluate_prospective_v1(
        receipts, manifest=manifest, production=production, mapper=mapper
    )
    jpath = out_json or DEFAULT_OUT_JSON
    mpath = out_md or DEFAULT_OUT_MD
    jpath.parent.mkdir(parents=True, exist_ok=True)
    jpath.write_text(json.dumps(report, indent=2) + "\n")
    mpath.write_text(render_markdown(report) + "\n")
    report["output_json"] = str(jpath)
    report["output_markdown"] = str(mpath)
    return report


def main() -> None:
    ap = argparse.ArgumentParser(description="Score prospective_v1 blind receipts")
    ap.add_argument("--results", type=Path, default=None, help="results/ directory")
    ap.add_argument(
        "--prereg",
        type=Path,
        default=None,
        help="paper/track_c/preregistered/prospective_v1",
    )
    ap.add_argument("--out-json", type=Path, default=None)
    ap.add_argument("--out-md", type=Path, default=None)
    args = ap.parse_args()
    try:
        summary = run_score(
            results_dir=args.results,
            prereg_dir=args.prereg,
            out_json=args.out_json,
            out_md=args.out_md,
        )
    except ProspectiveFreezeError as exc:
        raise SystemExit(str(exc)) from exc
    print(json.dumps({k: summary[k] for k in summary if k not in ("evaluations", "exclusions", "winner_agreement")}, indent=2))


if __name__ == "__main__":
    main()