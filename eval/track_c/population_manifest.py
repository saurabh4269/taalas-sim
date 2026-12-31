#!/usr/bin/env python3
"""Canonical Track C fit/evaluation membership manifests and overlap checks (ADR-109)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Iterable, Literal

from eval.track_c.analysis import (
    T2_PREREGISTERED_BLIND_SEEDS,
    count_t2_executed_calibration_timing_misses,
    load_calibration_pool,
    load_multi_image_calibration_pool,
    load_t16_calibration_fit_rows,
    load_t16_size_holdout_pool,
    load_t2_preregistered_blind_pool,
    load_t2_seed7_mapper_census_pool,
    load_t32_holdout_pool,
    load_t32_sealed_nonfree_routed,
    load_tournament_scorer_receipts,
)
from eval.track_c.calibration_pool import T16_CALIBRATION_WIDTHS
from eval.track_c.tournament import load_tournament_holdout_pool, workload_key

ROOT = Path(__file__).resolve().parents[2]

# Executed T2 calibration widths (excludes proposed-but-unrun S0 widths P1/P128).
T2_EXECUTED_CALIBRATION_WIDTHS = T16_CALIBRATION_WIDTHS
CALIBRATION_WIDTHS = T2_EXECUTED_CALIBRATION_WIDTHS
T16_OVERLAP_BLIND_WIDTHS = (8, 32, 64)
T2_WIDTH_BLIND = (4, 16)
T16_WIDTH_BLIND = (4, 16)


def receipt_row_key(rec: dict[str, Any]) -> str:
    """Stable identity for one scored implementation receipt."""
    cid = str(rec.get("configuration_id") or "")
    impl = int((rec.get("seed") or {}).get("implementation") or 0)
    path = str(rec.get("_path") or rec.get("source") or "")
    if cid and impl:
        return f"{cid}|s{impl}"
    return hashlib.sha256(f"{cid}|{impl}|{path}".encode()).hexdigest()[:24]


def _rows_manifest(rows: Iterable[dict[str, Any]], *, pool: str) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for rec in rows:
        out.append(
            {
                "pool": pool,
                "row_key": receipt_row_key(rec),
                "configuration_id": rec.get("configuration_id"),
                "image_id": rec.get("image_id"),
                "read_parallelism_p": rec.get("read_parallelism_p"),
                "storage_style": rec.get("storage_style"),
                "partition": rec.get("partition"),
                "implementation_seed": (rec.get("seed") or {}).get("implementation"),
                "timing_met": rec.get("timing_met"),
                "path": str(rec.get("_path") or ""),
            }
        )
    return out


def assert_unique_row_keys(rows: list[dict[str, Any]], *, label: str) -> None:
    keys = [r["row_key"] for r in rows]
    if len(keys) != len(set(keys)):
        dup = sorted({k for k in keys if keys.count(k) > 1})
        raise AssertionError(f"{label}: duplicate row keys: {dup[:8]}")


def assert_disjoint(a: set[str], b: set[str], *, label: str) -> None:
    overlap = a & b
    if overlap:
        raise AssertionError(f"{label}: {len(overlap)} overlapping row keys (e.g. {sorted(overlap)[:3]})")


def _nominal_t2_grid_rows() -> int:
    """Executed calibration grid: 3 widths × 5 families × 3 seeds (before timing_miss drops)."""
    return len(T2_EXECUTED_CALIBRATION_WIDTHS) * 5 * len(T2_PREREGISTERED_BLIND_SEEDS)


def _t2_extra_bram_replication_count(t2_all: list[dict[str, Any]]) -> int:
    allowed = set(T2_PREREGISTERED_BLIND_SEEDS)
    extra = [
        r
        for r in t2_all
        if int((r.get("seed") or {}).get("implementation") or 0) not in allowed
    ]
    return len(extra)


def classify_tournament_workload(wk: str, meta: dict[str, Any]) -> dict[str, Any]:
    image = str(meta.get("image_id") or "")
    p = int(meta.get("read_parallelism_p") or 0)
    partition = str(meta.get("partition") or "")
    overlap_fit = False
    cohort = "unknown"
    if image == "T2" and p in T2_WIDTH_BLIND:
        cohort = "t2_width_blind"
    elif image == "T16" and p in T16_WIDTH_BLIND:
        cohort = "t16_width_blind"
    elif image == "T16" and p in T16_OVERLAP_BLIND_WIDTHS:
        cohort = "t16_calibration_width_blind_scored"
        overlap_fit = True
    elif image == "T32":
        cohort = "t32_image_blind"
    elif image == "T16":
        cohort = "t16_other_blind"
    return {
        "workload_key": wk,
        "image_id": image,
        "read_parallelism_p": p,
        "partition": partition,
        "cohort": cohort,
        "overlaps_production_fit": overlap_fit,
        "fit_disjoint": not overlap_fit,
    }


def build_population_manifest(results_dir: Path | None = None) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    prod_cal = load_multi_image_calibration_pool(results_dir)
    t2_all = load_calibration_pool(results_dir)
    t2_balanced = [r for r in t2_all if int((r.get("seed") or {}).get("implementation") or 0) in set(T2_PREREGISTERED_BLIND_SEEDS)]
    t16_cal = load_t16_calibration_fit_rows(results_dir)
    balanced_cal = t2_balanced + t16_cal

    t2_blind = load_t2_preregistered_blind_pool(results_dir)
    t16_blind = load_t16_size_holdout_pool(results_dir)
    t32_blind_scored = load_t32_holdout_pool(results_dir)
    t32_blind_all_routed = load_t32_sealed_nonfree_routed()
    holdout_tournament = load_tournament_holdout_pool(results_dir)
    tournament_scorer = load_tournament_scorer_receipts(results_dir)

    mapper_census = load_t2_seed7_mapper_census_pool(results_dir)

    prod_rows = _rows_manifest(prod_cal, pool="production_multi_image_calibration")
    balanced_rows = _rows_manifest(balanced_cal, pool="balanced_seed_calibration")
    mapper_rows = _rows_manifest(mapper_census, pool="t2_seed7_mapper_census")

    assert_unique_row_keys(prod_rows, label="production_calibration")
    assert_unique_row_keys(balanced_rows, label="balanced_calibration")
    assert_unique_row_keys(mapper_rows, label="mapper_census")
    assert_disjoint(
        {r["row_key"] for r in mapper_rows},
        {r["row_key"] for r in _rows_manifest(t32_blind_scored, pool="t32")},
        label="mapper_census_vs_t32",
    )

    t16_cal_keys = {r["row_key"] for r in _rows_manifest(t16_cal, pool="t16_cal")}
    t16_hold_keys = {r["row_key"] for r in _rows_manifest(t16_blind, pool="t16_holdout")}
    t16_fit_overlap_holdout = t16_cal_keys & t16_hold_keys
    t16_blind_disjoint_from_fit = t16_hold_keys - t16_cal_keys

    timing_miss_excluded = count_t2_executed_calibration_timing_misses(results_dir)

    workloads: dict[str, dict[str, Any]] = {}
    for rec in tournament_scorer:
        wk = workload_key(rec)
        workloads.setdefault(
            wk,
            {
                "image_id": rec.get("image_id"),
                "read_parallelism_p": rec.get("read_parallelism_p"),
                "partition": rec.get("partition"),
            },
        )
    workload_rows = [classify_tournament_workload(wk, meta) for wk, meta in sorted(workloads.items())]
    fit_disjoint = sum(1 for w in workload_rows if w["fit_disjoint"])
    overlap_groups = sum(1 for w in workload_rows if w["overlaps_production_fit"])

    accounting = {
        "t2_nominal_grid_rows": _nominal_t2_grid_rows(),
        "t2_timing_miss_excluded_from_fit": len(timing_miss_excluded),
        "t2_rows_in_production_fit": sum(1 for r in prod_cal if str(r.get("image_id")) == "T2"),
        "t2_extra_bram_replication_rows": _t2_extra_bram_replication_count(t2_all),
        "t16_calibration_width_rows": len(t16_cal),
        "production_multi_image_total": len(prod_cal),
        "balanced_multi_image_total": len(balanced_cal),
        "reconciled_formula": (
            f"{_nominal_t2_grid_rows()} executed T2 grid "
            f"- {len(timing_miss_excluded)} timing_miss "
            f"+ {_t2_extra_bram_replication_count(t2_all)} extra T2 BRAM replication seeds "
            f"+ {len(t16_cal)} T16 calibration widths "
            f"= {len(prod_cal)} production rows"
        ),
        "tournament_scorer_receipt_count": len(tournament_scorer),
        "tournament_results_only_count": len(holdout_tournament),
        "t32_sealed_nonfree_routed_count": len(t32_blind_all_routed),
        "t32_holdout_scored_count": len(t32_blind_scored),
        "t32_timing_miss_excluded_from_mae": max(
            0, len(t32_blind_all_routed) - len(t32_blind_scored)
        ),
        "init_row_policy": (
            "Counts use eval.track_c.receipt_gate on committed receipts (route complete, "
            "timing_met where required; FREE and logic datapath_pruned excluded per pool). "
            "Does not re-run verify_ooc_datapath INIT leaf checks at scoring time. "
            "Synth gate must use per-image macro_trits/N (ADR-118); pre-fix default N=2048 "
            "on T16/PR16/T32 sweeps does not change which rows are already on disk."
        ),
    }

    manifest: dict[str, Any] = {
        "schema_version": "track-c-population-manifest-v1",
        "label": "measured_eda receipt membership (static loader gates)",
        "pools": {
            "production_multi_image_calibration": {
                "count": len(prod_cal),
                "rows": prod_rows,
            },
            "balanced_seed_calibration": {
                "count": len(balanced_cal),
                "note": "T2 restricted to implementation seeds 7/13/29; sensitivity vs production fit",
                "rows": balanced_rows,
            },
            "t2_blind_width_holdout": {"count": len(t2_blind), "rows": _rows_manifest(t2_blind, pool="t2_blind")},
            "t16_holdout_size": {"count": len(t16_blind), "rows": _rows_manifest(t16_blind, pool="t16_holdout")},
            "tournament_scorer_holdout": {
                "count": len(tournament_scorer),
                "note": "Receipts fed to run_tournament (results holdout + sealed T32 timing_met pool)",
                "rows": _rows_manifest(tournament_scorer, pool="tournament_scorer"),
            },
            "t32_holdout_all_routed": {
                "count": len(t32_blind_all_routed),
                "note": "Sealed T32 non-FREE route_completed (includes 1 timing_miss row)",
                "rows": _rows_manifest(t32_blind_all_routed, pool="t32_all_routed"),
            },
            "t32_holdout_scored": {
                "count": len(t32_blind_scored),
                "note": "T32 freeze MAE denominator (blind_validation_eligible; typically 59/60)",
                "rows": _rows_manifest(t32_blind_scored, pool="t32_scored"),
            },
            "t2_seed7_mapper_census": {
                "count": len(mapper_census),
                "rows": mapper_rows,
                "assert_one_per_family_per_p": True,
            },
        },
        "accounting": accounting,
        "tournament_workload_groups": {
            "workload_group_count": len(workload_rows),
            "fit_disjoint_workload_group_count": fit_disjoint,
            "overlapping_fit_workload_group_count": overlap_groups,
            "groups": workload_rows,
        },
        "overlap_assertions": {
            "t16_calibration_rows_overlapping_holdout_pool": len(t16_fit_overlap_holdout),
            "t16_holdout_rows_disjoint_from_production_fit": len(t16_blind_disjoint_from_fit),
            "production_calibration_unique_keys": True,
            "mapper_census_unique_keys": True,
        },
    }
    return manifest


def write_population_manifest(
    results_dir: Path | None = None,
    out_path: Path | None = None,
) -> Path:
    doc = build_population_manifest(results_dir)
    out = out_path or (ROOT / "paper" / "track_c" / "generated" / "population_manifest.json")
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(out, doc)
    return out


def assert_manifest_invariants(manifest: dict[str, Any] | None = None) -> None:
    """Fail closed for CI: population counts and disjointness."""
    doc = manifest or build_population_manifest()
    prod = doc["pools"]["production_multi_image_calibration"]["count"]
    bal = doc["pools"]["balanced_seed_calibration"]["count"]
    if prod != 64:
        raise AssertionError(f"expected 64 production calibration rows, got {prod}")
    if bal != 57:
        raise AssertionError(f"expected 57 balanced calibration rows, got {bal}")
    groups = doc["tournament_workload_groups"]
    if groups["workload_group_count"] != 12:
        raise AssertionError(f"expected 12 tournament workload groups, got {groups['workload_group_count']}")
    if groups["fit_disjoint_workload_group_count"] != 9:
        raise AssertionError(
            f"expected 9 fit-disjoint tournament groups, got {groups['fit_disjoint_workload_group_count']}"
        )
    if groups["overlapping_fit_workload_group_count"] != 3:
        raise AssertionError(
            "expected 3 tournament groups overlapping production fit (T16 P8/P32/P64)"
        )
    census_n = doc["pools"]["t2_seed7_mapper_census"]["count"]
    if census_n != 25:
        raise AssertionError(f"expected 25 T2 seed-7 mapper census rows (5 P × 5 families), got {census_n}")
    tourn = doc["pools"].get("tournament_scorer_holdout", {}).get("count")
    acct = doc.get("accounting") or {}
    if tourn and acct.get("tournament_scorer_receipt_count") != tourn:
        raise AssertionError("tournament_scorer receipt count mismatch")
    if tourn is not None and tourn != 130:
        raise AssertionError(
            f"expected tournament_scorer holdout count 130 (70 results + 60 T32), got {tourn}"
        )


# LOO fold train_t2_test_t16 (T2-only fit 49 rows, score 25 T16 blind @ seed 7 per
# paper/track_c/main.tex sec:t16-blind — not ADR-108 replication rows).
LOO_TRAIN_T2_TEST_T16_EXPECTED = {
    "n_train": 49,
    "n_test": 25,
    "fit_t16_row_count": 0,
    "bram_routed_fmax_mhz_mae": 10.980244245848013,
    "bram_n": 5,
}


def assert_loo_train_t2_test_t16_invariants(loo_doc: dict[str, Any]) -> None:
    """CI: T16 supplemental table fold must train on T2-only rows with stable BRAM fmax MAE."""
    fold = (loo_doc.get("folds") or {}).get("train_t2_test_t16")
    if not fold:
        raise AssertionError("missing LOO fold train_t2_test_t16")
    exp = LOO_TRAIN_T2_TEST_T16_EXPECTED
    n_train = int(fold.get("n_train") or 0)
    if n_train != exp["n_train"]:
        raise AssertionError(f"train_t2_test_t16 n_train: expected {exp['n_train']}, got {n_train}")
    n_test = int(fold.get("n_test") or 0)
    if n_test != exp["n_test"]:
        raise AssertionError(f"train_t2_test_t16 n_test: expected {exp['n_test']}, got {n_test}")
    t16_fit = int(fold.get("fit_t16_row_count", -1))
    if t16_fit != exp["fit_t16_row_count"]:
        raise AssertionError(f"train_t2_test_t16 fit_t16_row_count: expected 0, got {t16_fit}")
    bram = (fold.get("by_storage_family") or {}).get("bram") or {}
    bram_n = int(bram.get("n") or 0)
    if bram_n != exp["bram_n"]:
        raise AssertionError(f"train_t2_test_t16 BRAM n: expected {exp['bram_n']}, got {bram_n}")
    mae = bram.get("routed_fmax_mhz_mae")
    if mae is None:
        raise AssertionError("train_t2_test_t16 BRAM routed_fmax_mhz_mae missing")
    if abs(float(mae) - exp["bram_routed_fmax_mhz_mae"]) > 0.05:
        raise AssertionError(
            f"train_t2_test_t16 BRAM fmax MAE: expected ~{exp['bram_routed_fmax_mhz_mae']}, got {mae}"
        )


PoolKind = Literal["production", "balanced"]