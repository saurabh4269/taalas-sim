#!/usr/bin/env python3
"""WP02-bound synthesis closure checks (Codex audit #177 / WP03 resolved_sources)."""

from __future__ import annotations

from typing import Any

# WP02 acceptance record artifact_sha256 (single-slot @ 0a5d430).
MATCHED_WEIGHT_UNIT_SHA256 = (
    "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"
)
EMIT_OOC_PY_SHA256 = (
    "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
)
MATCHED_WEIGHT_UNIT_REL = "fpga/matched_v2/rtl/matched_weight_unit.sv"
EMIT_OOC_REL = "fpga/matched_v2/generator/emit_ooc.py"

FORBIDDEN_CHECKOUT_MARKERS = (
    "taalas-sim-wp03",
    "taalas-sim-exec",
    "/agent/repos/taalas-sim-wp03",
)

WP02_ACCEPTANCE_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
WP02_PROTOTYPE_RTL_SHA = "bfaa8c9fd979547c6488d31fec908bd5f2688f19"
PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256 = (
    "694e3a25f255cd38795cc79b15ee733be02591549045faddd6d9b580ec277cb2"
)


def resolved_sources_blob(doc: dict[str, Any]) -> dict[str, Any] | None:
    rs = doc.get("resolved_sources")
    if isinstance(rs, dict) and rs:
        return rs
    inputs = doc.get("inputs") or {}
    rs = inputs.get("resolved_sources")
    if isinstance(rs, dict) and rs:
        return rs
    return None


def _norm_path(p: str) -> str:
    return p.replace("\\", "/")


def _file_entries(rs: dict[str, Any]) -> list[dict[str, Any]]:
    files = rs.get("files")
    if not isinstance(files, list):
        return []
    return [f for f in files if isinstance(f, dict)]


def _find_by_suffix(entries: list[dict[str, Any]], suffix: str) -> dict[str, Any] | None:
    suffix = suffix.lstrip("/")
    for entry in entries:
        for key in ("rel_path", "path", "repo_path"):
            val = entry.get(key)
            if isinstance(val, str) and _norm_path(val).endswith(suffix):
                return entry
        ap = entry.get("abs_path") or entry.get("absolute_path")
        if isinstance(ap, str) and _norm_path(ap).endswith(suffix):
            return entry
    return None


def _path_inside_checkout(path: str, checkout_root: str) -> bool:
    path = _norm_path(path)
    root = _norm_path(checkout_root).rstrip("/")
    if path.startswith(root + "/") or path == root:
        return True
    # Repo-relative path (no leading slash) is OK when checkout_root is set.
    if not path.startswith("/") and ".." not in path.split("/"):
        return True
    return False


def validate_bound_resolved_sources(
    doc: dict[str, Any],
    *,
    matched_weight_unit_sha256: str | None = None,
) -> list[str]:
    """Return issues; empty list means WP03-bound closure satisfied."""
    unit_expected = matched_weight_unit_sha256 or MATCHED_WEIGHT_UNIT_SHA256
    issues: list[str] = []
    rs = resolved_sources_blob(doc)
    if rs is None:
        return ["missing resolved_sources (WP03 bound runner required)"]

    checkout = rs.get("run_checkout_root") or rs.get("checkout_root")
    if not isinstance(checkout, str) or not checkout.strip():
        issues.append("resolved_sources.run_checkout_root missing")
    else:
        checkout_n = _norm_path(checkout).rstrip("/")
        for marker in FORBIDDEN_CHECKOUT_MARKERS:
            if marker in checkout_n:
                issues.append(f"run_checkout_root references foreign tree ({marker})")

    if rs.get("clean_tree") is not True:
        issues.append(
            f"resolved_sources.clean_tree must be true (got {rs.get('clean_tree')!r})"
        )
    if doc.get("inputs", {}).get("git_dirty") is True:
        issues.append("inputs.git_dirty must be false for bound runs")
    if rs.get("git_dirty") is True:
        issues.append("resolved_sources.git_dirty must be false")

    entries = _file_entries(rs)
    if not entries:
        issues.append("resolved_sources.files empty")

    unit = _find_by_suffix(entries, MATCHED_WEIGHT_UNIT_REL)
    if unit is None:
        issues.append(f"resolved_sources missing {MATCHED_WEIGHT_UNIT_REL}")
    elif unit.get("sha256") != unit_expected:
        issues.append(
            f"{MATCHED_WEIGHT_UNIT_REL} sha256 "
            f"expected {unit_expected}, got {unit.get('sha256')!r}"
        )

    emit = _find_by_suffix(entries, EMIT_OOC_REL)
    if emit is None:
        issues.append(f"resolved_sources missing {EMIT_OOC_REL}")
    elif emit.get("sha256") != EMIT_OOC_PY_SHA256:
        issues.append(
            f"{EMIT_OOC_REL} sha256 expected {EMIT_OOC_PY_SHA256}, got {emit.get('sha256')!r}"
        )

    for entry in entries:
        for key in ("path", "rel_path", "repo_path", "abs_path", "absolute_path"):
            val = entry.get(key)
            if not isinstance(val, str):
                continue
            val_n = _norm_path(val)
            for marker in FORBIDDEN_CHECKOUT_MARKERS:
                if marker in val_n:
                    issues.append(f"foreign path in resolved_sources ({key}={val_n})")
                    break
            if checkout and val_n.startswith("/"):
                if not _path_inside_checkout(val_n, str(checkout)):
                    issues.append(f"path outside run_checkout_root: {val_n}")

    tools = rs.get("tools")
    if not isinstance(tools, dict) or not tools:
        issues.append("resolved_sources.tools missing (yosys/nextpnr/chipdb digests)")
    else:
        for required in ("yosys", "nextpnr_xilinx", "chipdb"):
            block = tools.get(required)
            if not isinstance(block, dict):
                issues.append(f"resolved_sources.tools.{required} missing")
            elif not block.get("sha256") and not block.get("digest_sha256"):
                issues.append(f"resolved_sources.tools.{required} missing sha256 digest")

    gates = rs.get("gates")
    if not isinstance(gates, dict):
        issues.append("resolved_sources.gates missing")
    else:
        tag_resize = gates.get("tag_resize_detected", gates.get("tag_resize"))
        if tag_resize is True:
            issues.append("tag_resize gate failed (TAG_W resizing detected)")
        if gates.get("tag_resize_ok") is False:
            issues.append("tag_resize_ok is false")
        fpc = gates.get("family_primitive_check")
        if isinstance(fpc, dict):
            if fpc.get("passed") is not True:
                issues.append("family_primitive_check.passed is not true")
        elif fpc is not None and fpc is not True:
            issues.append("family_primitive_check must pass")

    return issues


