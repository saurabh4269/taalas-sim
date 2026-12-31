#!/usr/bin/env python3
"""Load taalas-experiment-v2 receipts for Track C with partition gates."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from eval.experiment_integrity import apply_integrity_fields, fit_eligibility
from eval.receipts import SCHEMA_V2, SCHEMA_V2_ALIASES, load_receipt
from eval.track_c.matrix import frozen_matrix
from eval.track_c.calibration_pool import (
    T16_CALIBRATION_IMPLEMENTATION_SEED,
    T16_CALIBRATION_WIDTHS,
    expected_calibration_pool_bytes_sha256,
)
from eval.track_c.receipt_gate import (
    blind_validation_eligible,
    calibration_fit_eligible,
    is_pilot7_clean_v1,
    is_t16_clean_v1,
    is_t2_clean_v1,
    is_t32_clean_v1,
    multi_image_calibration_fit_eligible,
    post_adr081_verified,
)
from eval.track_c.sealed_cohorts import T32_SEALED_ROOT

ROOT = Path(__file__).resolve().parents[2]
RESULTS = ROOT / "results"

def _frozen_multi_image_calibration_reference() -> dict[str, Any]:
    ref = ROOT / "eval" / "track_c" / "t32_replay_reference.json"
    return json.loads(ref.read_text(encoding="utf-8"))


def multi_image_calibration_pool_bytes_sha256(rows: list[dict[str, Any]]) -> str:
    """Stable SHA-256 over sorted receipt basenames + raw bytes (ADR-116 / T32 replay)."""
    pool_hasher = hashlib.sha256()
    for row in sorted(rows, key=lambda r: str(r.get("_path") or "")):
        path = Path(str(row["_path"]))
        pool_hasher.update(path.name.encode("utf-8"))
        pool_hasher.update(path.read_bytes())
    return pool_hasher.hexdigest()


def assert_frozen_production_calibration_pool(rows: list[dict[str, Any]]) -> None:
    ref = _frozen_multi_image_calibration_reference()
    expected_n = int(ref["calibration_row_count"])
    expected_hash = expected_calibration_pool_bytes_sha256()
    if len(rows) != expected_n:
        raise ValueError(
            f"frozen production calibration pool row count {len(rows)}, expected {expected_n}"
        )
    pool_hash = multi_image_calibration_pool_bytes_sha256(rows)
    if pool_hash != expected_hash:
        raise ValueError(
            "frozen production calibration pool bytes hash mismatch: "
            f"got {pool_hash}, expected {expected_hash} "
            "(extra or changed results/ receipts would refit ridge; bump freeze via ADR, not gate)"
        )


def _iter_receipt_paths(directory: Path) -> list[Path]:
    return sorted(directory.glob("p_storage_P*_*.json")) + sorted(
        directory.glob("*_OP_*_P*.json")
    )


def load_receipt_strict(path: Path, *, pool: str = "calibration_fit") -> dict[str, Any]:
    doc = load_receipt(path)
    if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
        raise ValueError(f"{path}: expected schema in {sorted(SCHEMA_V2_ALIASES)!r}")
    doc = apply_integrity_fields(doc)
    from eval.track_c.receipt_gate import assert_pool_receipt

    assert_pool_receipt(doc, pool)  # type: ignore[arg-type]
    return doc


def discover_all_receipts(directory: Path | None = None) -> dict[str, Any]:
    base = directory or RESULTS
    rows: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError) as exc:
            rows.append({"file": path.name, "error": str(exc)})
            continue
        cal_ok, cal_why = calibration_fit_eligible(doc)
        blind_ok, blind_why = blind_validation_eligible(doc)
        post_ok, post_why = post_adr081_verified(doc)
        eligible, reason = fit_eligibility(doc)
        rows.append(
            {
                "file": path.name,
                "configuration_id": doc.get("configuration_id"),
                "partition": doc.get("partition"),
                "image_id": doc.get("image_id"),
                "fit_eligible": eligible,
                "fit_rejection_reason": reason,
                "post_adr081": post_ok,
                "post_adr081_reason": post_why,
                "calibration_fit_ok": cal_ok,
                "calibration_fit_reason": cal_why,
                "blind_validation_ok": blind_ok,
                "blind_validation_reason": blind_why,
            }
        )
    cal_n = sum(1 for r in rows if r.get("calibration_fit_ok"))
    return {
        "receipts": rows,
        "calibration_fit_count": cal_n,
        "eligible_legacy_fit": sum(1 for r in rows if r.get("fit_eligible")),
    }


def discover_track_c_receipts(directory: Path | None = None) -> list[dict[str, Any]]:
    """Legacy helper: matrix-matched v2 receipts that pass generic fit_eligible."""
    base = directory or RESULTS
    allowed = {row["configuration_id"] for row in frozen_matrix()}
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = load_receipt(path)
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        cid = doc.get("configuration_id")
        if cid not in allowed:
            continue
        doc = apply_integrity_fields(doc)
        eligible, _reason = fit_eligibility(doc)
        if not eligible:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_t16_calibration_fit_rows(directory: Path | None = None) -> list[dict[str, Any]]:
    """T16 t16_clean_v1 calibration widths P∈{8,32,64}, implementation seed 7 only (frozen fit).

    Excludes holdout replication corners (e.g. P=64 seeds 1–29 from ADR-115) that share
    the results/ filename glob but are not production-fit rows.
    """
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t16_clean_v1(doc):
            continue
        impl = int((doc.get("seed") or {}).get("implementation") or 0)
        if impl != T16_CALIBRATION_IMPLEMENTATION_SEED:
            continue
        p = int(doc.get("read_parallelism_p") or 0)
        if p not in T16_CALIBRATION_WIDTHS:
            continue
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        ok, _ = multi_image_calibration_fit_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return sorted(out, key=lambda r: str(r.get("_path") or ""))


def load_multi_image_calibration_pool(
    directory: Path | None = None,
    *,
    enforce_frozen_production_pool: bool | None = None,
) -> list[dict[str, Any]]:
    """T2 calibration rows plus T16 calibration-width rows for size-aware ridge fit.

    Membership frozen at ce734aa: 49 T2 + 15 T16 (seed 7 × WIDTHS_CALIBRATION). On the
    committed ``results/`` tree, assertions fail if new receipts would change the fit pool.
    Synthetic/test directories skip enforcement unless explicitly requested.
    """
    base = (directory or RESULTS).resolve()
    if enforce_frozen_production_pool is None:
        enforce_frozen_production_pool = base == RESULTS.resolve()
    t2 = load_calibration_pool(directory)
    t16 = load_t16_calibration_fit_rows(directory)
    rows = sorted(t2 + t16, key=lambda r: str(r.get("_path") or ""))
    if enforce_frozen_production_pool:
        assert_frozen_production_calibration_pool(rows)
    return rows


def load_balanced_multi_image_calibration_pool(
    directory: Path | None = None,
) -> list[dict[str, Any]]:
    """57-row calibration pool: T2 seeds 7/13/29 only (no extra replication seeds).

    Matches the review reconciliation: 45 T2 rows minus 3 timing misses plus 15 T16 cal-width rows.
    """
    allowed = set(T2_PREREGISTERED_BLIND_SEEDS)
    t2: list[dict[str, Any]] = []
    for doc in load_calibration_pool(directory):
        impl = int((doc.get("seed") or {}).get("implementation") or 0)
        if impl in allowed:
            t2.append(doc)
    t16 = load_t16_calibration_fit_rows(directory)
    return t2 + t16


def load_calibration_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t2_clean_v1(doc):
            continue
        ok, _ = calibration_fit_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_blind_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t2_clean_v1(doc):
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


T2_PREREGISTERED_BLIND_SEEDS = (7, 13, 29)


def load_t2_preregistered_blind_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    """T2 holdout_width blind rows for seeds 7/13/29 only (30 receipts; excludes seed-10 replication extras)."""
    allowed = set(T2_PREREGISTERED_BLIND_SEEDS)
    out: list[dict[str, Any]] = []
    for doc in load_blind_pool(directory):
        impl = int((doc.get("seed") or {}).get("implementation") or 0)
        if impl in allowed:
            out.append(doc)
    return out


def load_t2_clean_replication(directory: Path | None = None) -> list[dict[str, Any]]:
    """t2_clean_v1 multi-seed receipts (measured_eda diagnostics, not PILOT7 pools)."""
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        if "t2_clean_v1" not in path.name:
            continue
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not is_t2_clean_v1(doc):
            continue
        if not doc.get("route_completed"):
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_t16_size_holdout_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    """t16_clean_v1 rows stamped holdout_size (blind image-size extrapolation)."""
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t16_clean_v1(doc):
            continue
        if str(doc.get("partition") or "") != "holdout_size":
            continue
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def _iter_sealed_t32_receipt_paths() -> list[Path]:
    if not T32_SEALED_ROOT.is_dir():
        return []
    paths: list[Path] = []
    for seed_dir in sorted(T32_SEALED_ROOT.glob("seed*")):
        if seed_dir.is_dir():
            paths.extend(sorted(seed_dir.glob("p_storage_P*_*.json")))
    return paths


def load_t32_all_sealed_receipts() -> list[dict[str, Any]]:
    """Every sealed t32_clean_v1 receipt (including exclusions)."""
    out: list[dict[str, Any]] = []
    for path in _iter_sealed_t32_receipt_paths():
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t32_clean_v1(doc):
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_tournament_scorer_receipts(directory: Path | None = None) -> list[dict[str, Any]]:
    """Holdout receipts actually passed to tournament scoring (results + sealed T32)."""
    from eval.track_c.tournament import load_tournament_holdout_pool

    base = directory or RESULTS
    return load_tournament_holdout_pool(base) + load_t32_holdout_pool(base)


def load_t32_sealed_nonfree_routed() -> list[dict[str, Any]]:
    """All sealed T32 non-FREE receipts with route_completed (includes timing_miss)."""
    out: list[dict[str, Any]] = []
    for doc in load_t32_all_sealed_receipts():
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        if not doc.get("route_completed"):
            continue
        out.append(doc)
    return out


def count_t2_executed_calibration_timing_misses(directory: Path | None = None) -> list[dict[str, Any]]:
    """T2 t2_clean_v1 timing_miss on executed calibration grid P∈{8,32,64}, seeds 7/13/29 (before fit gate)."""
    from eval.s0_matrix import WIDTHS_CALIBRATION as _W  # noqa: F401 — legacy import guard

    executed_widths = (8, 32, 64)
    allowed = {7, 13, 29}
    base = directory or RESULTS
    misses: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not is_t2_clean_v1(doc):
            continue
        if str(doc.get("partition") or "") != "calibration":
            continue
        p = int(doc.get("read_parallelism_p") or 0)
        if p not in executed_widths:
            continue
        impl = int((doc.get("seed") or {}).get("implementation") or 0)
        if impl not in allowed:
            continue
        if doc.get("route_completed") and doc.get("timing_met") is False:
            doc["_path"] = str(path)
            misses.append(doc)
    return misses


def load_t32_holdout_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    """t32_clean_v1 blind receipts for tournament (timing_met routed; not FREE)."""
    sealed = load_t32_all_sealed_receipts()
    if sealed:
        out: list[dict[str, Any]] = []
        for doc in sealed:
            if str(doc.get("storage_style") or "").lower() == "free":
                continue
            ok, _ = blind_validation_eligible(doc)
            if not ok:
                continue
            out.append(doc)
        return out

    base = directory or RESULTS
    out = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        if not is_t32_clean_v1(doc):
            continue
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_pilot7_clean_replication(directory: Path | None = None) -> list[dict[str, Any]]:
    """pilot7_clean_v1 multi-seed receipts (diagnostic replication, not calibration fit)."""
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        if "pilot7_clean_v1" not in path.name:
            continue
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not is_pilot7_clean_v1(doc):
            continue
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        if not doc.get("route_completed"):
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


_MAPPER_CENSUS_WIDTHS = (4, 8, 16, 32, 64)


def load_t2_seed7_mapper_census_pool(directory: Path | None = None) -> list[dict[str, Any]]:
    """Exactly one routed receipt per (P, family) on T2 t2_clean_v1 implementation seed 7."""
    from eval.track_c.model import FAMILY_ORDER
    from eval.track_c.receipt_gate import post_adr081_verified

    out: list[dict[str, Any]] = []
    seen: set[tuple[int, str]] = set()
    for doc in load_t2_clean_replication(directory):
        if str(doc.get("image_id")) != "T2":
            continue
        if not is_t2_clean_v1(doc):
            continue
        impl = int((doc.get("seed") or {}).get("implementation") or 0)
        if impl != 7:
            continue
        style = str(doc.get("storage_style") or "").lower()
        if style not in FAMILY_ORDER:
            continue
        p = int(doc.get("read_parallelism_p") or 0)
        if p not in _MAPPER_CENSUS_WIDTHS:
            continue
        ok, why = post_adr081_verified(doc)
        if not ok:
            raise ValueError(f"mapper census receipt failed post_adr081 ({why}): {doc.get('configuration_id')}")
        key = (p, style)
        if key in seen:
            raise ValueError(
                f"duplicate mapper census key (P={p}, family={style}): {doc.get('configuration_id')}"
            )
        seen.add(key)
        out.append(doc)
    return sorted(out, key=lambda r: (int(r.get("read_parallelism_p") or 0), str(r.get("storage_style"))))


def load_free_diagnostic_receipts(directory: Path | None = None) -> list[dict[str, Any]]:
    """FREE-arm receipts for matched common-datapath baselines (diagnostic only)."""
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if str(doc.get("storage_style") or "").lower() != "free":
            continue
        if not doc.get("route_completed"):
            continue
        if not is_t2_clean_v1(doc) and not is_t16_clean_v1(doc) and not is_pilot7_clean_v1(doc):
            continue
        doc["_path"] = str(path)
        out.append(doc)
    return out


def load_policy_receipts(directory: Path | None = None) -> list[dict[str, Any]]:
    """Routed post-ADR-081 receipts for mapper policy (calibration or blind only)."""
    base = directory or RESULTS
    out: list[dict[str, Any]] = []
    for path in _iter_receipt_paths(base):
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if doc.get("schema_version") not in SCHEMA_V2_ALIASES:
            continue
        cal_ok, _ = calibration_fit_eligible(doc)
        blind_ok, _ = blind_validation_eligible(doc)
        if not (cal_ok or blind_ok):
            continue
        out.append(doc)
    return out


def summarize_eligibility(directory: Path | None = None) -> dict[str, Any]:
    return discover_all_receipts(directory)