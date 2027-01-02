#!/usr/bin/env python3
"""Negative-control pass rules and MAC vs scoreboard definitions (Task A cosim)."""

from __future__ import annotations

from typing import Any

MAC_VS_SCOREBOARD = (
    "mac_mismatches: per-response check that DUT partial MAC lanes match the "
    "partial ops implied by the DUT-reported trit_word and the driven activation "
    "(internal RTL consistency). scoreboard_mismatches: golden B2Q contract — "
    "DUT trit_word must equal the checkpoint coefficient word for that transaction; "
    "also ordering, activation alignment, fatal/error responses."
)

MAC_VS_SCOREBOARD_HARNESS_NOTE = (
    "PR #207 verified-update negatives compared MAC against golden checkpoint "
    "weights or used EDA FASM literals that perturbed decode with large trit_mm; "
    "Task A patched-impl cosim (ADR-163) keeps MAC self-consistent and requires "
    "scoreboard payload mismatch (or MAC/fatal) to prove the corrupted storage "
    "was loaded into the DUT."
)


def dut_corruption_trit_mismatch(nc: dict[str, Any]) -> int | None:
    corr = nc.get("dut_corruption")
    if isinstance(corr, dict) and "trit_mismatch_16384" in corr:
        return int(corr.get("trit_mismatch_16384") or 0)
    if nc.get("dut_corruption_trit_mismatch_16384") is not None:
        return int(nc["dut_corruption_trit_mismatch_16384"])
    return None


def dut_cosim_detected(nc: dict[str, Any]) -> bool:
    dut = nc.get("dut_cosim")
    if not isinstance(dut, dict):
        dut = nc
    if dut.get("status") in ("blocked", "skipped"):
        return False
    if "detected" in dut:
        return bool(dut["detected"])
    mac = int(dut.get("mac_mismatches") or 0)
    sb = int(dut.get("scoreboard_mismatches") or dut.get("mismatch_count") or 0)
    return mac > 0 or sb > 0


def negative_control_pass(nc: dict[str, Any], *, key: str) -> bool:
    """Pass only when applied storage corruption is detected in DUT cosim."""
    if not isinstance(nc, dict):
        return False
    if key == "neg_swapped_patch_sites":
        tri = dut_corruption_trit_mismatch(nc)
        if tri is not None and tri <= 0:
            return False
    if not dut_cosim_detected(nc):
        return False
    return True


def apply_negative_pass(nc: dict[str, Any], *, key: str) -> None:
    nc["negative_control_pass"] = negative_control_pass(nc, key=key)