def _wp02_acceptance_sha(doc: dict[str, Any]) -> str | None:
    val = doc.get("wp02_acceptance_sha")
    if isinstance(val, str) and val:
        return val
    inputs = doc.get("inputs") or {}
    val = inputs.get("wp02_acceptance_sha")
    if isinstance(val, str) and val:
        return val
    rs = resolved_sources_blob(doc)
    if isinstance(rs, dict):
        val = rs.get("wp02_acceptance_sha")
        if isinstance(val, str) and val:
            return val
    return None


def _stage_exit_code(doc: dict[str, Any], stage: str) -> int | None:
    stages = doc.get("stages")
    if isinstance(stages, dict):
        block = stages.get(stage)
        if isinstance(block, dict) and "exit_code" in block:
            try:
                return int(block["exit_code"])
            except (TypeError, ValueError):
                return None
    return None


def validate_qualified_routed_outcome(
    doc: dict[str, Any],
    *,
    acceptance_sha: str | None = None,
) -> list[str]:
    """WP03 proof receipts must be legally routed successes, not source-only stubs."""
    pin_sha = acceptance_sha or WP02_ACCEPTANCE_SHA
    issues: list[str] = []
    terminal = doc.get("terminal_status")
    if terminal != "qualified":
        issues.append(
            f"terminal_status must be 'qualified' (got {terminal!r})"
        )
    if doc.get("route_completed") is not True:
        issues.append("route_completed (top-level) must be true")
    res = doc.get("resources") or {}
    rb = res.get("routed_physical_bels") or {}
    wo = res.get("wire_overuse")
    if wo is None:
        wo = rb.get("wire_overuse")
    if wo not in (0, 0.0):
        issues.append(f"wire_overuse expected 0, got {wo!r}")
    lutx = rb.get("slice_lutx")
    if not isinstance(lutx, (int, float)) or lutx <= 0:
        issues.append(f"routed slice_lutx must be > 0 (got {lutx!r})")
    fmax = res.get("routed_fmax_mhz")
    if fmax is None:
        issues.append("resources.routed_fmax_mhz missing")
    elif not isinstance(fmax, (int, float)) or fmax <= 0:
        issues.append(f"resources.routed_fmax_mhz must be positive (got {fmax!r})")
    yosys_x = _stage_exit_code(doc, "synthesis")
    if yosys_x != 0:
        issues.append(f"yosys exit_code expected 0 (stages.synthesis.exit_code={yosys_x!r})")
    nxp_x = _stage_exit_code(doc, "routing")
    if nxp_x != 0:
        issues.append(
            f"nextpnr exit_code expected 0 (stages.routing.exit_code={nxp_x!r})"
        )
    top_exit = doc.get("exit_code")
    if top_exit is not None and top_exit != 0:
        issues.append(f"top-level exit_code expected 0, got {top_exit!r}")
    sha = _wp02_acceptance_sha(doc)
    if sha != pin_sha:
        issues.append(
            f"wp02_acceptance_sha expected {pin_sha}, got {sha!r}"
        )
    return issues


def validate_bound_core_receipt(
    doc: dict[str, Any],
    *,
    acceptance_sha: str | None = None,
    matched_weight_unit_sha256: str | None = None,
) -> list[str]:
    """Source closure plus qualified routed outcome (WP10 finalize gate)."""
    issues = validate_qualified_routed_outcome(doc, acceptance_sha=acceptance_sha)
    issues.extend(
        validate_bound_resolved_sources(
            doc, matched_weight_unit_sha256=matched_weight_unit_sha256
        )
    )
    return issues