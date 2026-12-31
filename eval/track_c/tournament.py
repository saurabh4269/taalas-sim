#!/usr/bin/env python3
"""Blind holdout tournament: calibrated mapper vs prespecified heuristics (S0 §6.8, §8.7)."""

from __future__ import annotations

import hashlib
import json
import math
import subprocess
import statistics
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Callable, Literal, Sequence

import numpy as np

from eval.receipts import load_receipt
from eval.storage_model import (
    BITS_PER_TRIT,
    DEVICE_FF,
    DEVICE_LUT_POSITIONS,
    DEVICE_RAMB36,
    MACRO_TRITS,
    RAMB36_STORAGE_BITS,
    predict as structural_predict,
)
from eval.track_c.analysis import (
    T2_PREREGISTERED_BLIND_SEEDS,
    _iter_receipt_paths,
    load_multi_image_calibration_pool,
    load_t32_holdout_pool,
)
from eval.track_c.sealed_cohorts import load_committed_t32_freeze, load_sealed_manifest
from eval.track_c.attribution import _df_max_fraction
from eval.track_c.matrix import TRACK_C_CLOCK
from eval.track_c.model import (
    FAMILY_ORDER,
    STYLE_TO_STRUCTURAL,
    TrackCPredictiveModel,
    fit_predictive_model,
)
from eval.track_c.receipt_gate import blind_validation_eligible
from eval.experiment_integrity import apply_integrity_fields

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"

SELECT_FAMILIES = FAMILY_ORDER  # FREE diagnostic-only (S0)
TARGET_MHZ = float(TRACK_C_CLOCK["target_mhz"])
CLEAN_COHORT_RE = ("t2_clean_v1", "t16_clean_v1", "t32_clean_v1")
TOURNAMENT_MATCHED_SEEDS = set(T2_PREREGISTERED_BLIND_SEEDS)

BRAM_PRECONSUME_FRACTIONS = (0.0, 0.25, 0.5)
FMAX_TARGETS_MHZ = (100.0, 200.0, 225.0)

T2_WIDTH_BLIND = frozenset({4, 16})
T16_WIDTH_BLIND = frozenset({4, 16})
T16_OVERLAP_BLIND_WIDTHS = frozenset({8, 32, 64})

POPULATION_PRIMARY = "PRIMARY"
POPULATION_RETROSPECTIVE = "RETROSPECTIVE_SECONDARY"

FIXED_FAMILY_POLICIES: tuple[str, ...] = (
    "always_bram",
    "always_init_p",
    "always_init_s",
    "always_logic_inferred",
    "always_dist",
)

PopulationName = Literal["PRIMARY", "RETROSPECTIVE_SECONDARY"]


@dataclass(frozen=True)
class TournamentScenario:
    scenario_id: str
    target_mhz: float
    bram_preconsumed_fraction: float
    description: str


def tournament_scenarios() -> tuple[TournamentScenario, ...]:
    """Modeled BRAM preconsume (other logic) + fmax target; scoring uses measured_eda holdout."""
    rows: list[TournamentScenario] = []
    for target in FMAX_TARGETS_MHZ:
        for frac in BRAM_PRECONSUME_FRACTIONS:
            pct = int(round(frac * 100))
            sid = f"target_{int(target)}mhz_bram_pre_{pct}pct"
            rows.append(
                TournamentScenario(
                    scenario_id=sid,
                    target_mhz=target,
                    bram_preconsumed_fraction=frac,
                    description=(
                        f"DF_max under {frac:.0%} BRAM preconsumed by other logic, "
                        f"fmax>={target:.0f} MHz (conservative seed swing on projected picks)"
                    ),
                )
            )
    return tuple(rows)


def baseline_scenario() -> TournamentScenario:
    return tournament_scenarios()[0]


def bram_weight_budget_equiv(preconsumed_fraction: float) -> float:
    return max(0.0, (1.0 - preconsumed_fraction) * DEVICE_RAMB36)


def scenario_df_max(
    lutx: float,
    ramb_eq: float,
    ffx: float,
    *,
    bram_preconsumed_fraction: float,
) -> float:
    reserved = bram_preconsumed_fraction * DEVICE_RAMB36
    return max(
        lutx / DEVICE_LUT_POSITIONS,
        (ramb_eq + reserved) / DEVICE_RAMB36,
        ffx / DEVICE_FF,
    )


def scenario_df_max_remaining_capacity(
    lutx: float,
    ramb_eq: float,
    ffx: float,
    *,
    bram_preconsumed_fraction: float,
) -> float:
    """POST-HOC sensitivity: BRAM denominator is remaining pool B/[365(1-r)]."""
    remaining = max((1.0 - bram_preconsumed_fraction) * DEVICE_RAMB36, 1e-9)
    return max(
        lutx / DEVICE_LUT_POSITIONS,
        ramb_eq / remaining,
        ffx / DEVICE_FF,
    )


ReservationDfMode = Literal["additive_preconsume", "remaining_capacity_denominator"]

PolicyFn = Callable[
    [str, int, int, dict[tuple[str, int, str], dict[str, Any]], dict[str, Any]],
    tuple[str | None, str, dict[str, Any]],
]


