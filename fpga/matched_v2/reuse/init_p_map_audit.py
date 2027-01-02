#!/usr/bin/env python3
"""INIT-P: independent prjxray pin-map path vs parent-learned calibration."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.init_p_lut_pin_perm import LutPinMap, pin_map_from_attributes
from fpga.matched_v2.reuse.init_p_prjxray_calib import (
    build_pin_perm_calib,
    calibrate_from_parent,
    collect_yosys_fasm_pairs,
    discover_global_perm,
)


def _perm_tuple(m: LutPinMap) -> tuple[int | None, ...]:
    return tuple(m.pin_to_logical)


def compare_init_p_learned_vs_independent_pin_perm(
    parent_run: Path,
    parent_doc: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Independent pin_perm from X_ORIG_PORT attributes; learned = calibrate_from_parent pin maps."""
    parent_run = Path(parent_run)
    if parent_doc is None:
        parent_doc = json.loads((parent_run / "routed.json").read_text())
    fasm_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    _cal6, _cal5, learned_rep = calibrate_from_parent(parent_run)
    _, indep_rep = build_pin_perm_calib(parent_doc, fasm_map)
    learned_pin = learned_rep.get("pin_perm") or {}
    indep_calib, _ = build_pin_perm_calib(parent_doc, fasm_map)
    indep_pins = indep_calib.pin_by_lhs if indep_calib else {}
    learned_pins = {}
    if _cal6 and _cal6.method == "pin_perm" and _cal6.pin_by_lhs:
        learned_pins = _cal6.pin_by_lhs
    pairs = collect_yosys_fasm_pairs(parent_doc, fasm_map)
    lut_pairs = [p for p in pairs if p.get("half") == "LUT6_2"]
    global_perm = discover_global_perm(lut_pairs, width=64)
    mism: list[dict[str, Any]] = []
    for lhs in sorted(set(learned_pins) | set(indep_pins)):
        lp = learned_pins.get(lhs)
        ip = indep_pins.get(lhs)
        if not lp or not ip:
            mism.append({"lhs": lhs, "reason": "missing_side"})
            continue
        lm6, lm5 = lp
        im6, im5 = ip
        if _perm_tuple(lm6) != _perm_tuple(im6) or _perm_tuple(lm5) != _perm_tuple(im5):
            mism.append({"lhs": lhs})
    pin_equal = len(mism) == 0 and len(indep_pins) > 0
    return {
        "label": "measured_eda",
        "independent_pin_rep": indep_rep,
        "learned_pin_rep": learned_pin,
        "learned_global_bit_perm_head": (global_perm or {}).get("perm", [])[:16],
        "n_lhs_compared": len(set(learned_pins) | set(indep_pins)),
        "n_pin_perm_equal": len(indep_pins) - len(mism) if pin_equal else 0,
        "n_pin_perm_mismatch": len(mism),
        "mismatch_sample": mism[:12],
        "pass": pin_equal and bool(indep_rep.get("pass")),
        "note": (
            "When calibrate_from_parent uses pin_perm, learned and independent both derive "
            "LUT6/LUT5 X_ORIG_PORT from routed.json attributes; global_bit_perm is the fallback "
            "fingerprint when pin_perm sites fail."
        ),
    }