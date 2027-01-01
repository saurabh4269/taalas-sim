#!/usr/bin/env python3
"""WP09 intervention receipt checks (synthesis-loaded memory; not word_hex.svh metadata)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
INTERVENTION_MANIFEST_PATH = (
    ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
)


def load_intervention_manifest(path: Path = INTERVENTION_MANIFEST_PATH) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(f"missing intervention manifest {path}")
    return json.loads(path.read_text())


def _resolved_sources(doc: dict[str, Any]) -> dict[str, Any] | None:
    rs = doc.get("resolved_sources")
    if isinstance(rs, dict):
        return rs
    return doc.get("inputs", {}).get("resolved_sources")


def _gates(doc: dict[str, Any]) -> dict[str, Any] | None:
    rs = _resolved_sources(doc)
    if isinstance(rs, dict) and isinstance(rs.get("gates"), dict):
        return rs["gates"]
    g = doc.get("gates")
    return g if isinstance(g, dict) else None


def is_intervention_receipt(doc: dict[str, Any], path: Path | None = None) -> bool:
    if path is not None:
        p = str(path).replace("\\", "/")
        if "/intervention_runs/" in p:
            if path.name.startswith("p_storage_") or path.name in (
                "terminal_receipt.json",
                "shadow_receipt.json",
            ):
                return True
        elif "rearranged_synthetic" in p and path.name.startswith("p_storage_"):
            return True
        if "__intervention" in p or "matched_v2_intervention" in p:
            return True
    inputs = doc.get("inputs") or {}
    if inputs.get("intervention_variant") or inputs.get("intervention_id"):
        return True
    if doc.get("intervention_variant") or doc.get("intervention_id"):
        return True
    attempt = str(doc.get("attempt_id") or "")
    if "rearranged" in attempt or "intervention" in attempt:
        return True
    gates = _gates(doc)
    if gates is not None and (
        "treatment_ne_control_loaded_memory" in gates
        or "treatment_ne_control_digest" in gates
    ):
        return True
    return False


def infer_intervention_variant(doc: dict[str, Any], path: Path | None = None) -> str | None:
    for key in ("intervention_variant",):
        val = doc.get(key)
        if isinstance(val, str):
            return val
        val = (doc.get("inputs") or {}).get(key)
        if isinstance(val, str):
            return val
    if path is not None:
        p = str(path).replace("\\", "/")
        if "rearranged_synthetic" in p:
            return "rearranged_synthetic"
        if "/original/" in p or "control" in p:
            return "original"
    return None


def validate_intervention_loaded_memory(
    doc: dict[str, Any],
    *,
    path: Path | None = None,
    manifest: dict[str, Any] | None = None,
) -> list[str]:
    """Intervention treatments must pass loaded-memory gate and WP04 rearranged digests."""
    issues: list[str] = []
    if not is_intervention_receipt(doc, path):
        return issues
    variant = infer_intervention_variant(doc, path)
    if variant != "rearranged_synthetic":
        return issues

    if manifest is None:
        try:
            manifest = load_intervention_manifest()
        except FileNotFoundError as e:
            return [str(e)]

    rearr = (manifest.get("variants") or {}).get("rearranged_synthetic") or {}
    expect_stream = rearr.get("scheduled_stream_sha256")
    expect_words = rearr.get("packed_words_sha256")
    gates = _gates(doc) or {}

    if gates.get("treatment_ne_control_loaded_memory") is False:
        issues.append(
            "gates.treatment_ne_control_loaded_memory=false (treatment ROM bytes match control)"
        )
    if gates.get("treatment_ne_control_digest") is False:
        issues.append("gates.treatment_ne_control_digest=false for rearranged intervention")

    loaded = gates.get("loaded_memory_sha256")
    control_loaded = gates.get("control_loaded_memory_sha256")
    if loaded and control_loaded and loaded == control_loaded:
        issues.append(
            "gates.loaded_memory_sha256 equals control_loaded_memory_sha256 "
            "(synthesis loaded rearranged bytes but digest matches control — see L-185)"
        )

    if expect_words and gates.get("wp04_rearranged_word_digest_ok") is False:
        issues.append("gates.wp04_rearranged_word_digest_ok is false")
    if expect_stream and gates.get("wp04_rearranged_stream_digest_ok") is False:
        issues.append("gates.wp04_rearranged_stream_digest_ok is false")

    inputs = doc.get("inputs") or {}
    word_d = inputs.get("word_digest") or doc.get("word_digest")
    op_d = inputs.get("op_stream_digest") or doc.get("op_stream_digest")
    if expect_words and word_d and word_d != expect_words:
        issues.append(f"receipt word_digest {word_d} != WP04 rearranged {expect_words}")
    if expect_stream and op_d and op_d != expect_stream:
        issues.append(f"receipt op_stream_digest {op_d} != WP04 rearranged {expect_stream}")

    receipt_loaded = inputs.get("loaded_memory_sha256") or doc.get("loaded_memory_sha256")
    if loaded and receipt_loaded and loaded != receipt_loaded:
        issues.append("gates.loaded_memory_sha256 disagrees with receipt loaded_memory_sha256")

    if "treatment_ne_control_loaded_memory" not in gates:
        issues.append("intervention receipt gates missing treatment_ne_control_loaded_memory")

    return issues


def validate_intervention_receipt(
    doc: dict[str, Any],
    *,
    path: Path | None = None,
    manifest: dict[str, Any] | None = None,
) -> list[str]:
    return validate_intervention_loaded_memory(doc, path=path, manifest=manifest)