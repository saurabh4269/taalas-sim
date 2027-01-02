#!/usr/bin/env python3
"""Receipt helpers: stall-calibration arms and overall_pass audit."""

from __future__ import annotations

from typing import Any

from fpga.matched_v2.reuse.negative_control_semantics import negative_control_pass

CALIBRATION_ARM_KEYS = (
    "patched_decode_b2q_golden",
    "rtl_emit_b2q_no_patch",
    "unpatched_parent_t16",
)

REQUIRED_POSITIVE_SIM_KEYS = (
    "exhaustive_mac_scoreboard",
    "stall_backpressure_reset",
)

REQUIRED_NEGATIVE_CONTROL_KEYS = (
    "neg_flip_coeff_bit",
    "neg_swapped_patch_sites",
    "neg_unpatched_template",
)


def calibration_arm_pass(cal: dict[str, Any], key: str) -> bool | None:
    sub = cal.get(key)
    if not isinstance(sub, dict):
        return None
    return bool(sub.get("pass"))


def calibration_all_arms_pass(cal: dict[str, Any]) -> tuple[bool, dict[str, bool]]:
    """True only when every calibration arm dict exists and pass is true."""
    arm_pass: dict[str, bool] = {}
    for key in CALIBRATION_ARM_KEYS:
        got = calibration_arm_pass(cal, key)
        if got is None:
            arm_pass[key] = False
        else:
            arm_pass[key] = got
    return all(arm_pass.values()), arm_pass


def audit_overall_pass(row: dict[str, Any]) -> tuple[bool, dict[str, Any]]:
    """Recompute overall_pass: AND of decode, positives, stall suite, all cal arms, negatives."""
    patch = row.get("reconstruction") or {}
    pos = row.get("positive_simulation") or {}
    cal = row.get("stall_calibration") or {}
    negs = row.get("negative_controls") or {}

    decode_ok = bool(patch.get("decode_ok"))
    positive_ok = True
    positive_detail: dict[str, bool] = {}
    for key in REQUIRED_POSITIVE_SIM_KEYS:
        block = pos.get(key)
        ok = isinstance(block, dict) and block.get("pass") is True
        positive_detail[key] = ok
        positive_ok = positive_ok and ok
    cal_ok, arm_pass = calibration_all_arms_pass(cal)
    neg_ok = True
    for key in REQUIRED_NEGATIVE_CONTROL_KEYS:
        block = negs.get(key)
        if not isinstance(block, dict):
            neg_ok = False
            continue
        if not negative_control_pass(block, key=key):
            neg_ok = False

    components: dict[str, Any] = {
        "decode_ok": decode_ok,
        "positive_simulation": positive_ok,
        "positive_simulation_blocks": positive_detail,
        "stall_calibration_all": cal_ok,
        "stall_calibration_arms": arm_pass,
        "negative_controls": neg_ok,
    }
    overall = decode_ok and positive_ok and cal_ok and neg_ok
    return overall, components


def negative_control_mac_mismatches(nc: dict[str, Any]) -> int:
    """MAC mismatch count from dut_cosim or flat cosim row (flip/unpatched)."""
    dut = nc.get("dut_cosim")
    if isinstance(dut, dict) and "mac_mismatches" in dut:
        return int(dut.get("mac_mismatches") or 0)
    if "mac_mismatches" in nc:
        return int(nc.get("mac_mismatches") or 0)
    return 0


def assert_overall_matches_audit(row: dict[str, Any]) -> None:
    computed, audit = audit_overall_pass(row)
    if bool(row.get("overall_pass")) != computed:
        raise AssertionError(
            f"overall_pass={row.get('overall_pass')} != audited {computed}: {audit}"
        )
    stored = row.get("overall_pass_audit")
    if isinstance(stored, dict):
        if stored.get("stall_calibration_arms") != audit.get("stall_calibration_arms"):
            raise AssertionError("overall_pass_audit stall arms stale vs recompute")