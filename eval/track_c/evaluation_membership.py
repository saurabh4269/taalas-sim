#!/usr/bin/env python3
"""Frozen evaluation membership manifest (ADR-119): receipts per analysis population."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Callable, Sequence

from eval.experiment_integrity import apply_integrity_fields
from eval.receipts import load_receipt
from eval.track_c.analysis import (
    T2_PREREGISTERED_BLIND_SEEDS,
    _iter_receipt_paths,
    load_blind_pool,
    load_calibration_pool,
    load_multi_image_calibration_pool,
    load_pilot7_clean_replication,
    load_policy_receipts,
    load_t16_calibration_fit_rows,
    load_t16_size_holdout_pool,
    load_t2_clean_replication,
    load_t2_preregistered_blind_pool,
    load_t2_seed7_mapper_census_pool,
    load_t32_holdout_pool,
)
from eval.track_c.calibration_pool import (
    EXPECTED_CALIBRATION_ROW_COUNT,
    assert_frozen_calibration_pool,
    calibration_pool_bytes_sha256,
)
from eval.track_c.seed_replication_report import ALL_SEEDS as REPLICATION_SEEDS
ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MANIFEST = ROOT / "paper" / "track_c" / "generated" / "evaluation_membership.json"
ADR_ID = "ADR-119"


def _attempt(doc: dict[str, Any], path: Path) -> str:
    att = doc.get("attempt_id") or doc.get("attempt_tag")
    if att:
        return str(att).split("::")[0]
    name = path.name
    for tag in ("t2_clean_v1", "t16_clean_v1", "t32_clean_v1", "pilot7_clean_v1", "pr16_prospective_v1"):
        if tag in name:
            return tag
    return "unknown"


def _family(doc: dict[str, Any]) -> str:
    return str(doc.get("storage_style") or "").lower()


def _seed(doc: dict[str, Any]) -> int:
    return int((doc.get("seed") or {}).get("implementation") or 0)


def _receipt_sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def receipt_membership_row(doc: dict[str, Any], path: Path) -> dict[str, Any]:
    rel = path
    try:
        rel = path.relative_to(ROOT)
    except ValueError:
        pass
    return {
        "path": str(rel).replace("\\", "/"),
        "sha256": _receipt_sha256(path),
        "image_id": str(doc.get("image_id") or ""),
        "attempt": _attempt(doc, path),
        "family": _family(doc),
        "read_parallelism_p": int(doc.get("read_parallelism_p") or 0),
        "seed": _seed(doc),
        "partition": str(doc.get("partition") or ""),
        "configuration_id": doc.get("configuration_id"),
    }


def _rows_from_docs(docs: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for doc in docs:
        path_s = doc.get("_path")
        if not path_s:
            continue
        path = Path(path_s)
        if not path.is_file():
            path = ROOT / path_s
        out.append(receipt_membership_row(doc, path))
    return out


def _filter_t2_seed7_policy(docs: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    return [
        d
        for d in docs
        if str(d.get("image_id") or "").upper() == "T2"
        and _seed(d) == 7
        and str(d.get("storage_style") or "").lower() != "free"
    ]


def _paired_paths(
    attempt: str,
    p: int,
    seeds: Sequence[int],
    *,
    families: tuple[str, str] = ("bram", "dist"),
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for s in seeds:
        for style in families:
            path = ROOT / "results" / f"p_storage_P{p}_{style}_s{s}_{attempt}.json"
            if not path.is_file():
                continue
            doc = apply_integrity_fields(load_receipt(path))
            doc["_path"] = str(path)
            rows.append(receipt_membership_row(doc, path))
    return rows


def _assert_population(name: str, rows: Sequence[dict[str, Any]], *, disjoint_from: Sequence[str] = ()) -> None:
    keys = [(r["image_id"], r["attempt"], r["family"], r["read_parallelism_p"], r["seed"]) for r in rows]
    if len(keys) != len(set(keys)):
        raise ValueError(f"{name}: duplicate (image, attempt, family, P, seed) in membership")
    rep_keys = {
        (r["image_id"], r["attempt"], r["family"], r["read_parallelism_p"], r["seed"])
        for r in rows
        if _seed_int(r) in REPLICATION_SEEDS and r["attempt"] in ("t2_clean_v1", "t16_clean_v1", "pilot7_clean_v1")
    }
    _ = rep_keys  # documented in manifest notes


def _seed_int(row: dict[str, Any]) -> int:
    return int(row["seed"])


def build_evaluation_membership(results_dir: Path | None = None) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    t2_cal = load_calibration_pool(results_dir)
    multi_cal = load_multi_image_calibration_pool(results_dir)
    if len(multi_cal) == EXPECTED_CALIBRATION_ROW_COUNT:
        pool_hash = assert_frozen_calibration_pool(multi_cal, label="multi_image_calibration")
    else:
        pool_hash = calibration_pool_bytes_sha256(multi_cal) if multi_cal else None
    t16_cal = load_t16_calibration_fit_rows(results_dir)
    t2_blind = load_t2_preregistered_blind_pool(results_dir)
    t16_hold_all = load_t16_size_holdout_pool(results_dir)
    t16_hold_s7 = [d for d in t16_hold_all if _seed(d) == 7]
    t16_hold_matched = [
        d for d in t16_hold_all if _seed(d) in T2_PREREGISTERED_BLIND_SEEDS
    ]
    t32_hold = load_t32_holdout_pool(results_dir)
    from eval.track_c.analysis import load_tournament_scorer_receipts

    tournament = load_tournament_scorer_receipts(results_dir)
    policy = load_policy_receipts(results_dir)
    t2_mapper_s7 = load_t2_seed7_mapper_census_pool(results_dir)

    def _pareto_seed7_pool() -> list[dict[str, Any]]:
        raw = [
            d
            for d in (policy or [])
            if _seed(d) == 7
            and str(d.get("image_id") or "").upper() in ("T2", "T16")
            and str(d.get("storage_style") or "").lower() != "free"
        ]
        ranked: dict[tuple[Any, ...], dict[str, Any]] = {}
        part_rank = {"holdout_size": 3, "holdout_width": 2, "calibration": 1}
        for doc in raw:
            key = (
                str(doc.get("image_id") or "").upper(),
                _attempt(doc, Path(str(doc.get("_path") or "x.json"))),
                _family(doc),
                int(doc.get("read_parallelism_p") or 0),
                _seed(doc),
            )
            score = part_rank.get(str(doc.get("partition") or ""), 0)
            prev = ranked.get(key)
            if prev is None or score > part_rank.get(str(prev.get("partition") or ""), 0):
                ranked[key] = doc
        return list(ranked.values())

    populations: dict[str, Any] = {
        "t2_calibration": {
            "description": "T2 t2_clean_v1 calibration-fit rows (all eligible implementation seeds).",
            "label": "measured_eda",
            "receipts": _rows_from_docs(t2_cal),
        },
        "multi_image_calibration": {
            "description": (
                "Production fit pool: 45 executed T2 grid −3 timing_miss +7 BRAM extras + "
                "15 T16 cal-width @ seed 7 (=64 rows); bytes hash pinned for T32/prospective freeze."
            ),
            "label": "measured_eda",
            "receipt_count": len(multi_cal),
            "calibration_pool_bytes_sha256": pool_hash,
            "calibration_pool_frozen_asserted": len(multi_cal) == EXPECTED_CALIBRATION_ROW_COUNT,
            "receipts": _rows_from_docs(multi_cal),
        },
        "loo_train_t2_test_t16": {
            "description": (
                "Primary T2→T16 LOO test (ADR-109 / paper sec:t16-blind): T16 holdout_size, "
                "implementation seed 7 only (25 receipts); excludes ADR-108 replication seeds."
            ),
            "label": "measured_eda",
            "receipts": _rows_from_docs(t16_hold_s7),
        },
        "t16_holdout_all_seeds": {
            "description": (
                "Secondary diagnostic cohort: all eligible t16_clean_v1 holdout_size receipts "
                "(all implementation seeds; typically 43 rows when fully swept)."
            ),
            "label": "measured_eda",
            "receipts": _rows_from_docs(t16_hold_all),
        },
        "loo_train_t2_test_t16_matched_seeds": {
            "description": (
                "Extended LOO test: seeds 7/13/29 where routed receipts exist "
                "(excludes replication-only corners beyond preregistered holdout grid)."
            ),
            "label": "measured_eda",
            "receipts": _rows_from_docs(t16_hold_matched),
        },
        "loo_train_t16_test_t2": {
            "description": "LOO train T16 calibration-width rows; test uses T2 calibration rows.",
            "label": "measured_eda",
            "receipts": _rows_from_docs(t16_cal),
            "test_receipts_t2_calibration": _rows_from_docs(t2_cal),
        },
        "t16_diagnostic_seed7": {
            "description": (
                "T16 holdout_size descriptive timing table: implementation seed 7 only (25 receipts)."
            ),
            "label": "measured_eda",
            "receipts": _rows_from_docs(t16_hold_s7),
        },
        "t16_mixed_model_diagnostic": {
            "description": (
                "Secondary projected diagnostic: same receipts as t16_holdout_all_seeds; scored with "
                "production multi-image ridge (15 T16 cal-width rows overlapped training)."
            ),
            "label": "projected",
            "receipts": _rows_from_docs(t16_hold_all),
        },
        "t32_holdout": {
            "description": "T32 sealed holdout_size scored cohort (timing-met non-FREE).",
            "label": "measured_eda",
            "receipts": _rows_from_docs(t32_hold),
        },
        "tournament": {
            "description": (
                "Tournament scorer input: results holdout (T2/T16 blind seeds 7/13/29, includes "
                "ADR-097 T2 P16 BRAM replication extras) + sealed T32 timing_met."
            ),
            "label": "measured_eda",
            "receipt_count": len(tournament),
            "tournament_accounting": (
                f"{len(tournament) - len(t32_hold)} results_holdout + {len(t32_hold)} t32_scored "
                f"= {len(tournament)} scorer (manuscript authority; not 133)"
            ),
            "receipts": _rows_from_docs(tournament),
        },
        "paired_replication_pilot7_p8": {
            "description": "PILOT7 P=8 BRAM vs LUTRAM ten-seed paired replication.",
            "label": "measured_eda",
            "receipts": _paired_paths("pilot7_clean_v1", 8, REPLICATION_SEEDS),
        },
        "paired_replication_t16_p16": {
            "description": "T16 P=16 BRAM vs LUTRAM ten-seed paired replication.",
            "label": "measured_eda",
            "receipts": _paired_paths("t16_clean_v1", 16, REPLICATION_SEEDS),
        },
        "paired_replication_t16_p64": {
            "description": "T16 P=64 INIT-S vs BRAM ten-seed paired replication (ADR-115).",
            "label": "measured_eda",
            "receipts": _paired_paths(
                "t16_clean_v1",
                64,
                REPLICATION_SEEDS,
                families=("init_s", "bram"),
            ),
        },
        "t2_mapper_policy_seed7": {
            "description": "Descriptive T2 seed-7 mapper/crossover table (one receipt per P×family).",
            "label": "measured_eda",
            "receipts": _rows_from_docs(t2_mapper_s7),
        },
        "timing_pareto_seed7": {
            "description": (
                "Pareto/matched-seed timing figures: T2 and T16, implementation seed 7 only; "
                "when partition overlaps (T16 cal vs holdout width), holdout_size wins."
            ),
            "label": "measured_eda",
            "receipts": _rows_from_docs(_pareto_seed7_pool()),
        },
        "seed_replication_t2_diagnostic": {
            "description": "T2 multi-seed fmax variance diagnostic (not calibration-fit).",
            "label": "measured_eda",
            "receipts": _rows_from_docs(load_t2_clean_replication(results_dir)),
        },
        "seed_replication_pilot7_diagnostic": {
            "description": "PILOT7 multi-seed replication diagnostic (not calibration-fit).",
            "label": "measured_eda",
            "receipts": _rows_from_docs(load_pilot7_clean_replication(results_dir)),
        },
    }

    cal_keys = {
        (r["image_id"], r["attempt"], r["family"], r["read_parallelism_p"], r["seed"])
        for r in populations["multi_image_calibration"]["receipts"]
    }
    for rep_name in (
        "paired_replication_pilot7_p8",
        "paired_replication_t16_p16",
        "paired_replication_t16_p64",
        "seed_replication_t2_diagnostic",
        "seed_replication_pilot7_diagnostic",
    ):
        rep_rows = populations[rep_name]["receipts"]
        overlap = [
            r
            for r in rep_rows
            if (r["image_id"], r["attempt"], r["family"], r["read_parallelism_p"], r["seed"]) in cal_keys
        ]
        populations[rep_name]["disjoint_from_multi_image_calibration"] = len(overlap) == 0
        populations[rep_name]["overlap_count_with_calibration"] = len(overlap)

    for name, blob in populations.items():
        _assert_population(name, blob["receipts"])

    return {
        "schema": "track_c_evaluation_membership/1",
        "adr": ADR_ID,
        "label": "measured_eda",
        "populations": populations,
        "notes": {
            "uniqueness": "Each population asserts unique (image, attempt, family, P, seed).",
            "replication_separation": (
                "Ten-seed paired populations must not overlap multi_image_calibration keys; "
                "overlap_count is reported per replication population."
            ),
            "df_max_denominator": {
                "lut_positions": 134_600,
                "ramb36_equiv": 365,
                "slice_ff": 269_200,
                "lut_metric_primary": "slice_lutx_packed",
                "lut_metric_alt": "occupied_lut_positions",
            },
        },
    }


def load_membership_docs(
    analysis_id: str,
    results_dir: Path | None = None,
    *,
    manifest_path: Path | None = None,
) -> list[dict[str, Any]]:
    path = manifest_path or DEFAULT_MANIFEST
    if path.is_file():
        manifest = json.loads(path.read_text())
        pop = (manifest.get("populations") or {}).get(analysis_id)
        if not pop:
            raise KeyError(f"unknown analysis_id {analysis_id!r} in {path}")
        out: list[dict[str, Any]] = []
        for row in pop.get("receipts") or []:
            rpath = ROOT / row["path"]
            doc = apply_integrity_fields(load_receipt(rpath))
            doc["_path"] = str(rpath)
            out.append(doc)
        return out
    return _fallback_loaders()[analysis_id](results_dir)


def _fallback_loaders() -> dict[str, Callable[[Path | None], list[dict[str, Any]]]]:
    def loo_t16(rd: Path | None) -> list[dict[str, Any]]:
        return [d for d in load_t16_size_holdout_pool(rd) if _seed(d) == 7]

    def loo_t16_matched(rd: Path | None) -> list[dict[str, Any]]:
        return [
            d
            for d in load_t16_size_holdout_pool(rd)
            if _seed(d) in T2_PREREGISTERED_BLIND_SEEDS
        ]

    def t16_s7(rd: Path | None) -> list[dict[str, Any]]:
        return [d for d in load_t16_size_holdout_pool(rd) if _seed(d) == 7]

    def t2_map(rd: Path | None) -> list[dict[str, Any]]:
        return load_t2_seed7_mapper_census_pool(rd)

    def pareto_s7(rd: Path | None) -> list[dict[str, Any]]:
        pol = load_policy_receipts(rd) or []
        return [
            d
            for d in pol
            if _seed(d) == 7
            and str(d.get("image_id") or "").upper() in ("T2", "T16")
            and str(d.get("storage_style") or "").lower() != "free"
        ]

    return {
        "t2_calibration": load_calibration_pool,
        "multi_image_calibration": load_multi_image_calibration_pool,
        "loo_train_t2_test_t16": loo_t16,
        "loo_train_t2_test_t16_matched_seeds": loo_t16_matched,
        "loo_train_t16_test_t2": load_t16_calibration_fit_rows,
        "t16_diagnostic_seed7": t16_s7,
        "t16_holdout_all_seeds": lambda rd: load_t16_size_holdout_pool(rd),
        "t16_mixed_model_diagnostic": lambda rd: load_t16_size_holdout_pool(rd),
        "t32_holdout": lambda rd: load_t32_holdout_pool(rd),
        "tournament": lambda rd: __import__(
            "eval.track_c.analysis", fromlist=["load_tournament_scorer_receipts"]
        ).load_tournament_scorer_receipts(rd),
        "paired_replication_pilot7_p8": lambda _: [],
        "paired_replication_t16_p16": lambda _: [],
        "paired_replication_t16_p64": lambda _: [],
        "t2_mapper_policy_seed7": t2_map,
        "timing_pareto_seed7": pareto_s7,
        "seed_replication_t2_diagnostic": load_t2_clean_replication,
        "seed_replication_pilot7_diagnostic": load_pilot7_clean_replication,
    }


def evaluation_membership_summary_table_tex(
    doc: dict[str, Any], *, results_dir: Path | None = None
) -> str:
    """Compact population→role table for paper/track_c (PR #115)."""
    from eval.track_c.analysis import load_t2_preregistered_blind_pool

    pops = doc.get("populations") or {}

    def nrow(key: str) -> int:
        return len((pops.get(key) or {}).get("receipts") or [])

    t16_cal_rows = nrow("multi_image_calibration") - nrow("t2_calibration")
    t2_blind_n = len(load_t2_preregistered_blind_pool(results_dir))
    lines = [
        "% auto-generated from evaluation_membership.json; evidence: measured_eda / projected per row",
        r"\begin{tabular}{@{}p{0.40\linewidth}r p{0.18\linewidth}@{}}",
        r"\toprule",
        "Population (ADR-119) & $n$ & Role \\\\",
        r"\midrule",
        f"Production grouped-ridge fit & {nrow('multi_image_calibration')} & Fit \\\\",
        f"T16 cal-width rows in LOO train & {t16_cal_rows} & Fit (LOO) \\\\",
        f"T2 \\texttt{{holdout\\_width}} scoring & {t2_blind_n} & Score \\\\",
        f"LOO T2$\\rightarrow$T16 (seed 7) & {nrow('loo_train_t2_test_t16')} & Score \\\\",
        f"T16 \\texttt{{holdout\\_size}} (all seeds) & {nrow('t16_holdout_all_seeds')} & Score / diagnostic \\\\",
        f"T32 sealed holdout & {nrow('t32_holdout')} & Score (replay freeze) \\\\",
        f"Tournament scorer (results+T32) & {nrow('tournament')} & Score (policy) \\\\",
        f"PILOT7 $P{{=}}8$ paired replication & {nrow('paired_replication_pilot7_p8')} & Replication \\\\",
        f"T16 $P{{=}}16$ paired replication & {nrow('paired_replication_t16_p16')} & Replication \\\\",
        f"T16 $P{{=}}64$ INIT-S vs BRAM (ten seeds) & {nrow('paired_replication_t16_p64')} & Replication \\\\",
        r"\bottomrule",
        r"\end{tabular}",
    ]
    return "\n".join(lines) + "\n"


def write_evaluation_membership(
    *,
    results_dir: Path | None = None,
    out_path: Path | None = None,
) -> Path:
    out_path = out_path or DEFAULT_MANIFEST
    out_path.parent.mkdir(parents=True, exist_ok=True)
    from eval.track_c.repo_paths import write_generated_json

    doc = build_evaluation_membership(results_dir)
    write_generated_json(out_path, doc)
    tex_path = out_path.parent / "table_evaluation_membership.tex"
    tex_path.write_text(evaluation_membership_summary_table_tex(doc, results_dir=results_dir))
    return out_path


def assert_membership_file(path: Path | None = None) -> None:
    path = path or DEFAULT_MANIFEST
    doc = json.loads(path.read_text())
    for name, pop in (doc.get("populations") or {}).items():
        rows = pop.get("receipts") or []
        _assert_population(name, rows)