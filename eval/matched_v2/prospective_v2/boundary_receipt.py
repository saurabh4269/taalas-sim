"""Yosys-stage receipts for preregistered degenerate BRAM constant-fold boundary (MI2_DEG_Z)."""

from __future__ import annotations

from typing import Any

BOUNDARY_KIND = "degenerate_bram_constant_fold"
BOUNDARY_IMAGE = "MI2_DEG_Z"


def is_yosys_boundary_receipt(doc: dict[str, Any]) -> bool:
    block = doc.get("prospective_v2_boundary") or {}
    return (
        block.get("kind") == BOUNDARY_KIND
        and doc.get("image_id") == BOUNDARY_IMAGE
        and doc.get("storage_style") == "bram"
    )


def validate_yosys_boundary_receipt(doc: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    if not is_yosys_boundary_receipt(doc):
        issues.append("missing or invalid prospective_v2_boundary block")
    if doc.get("route_completed") is not False:
        issues.append("route_completed must be false for yosys boundary")
    stages = doc.get("stages") or {}
    syn = (stages.get("synthesis") or {}).get("exit_code")
    if syn != 0:
        issues.append(f"synthesis exit_code expected 0, got {syn!r}")
    rout = stages.get("routing")
    if isinstance(rout, dict) and rout.get("exit_code") not in (None, 125, "skipped"):
        if rout.get("status") != "skipped_degenerate_bram":
            issues.append("routing stage must be skipped for boundary")
    gates = doc.get("post_synth_gates") or {}
    fpc = gates.get("family_primitive_check") or {}
    if fpc.get("family") != "bram":
        issues.append("family_primitive_check.family must be bram")
    if (fpc.get("ramb36") or 0) != 0 or (fpc.get("ramb18") or 0) != 0:
        issues.append("boundary expects Yosys RAMB primitives folded to zero")
    res = doc.get("resources") or {}
    rb = res.get("routed_physical_bels") or {}
    lutx = rb.get("slice_lutx", res.get("slice_lutx"))
    if not isinstance(lutx, (int, float)) or lutx <= 0:
        issues.append("yosys slice_lutx must be > 0 in resources")
    bram = rb.get("ramb36e1")
    if bram is None:
        bram = res.get("ramb36_equiv")
    if bram not in (0, 0.0):
        issues.append(f"boundary packed bram must be 0 (got {bram!r})")
    return issues


def annotate_yosys_boundary_receipt(
    doc: dict[str, Any], *, gates: dict[str, Any], p: int
) -> dict[str, Any]:
    """Fill boundary fields and yosys-only packed triplet for scoring."""
    out = dict(doc)
    cells = (gates.get("family_primitive_check") or {}) | {}
    res = dict(out.get("resources") or {})
    lut_cells = res.get("cells_by_type") or {}
    lutx = sum(int(lut_cells.get(k) or 0) for k in ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2"))
    ffx = sum(
        int(lut_cells.get(k) or 0)
        for k in ("FDRE", "FDCE", "FDPE", "FDSE", "FDRECE", "FDE")
    )
    rb = {
        "slice_lutx": lutx or res.get("slice_lutx"),
        "slice_ffx": ffx or res.get("ff"),
        "ramb36e1": 0,
        "wire_overuse": None,
    }
    res["routed_physical_bels"] = rb
    res["slice_lutx"] = rb["slice_lutx"]
    res["ff"] = rb["slice_ffx"]
    res["ramb36_equiv"] = 0.0
    res["ramb36_equiv_label"] = "yosys_boundary_constant_fold"
    res["routed_fmax_mhz"] = None
    res["routed_fmax_mhz_label"] = "not_routed_boundary"
    out["resources"] = res
    out["route_completed"] = False
    out["route_legal"] = False
    out["terminal_status"] = "yosys_boundary_qualified"
    out["label"] = "yosys_boundary_degenerate"
    out["post_synth_gates"] = gates
    out["prospective_v2_boundary"] = {
        "kind": BOUNDARY_KIND,
        "image_id": BOUNDARY_IMAGE,
        "read_parallelism_p": p,
        "falsification_boundary": True,
        "nextpnr_skipped_reason": "all_zero_image_yosys_constant_fold_bram_primitives_zero",
        "hypothesis_reporting": "H_boundary_degenerate separate from holdout H1 counts",
    }
    stages = dict(out.get("stages") or {})
    stages["routing"] = {
        "status": "skipped_degenerate_bram",
        "exit_code": None,
        "evidence": "preregistered_constant_fold_boundary",
    }
    out["stages"] = stages
    out["notes"] = (
        (out.get("notes") or "")
        + " Yosys-stage boundary receipt: BRAM primitives constant-folded to zero; "
        "nextpnr not run (MI2_DEG_Z falsification boundary)."
    ).strip()
    return out