def _git_head(repo: Path = ROOT) -> str:
    try:
        out = subprocess.check_output(
            ["git", "rev-parse", "HEAD"],
            cwd=repo,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        return out.strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unknown"


def _model_digest(model: TrackCPredictiveModel) -> str:
    blob = json.dumps(model.to_dict(), sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(blob.encode("utf-8")).hexdigest()


def _cohort_clean_v1(receipt: dict[str, Any]) -> bool:
    blob = " ".join(
        str(receipt.get(k) or "")
        for k in ("source", "_path", "attempt_id")
    )
    return any(tag in blob for tag in CLEAN_COHORT_RE)


def _tournament_seed_ok(receipt: dict[str, Any]) -> bool:
    image = str(receipt.get("image_id") or "").upper()
    impl = int((receipt.get("seed") or {}).get("implementation") or 0)
    if image in ("T2", "T16", "T32"):
        return impl in TOURNAMENT_MATCHED_SEEDS
    return True


def _tournament_t2_p16_bram_replication_extra(directory: Path) -> list[dict[str, Any]]:
    """ADR-097 T2 P16 BRAM arms beyond preregistered seeds (near-crossover diagnostics)."""
    from eval.track_c.seed_replication_report import ALL_SEEDS

    extra: list[dict[str, Any]] = []
    for seed in ALL_SEEDS:
        if seed in TOURNAMENT_MATCHED_SEEDS:
            continue
        path = directory / f"p_storage_P16_bram_s{seed}_t2_clean_v1.json"
        if not path.is_file():
            continue
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not _cohort_clean_v1(doc):
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        extra.append(doc)
    return extra


def load_tournament_holdout_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    """Blind-validation receipts from preregistered clean cohorts (re-runnable as new merge)."""
    base = directory or (ROOT / "results")
    out: list[dict[str, Any]] = []
    seen: set[tuple[str, int]] = set()
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not _cohort_clean_v1(doc):
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        if not _tournament_seed_ok(doc):
            continue
        style = str(doc.get("storage_style") or "").lower()
        if style == "free":
            continue
        doc["_path"] = str(path)
        key = (str(doc.get("configuration_id") or ""), int((doc.get("seed") or {}).get("implementation") or 0))
        if key in seen:
            continue
        seen.add(key)
        out.append(doc)
    for doc in _tournament_t2_p16_bram_replication_extra(base):
        key = (str(doc.get("configuration_id") or ""), int((doc.get("seed") or {}).get("implementation") or 0))
        if key in seen:
            continue
        seen.add(key)
        out.append(doc)
    return out


def workload_key(receipt: dict[str, Any]) -> str:
    image = str(receipt.get("image_id") or "unknown")
    p = int(receipt.get("read_parallelism_p") or 0)
    return f"{image}|P{p}"


def classify_tournament_workload(wk: str, meta: dict[str, Any]) -> dict[str, Any]:
    """Delegate to population_manifest (lazy import avoids tournament ↔ manifest cycle)."""
    from eval.track_c.population_manifest import classify_tournament_workload as _classify

    return _classify(wk, meta)


def workloads_for_population(
    workloads: dict[str, dict[str, Any]],
    population: PopulationName,
) -> dict[str, dict[str, Any]]:
    if population == POPULATION_RETROSPECTIVE:
        return workloads
    return {
        wk: meta
        for wk, meta in workloads.items()
        if classify_tournament_workload(wk, meta)["fit_disjoint"]
    }


def _tex_policy(name: str) -> str:
    escaped = name.replace("_", r"\_")
    return rf"\texttt{{{escaped}}}"


def synthetic_holdout_receipt(
    *,
    image_id: str,
    read_parallelism_p: int,
    storage_style: str,
    macro_trits: int = MACRO_TRITS,
) -> dict[str, Any]:
    fam = storage_style.strip().lower()
    cid = f"{image_id}_OP_{fam}_P{read_parallelism_p}"
    return {
        "configuration_id": cid,
        "image_id": image_id,
        "partition": "holdout_width",
        "storage_style": fam,
        "read_parallelism_p": read_parallelism_p,
        "macro_trits": macro_trits,
        "clock_cohort": TRACK_C_CLOCK["cohort"],
    }


def _structural_style(storage_style: str) -> str:
    key = storage_style.strip().lower()
    return STYLE_TO_STRUCTURAL[key]


def structural_resource_row(
    image_id: str,
    p: int,
    storage_style: str,
    *,
    macro_trits: int = MACRO_TRITS,
) -> dict[str, Any]:
    analytic = _structural_style(storage_style)
    base = structural_predict(analytic, p, n_trits=macro_trits)
    lutx = float(base["lut_sites"])
    ramb = float(base["ramb36_equiv"])
    ffx = float(base["ff"])
    return {
        "label": "projected",
        "slice_lutx": lutx,
        "ramb36_equiv": ramb,
        "slice_ffx": ffx,
        "routed_fmax_mhz": None,
        "df_max": _df_max_fraction(lutx, ramb, ffx),
        "structural": base,
    }


def _useful_bits(n_trits: int) -> int:
    return n_trits * BITS_PER_TRIT


def _allocated_bits(storage_style: str, p: int, *, n_trits: int) -> int:
    analytic = _structural_style(storage_style)
    base = structural_predict(analytic, p, n_trits=n_trits)
    style = storage_style.lower()
    useful = _useful_bits(n_trits)
    if style == "bram":
        blocks = math.ceil(useful / RAMB36_STORAGE_BITS)
        return int(blocks * RAMB36_STORAGE_BITS)
    if style in ("init_p", "init_s", "logic_inferred", "dist", "lutram"):
        leaves = int(base["lut6_2_leaf_positions"])
        return leaves * 64
    return useful


def predicted_row(model: TrackCPredictiveModel, receipt: dict[str, Any]) -> dict[str, Any]:
    pred = model.predict(receipt)
    coords = pred["coordinates"]
    lutx = float(coords["slice_lutx"]["value"])
    ramb = float(coords["ramb36_equiv"]["value"])
    ffx = float(coords["slice_ffx"]["value"])
    fmax = float(coords["routed_fmax_mhz"]["value"])
    return {
        "label": "projected",
        "slice_lutx": lutx,
        "ramb36_equiv": ramb,
        "slice_ffx": ffx,
        "routed_fmax_mhz": fmax,
        "df_max": _df_max_fraction(lutx, ramb, ffx),
    }


def measured_row(receipt: dict[str, Any]) -> dict[str, Any]:
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    lutx = float(bel.get("slice_lutx") or res.get("slice_lutx") or math.inf)
    r18 = float(bel.get("ramb18e1") or 0)
    r36 = float(bel.get("ramb36e1") or 0)
    ramb = r36 + 0.5 * r18
    ffx = float(bel.get("slice_ffx") or res.get("slice_ff") or 0)
    fmax = float(res.get("routed_fmax_mhz") or 0)
    return {
        "label": str(bel.get("label") or res.get("label") or "measured_eda"),
        "slice_lutx": lutx,
        "ramb36_equiv": ramb,
        "slice_ffx": ffx,
        "routed_fmax_mhz": fmax,
        "df_max": _df_max_fraction(lutx, ramb, ffx),
        "configuration_id": receipt.get("configuration_id"),
        "seed": (receipt.get("seed") or {}).get("implementation"),
    }


def _workload_complete_seed_grid(
    buckets: dict[tuple[str, int, str], list[dict[str, Any]]],
    image: str,
    p: int,
) -> frozenset[int]:
    """Seeds 7/13/29 where every SELECT family has a receipt for (image, P)."""
    complete: set[int] = set()
    for seed in TOURNAMENT_MATCHED_SEEDS:
        if all(
            any(
                int((r.get("seed") or {}).get("implementation") or 0) == seed
                for r in buckets.get((image, p, fam), [])
            )
            for fam in SELECT_FAMILIES
        ):
            complete.add(seed)
    return frozenset(complete)


def aggregate_measured_by_family(
    receipts: Sequence[dict[str, Any]],
    *,
    primary_implementation_seed: int | None = 7,
    matched_seeds_sensitivity: bool = False,
    matched_seeds_only: bool | None = None,
    matched_seeds_require_complete_grid: bool = True,
) -> dict[tuple[str, int, str], dict[str, Any]]:
    """One row per (image, P, family).

    Primary tournament (default): implementation seed 7 for every image/family.
    ``matched_seeds_sensitivity=True``: min fmax across seeds in the per-workload
    intersection of {7,13,29} where every family has a receipt (when
    ``matched_seeds_require_complete_grid``).
    """
    if matched_seeds_only is not None and not matched_seeds_sensitivity:
        matched_seeds_sensitivity = bool(matched_seeds_only) and primary_implementation_seed is None

    def _include(rec: dict[str, Any]) -> bool:
        impl = int((rec.get("seed") or {}).get("implementation") or 0)
        if matched_seeds_sensitivity:
            return _tournament_seed_ok(rec)
        if primary_implementation_seed is not None:
            return impl == primary_implementation_seed
        return True

    buckets: dict[tuple[str, int, str], list[dict[str, Any]]] = defaultdict(list)
    for rec in receipts:
        if not _include(rec):
            continue
        image = str(rec.get("image_id") or "")
        p = int(rec.get("read_parallelism_p") or 0)
        style = str(rec.get("storage_style") or "").lower()
        if style not in SELECT_FAMILIES:
            continue
        buckets[(image, p, style)].append(rec)

    workload_seeds: dict[tuple[str, int], frozenset[int]] = {}
    if matched_seeds_sensitivity and matched_seeds_require_complete_grid:
        workloads_seen = {(image, p) for (image, p, _fam) in buckets}
        for image, p in workloads_seen:
            workload_seeds[(image, p)] = _workload_complete_seed_grid(buckets, image, p)

    out: dict[tuple[str, int, str], dict[str, Any]] = {}
    for key, group in buckets.items():
        image, p, _style = key
        if matched_seeds_sensitivity and matched_seeds_require_complete_grid:
            allowed = workload_seeds.get((image, p), frozenset())
            group = [
                r
                for r in group
                if int((r.get("seed") or {}).get("implementation") or 0) in allowed
            ]
            if not group:
                continue
        rows = [measured_row(r) for r in group]
        fmaxs = [r["routed_fmax_mhz"] for r in rows if r["routed_fmax_mhz"]]
        lutx = statistics.fmean([r["slice_lutx"] for r in rows])
        ramb = statistics.fmean([r["ramb36_equiv"] for r in rows])
        ffx = statistics.fmean([r["slice_ffx"] for r in rows])
        fmax_min = min(fmaxs) if fmaxs else 0.0
        out[key] = {
            "label": rows[0]["label"],
            "slice_lutx": lutx,
            "ramb36_equiv": ramb,
            "slice_ffx": ffx,
            "routed_fmax_mhz": fmax_min,
            "routed_fmax_mhz_conservative": fmax_min,
            "df_max": _df_max_fraction(lutx, ramb, ffx),
            "n_receipts": len(group),
            "seeds": sorted(
                {
                    int((r.get("seed") or {}).get("implementation") or 0)
                    for r in group
                }
            ),
        }
    return out


def seed_swing_table(replication_receipts: Sequence[dict[str, Any]]) -> dict[int, float]:
    """Per-P max per-family fmax swing (MHz) from multi-seed cohort (e.g. pilot7_clean_v1)."""
    buckets: dict[tuple[int, str], list[float]] = defaultdict(list)
    for rec in replication_receipts:
        p = int(rec.get("read_parallelism_p") or 0)
        style = str(rec.get("storage_style") or "").lower()
        fmax = float((rec.get("resources") or {}).get("routed_fmax_mhz") or 0)
        if fmax > 0:
            buckets[(p, style)].append(fmax)
    swing_by_p: dict[int, float] = defaultdict(float)
    for (p, _style), vals in buckets.items():
        if len(vals) >= 2:
            swing_by_p[p] = max(swing_by_p[p], max(vals) - min(vals))
    return dict(swing_by_p)


def predicted_feasible(
    row: dict[str, Any],
    *,
    target_mhz: float,
    seed_swing_mhz: float,
) -> bool:
    fmax = row.get("routed_fmax_mhz")
    if fmax is None:
        return True
    fval = float(fmax)
    return (fval - seed_swing_mhz) >= target_mhz


def measured_feasible(row: dict[str, Any], *, target_mhz: float) -> bool:
    fmax = float(row.get("routed_fmax_mhz_conservative") or row.get("routed_fmax_mhz") or 0)
    return fmax >= target_mhz


def measured_bram_budget_feasible(row: dict[str, Any], scenario: TournamentScenario) -> bool:
    budget = bram_weight_budget_equiv(scenario.bram_preconsumed_fraction)
    return float(row.get("ramb36_equiv") or 0) <= budget + 1e-6


def measured_feasible_scenario(row: dict[str, Any], scenario: TournamentScenario) -> bool:
    if not measured_feasible(row, target_mhz=scenario.target_mhz):
        return False
    return measured_bram_budget_feasible(row, scenario)


def predicted_feasible_scenario(
    row: dict[str, Any],
    scenario: TournamentScenario,
    *,
    seed_swing_mhz: float,
) -> bool:
    fmax = row.get("routed_fmax_mhz")
    if fmax is not None:
        if not predicted_feasible(
            row,
            target_mhz=scenario.target_mhz,
            seed_swing_mhz=seed_swing_mhz,
        ):
            return False
    budget = bram_weight_budget_equiv(scenario.bram_preconsumed_fraction)
    return float(row.get("ramb36_equiv") or 0) <= budget + 1e-6


def df_max_for_scenario(
    row: dict[str, Any],
    scenario: TournamentScenario,
    *,
    reservation_df_mode: ReservationDfMode = "additive_preconsume",
) -> float:
    lutx = float(row.get("slice_lutx") or 0)
    ramb = float(row.get("ramb36_equiv") or 0)
    ffx = float(row.get("slice_ffx") or 0)
    frac = scenario.bram_preconsumed_fraction
    if reservation_df_mode == "remaining_capacity_denominator":
        return scenario_df_max_remaining_capacity(lutx, ramb, ffx, bram_preconsumed_fraction=frac)
    return scenario_df_max(lutx, ramb, ffx, bram_preconsumed_fraction=frac)


def _policy_df_max(row: dict[str, Any], ctx: dict[str, Any]) -> float:
    scenario: TournamentScenario = ctx["scenario"]
    mode: ReservationDfMode = ctx.get("reservation_df_mode", "additive_preconsume")
    return df_max_for_scenario(row, scenario, reservation_df_mode=mode)


def _tie_pick(candidates: list[tuple[str, float]]) -> str:
    candidates.sort(key=lambda t: (t[1], SELECT_FAMILIES.index(t[0])))
    return candidates[0][0]


MAPPER_TIE_BREAK_RULE = (
    "lowest DF_max (or wasted-bits / structural objective), then FAMILY_ORDER index "
    f"{list(SELECT_FAMILIES)}; not lower BRAM then lower LUTX"
)


def policy_always(storage_style: str) -> PolicyFn:
    def _pick(
        image: str,
        p: int,
        n_trits: int,
        frozen: dict[tuple[str, int, str], dict[str, Any]],
        ctx: dict[str, Any],
    ) -> tuple[str | None, str, dict[str, Any]]:
        key = (image, p, storage_style)
        row = frozen.get(key)
        if not row:
            return None, "missing_frozen_prediction", {}
        return storage_style, row["label"], row

    return _pick


def policy_minimum_wasted_bits(
    image: str,
    p: int,
    n_trits: int,
    frozen: dict[tuple[str, int, str], dict[str, Any]],
    ctx: dict[str, Any],
) -> tuple[str | None, str, dict[str, Any]]:
    scenario: TournamentScenario = ctx["scenario"]
    swing = float(ctx.get("seed_swing_by_p", {}).get(p, 0.0))
    useful = _useful_bits(n_trits)
    cands: list[tuple[str, int]] = []
    for fam in SELECT_FAMILIES:
        prow = frozen.get((image, p, fam))
        if prow and not predicted_feasible_scenario(prow, scenario, seed_swing_mhz=swing):
            continue
        alloc = _allocated_bits(fam, p, n_trits=n_trits)
        cands.append((fam, alloc - useful))
    if not cands:
        for fam in SELECT_FAMILIES:
            alloc = _allocated_bits(fam, p, n_trits=n_trits)
            cands.append((fam, alloc - useful))
    cands.sort(key=lambda t: (t[1], SELECT_FAMILIES.index(t[0])))
    fam = cands[0][0]
    row = frozen.get((image, p, fam)) or structural_resource_row(image, p, fam, macro_trits=n_trits)
    return fam, "projected", row


def policy_uncalibrated_structural(
    image: str,
    p: int,
    n_trits: int,
    frozen: dict[tuple[str, int, str], dict[str, Any]],
    ctx: dict[str, Any],
) -> tuple[str | None, str, dict[str, Any]]:
    scenario: TournamentScenario = ctx["scenario"]
    swing = float(ctx.get("seed_swing_by_p", {}).get(p, 0.0))
    pool: list[tuple[str, float]] = []
    for fam in SELECT_FAMILIES:
        srow = structural_resource_row(image, p, fam, macro_trits=n_trits)
        infeas = srow["structural"].get("capacity_infeasible") or []
        if infeas:
            continue
        prow = frozen.get((image, p, fam))
        if prow and not predicted_feasible_scenario(prow, scenario, seed_swing_mhz=swing):
            continue
        pool.append((fam, _policy_df_max(srow, ctx)))
    if not pool:
        pool = [
            (
                fam,
                _policy_df_max(
                    structural_resource_row(image, p, fam, macro_trits=n_trits),
                    ctx,
                ),
            )
            for fam in SELECT_FAMILIES
        ]
    fam = _tie_pick(pool)
    row = structural_resource_row(image, p, fam, macro_trits=n_trits)
    return fam, "projected", row


def policy_mapper_calibrated(
    image: str,
    p: int,
    n_trits: int,
    frozen: dict[tuple[str, int, str], dict[str, Any]],
    ctx: dict[str, Any],
) -> tuple[str | None, str, dict[str, Any]]:
    mapper_frozen: dict[tuple[str, int, str], dict[str, Any]] = (
        ctx.get("mapper_frozen_map") or frozen
    )
    scenario: TournamentScenario = ctx["scenario"]
    swing = float(ctx.get("seed_swing_by_p", {}).get(p, 0.0))
    feasible: list[tuple[str, float]] = []
    for fam in SELECT_FAMILIES:
        row = mapper_frozen.get((image, p, fam))
        if not row:
            continue
        if predicted_feasible_scenario(row, scenario, seed_swing_mhz=swing):
            feasible.append((fam, _policy_df_max(row, ctx)))
    pool = feasible
    if not pool:
        pool = [
            (fam, _policy_df_max(mapper_frozen[(image, p, fam)], ctx))
            for fam in SELECT_FAMILIES
            if (image, p, fam) in mapper_frozen
        ]
    if not pool:
        return None, "missing_frozen_prediction", {}
    fam = _tie_pick(pool)
    pick = mapper_frozen[(image, p, fam)]
    return fam, pick["label"], pick


POLICIES: dict[str, PolicyFn] = {
    "mapper_calibrated": policy_mapper_calibrated,
    "always_bram": policy_always("bram"),
    "always_init_p": policy_always("init_p"),
    "always_init_s": policy_always("init_s"),
    "always_logic_inferred": policy_always("logic_inferred"),
    "always_lutram": policy_always("dist"),
    "always_dist": policy_always("dist"),
    "minimum_wasted_bits": policy_minimum_wasted_bits,
    "uncalibrated_structural": policy_uncalibrated_structural,
}


def freeze_mapper_predictions(
    model: TrackCPredictiveModel,
    holdout_workloads: Sequence[tuple[str, int, int]],
    *,
    cohort: str = "holdout",
) -> tuple[dict[str, Any], dict[tuple[str, int, str], dict[str, Any]]]:
    """Predict every holdout (image,P,family) before scoring measured outcomes."""
    preds: list[dict[str, Any]] = []
    frozen_map: dict[tuple[str, int, str], dict[str, Any]] = {}
    for image, p, n_trits in holdout_workloads:
        for fam in SELECT_FAMILIES:
            rec = synthetic_holdout_receipt(
                image_id=image,
                read_parallelism_p=p,
                storage_style=fam,
                macro_trits=n_trits,
            )
            row = predicted_row(model, rec)
            row.update(
                {
                    "configuration_id": rec["configuration_id"],
                    "image_id": image,
                    "read_parallelism_p": p,
                    "storage_style": fam,
                    "evidence": "projected",
                }
            )
            preds.append(row)
            frozen_map[(image, p, fam)] = row

    doc = {
        "status": "frozen",
        "cohort": cohort,
        "git_head": _git_head(),
        "model_digest_sha256": _model_digest(model),
        "model_lambda": model.lambda_,
        "n_calibration": model.n_calibration,
        "target_mhz": TARGET_MHZ,
        "families": list(SELECT_FAMILIES),
        "predictions": preds,
    }
    doc["bundle_sha256"] = hashlib.sha256(
        json.dumps(doc, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()
    return doc, frozen_map


def _regret(chosen_df: float, oracle_df: float) -> float | None:
    if not math.isfinite(oracle_df) or oracle_df <= 0:
        return None
    return (chosen_df - oracle_df) / oracle_df


def _best_fixed_family(policy_summary: dict[str, Any]) -> tuple[str | None, float]:
    best_policy = None
    best_median = math.inf
    for name in FIXED_FAMILY_POLICIES:
        med = policy_summary.get(name, {}).get("median_bounded_loss")
        if med is not None and med < best_median:
            best_median = med
            best_policy = name
    if best_policy is None:
        return None, math.inf
    return best_policy, best_median


def frozen_map_clamp_nonneg_bram(
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
) -> dict[tuple[str, int, str], dict[str, Any]]:
    """Post-hoc sensitivity: clip negative predicted RAMB36 at 0 (production freeze untouched)."""
    out: dict[tuple[str, int, str], dict[str, Any]] = {}
    for key, row in frozen_map.items():
        nr = dict(row)
        lutx = float(nr.get("slice_lutx") or 0)
        ramb = max(0.0, float(nr.get("ramb36_equiv") or 0))
        ffx = float(nr.get("slice_ffx") or 0)
        nr["ramb36_equiv"] = ramb
        nr["df_max"] = _df_max_fraction(lutx, ramb, ffx)
        out[key] = nr
    return out


def count_negative_bram_predictions(
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
) -> int:
    return sum(
        1
        for row in frozen_map.values()
        if float(row.get("ramb36_equiv") or 0) < -1e-12
    )


def _negative_bram_prediction_examples(
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
    *,
    limit: int = 6,
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for (image, p, fam), row in sorted(frozen_map.items()):
        ramb = float(row.get("ramb36_equiv") or 0)
        if ramb >= -1e-12:
            continue
        rows.append(
            {
                "image_id": image,
                "read_parallelism_p": p,
                "storage_style": fam,
                "ramb36_equiv": round(ramb, 5),
            }
        )
        if len(rows) >= limit:
            break
    return rows


def _count_scorer_receipts(
    receipts: Sequence[dict[str, Any]],
    *,
    implementation_seed: int | None,
    matched_intersection: bool = False,
) -> int:
    filtered = [
        r
        for r in receipts
        if str(r.get("storage_style") or "").lower() in SELECT_FAMILIES
    ]
    if implementation_seed is not None:
        return sum(
            1
            for r in filtered
            if int((r.get("seed") or {}).get("implementation") or 0) == implementation_seed
        )
    if matched_intersection:
        measured = aggregate_measured_by_family(
            receipts,
            matched_seeds_sensitivity=True,
            primary_implementation_seed=None,
        )
        return sum(
            int(row.get("n_receipts") or 0) for row in measured.values()
        )
    return len(filtered)


def build_population_receipt_accounting(
    *,
    scorer_receipts: Sequence[dict[str, Any]],
    primary_workloads: dict[str, dict[str, Any]],
    retrospective_workloads: dict[str, dict[str, Any]],
    population_scenarios: dict[str, dict[str, dict[str, Any]]],
) -> dict[str, Any]:
    loaded = len(scorer_receipts)
    primary_used = _count_scorer_receipts(scorer_receipts, implementation_seed=7)
    matched_used = _count_scorer_receipts(
        scorer_receipts, implementation_seed=None, matched_intersection=True
    )

    def _scenario_oracle_counts(pop_name: str) -> dict[str, int]:
        scenarios = population_scenarios.get(pop_name) or {}
        return {
            sid: int((doc or {}).get("n_evaluable_oracle") or 0)
            for sid, doc in scenarios.items()
        }

    return {
        POPULATION_PRIMARY: {
            "label": "fit_disjoint_primary_seed_7",
            "loaded_receipt_count": loaded,
            "used_receipt_count": primary_used,
            "workload_count": len(primary_workloads),
            "implementation_seed_policy": 7,
            "feasible_oracle_count_by_scenario": _scenario_oracle_counts(POPULATION_PRIMARY),
        },
        POPULATION_RETROSPECTIVE: {
            "label": "retrospective_primary_seed_7",
            "loaded_receipt_count": loaded,
            "used_receipt_count": primary_used,
            "workload_count": len(retrospective_workloads),
            "implementation_seed_policy": 7,
            "feasible_oracle_count_by_scenario": _scenario_oracle_counts(
                POPULATION_RETROSPECTIVE
            ),
        },
        "matched_seed_intersection_sensitivity": {
            "label": "post_hoc_conservative_min_fmax",
            "loaded_receipt_count": loaded,
            "used_receipt_count": matched_used,
            "implementation_seeds": sorted(TOURNAMENT_MATCHED_SEEDS),
            "require_complete_family_grid_per_workload": True,
            "feasible_oracle_count_baseline_scenario": int(
                (
                    population_scenarios.get(POPULATION_RETROSPECTIVE, {})
                    .get("target_100mhz_bram_pre_0pct", {})
                    .get("n_evaluable_oracle")
                )
                or 0
            ),
        },
    }


def _mapper_vs_comparator(
    workload_decisions: list[dict[str, Any]],
    comparator: str,
) -> dict[str, int]:
    wins = ties = losses = skipped = 0
    for entry in workload_decisions:
        if not entry.get("oracle_family"):
            continue
        mapper_bl = entry["policies"]["mapper_calibrated"].get("bounded_loss")
        comp_bl = entry["policies"][comparator].get("bounded_loss")
        if mapper_bl is None or comp_bl is None:
            skipped += 1
            continue
        if mapper_bl < comp_bl - 1e-12:
            wins += 1
        elif mapper_bl > comp_bl + 1e-12:
            losses += 1
        else:
            ties += 1
    return {
        "strict_wins": wins,
        "ties": ties,
        "strict_losses": losses,
        "skipped": skipped,
    }


def _strongest_heuristic(policy_summary: dict[str, Any]) -> tuple[str | None, float]:
    heuristic_names = [
        n
        for n in POLICIES
        if n
        not in (
            "mapper_calibrated",
            "uncalibrated_structural",
            "always_lutram",  # duplicate of always_dist
        )
    ]
    best_heuristic = None
    best_median = math.inf
    for hn in heuristic_names:
        med = policy_summary[hn].get("median_bounded_loss")
        if med is not None and med < best_median:
            best_median = med
            best_heuristic = hn
    return best_heuristic, best_median


def _policy_stats_for_scenario(
    workload_decisions: list[dict[str, Any]],
    *,
    holdout_nonempty: bool,
) -> dict[str, Any]:
    def _policy_stats(name: str) -> dict[str, Any]:
        regrets = [
            e["policies"][name]["regret_total"]
            for e in workload_decisions
            if e["policies"][name]["regret_total"] is not None
        ]
        finite = [r for r in regrets if math.isfinite(r)]
        evaluable = [e for e in workload_decisions if e.get("oracle_family")]
        losses = [
            e["policies"][name]["bounded_loss"]
            for e in evaluable
            if e["policies"][name]["bounded_loss"] is not None
        ]
        pol_entries = [e["policies"][name] for e in workload_decisions]
        feasible_rec = sum(
            1
            for e in evaluable
            if e["policies"][name]["choice"]
            and e["policies"][name]["measured_feasible"]
        )
        false_pos = sum(1 for e in workload_decisions if e["policies"][name]["false_feasible"])
        abstentions = sum(1 for p in pol_entries if p.get("abstained"))
        infeasible_rec = sum(1 for p in pol_entries if p.get("infeasible_recommendation"))
        missing_meas = sum(1 for p in pol_entries if p.get("missing_measured_row"))
        no_oracle = len(workload_decisions) - len(evaluable)
        return {
            "n_workloads": len(workload_decisions),
            "n_evaluable_oracle": len(evaluable),
            "n_no_feasible_oracle": no_oracle,
            "n_bounded_loss_scored": len(losses),
            "abstentions": abstentions,
            "infeasible_recommendations": infeasible_rec,
            "missing_measured_recommendations": missing_meas,
            "median_finite_regret": statistics.median(finite) if finite else None,
            "mean_finite_regret": statistics.fmean(finite) if finite else None,
            "mean_bounded_loss": statistics.fmean(losses) if losses else None,
            "worst_finite_regret": max(finite) if finite else None,
            "finite_regret_values": finite,
            "bounded_loss_values": losses,
            "median_bounded_loss": statistics.median(losses) if losses else None,
            "feasible_recommendation_rate": (
                feasible_rec / len(evaluable) if evaluable else None
            ),
            "false_feasible_rate": false_pos / len(workload_decisions) if workload_decisions else None,
            "label": "measured_eda" if holdout_nonempty else "unverified",
        }

    return {name: _policy_stats(name) for name in POLICIES}


def _mapper_choice_counts(workload_decisions: list[dict[str, Any]]) -> dict[str, int]:
    counts: dict[str, int] = defaultdict(int)
    for entry in workload_decisions:
        choice = entry["policies"]["mapper_calibrated"].get("choice")
        if choice:
            counts[str(choice)] += 1
    return dict(counts)


def score_tournament_scenario(
    *,
    workloads: dict[str, dict[str, Any]],
    measured: dict[tuple[str, int, str], dict[str, Any]],
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
    scenario: TournamentScenario,
    swing_by_p: dict[int, float],
    holdout_nonempty: bool,
    mapper_frozen_map: dict[tuple[str, int, str], dict[str, Any]] | None = None,
    reservation_df_mode: ReservationDfMode = "additive_preconsume",
) -> dict[str, Any]:
    workload_decisions: list[dict[str, Any]] = []
    ctx: dict[str, Any] = {
        "scenario": scenario,
        "target_mhz": scenario.target_mhz,
        "seed_swing_by_p": swing_by_p,
        "reservation_df_mode": reservation_df_mode,
    }
    if mapper_frozen_map is not None:
        ctx["mapper_frozen_map"] = mapper_frozen_map

    def _df(row: dict[str, Any]) -> float:
        return df_max_for_scenario(row, scenario, reservation_df_mode=reservation_df_mode)

    for wk, meta in sorted(workloads.items()):
        image = str(meta["image_id"])
        p = int(meta["read_parallelism_p"])
        n_trits = int(meta["macro_trits"])

        oracle_pool: list[tuple[str, float]] = []
        for fam in SELECT_FAMILIES:
            mrow = measured.get((image, p, fam))
            if not mrow:
                continue
            if measured_feasible_scenario(mrow, scenario):
                oracle_pool.append((fam, _df(mrow)))
        oracle_family = _tie_pick(oracle_pool) if oracle_pool else None
        oracle_df = min((df for _f, df in oracle_pool), default=None)

        entry: dict[str, Any] = {
            "workload_key": wk,
            "image_id": image,
            "read_parallelism_p": p,
            "macro_trits": n_trits,
            "scenario_id": scenario.scenario_id,
            "oracle_family": oracle_family,
            "oracle_df_max": oracle_df,
            "oracle_label": "measured_eda",
            "families_observed": sum(1 for fam in SELECT_FAMILIES if (image, p, fam) in measured),
            "policies": {},
        }

        for pname, fn in POLICIES.items():
            choice, label, _prow = fn(image, p, n_trits, frozen_map, ctx)
            mrow = measured.get((image, p, choice)) if choice else None
            pred_row = frozen_map.get((image, p, choice)) if choice else None
            swing = float(swing_by_p.get(p, 0.0))
            meas_clock = (
                measured_feasible(mrow, target_mhz=scenario.target_mhz) if mrow else False
            )
            meas_resource = (
                measured_bram_budget_feasible(mrow, scenario) if mrow else False
            )
            meas_feas = meas_clock and meas_resource
            pred_feas = (
                predicted_feasible_scenario(pred_row, scenario, seed_swing_mhz=swing)
                if pred_row
                else None
            )
            chosen_df = _df(mrow) if mrow else None
            reg = (
                _regret(chosen_df, oracle_df)
                if (mrow and oracle_df is not None and meas_feas and chosen_df is not None)
                else None
            )
            false_feasible = bool(choice and pred_feas and mrow and not meas_feas)
            abstained = choice is None
            missing_measured = bool(choice and not mrow)
            infeasible_rec = bool(choice and mrow and not meas_feas)
            if not oracle_pool:
                bounded_loss = None
            elif abstained or missing_measured or infeasible_rec:
                bounded_loss = 1.0
            elif reg is not None:
                bounded_loss = min(1.0, float(reg))
            else:
                bounded_loss = 1.0
            entry["policies"][pname] = {
                "choice": choice,
                "choice_label": label,
                "measured_df_max": chosen_df,
                "measured_feasible": meas_feas,
                "measured_clock_feasible": meas_clock,
                "measured_resource_feasible": meas_resource,
                "predicted_feasible": pred_feas,
                "false_feasible": false_feasible,
                "abstained": abstained,
                "missing_measured_row": missing_measured,
                "infeasible_recommendation": infeasible_rec,
                "regret_total": reg,
                "bounded_loss": bounded_loss,
            }

        workload_decisions.append(entry)

    policy_summary = _policy_stats_for_scenario(
        workload_decisions, holdout_nonempty=holdout_nonempty
    )
    best_heuristic, best_median = _strongest_heuristic(policy_summary)
    best_fixed, best_fixed_median = _best_fixed_family(policy_summary)
    mapper_med = policy_summary["mapper_calibrated"].get("median_bounded_loss")
    bram_med = policy_summary["always_bram"].get("median_bounded_loss")
    mapper_beats = (
        mapper_med is not None
        and best_heuristic is not None
        and mapper_med < best_median - 1e-12
    )
    n_oracle = int(policy_summary["mapper_calibrated"].get("n_evaluable_oracle") or 0)
    insufficient_n = scenario.target_mhz >= 225.0 - 1e-6 and n_oracle < 3
    mapper_vs_bram = _mapper_vs_comparator(workload_decisions, "always_bram")
    mapper_vs_fixed = (
        _mapper_vs_comparator(workload_decisions, best_fixed)
        if best_fixed
        else None
    )
    mapper_beats_bram_median = (
        mapper_med is not None
        and bram_med is not None
        and mapper_med < bram_med - 1e-12
    )

    def _comparator_block(policy_name: str) -> dict[str, Any]:
        pol_med = policy_summary.get(policy_name, {}).get("median_bounded_loss")
        return {
            "median_bounded_loss": pol_med,
            "mapper_median_bounded_loss": mapper_med,
            "mapper_strictly_lower_median": (
                mapper_med is not None
                and pol_med is not None
                and mapper_med < pol_med - 1e-12
            ),
            "mapper_vs": _mapper_vs_comparator(workload_decisions, policy_name),
        }

    return {
        "scenario_id": scenario.scenario_id,
        "target_mhz": scenario.target_mhz,
        "bram_preconsumed_fraction": scenario.bram_preconsumed_fraction,
        "description": scenario.description,
        "policy_summary": policy_summary,
        "mapper_beats_strongest_heuristic": mapper_beats,
        "strongest_heuristic_by_median_bounded_loss": best_heuristic,
        "workloads": workload_decisions,
        "n_evaluable_oracle": n_oracle,
        "insufficient_n_for_inference": insufficient_n,
        "comparators": {
            "always_bram": {
                "median_bounded_loss": bram_med,
                "mapper_median_bounded_loss": mapper_med,
                "mapper_strictly_lower_median": mapper_beats_bram_median,
                "mapper_vs": mapper_vs_bram,
            },
            "always_lutram": _comparator_block("always_lutram"),
            "always_init_s": _comparator_block("always_init_s"),
            "best_fixed_family": {
                "policy": best_fixed,
                "median_bounded_loss": best_fixed_median if best_fixed else None,
                "mapper_median_bounded_loss": mapper_med,
                "mapper_strictly_lower_median": (
                    mapper_med is not None
                    and best_fixed is not None
                    and mapper_med < best_fixed_median - 1e-12
                ),
                "mapper_vs": mapper_vs_fixed,
            },
        },
        "mapper_choice_counts": _mapper_choice_counts(workload_decisions),
        "honesty": {
            "mapper_vs_heuristic": (
                "mapper_calibrated demonstrates lower median bounded loss than the strongest "
                "evaluated heuristic on the matched-oracle workload set"
                if mapper_beats
                else "mapper_calibrated did not demonstrate lower median bounded loss than the "
                "strongest evaluated heuristic on the matched-oracle workload set"
            ),
            "mapper_vs_always_bram_median": (
                "mapper strictly lower median bounded loss than always_bram"
                if mapper_beats_bram_median
                else "mapper did not strictly beat always_bram median bounded loss (ties are not wins)"
            ),
            "seed_policy": (
                "Primary: implementation seed 7 on every image; fmax/lut from that receipt. "
                "T2/T32 matched-seed sensitivity: min fmax across seeds 7/13/29 where present."
            ),
        },
    }


def run_tournament(
    *,
    results_dir: Path | None = None,
    out_dir: Path | None = None,
    replication_receipts: Sequence[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)

    calibration = load_multi_image_calibration_pool(results_dir)
    holdout = load_tournament_holdout_pool(results_dir)
    t32_receipts = load_t32_holdout_pool(results_dir)
    measured = aggregate_measured_by_family(
        holdout, primary_implementation_seed=7, matched_seeds_sensitivity=False
    )
    measured_matched = aggregate_measured_by_family(
        holdout, matched_seeds_sensitivity=True, primary_implementation_seed=None
    )

    swing_by_p = seed_swing_table(replication_receipts or [])

    t2_cal_n = sum(1 for r in calibration if str(r.get("image_id")) == "T2")
    t16_cal_n = len(calibration) - t2_cal_n

    results_holdout_count = len(holdout)

    if len(calibration) < 2:
        pending = {
            "status": "pending_calibration",
            "eligible_calibration_count": len(calibration),
            "results_holdout_receipt_count": results_holdout_count,
            "holdout_receipt_count": results_holdout_count,
            "independent_workload_count": 0,
        }
        from eval.track_c.repo_paths import write_generated_json

        path = out_dir / "tournament_report.json"
        write_generated_json(path, pending)
        return pending

    from eval.track_c.model import fit_production_model

    model, _selection = fit_production_model(calibration)

    t32_manifest = load_sealed_manifest("t32_clean_v1")
    t32_freeze_doc, t32_frozen_map = load_committed_t32_freeze()
    t32_freeze_doc = dict(t32_freeze_doc)
    t32_freeze_doc["sealed_manifest_sha256"] = hashlib.sha256(
        json.dumps(t32_manifest, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()
    t32_freeze_doc["receipts_present"] = bool(t32_receipts)
    t32_freeze_path = out_dir / "tournament_predictions_t32_sealed.json"
    from eval.track_c.repo_paths import write_generated_json as _wgj

    _wgj(t32_freeze_path, t32_freeze_doc)

    workloads: dict[str, dict[str, Any]] = {}
    for rec in holdout:
        wk = workload_key(rec)
        workloads.setdefault(
            wk,
            {
                "image_id": rec.get("image_id"),
                "read_parallelism_p": rec.get("read_parallelism_p"),
                "macro_trits": int(rec.get("macro_trits") or MACRO_TRITS),
                "partition": rec.get("partition"),
            },
        )

    holdout_triples = [
        (str(w["image_id"]), int(w["read_parallelism_p"]), int(w["macro_trits"]))
        for w in workloads.values()
    ]
    freeze_doc, frozen_map = freeze_mapper_predictions(
        model, holdout_triples, cohort="measured_holdout"
    )
    if t32_receipts:
        for rec in t32_receipts:
            wk = workload_key(rec)
            workloads.setdefault(
                wk,
                {
                    "image_id": rec.get("image_id"),
                    "read_parallelism_p": rec.get("read_parallelism_p"),
                    "macro_trits": int(rec.get("macro_trits") or MACRO_TRITS),
                    "partition": rec.get("partition"),
                },
            )
        for key, row in t32_frozen_map.items():
            frozen_map[key] = row
        holdout = holdout + t32_receipts
        scorer_receipt_count = len(holdout)
        measured = aggregate_measured_by_family(
            holdout, primary_implementation_seed=7, matched_seeds_sensitivity=False
        )
        measured_matched = aggregate_measured_by_family(
            holdout, matched_seeds_sensitivity=True, primary_implementation_seed=None
        )
    else:
        scorer_receipt_count = results_holdout_count

    population_workloads = {
        POPULATION_PRIMARY: workloads_for_population(workloads, POPULATION_PRIMARY),
        POPULATION_RETROSPECTIVE: workloads,
    }
    population_scenarios: dict[str, dict[str, Any]] = {}
    for pop_name, wl in population_workloads.items():
        pop_scenarios: dict[str, Any] = {}
        for scenario in tournament_scenarios():
            pop_scenarios[scenario.scenario_id] = score_tournament_scenario(
                workloads=wl,
                measured=measured,
                frozen_map=frozen_map,
                scenario=scenario,
                swing_by_p=swing_by_p,
                holdout_nonempty=bool(holdout),
            )
        population_scenarios[pop_name] = pop_scenarios

    scenario_results = population_scenarios[POPULATION_RETROSPECTIVE]

    clipped_frozen = frozen_map_clamp_nonneg_bram(frozen_map)
    neg_bram_count = count_negative_bram_predictions(frozen_map)
    neg_bram_total = len(
        [k for k in frozen_map if str(k[2]) in SELECT_FAMILIES]
    )
    physical_sensitivity: dict[str, Any] = {
        "label": "post_hoc_mapper_nonneg_bram_clamp",
        "touches_committed_freeze": False,
        "negative_bram_prediction_count": neg_bram_count,
        "negative_bram_prediction_denominator": neg_bram_total,
        "negative_bram_examples": _negative_bram_prediction_examples(frozen_map),
        "populations": {},
    }
    for pop_name, wl in population_workloads.items():
        pop_sens: dict[str, Any] = {}
        for scenario in tournament_scenarios():
            sid = scenario.scenario_id
            baseline_doc = population_scenarios[pop_name][sid]
            clipped_doc = score_tournament_scenario(
                workloads=wl,
                measured=measured,
                frozen_map=frozen_map,
                mapper_frozen_map=clipped_frozen,
                scenario=scenario,
                swing_by_p=swing_by_p,
                holdout_nonempty=bool(holdout),
            )
            pop_sens[sid] = {
                "baseline_mapper_vs_always_bram": (
                    baseline_doc.get("comparators", {})
                    .get("always_bram", {})
                    .get("mapper_vs")
                ),
                "clipped_mapper_vs_always_bram": (
                    clipped_doc.get("comparators", {})
                    .get("always_bram", {})
                    .get("mapper_vs")
                ),
                "baseline_mapper_vs_lutram": (
                    baseline_doc.get("comparators", {})
                    .get("always_lutram", {})
                    .get("mapper_vs")
                ),
                "clipped_mapper_vs_lutram": (
                    clipped_doc.get("comparators", {})
                    .get("always_lutram", {})
                    .get("mapper_vs")
                ),
            }
        physical_sensitivity["populations"][pop_name] = pop_sens

    remaining_capacity_sensitivity: dict[str, Any] = {
        "label": "post_hoc_remaining_capacity_denominator",
        "formula": "df_bram = ramb36_equiv / (365 * (1 - r)); historical uses additive preconsume",
        "touches_committed_freeze": False,
        "populations": {},
    }
    for pop_name, wl in population_workloads.items():
        pop_rem: dict[str, Any] = {}
        for scenario in tournament_scenarios():
            sid = scenario.scenario_id
            baseline_doc = population_scenarios[pop_name][sid]
            rem_doc = score_tournament_scenario(
                workloads=wl,
                measured=measured,
                frozen_map=frozen_map,
                scenario=scenario,
                swing_by_p=swing_by_p,
                holdout_nonempty=bool(holdout),
                reservation_df_mode="remaining_capacity_denominator",
            )
            bram_cmp = (baseline_doc.get("comparators") or {}).get("always_bram") or {}
            rem_cmp = (rem_doc.get("comparators") or {}).get("always_bram") or {}
            pop_rem[sid] = {
                "additive_mapper_vs_always_bram": bram_cmp.get("mapper_vs"),
                "remaining_capacity_mapper_vs_always_bram": rem_cmp.get("mapper_vs"),
                "mapper_ties_additive": (bram_cmp.get("mapper_vs") or {}).get("ties"),
                "mapper_ties_remaining_capacity": (rem_cmp.get("mapper_vs") or {}).get(
                    "ties"
                ),
            }
        remaining_capacity_sensitivity["populations"][pop_name] = pop_rem

    population_receipt_accounting = build_population_receipt_accounting(
        scorer_receipts=holdout,
        primary_workloads=population_workloads[POPULATION_PRIMARY],
        retrospective_workloads=workloads,
        population_scenarios=population_scenarios,
    )

    baseline = baseline_scenario()
    baseline_doc = scenario_results[baseline.scenario_id]
    primary_workloads = population_workloads[POPULATION_PRIMARY]

    report = {
        "status": "scored",
        "label": "measured_eda",
        "git_head": freeze_doc["git_head"],
        "model_digest_sha256": freeze_doc["model_digest_sha256"],
        "bundle_sha256": freeze_doc["bundle_sha256"],
        "baseline_scenario_id": baseline.scenario_id,
        "scenario_ids": [s.scenario_id for s in tournament_scenarios()],
        "seed_swing_by_p_mhz": swing_by_p,
        "calibration_receipt_count": len(calibration),
        "calibration_t2_count": t2_cal_n,
        "calibration_t16_count": t16_cal_n,
        "results_holdout_receipt_count": results_holdout_count,
        "scorer_receipt_count": scorer_receipt_count,
        "holdout_receipt_count": scorer_receipt_count,
        "t32_receipt_count": len(t32_receipts),
        "scorer_accounting": (
            f"{results_holdout_count} results_holdout + {len(t32_receipts)} t32_scored"
        ),
        "t32_sealed_frozen_before_scoring": True,
        "workload_group_count": len(workloads),
        "fit_disjoint_workload_group_count": len(primary_workloads),
        "primary_workload_group_count": len(primary_workloads),
        "retrospective_workload_group_count": len(workloads),
        "overlapping_fit_workload_group_count": len(workloads) - len(primary_workloads),
        "population_receipt_accounting": population_receipt_accounting,
        "holdout_families": list(SELECT_FAMILIES),
        "populations": {
            POPULATION_PRIMARY: {
                "label": "fit_disjoint_primary",
                "workload_group_count": len(primary_workloads),
                "workload_keys": sorted(primary_workloads),
                "scenarios": population_scenarios[POPULATION_PRIMARY],
            },
            POPULATION_RETROSPECTIVE: {
                "label": "retrospective_including_calibration_overlap",
                "workload_group_count": len(workloads),
                "workload_keys": sorted(workloads),
                "scenarios": scenario_results,
            },
        },
        "scenarios": scenario_results,
        "matched_seed_sensitivity": {
            "baseline_scenario_id": baseline.scenario_id,
            "complete_grid_intersection": True,
            "policy_summary": (
                score_tournament_scenario(
                    workloads=workloads,
                    measured=measured_matched,
                    frozen_map=frozen_map,
                    scenario=baseline,
                    swing_by_p=swing_by_p,
                    holdout_nonempty=bool(holdout),
                )["policy_summary"]
                if holdout
                else {}
            ),
        },
        "policy_summary": baseline_doc["policy_summary"],
        "mapper_beats_strongest_heuristic": baseline_doc["mapper_beats_strongest_heuristic"],
        "strongest_heuristic_by_median_bounded_loss": baseline_doc[
            "strongest_heuristic_by_median_bounded_loss"
        ],
        "workloads": baseline_doc["workloads"],
        "physical_clamp_sensitivity": physical_sensitivity,
        "remaining_capacity_reservation_sensitivity": remaining_capacity_sensitivity,
        "mapper_tie_break_rule": MAPPER_TIE_BREAK_RULE,
        "reservation_objective_note": (
            "Modeled BRAM preconsume adds reserved block RAM to each candidate's consumed "
            "BRAM before device-fraction max; zero-BRAM families can tie on measured DF_max. "
            "Mapper advantage vs always_bram at 25--50% reservation is largely selection among "
            "LUTRAM-class picks, not unique regret reduction vs fixed LUTRAM/INIT-S."
        ),
        "honesty": {
            "measured_eda_scoring": True,
            "frozen_predictions_before_scoring": True,
            "t32_sealed_bundle_sha256": t32_freeze_doc.get("bundle_sha256"),
            "t32_workloads_scored": bool(t32_receipts),
            "t16_calibration_widths_in_fit": [8, 32, 64],
            "bram_preconsume_modeled": True,
            "matched_implementation_seeds": sorted(TOURNAMENT_MATCHED_SEEDS),
            "mapper_tie_break_rule": MAPPER_TIE_BREAK_RULE,
            "bounded_loss_denominator": "workloads with feasible oracle; abstentions/missing/infeasible count as loss 1.0",
            "baseline": baseline_doc["honesty"],
            "per_scenario_mapper_beats": {
                sid: doc["mapper_beats_strongest_heuristic"]
                for sid, doc in scenario_results.items()
            },
            "mapper_vs_heuristic": baseline_doc["honesty"]["mapper_vs_heuristic"],
        },
    }

    from eval.track_c.repo_paths import write_generated_json

    freeze_path = out_dir / "tournament_predictions_frozen.json"
    write_generated_json(freeze_path, freeze_doc)
    report_path = out_dir / "tournament_report.json"
    write_generated_json(report_path, report)

    _write_tournament_tables(report, out_dir)
    _write_tournament_scenarios_table(report, out_dir)
    _write_tournament_population_summary(report, out_dir)
    _write_tournament_wtl_table(report, out_dir)
    _write_tournament_physical_clamp_table(report, out_dir)
    _write_regret_cdf(report, out_dir / "figures" / "track_c_regret_cdf.png")

    def _rel(p: Path) -> str:
        try:
            return str(p.relative_to(ROOT))
        except ValueError:
            return str(p)

    report["outputs"] = {
        "frozen_predictions": _rel(freeze_path),
        "t32_sealed_predictions": _rel(t32_freeze_path),
        "report": _rel(report_path),
    }
    return report


def _write_tournament_tables(report: dict[str, Any], out_dir: Path) -> None:
    summ = report.get("policy_summary") or {}
    lines = [
        "% auto-generated; evidence: measured_eda holdout receipts",
        "\\begin{tabular}{@{}l r r r r r@{}}",
        "\\toprule",
        "Policy & Oracle wl & Med. bounded loss & Median regret & Feasible rate & Infeasible rec \\\\",
        "\\midrule",
    ]
    for name, stats in sorted(summ.items()):
        med_bl = stats.get("median_bounded_loss")
        med_bl_s = f"{med_bl:.3f}" if med_bl is not None else "---"
        med = stats.get("median_finite_regret")
        med_s = f"{med:.3f}" if med is not None else "---"
        fr = stats.get("feasible_recommendation_rate")
        fr_s = f"{fr * 100:.2f}\\%" if fr is not None else "---"
        infeas = stats.get("infeasible_recommendations")
        infeas_s = str(infeas) if infeas is not None else "---"
        lines.append(
            f"{_tex_policy(name)} & {stats.get('n_evaluable_oracle', 0)} & "
            f"{med_bl_s} & {med_s} & {fr_s} & {infeas_s} \\\\"
        )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    (out_dir / "table_tournament_summary.tex").write_text("\n".join(lines) + "\n")

    dec_lines = [
        "% auto-generated; evidence: measured_eda",
        "\\begin{tabular}{@{}l r l l r@{}}",
        "\\toprule",
        "Workload & $P$ & Oracle & Mapper & Mapper regret \\\\",
        "\\midrule",
    ]
    for w in report.get("workloads") or []:
        mp = w["policies"].get("mapper_calibrated", {})
        reg = mp.get("regret_total")
        reg_s = f"{reg:.3f}" if reg is not None else "---"
        dec_lines.append(
            f"{w['image_id']} & {w['read_parallelism_p']} & "
            f"{w.get('oracle_family') or '---'} & {mp.get('choice') or '---'} & {reg_s} \\\\"
        )
    dec_lines.append("\\bottomrule")
    dec_lines.append("\\end{tabular}")
    (out_dir / "table_tournament_decisions.tex").write_text("\n".join(dec_lines) + "\n")

    cmp_lines = [
        "% auto-generated; evidence: measured_eda",
        "\\begin{tabular}{@{}p{0.92\\linewidth}@{}}",
        "\\toprule",
    ]
    honesty = report.get("honesty") or {}
    cmp_lines.append(f"{honesty.get('mapper_vs_heuristic', 'unverified')}. \\\\")
    best = report.get("strongest_heuristic_by_median_bounded_loss")
    beats = report.get("mapper_beats_strongest_heuristic")
    mp = (report.get("policy_summary") or {}).get("mapper_calibrated", {})
    best_stats = (report.get("policy_summary") or {}).get(best or "", {})
    mp_bl = mp.get("median_bounded_loss")
    best_bl = best_stats.get("median_bounded_loss")
    mp_bl_s = f"{mp_bl:.3f}" if mp_bl is not None else "---"
    best_bl_s = f"{best_bl:.3f}" if best_bl is not None else "---"
    cmp_lines.append(
        f"Strongest evaluated heuristic: {_tex_policy(str(best)) if best else '---'} "
        f"(median bounded loss {best_bl_s}); mapper {mp_bl_s}; strict improvement: \\textbf{{{beats}}}."
    )
    cmp_lines.append(
        "Ties against \\texttt{always\\_bram} are not wins; see "
        "Table~\\ref{tab:tournament-scenarios} for per-scenario strict win/tie/loss counts."
    )
    cmp_lines.append("\\bottomrule")
    cmp_lines.append("\\end{tabular}")
    (out_dir / "table_tournament_vs_heuristic.tex").write_text("\n".join(cmp_lines) + "\n")


def _fmt_bl(value: float | None) -> str:
    return f"{value:.5f}" if value is not None else "---"


def _fmt_wtl(counts: dict[str, int] | None) -> str:
    if not counts:
        return "---"
    return (
        f"{counts.get('strict_wins', 0)}/{counts.get('ties', 0)}/"
        f"{counts.get('strict_losses', 0)}"
    )


def _scenario_pop_doc(
    report: dict[str, Any], pop_name: str, sid: str
) -> dict[str, Any]:
    pops = report.get("populations") or {
        POPULATION_RETROSPECTIVE: {"scenarios": report.get("scenarios") or {}},
    }
    pop_doc = pops.get(pop_name) or {}
    scenarios = pop_doc.get("scenarios") or {}
    return scenarios.get(sid) or {}


def _scenario_row_cells(doc: dict[str, Any]) -> tuple[str, str]:
    cmp_doc = doc.get("comparators") or {}
    bram = cmp_doc.get("always_bram") or {}
    fixed = cmp_doc.get("best_fixed_family") or {}
    lutram = cmp_doc.get("always_lutram") or {}
    init_s = cmp_doc.get("always_init_s") or {}
    n_oracle = doc.get("n_evaluable_oracle", 0)
    med_bl = doc.get("policy_summary", {}).get("mapper_calibrated", {}).get(
        "median_bounded_loss"
    )
    note = "insuff." if doc.get("insufficient_n_for_inference") else ""
    metrics = (
        f"{n_oracle} & {_fmt_bl(med_bl)} & "
        f"{_fmt_wtl(bram.get('mapper_vs'))} & {_fmt_wtl(fixed.get('mapper_vs'))} & "
        f"{_fmt_wtl(lutram.get('mapper_vs'))} & {_fmt_wtl(init_s.get('mapper_vs'))} & "
        f"{_fmt_bl(bram.get('median_bounded_loss'))}"
    )
    return metrics, note


def _write_tournament_scenarios_table(report: dict[str, Any], out_dir: Path) -> None:
    # One row per scenario; PRI and RET columns side-by-side (saves a float page vs 18 rows).
    lines = [
        "% auto-generated; measured_eda holdout; modeled BRAM preconsume + fmax targets",
        "% PRIMARY: 9 fit-disjoint groups; RETROSPECTIVE: 12 incl. 3 calibration overlap",
        "{\\scriptsize",
        "\\resizebox{\\linewidth}{!}{%",
        "\\begin{tabular}{@{}r r rrrrrrr rrrrrrr l@{}}",
        "\\toprule",
        " &  & \\multicolumn{7}{c|}{PRIMARY} & \\multicolumn{7}{c|}{RETROSPECTIVE} & \\\\",
        "$f$ & BRAM\\% & $n$ & Map & W/T/L$_B$ & W/T/L$_{fix}$ & W/T/L$_{lut}$ & "
        "W/T/L$_{initS}$ & BRAM BL & "
        "$n$ & Map & W/T/L$_B$ & W/T/L$_{fix}$ & W/T/L$_{lut}$ & W/T/L$_{initS}$ & "
        "BRAM BL & Note \\\\",
        "\\midrule",
    ]
    for sid in report.get("scenario_ids") or []:
        pri = _scenario_pop_doc(report, POPULATION_PRIMARY, sid)
        retro = _scenario_pop_doc(report, POPULATION_RETROSPECTIVE, sid)
        doc0 = pri or retro
        target = int(doc0.get("target_mhz") or 0)
        frac = doc0.get("bram_preconsumed_fraction")
        frac_s = f"{round(float(frac) * 100)}" if frac is not None else "---"
        pri_cells, pri_note = _scenario_row_cells(pri)
        retro_cells, retro_note = _scenario_row_cells(retro)
        note = pri_note or retro_note
        lines.append(
            f"{target} & {frac_s}\\% & {pri_cells} & {retro_cells} & {note} \\\\"
        )
    lines.extend(
        [
            "\\bottomrule",
            "\\end{tabular}",
            "}",
            "}",
        ]
    )
    (out_dir / "table_tournament_scenarios.tex").write_text("\n".join(lines) + "\n")


def _write_tournament_population_summary(report: dict[str, Any], out_dir: Path) -> None:
    pri_n = report.get("primary_workload_group_count")
    retro_n = report.get("retrospective_workload_group_count")
    overlap = report.get("overlapping_fit_workload_group_count")
    acct = (report.get("population_receipt_accounting") or {}).get(POPULATION_PRIMARY) or {}
    note = report.get("reservation_objective_note") or ""
    retro_pop = (report.get("populations") or {}).get(POPULATION_RETROSPECTIVE, {})
    res_lines: list[str] = []
    for frac_pct in (25, 50):
        sid = f"target_100mhz_bram_pre_{frac_pct}pct"
        sdoc = (retro_pop.get("scenarios") or {}).get(sid) or {}
        counts = sdoc.get("mapper_choice_counts") or {}
        lut_n = counts.get("dist", 0)
        cmp_doc = sdoc.get("comparators") or {}
        lut_bl = (cmp_doc.get("always_lutram") or {}).get("median_bounded_loss")
        init_bl = (cmp_doc.get("always_init_s") or {}).get("median_bounded_loss")
        res_lines.append(
            f"At 100\\,MHz / {frac_pct}\\% modeled BRAM preconsume (retrospective "
            f"$n={sdoc.get('n_evaluable_oracle', '---')}$): mapper picks LUTRAM/dist on "
            f"\\textbf{{{lut_n}}}/{retro_n} groups; fixed LUTRAM and INIT-S median bounded "
            f"loss {_fmt_bl(lut_bl)} and {_fmt_bl(init_bl)}. \\\\"
        )
    lines = [
        "% auto-generated; tournament workload populations (measured_eda)",
        "\\begin{tabular}{@{}p{0.92\\linewidth}@{}}",
        "\\toprule",
        f"PRIMARY ($n={pri_n}$ fit-disjoint): T2 $P\\in\\{{4,16\\}}$, T16 $P\\in\\{{4,16\\}}$, "
        f"T32 all five widths; loaded receipts {acct.get('loaded_receipt_count', '---')}, "
        f"seed-7 rows used {acct.get('used_receipt_count', '---')}. \\\\",
        f"RETROSPECTIVE ($n={retro_n}$, overlap {overlap} T16 $P\\in\\{{8,32,64\\}}$ in fit). \\\\",
        f"{note} \\\\",
        *res_lines,
        "Comparators per scenario: `always\\_bram`, best fixed family, fixed LUTRAM "
        "(`always\\_lutram`$\\equiv$dist), fixed INIT-S; strict W/T/L per evaluable oracle "
        "(ties $\\neq$ wins). \\\\",
        "\\bottomrule",
        "\\end{tabular}",
    ]
    (out_dir / "table_tournament_populations.tex").write_text("\n".join(lines) + "\n")


def _write_tournament_wtl_table(report: dict[str, Any], out_dir: Path) -> None:
    """Codex audit table: per-scenario mapper vs always_bram strict W/T/L (PRI + RET)."""
    lines = [
        "% auto-generated; mapper vs always_bram strict W/T/L (measured_eda holdout)",
        "{\\footnotesize",
        "\\begin{tabular}{@{}r r r r r r r@{}}",
        "\\toprule",
        "$f$ (MHz) & BRAM pre & $n_{pri}$ & PRI W/T/L & $n_{ret}$ & RET W/T/L & Note \\\\",
        "\\midrule",
    ]
    for sid in report.get("scenario_ids") or []:
        pri = _scenario_pop_doc(report, POPULATION_PRIMARY, sid)
        retro = _scenario_pop_doc(report, POPULATION_RETROSPECTIVE, sid)
        doc0 = pri or retro
        target = int(doc0.get("target_mhz") or 0)
        frac = doc0.get("bram_preconsumed_fraction")
        frac_s = f"{round(float(frac) * 100)}\\%" if frac is not None else "---"
        pri_wtl = _fmt_wtl((pri.get("comparators") or {}).get("always_bram", {}).get("mapper_vs"))
        ret_wtl = _fmt_wtl(
            (retro.get("comparators") or {}).get("always_bram", {}).get("mapper_vs")
        )
        note = "insuff." if (pri.get("insufficient_n_for_inference") or retro.get("insufficient_n_for_inference")) else ""
        lines.append(
            f"{target} & {frac_s} & {pri.get('n_evaluable_oracle', 0)} & {pri_wtl} & "
            f"{retro.get('n_evaluable_oracle', 0)} & {ret_wtl} & {note} \\\\"
        )
    lines.extend(["\\bottomrule", "\\end{tabular}", "}"])
    (out_dir / "table_tournament_wtl_bram.tex").write_text("\n".join(lines) + "\n")


def _write_tournament_physical_clamp_table(report: dict[str, Any], out_dir: Path) -> None:
    sens = report.get("physical_clamp_sensitivity") or {}
    pops = sens.get("populations") or {}
    pri = pops.get(POPULATION_PRIMARY) or {}
    ex = sens.get("negative_bram_examples") or []
    lines = [
        "% auto-generated; post-hoc mapper sensitivity (clip predicted RAMB36<0 at 0)",
        "% Committed tournament freeze bundle untouched.",
        "\\begin{tabular}{@{}p{0.92\\linewidth}@{}}",
        "\\toprule",
        "Ridge sometimes predicts negative BRAM equivalents on non-BRAM families; ranking "
        "uses projected coordinates before measured scoring. \\\\",
        f"Negative-BRAM prediction count: {sens.get('negative_bram_prediction_count', '---')}/"
        f"{sens.get('negative_bram_prediction_denominator', '---')} (post-hoc projected). \\\\",
        f"Mapper tie-break: {report.get('mapper_tie_break_rule', 'unverified')}. \\\\",
    ]
    if ex:
        samp = ex[0]
        lines.append(
            f"Example: {samp.get('image_id')} $P={samp.get('read_parallelism_p')}$ "
            f"{samp.get('storage_style')} predicted RAMB36 $={samp.get('ramb36_equiv')}$. \\\\"
        )
    focus = [
        ("target_200mhz_bram_pre_25pct", "200 MHz / 25\\% BRAM pre"),
        ("target_200mhz_bram_pre_50pct", "200 MHz / 50\\% BRAM pre"),
    ]
    for sid, label in focus:
        row = pri.get(sid) or {}
        base = _fmt_wtl(row.get("baseline_mapper_vs_always_bram"))
        clip = _fmt_wtl(row.get("clipped_mapper_vs_always_bram"))
        lines.append(
            f"PRIMARY {label}: mapper vs `always\\_bram` strict W/T/L baseline {base}, "
            f"nonneg-BRAM clamp {clip}. \\\\"
        )
    lines.extend(["\\bottomrule", "\\end{tabular}"])
    (out_dir / "table_tournament_physical_clamp.tex").write_text("\n".join(lines) + "\n")


def _write_regret_cdf(report: dict[str, Any], dest: Path) -> None:
    try:
        import matplotlib.pyplot as plt
    except ImportError:
        return
    summ = report.get("policy_summary") or {}
    fig, ax = plt.subplots(figsize=(5.0, 3.4))
    for name in ("mapper_calibrated", "minimum_wasted_bits", "always_bram", "always_init_p"):
        vals = sorted(summ.get(name, {}).get("finite_regret_values") or [])
        if not vals:
            continue
        xs = np.linspace(0, 1, len(vals), endpoint=True)
        ax.step(xs, vals, where="post", label=name)
    ax.set_xlabel("Holdout workload fraction")
    ax.set_ylabel("Total DF$_{max}$ regret")
    ax.set_title("Regret CDF (measured_eda holdout)")
    if ax.get_legend_handles_labels()[0]:
        ax.legend(fontsize=7)
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def main() -> None:
    import argparse
    from eval.track_c.analysis import load_pilot7_clean_replication

    ap = argparse.ArgumentParser(description="Track C blind holdout tournament")
    ap.add_argument("--results", type=Path, default=None)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    rep = load_pilot7_clean_replication(args.results) if args.results else load_pilot7_clean_replication()
    doc = run_tournament(results_dir=args.results, out_dir=args.out, replication_receipts=rep)
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()