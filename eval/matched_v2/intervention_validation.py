#!/usr/bin/env python3
"""WP09 intervention receipt checks (loaded memory vs WP04 manifest; not core seal path)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
INTERVENTION_MANIFEST_PATH = (
    ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
)

# Bound T16 P8 init_s s7 control `word_hex.svh` digest (receipt resolved_sources).
CONTROL_WORD_HEX_SVH_SHA256 = (
    "22478b261783233cf5fd8bdbbaeb342a39eb18dab3a2a91ff22e6a9c54c1a78f"
)

MEMORY_BASENAME_SUFFIXES = (".svh", ".hex", ".sv")
MEMORY_BASENAME_MARKERS = (
    "word_hex.svh",
    "weight_words",
    "weight_init_",
    "weight_logic",
    "weight_bram",
    "weight_dist",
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
        if "/intervention_runs/" in p or "rearranged_synthetic" in p:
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
    if gates is not None and "treatment_ne_control_digest" in gates:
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


def _basename(path: str) -> str:
    return path.replace("\\", "/").rsplit("/", 1)[-1]


def memory_load_entries(rs: dict[str, Any]) -> list[dict[str, Any]]:
    entries: list[dict[str, Any]] = []
    for entry in rs.get("files") or []:
        if not isinstance(entry, dict):
            continue
        rel = entry.get("rel_path") or entry.get("path") or entry.get("abs_path")
        if not isinstance(rel, str):
            continue
        base = _basename(rel)
        if base == "word_hex.svh":
            entries.append(entry)
            continue
        if base.startswith("weight_words"):
            entries.append(entry)
            continue
        if base.startswith("weight_init_") or base.startswith("weight_"):
            if base.endswith(".sv") and "weight_init_" in base:
                entries.append(entry)
    return entries


def _manifest_variant_digests(
    manifest: dict[str, Any], variant: str
) -> tuple[str | None, str | None]:
    block = (manifest.get("variants") or {}).get(variant)
    if not isinstance(block, dict):
        return None, None
    return block.get("scheduled_stream_sha256"), block.get("packed_words_sha256")


def validate_intervention_loaded_memory(
    doc: dict[str, Any],
    *,
    path: Path | None = None,
    manifest: dict[str, Any] | None = None,
) -> list[str]:
    """Intervention treatments must load WP04 rearranged bytes, not control memory."""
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

    orig_sched, orig_packed = _manifest_variant_digests(manifest, "original")
    treat_sched, treat_packed = _manifest_variant_digests(manifest, "rearranged_synthetic")
    if not treat_packed or not orig_packed:
        issues.append("intervention manifest missing original/rearranged packed_words_sha256")
        return issues

    rs = _resolved_sources(doc)
    if not isinstance(rs, dict):
        issues.append("intervention receipt missing resolved_sources")
        return issues

    mem_entries = memory_load_entries(rs)
    if not mem_entries:
        issues.append("intervention receipt has no loaded-memory entries in resolved_sources.files")
        return issues

    digests = [e.get("sha256") for e in mem_entries if e.get("sha256")]
    gates = _gates(doc) or {}

    word_hex_digests = [
        e.get("sha256")
        for e in mem_entries
        if _basename(str(e.get("path") or e.get("rel_path") or "")) == "word_hex.svh"
    ]
    if word_hex_digests and all(d == CONTROL_WORD_HEX_SVH_SHA256 for d in word_hex_digests):
        issues.append(
            "word_hex.svh sha256 matches T16 P8 init_s s7 control "
            f"({CONTROL_WORD_HEX_SVH_SHA256}) but variant is rearranged_synthetic"
        )
        if gates.get("treatment_ne_control_digest") is True:
            issues.append(
                "gates.treatment_ne_control_digest=true contradicts control-identical word_hex.svh"
            )

    has_rearranged_packed = treat_packed in digests
    has_rearranged_sched = bool(treat_sched and treat_sched in digests)
    if orig_packed in digests:
        issues.append(
            f"loaded memory digest matches WP04 original packed image ({orig_packed}), "
            "not rearranged_synthetic"
        )
    if treat_sched and orig_sched and orig_sched in digests and treat_sched not in digests:
        issues.append(
            f"loaded memory matches original scheduled stream ({orig_sched}) not treatment "
            f"({treat_sched})"
        )
    if not has_rearranged_packed and not has_rearranged_sched:
        issues.append(
            f"no loaded-memory sha256 matches WP04 rearranged image "
            f"(packed={treat_packed}, scheduled={treat_sched}); "
            f"resolved_sources digests={[d for d in digests if d]}"
        )

    if gates.get("treatment_ne_control_digest") is True and not (
        has_rearranged_packed or has_rearranged_sched
    ):
        issues.append(
            "gates.treatment_ne_control_digest=true but loaded-memory digests do not "
            "include WP04 rearranged packed image"
        )
    if gates.get("treatment_ne_control_digest") is False:
        issues.append("gates.treatment_ne_control_digest is not true for rearranged intervention")

    return issues


def validate_intervention_receipt(
    doc: dict[str, Any],
    *,
    path: Path | None = None,
    manifest: dict[str, Any] | None = None,
) -> list[str]:
    return validate_intervention_loaded_memory(doc, path=path, manifest=manifest)