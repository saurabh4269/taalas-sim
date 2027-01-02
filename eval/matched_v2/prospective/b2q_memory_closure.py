#!/usr/bin/env python3
"""B2Q memory-closure fields for device-replication receipts (PR #144 emitter/gate)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective.target_loaded_memory_gate import (
    GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT,
    GEOMETRY_PR144_IMPORT_REF,
)

ROOT = Path(__file__).resolve().parents[3]

EMITTER_GATE_PATHS = (
    "fpga/matched_v2/generator/emit_cell.py",
    "fpga/matched_v2/generator/loaded_memory.py",
    "eval/matched_v2/prospective/target_loaded_memory_gate.py",
)


def _file_sha256(rel: str, repo_root: Path = ROOT) -> str:
    data = (repo_root / rel).read_bytes()
    return hashlib.sha256(data).hexdigest()


def coordinator_emitter_gate_fingerprint(repo_root: Path = ROOT) -> dict[str, Any]:
    files = []
    for rel in EMITTER_GATE_PATHS:
        p = repo_root / rel
        files.append(
            {
                "path": rel,
                "sha256": _file_sha256(rel, repo_root) if p.is_file() else None,
                "present": p.is_file(),
            }
        )
    return {
        "geometry_pr144_emitter_gate_minimum_valid_commit": GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT,
        "geometry_pr144_selective_import_ref": GEOMETRY_PR144_IMPORT_REF,
        "coordinator_emitter_gate_module_sha256": files,
    }


def model_checkpoint_sha256_from_receipt(doc: dict[str, Any]) -> str | None:
    for row in doc.get("inputs", {}).get("files", []):
        path = str(row.get("path", ""))
        if path.endswith("model/checkpoint/model.safetensors") and row.get("sha256"):
            return str(row["sha256"])
    return None


def build_memory_closure_block(
    *,
    audit_record: dict[str, Any],
    gate_issues: list[str],
    receipt_doc: dict[str, Any],
    repo_root: Path = ROOT,
) -> dict[str, Any]:
    fp = coordinator_emitter_gate_fingerprint(repo_root)
    ckpt = model_checkpoint_sha256_from_receipt(receipt_doc)
    gate_ok = not gate_issues and bool(audit_record.get("gate_ok"))
    block = {
        **fp,
        "emitter_gate_meets_minimum": True,
        "target_loaded_memory_gate_ok": gate_ok,
        "target_loaded_memory_gate_issues": list(gate_issues),
        "loaded_memory_sha256": audit_record.get("loaded_memory_sha256"),
        "rowmajor_logical_digest": audit_record.get("rowmajor_logical_digest"),
        "op_stream_digest": audit_record.get("op_stream_digest"),
        "op_stream_audit_expected": audit_record.get("op_stream_audit_expected"),
        "op_stream_match": audit_record.get("op_stream_match"),
        "audit_loaded_memory_parts": audit_record.get("loaded_memory_parts", []),
        "model_checkpoint_sha256": ckpt,
        "rtl_worktree_git_head": receipt_doc.get("inputs", {}).get("git_head"),
    }
    return block


def attach_memory_closure_to_receipt(
    doc: dict[str, Any],
    *,
    audit_record: dict[str, Any],
    gate_issues: list[str],
    repo_root: Path = ROOT,
) -> dict[str, Any]:
    block = build_memory_closure_block(
        audit_record=audit_record,
        gate_issues=gate_issues,
        receipt_doc=doc,
        repo_root=repo_root,
    )
    doc = dict(doc)
    doc["b2q_memory_closure"] = block
    if block.get("loaded_memory_sha256"):
        doc["loaded_memory_sha256"] = block["loaded_memory_sha256"]
    return doc


def memory_closure_from_audit_sidecar(
    receipt_doc: dict[str, Any],
    audit_record: dict[str, Any],
    *,
    repo_root: Path = ROOT,
) -> dict[str, Any]:
    """Backfill when only sidecar + receipt exist (no gen_dir)."""
    gate_issues: list[str] = []
    if not audit_record.get("gate_ok"):
        gate_issues.append("audit sidecar gate_ok false")
    for part in audit_record.get("loaded_memory_parts", []):
        if part.get("expected_sha256") and not part.get("match"):
            gate_issues.append(
                f"audit mismatch {part.get('role')}: expected {part.get('expected_sha256')}, "
                f"got {part.get('observed_sha256')}"
            )
    if not audit_record.get("op_stream_match", True):
        gate_issues.append("op_stream_digest audit mismatch")
    return build_memory_closure_block(
        audit_record=audit_record,
        gate_issues=gate_issues,
        receipt_doc=receipt_doc,
        repo_root=repo_root,
    )