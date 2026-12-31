#!/usr/bin/env python3
"""Uniform datapath/INIT gate policy for POST-HOC sensitivity (ADR-118)."""

from __future__ import annotations

from typing import Any


def prospective_style_datapath_exclusion(receipt: dict[str, Any]) -> str | None:
    """Match ``score_prospective_v1._primary_scoring_exclusion`` datapath/INIT rules only."""
    style = str(receipt.get("storage_style") or "").lower()
    if style == "free":
        return "free_diagnostic_excluded"
    if not receipt.get("route_completed"):
        if style == "logic_inferred":
            return "logic_inferred_datapath_pruned"
        return "route_incomplete"
    res = receipt.get("resources") or {}
    if res.get("datapath_gate_ok") is False:
        return "datapath_gate_failed"
    if res.get("init_gate_ok") is False:
        return "init_gate_failed"
    if receipt.get("timing_met") is False:
        return "timing_miss"
    return None


def t32_holdout_datapath_extra(receipt: dict[str, Any]) -> str | None:
    """Prospective-style datapath/INIT check layered on ``t32_holdout._exclusion_reason`` rules."""
    style = str(receipt.get("storage_style") or "").lower()
    if style == "free":
        return None
    res = receipt.get("resources") or {}
    if res.get("datapath_gate_ok") is False:
        return "datapath_gate_failed"
    if res.get("init_gate_ok") is False:
        return "init_gate_failed"
    return None