#!/usr/bin/env python3
"""Fail-closed receipt gates for Track C calibration fit and blind validation."""

from __future__ import annotations

import math
import re
from typing import Any, Literal

from eval.experiment_integrity import fit_eligibility
from eval.receipts import SCHEMA_V2, SCHEMA_V2_ALIASES
from eval.s0_matrix import WIDTHS_CALIBRATION

BLIND_PARTITIONS = frozenset(
    {
        "holdout_width",
        "holdout_content",
        "holdout_size",
        "holdout_content",
        "holdout_depth",
        "holdout_large_depth",
        "holdout_image",
        "holdout_schedule",
        "holdout_pressure",
        "holdout_system",
        "holdout_tool",
        "holdout_device",
        "holdout_model",
    }
)

_DIST_RAM_RE = re.compile(r"^(RAM32|RAM64|RAM128|RAM256|RAMD|RAMS)")

FitRejection = str | None
PoolKind = Literal["calibration_fit", "multi_image_calibration_fit", "blind_validation"]


class ReceiptGateError(ValueError):
    """Receipt must not enter the named pool."""


def _cells_by_type(receipt: dict[str, Any]) -> dict[str, int]:
    res = receipt.get("resources") or {}
    yosys = res.get("yosys_synth_cells") or {}
    raw = yosys.get("cells_by_type") or res.get("cells_by_type") or {}
    out: dict[str, int] = {}
    for key, val in raw.items():
        try:
            out[str(key)] = int(val)
        except (TypeError, ValueError):
            continue
    return out


def ram_primitive_counts(receipt: dict[str, Any]) -> tuple[int, int, int]:
    """Return (ramb18, ramb36, distributed_ram_cells) from synthesis inventory."""
    cells = _cells_by_type(receipt)
    ramb18 = int(cells.get("RAMB18E1", 0))
    ramb36 = int(cells.get("RAMB36E1", 0))
    dist = 0
    for ctype, count in cells.items():
        if _DIST_RAM_RE.match(ctype):
            dist += int(count)
    return ramb18, ramb36, dist


def post_adr081_verified(receipt: dict[str, Any]) -> tuple[bool, str | None]:
    """Structural evidence required before any Track C model use (ADR-078–081)."""
    if receipt.get("schema_version") not in SCHEMA_V2_ALIASES:
        return False, "schema_not_v2"

    syn = receipt.get("synthesis_manifest") or {}
    if not isinstance(syn, dict) or not syn.get("sha256"):
        return False, "missing_synthesis_manifest"

    period = (receipt.get("clock") or {}).get("period_ns")
    if period is None:
        period = (receipt.get("configuration") or {}).get("clock", {}).get("period_ns")
    try:
        pns = float(period)
    except (TypeError, ValueError):
        return False, "clock_period_not_finite"
    if not math.isfinite(pns) or pns <= 0:
        return False, "clock_period_not_finite"

    if not receipt.get("route_completed"):
        return False, "route_incomplete"
    bel = (receipt.get("resources") or {}).get("routed_physical_bels") or {}
    if bel.get("label") != "measured_eda":
        return False, "missing_routed_physical_bels"
    if bel.get("slice_lutx") is None:
        return False, "missing_routed_physical_bels"

    style = str(receipt.get("storage_style") or "").lower()
    r18, r36, dist = ram_primitive_counts(receipt)
    if style == "bram" and (r18 + r36) < 1:
        return False, "pre_adr080_bram_lut_fallback"
    if style in ("dist", "lutram") and dist < 1:
        return False, "pre_adr080_dist_lut_fallback"

    return True, None


