"""Load WP04 frozen intervention manifests for WP02 generator / WP09 runners."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Literal

from fpga.p_storage.layout import pack_words

from eval.matched_v2.intervention.histogram_regularity import PRIMARY_P, scheduled_stream_sha256

VariantId = Literal["original", "rearranged_synthetic"]

MANIFEST_REL = Path("results/matched_v2/intervention_definition/intervention_manifest.json")


def default_manifest_path(repo_root: Path) -> Path:
    return repo_root / MANIFEST_REL


def load_manifest(path: Path) -> dict[str, Any]:
    data = json.loads(path.read_text())
    if data.get("intervention_id") != "histogram_preserving_regularity_v1":
        raise ValueError(f"unsupported intervention_id in {path}")
    return data


def variant_record(manifest: dict[str, Any], variant: VariantId) -> dict[str, Any]:
    try:
        return manifest["variants"][variant]
    except KeyError as exc:
        raise KeyError(f"unknown intervention variant {variant!r}") from exc


def scheduled_codes_path(repo_root: Path, manifest: dict[str, Any], variant: VariantId) -> Path:
    rec = variant_record(manifest, variant)
    arts = rec.get("artifacts") or {}
    for key, rel in arts.items():
        if key.endswith(".codes"):
            return repo_root / rel
    raise FileNotFoundError(f"no scheduled .codes artifact for variant {variant}")


def read_scheduled_codes(path: Path) -> list[int]:
    raw = path.read_bytes()
    if len(raw) != 16_384:
        raise ValueError(f"expected 16384 scheduled bytes in {path}, got {len(raw)}")
    codes = [int(b) & 3 for b in raw]
    if any(c > 2 for c in codes):
        raise ValueError(f"illegal ternary code bytes in {path}")
    return codes


def verify_scheduled_codes_file(path: Path, *, expected_sha256: str) -> list[int]:
    codes = read_scheduled_codes(path)
    digest = scheduled_stream_sha256(codes)
    if digest != expected_sha256.lower():
        raise ValueError(
            f"scheduled stream digest mismatch for {path}: got {digest}, expected {expected_sha256}"
        )
    return codes


def load_variant_scheduled_stream(
    repo_root: Path,
    manifest: dict[str, Any],
    variant: VariantId,
) -> list[int]:
    rec = variant_record(manifest, variant)
    path = scheduled_codes_path(repo_root, manifest, variant)
    return verify_scheduled_codes_file(path, expected_sha256=rec["scheduled_stream_sha256"])


def pack_words_for_wp02(stream: list[int], *, p: int = PRIMARY_P) -> list[int]:
    """Packed words for matched_v2 generator (canonical lane order)."""
    if len(stream) % p != 0:
        raise ValueError("stream not divisible by P")
    return pack_words(stream, p)


def wp02_generator_binding(manifest: dict[str, Any]) -> dict[str, Any]:
    """Machine-readable contract: how WP02 emit must bind coefficient payloads."""
    return {
        "schema": "matched_v2_intervention_generator_binding_v1",
        "intervention_id": manifest["intervention_id"],
        "layout": "S0_OP_scheduled_flat",
        "coefficient_indexing": "index = word*P + lane; word = g*I+i; lane k = code(W[i,g*P+k])",
        "p": manifest["image"]["p"],
        "n_coefficients": manifest["image"]["n_coefficients"],
        "do_not": [
            "Rebuild rearranged_synthetic by sorting row-major checkpoint trits then OP-mapping",
            "Apply histogram_preserving_lane_sort in the generator for WP09 cells",
            "Use t16_trits() / coeff_stream_linear row-major alone without S0 OP scheduling",
        ],
        "wp09_rearranged_cells": {
            "intervention_variant": "rearranged_synthetic",
            "scheduled_codes_artifact_key_suffix": ".codes",
            "digest_field": "scheduled_stream_sha256",
            "init_emit_input": "Use loaded scheduled stream as coeffs for emit_init_* (word*P+lane indexing)",
            "packed_word_digest_field": "packed_words_sha256",
        },
        "wp09_reference_cells": {
            "intervention_variant": "original",
            "may_use": "checkpoint OP schedule via WP02 build_op_layout OR frozen original .codes",
        },
    }