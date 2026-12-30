#!/usr/bin/env python3
"""Phase-1 preregistered predictions for fresh 128×128 content holdout (prospective_v1).

No EDA receipts in phase 1: seal manifest, ridge predictions, and mapper policy picks
before any implementation runs on the chosen projection.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.analysis import (
    load_balanced_multi_image_calibration_pool,
    load_multi_image_calibration_pool,
    load_t2_clean_replication,
)
from eval.track_c.model import (
    MODEL_ID_BALANCED_SENSITIVITY,
    MODEL_ID_SELECTED,
    fit_balanced_sensitivity_model,
    fit_production_model,
)
from eval.track_c.tournament import (
    POLICIES,
    baseline_scenario,
    freeze_mapper_predictions,
    seed_swing_table,
)

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"

IMAGE_ID = "PR16"
COHORT = "prospective_v1"
ATTEMPT_TAG = "pr16_prospective_v1"
PROJECTION = "b1_q"
N_TRITS = 16_384
INPUTS = 128
OUTPUTS = 128
# b1_q 128×128 from primary checkpoint (distinct from T16 b0_q digest).
LOGICAL_TRITS_SHA256 = (
    "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
)
CONTROLLER_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)
WIDTHS_P: tuple[int, ...] = (4, 8, 16, 32, 64)
IMPLEMENTATION_SEEDS: tuple[int, ...] = (7, 13, 29)
STORAGE_FAMILIES: tuple[str, ...] = (
    "init_p",
    "init_s",
    "logic_inferred",
    "dist",
    "bram",
)
MAPPER_POLICY_NAMES: tuple[str, ...] = tuple(
    k for k in POLICIES if k != "always_lutram"
)


def prospective_workloads() -> list[tuple[str, int, int]]:
    return [(IMAGE_ID, int(p), N_TRITS) for p in WIDTHS_P]


def _git_head() -> str:
    return subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True
    ).strip()


def _digest_untouched_evidence() -> dict[str, Any]:
    """Evidence that no synthesis receipts exist for this logical image."""
    prefix = LOGICAL_TRITS_SHA256[:16]
    results_hits: list[str] = []
    results_root = ROOT / "results"
    if results_root.is_dir():
        for path in results_root.glob("p_storage_P*_*.json"):
            try:
                text = path.read_text(errors="ignore")
            except OSError:
                continue
            if LOGICAL_TRITS_SHA256 in text or prefix in text:
                results_hits.append(path.name)
        for path in results_root.glob("*_OP_*_P*.json"):
            try:
                text = path.read_text(errors="ignore")
            except OSError:
                continue
            if LOGICAL_TRITS_SHA256 in text:
                results_hits.append(path.name)
    # Receipts/synthesis only — ignore preregistration JSON under paper/.
    git_log = subprocess.check_output(
        [
            "git",
            "log",
            "--all",
            "-S",
            LOGICAL_TRITS_SHA256,
            "--oneline",
            "--",
            "results/",
            "sealed/",
            "runs/",
            "fpga/gen/",
        ],
        cwd=ROOT,
        text=True,
    ).strip()
    return {
        "logical_trits_sha256": LOGICAL_TRITS_SHA256,
        "results_receipt_hits": results_hits,
        "git_log_hits_lines": [ln for ln in git_log.splitlines() if ln.strip()],
        "untouched_ok": len(results_hits) == 0 and len(git_log.splitlines()) == 0,
    }


def exclusion_rules_manifest() -> dict[str, Any]:
    return {
        "phase": 1,
        "eda_allowed": False,
        "fit_eligible": False,
        "partition": "holdout_content",
        "calibration_pool_exclusion": (
            "image_id=PR16 and logical_trits_sha256="
            f"{LOGICAL_TRITS_SHA256} must not enter "
            "multi_image or balanced calibration loaders before phase-2 scoring"
        ),
        "attempt_tag": ATTEMPT_TAG,
        "free_family": {
            "sweep_in_phase_2": True,
            "included_in_ridge_prediction_grid": False,
            "rationale": "MATCH SELECT_FAMILIES / T32 freeze (diagnostic FREE is separate)",
        },
        "scoring_denominator_phase_2": {
            "requires": [
                "route_completed",
                "wire_overuse==0",
                "datapath_gate_pass",
                "init_gate_pass",
                "storage_style in SELECT_FAMILIES",
                "attempt tag pr16_prospective_v1",
                "logical_trits_sha256 matches manifest",
            ],
            "primary_mae": "timing_met routed only (FREE excluded)",
            "timing_miss_sensitivity": "report separately; do not silently drop legal misses",
        },
        "implementation_seeds": list(IMPLEMENTATION_SEEDS),
        "clock_cohort": "OOC_100MHz",
    }


def build_manifest(
    *,
    git_head: str,
    untouched: dict[str, Any],
    production_digest: str,
    balanced_digest: str,
    file_sha256: dict[str, str],
) -> dict[str, Any]:
    return {
        "schema": "taalas-prospective-v1-manifest",
        "status": "frozen",
        "phase": 1,
        "cohort": COHORT,
        "image_id": IMAGE_ID,
        "projection": PROJECTION,
        "geometry": {
            "inputs": INPUTS,
            "outputs": OUTPUTS,
            "n_trits": N_TRITS,
            "same_dimensions_as": "T16_b0_q_128x128",
            "distinct_coefficients": True,
        },
        "logical_trits_sha256": LOGICAL_TRITS_SHA256,
        "controller_weights_hex_sha256": CONTROLLER_WEIGHTS_HEX_SHA256,
        "widths_p": list(WIDTHS_P),
        "storage_families": list(STORAGE_FAMILIES),
        "implementation_seeds": list(IMPLEMENTATION_SEEDS),
        "exclusion_rules": exclusion_rules_manifest(),
        "models": {
            "production": {
                "model_id": MODEL_ID_SELECTED,
                "refit_on_holdout": False,
                "fit_pool": "load_multi_image_calibration_pool(results/) at generator git_head",
                "model_digest_sha256": production_digest,
            },
            "balanced_sensitivity": {
                "model_id": MODEL_ID_BALANCED_SENSITIVITY,
                "refit_on_holdout": False,
                "fit_pool": "load_balanced_multi_image_calibration_pool(results/)",
                "inner_cv_preprocessing": "fold_local",
                "model_digest_sha256": balanced_digest,
            },
        },
        "mapper_policies": list(MAPPER_POLICY_NAMES),
        "mapper_scenario_id": baseline_scenario().scenario_id,
        "untouched_verification": untouched,
        "git_head": git_head,
        "artifact_sha256": file_sha256,
    }


def _expand_predictions_with_seeds(
    freeze_doc: dict[str, Any],
) -> list[dict[str, Any]]:
    """Attach implementation_seed for each planned EDA cell (P × family × seed)."""
    rows: list[dict[str, Any]] = []
    for seed in IMPLEMENTATION_SEEDS:
        for row in freeze_doc.get("predictions") or []:
            out = dict(row)
            out["implementation_seed"] = seed
            out["attempt_tag"] = ATTEMPT_TAG
            out["partition"] = "holdout_content"
            rows.append(out)
    rows.sort(
        key=lambda r: (
            int(r.get("read_parallelism_p") or 0),
            str(r.get("storage_style") or ""),
            int(r.get("implementation_seed") or 0),
        )
    )
    return rows


def _bundle_sha256(doc: dict[str, Any]) -> str:
    payload = {k: v for k, v in doc.items() if k != "bundle_sha256"}
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def _prediction_doc(
    *,
    role: str,
    model_id: str,
    model_digest: str,
    n_calibration: int,
    freeze_doc: dict[str, Any],
    git_head: str,
) -> dict[str, Any]:
    doc = {
        "status": "frozen",
        "phase": 1,
        "cohort": COHORT,
        "model_role": role,
        "model_id": model_id,
        "git_head": git_head,
        "model_digest_sha256": model_digest,
        "n_calibration": n_calibration,
        "image_id": IMAGE_ID,
        "logical_trits_sha256": LOGICAL_TRITS_SHA256,
        "target_mhz": freeze_doc.get("target_mhz"),
        "families": freeze_doc.get("families"),
        "predictions": _expand_predictions_with_seeds(freeze_doc),
        "evidence": "projected",
    }
    doc["bundle_sha256"] = _bundle_sha256(doc)
    return doc


def build_mapper_choices(
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
    *,
    swing_by_p: dict[int, float],
    git_head: str,
    production_digest: str,
) -> dict[str, Any]:
    scenario = baseline_scenario()
    ctx = {
        "scenario": scenario,
        "target_mhz": scenario.target_mhz,
        "seed_swing_by_p": swing_by_p,
    }
    cells: list[dict[str, Any]] = []
    for p in WIDTHS_P:
        for seed in IMPLEMENTATION_SEEDS:
            entry: dict[str, Any] = {
                "image_id": IMAGE_ID,
                "read_parallelism_p": p,
                "implementation_seed": seed,
                "macro_trits": N_TRITS,
                "scenario_id": scenario.scenario_id,
                "seed_swing_mhz": float(swing_by_p.get(p, 0.0)),
                "policies": {},
            }
            for pname in MAPPER_POLICY_NAMES:
                fn = POLICIES[pname]
                choice, label, prow = fn(IMAGE_ID, p, N_TRITS, frozen_map, ctx)
                pred_row = frozen_map.get((IMAGE_ID, p, choice)) if choice else None
                entry["policies"][pname] = {
                    "choice": choice,
                    "choice_label": label,
                    "predicted_routed_fmax_mhz": (
                        (prow or {}).get("routed_fmax_mhz") if prow else None
                    ),
                    "predicted_df_max": (
                        (prow or {}).get("df_max") if prow else None
                    ),
                    "predicted_row_configuration_id": (
                        (prow or {}).get("configuration_id") if prow else None
                    ),
                    "abstained": choice is None,
                }
            cells.append(entry)
    doc = {
        "status": "frozen",
        "phase": 1,
        "cohort": COHORT,
        "git_head": git_head,
        "model_role": "production_mapper",
        "model_id": MODEL_ID_SELECTED,
        "model_digest_sha256": production_digest,
        "scenario": {
            "scenario_id": scenario.scenario_id,
            "target_mhz": scenario.target_mhz,
            "bram_preconsumed_fraction": scenario.bram_preconsumed_fraction,
        },
        "seed_swing_by_p": {str(k): float(v) for k, v in sorted(swing_by_p.items())},
        "cells": cells,
    }
    doc["bundle_sha256"] = _bundle_sha256(doc)
    return doc


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def write_sha256sums(out_dir: Path, names: Sequence[str]) -> dict[str, str]:
    rel_hashes: dict[str, str] = {}
    for name in names:
        rel_hashes[name] = sha256_file(out_dir / name)
    sums_path = out_dir / "SHA256SUMS.json"
    doc = {
        "algorithm": "sha256",
        "files": rel_hashes,
        "prospective_bundle_sha256": hashlib.sha256(
            json.dumps(rel_hashes, sort_keys=True, separators=(",", ":")).encode(
                "utf-8"
            )
        ).hexdigest(),
    }
    sums_path.write_text(json.dumps(doc, indent=2) + "\n")
    rel_hashes["SHA256SUMS.json"] = sha256_file(sums_path)
    return rel_hashes


def generate(
    *,
    results_dir: Path | None = None,
    out_dir: Path | None = None,
) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    out_dir = out_dir or OUT_DIR
    out_dir.mkdir(parents=True, exist_ok=True)

    untouched = _digest_untouched_evidence()
    if not untouched["untouched_ok"]:
        raise SystemExit(
            "Refusing to seal prospective_v1: logical digest already appears in "
            f"results/ or git history: {untouched}"
        )

    cal_prod = load_multi_image_calibration_pool(results_dir)
    cal_bal = load_balanced_multi_image_calibration_pool(results_dir)
    if any(str(r.get("image_id") or "").upper() == IMAGE_ID for r in cal_prod):
        raise SystemExit("PR16 rows present in production calibration pool")

    prod_model, _prod_sel = fit_production_model(cal_prod)
    bal_model, _bal_sel = fit_balanced_sensitivity_model(cal_bal)

    from eval.track_c.tournament import _model_digest

    prod_digest = _model_digest(prod_model)
    bal_digest = _model_digest(bal_model)
    git_head = _git_head()

    workloads = prospective_workloads()
    prod_freeze, prod_frozen = freeze_mapper_predictions(
        prod_model, workloads, cohort=f"{COHORT}_production"
    )
    bal_freeze, _bal_frozen = freeze_mapper_predictions(
        bal_model, workloads, cohort=f"{COHORT}_balanced_sensitivity"
    )

    t2_rep = load_t2_clean_replication(results_dir)
    swing_by_p = seed_swing_table(t2_rep)

    prod_doc = _prediction_doc(
        role="production",
        model_id=MODEL_ID_SELECTED,
        model_digest=prod_digest,
        n_calibration=len(cal_prod),
        freeze_doc=prod_freeze,
        git_head=git_head,
    )
    bal_doc = _prediction_doc(
        role="balanced_sensitivity",
        model_id=MODEL_ID_BALANCED_SENSITIVITY,
        model_digest=bal_digest,
        n_calibration=len(cal_bal),
        freeze_doc=bal_freeze,
        git_head=git_head,
    )
    mapper_doc = build_mapper_choices(
        prod_frozen,
        swing_by_p=swing_by_p,
        git_head=git_head,
        production_digest=prod_digest,
    )

    names = [
        "predictions_production.json",
        "predictions_balanced_sensitivity.json",
        "mapper_choices.json",
    ]
    (out_dir / names[0]).write_text(json.dumps(prod_doc, indent=2) + "\n")
    (out_dir / names[1]).write_text(json.dumps(bal_doc, indent=2) + "\n")
    (out_dir / names[2]).write_text(json.dumps(mapper_doc, indent=2) + "\n")

    file_sha = write_sha256sums(out_dir, names)
    manifest = build_manifest(
        git_head=git_head,
        untouched=untouched,
        production_digest=prod_digest,
        balanced_digest=bal_digest,
        file_sha256=file_sha,
    )
    (out_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    file_sha["manifest.json"] = sha256_file(out_dir / "manifest.json")
    manifest["artifact_sha256"] = file_sha
    (out_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    write_sha256sums(
        out_dir,
        ["manifest.json", *names],
    )

    return {
        "out_dir": str(out_dir),
        "git_head": git_head,
        "production_bundle_sha256": prod_doc["bundle_sha256"],
        "balanced_bundle_sha256": bal_doc["bundle_sha256"],
        "mapper_bundle_sha256": mapper_doc["bundle_sha256"],
        "prospective_bundle_sha256": json.loads(
            (out_dir / "SHA256SUMS.json").read_text()
        )["prospective_bundle_sha256"],
        "prediction_rows_per_model": len(prod_doc["predictions"]),
        "mapper_cells": len(mapper_doc["cells"]),
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="Seal prospective_v1 phase-1 predictions")
    ap.add_argument("--results", type=Path, default=None)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    summary = generate(results_dir=args.results, out_dir=args.out)
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()