def assert_pool_receipt(
    receipt: dict[str, Any],
    pool: PoolKind,
    *,
    require_fit_eligible: bool = True,
) -> None:
    """Fail closed when a receipt violates partition or integrity rules."""
    partition = str(receipt.get("partition") or "")
    style = str(receipt.get("storage_style") or "").lower()

    if pool == "calibration_fit":
        if partition != "calibration":
            raise ReceiptGateError(f"partition={partition!r} not allowed for calibration fit")
        if receipt.get("route_completed") and receipt.get("timing_met") is False:
            raise ReceiptGateError("timing_miss excluded from calibration fit")
    elif pool == "multi_image_calibration_fit":
        if receipt.get("route_completed") and receipt.get("timing_met") is False:
            raise ReceiptGateError("timing_miss excluded from calibration fit")
        if not _multi_image_calibration_partition_ok(receipt):
            raise ReceiptGateError(
                f"partition={partition!r} / image not allowed for multi-image calibration fit"
            )
    else:
        if partition not in BLIND_PARTITIONS:
            raise ReceiptGateError(f"partition={partition!r} not a blind validation partition")

    if partition in ("historical", "exploratory", "development"):
        raise ReceiptGateError(f"partition={partition!r} excluded from Track C pools")

    if str(receipt.get("image_id")) == "PILOT7":
        raise ReceiptGateError("PILOT7 development image excluded from model pools")

    if style == "free":
        raise ReceiptGateError("FREE diagnostic arm excluded from model pools")

    if pool == "blind_validation":
        # Holdout partitions are fit_eligible=false by S0 matrix policy (holdout_partition).
        require_fit_eligible = False
        eligible, reason = fit_eligibility(receipt)
        if not eligible and reason not in ("holdout_partition", None):
            raise ReceiptGateError(f"fit_eligible=false ({reason})")
    elif require_fit_eligible:
        if pool == "multi_image_calibration_fit" and _multi_image_calibration_partition_ok(
            receipt
        ):
            require_fit_eligible = False
    if require_fit_eligible and pool != "blind_validation":
        eligible, reason = fit_eligibility(receipt)
        if not eligible:
            raise ReceiptGateError(f"fit_eligible=false ({reason})")

    ok, why = post_adr081_verified(receipt)
    if not ok:
        raise ReceiptGateError(why or "post_adr081_verification_failed")


def _multi_image_calibration_partition_ok(receipt: dict[str, Any]) -> bool:
    iid = str(receipt.get("image_id") or "").upper()
    partition = str(receipt.get("partition") or "")
    p = int(receipt.get("read_parallelism_p") or 0)
    if iid == "T2" and partition == "calibration":
        return True
    if iid == "T16" and is_t16_clean_v1(receipt) and p in WIDTHS_CALIBRATION:
        return partition in ("calibration", "holdout_size")
    return False


def calibration_fit_eligible(receipt: dict[str, Any]) -> tuple[bool, FitRejection]:
    try:
        assert_pool_receipt(receipt, "calibration_fit")
    except ReceiptGateError as exc:
        return False, str(exc)
    return True, None


def multi_image_calibration_fit_eligible(receipt: dict[str, Any]) -> tuple[bool, FitRejection]:
    try:
        assert_pool_receipt(receipt, "multi_image_calibration_fit")
    except ReceiptGateError as exc:
        return False, str(exc)
    return True, None


def blind_validation_eligible(receipt: dict[str, Any]) -> tuple[bool, FitRejection]:
    try:
        assert_pool_receipt(receipt, "blind_validation", require_fit_eligible=False)
    except ReceiptGateError as exc:
        return False, str(exc)
    return True, None


def cohort_attempt_tag(receipt: dict[str, Any]) -> str | None:
    for blob in (
        str(receipt.get("source") or ""),
        str(receipt.get("_path") or ""),
        str(receipt.get("attempt_id") or ""),
    ):
        for tag in (
            "t2_clean_v1",
            "t16_clean_v1",
            "t32_clean_v1",
            "pilot7_clean_v1",
            "pr16_prospective_v1",
        ):
            if tag in blob:
                return tag
    return None


def is_t2_clean_v1(receipt: dict[str, Any]) -> bool:
    if str(receipt.get("image_id")) != "T2":
        return False
    if cohort_attempt_tag(receipt) == "t2_clean_v1":
        return True
    path = str(receipt.get("_path") or receipt.get("source") or "")
    return "t2_clean_v1" in path


def is_t16_clean_v1(receipt: dict[str, Any]) -> bool:
    if str(receipt.get("image_id")) != "T16":
        return False
    if cohort_attempt_tag(receipt) == "t16_clean_v1":
        return True
    path = str(receipt.get("_path") or receipt.get("source") or "")
    return "t16_clean_v1" in path


def is_t32_clean_v1(receipt: dict[str, Any]) -> bool:
    if str(receipt.get("image_id")) != "T32":
        return False
    if cohort_attempt_tag(receipt) == "t32_clean_v1":
        return True
    path = str(receipt.get("_path") or receipt.get("source") or "")
    return "t32_clean_v1" in path


def is_pilot7_clean_v1(receipt: dict[str, Any]) -> bool:
    if str(receipt.get("image_id")) != "PILOT7":
        return False
    if cohort_attempt_tag(receipt) == "pilot7_clean_v1":
        return True
    path = str(receipt.get("_path") or receipt.get("source") or "")
    return "pilot7_clean_v1" in path