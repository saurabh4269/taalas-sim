#!/usr/bin/env python3
"""Build and verify prospective_multi_image_v2 protocol seal."""

from __future__ import annotations

import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import (
    ANALYSIS_SCRIPT,
    COHORT,
    IMPLEMENTATION_SEED,
    N_TRITS,
    PLANNED_CELLS,
    REFERENCE_ATTEMPT,
    REFERENCE_IMAGE_ID,
    ROOT,
    SCHEMA_PROTOCOL,
    STORAGE_STYLES,
    WIDTHS_P,
)
from eval.matched_v2.prospective_v2.images import all_image_records


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    return sha256_bytes(path.read_bytes())


def canonical_json(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def build_protocol_document(*, git_head: str | None = None) -> dict[str, Any]:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    images = all_image_records()
    doc: dict[str, Any] = {
        "schema": SCHEMA_PROTOCOL,
        "phase": "protocol",
        "status": "frozen",
        "cohort": COHORT,
        "created_at_utc": now,
        "git_head_at_freeze": git_head,
        "motivation": (
            "Codex PC review: one T16/B2Q image pair is insufficient to test geometry "
            "reuse across content; preregister multi-image holdout before any v2 routing."
        ),
        "geometry": {
            "n_trits": N_TRITS,
            "inputs": 128,
            "outputs": 128,
            "layout": "S0_OP_rowmajor",
        },
        "reference_calibration": {
            "image_id": REFERENCE_IMAGE_ID,
            "attempt": REFERENCE_ATTEMPT,
            "receipt_glob": "results/p_storage_P{P}_{style}_s{seed}_t16_clean_v1.json",
            "role": "Packed triplet source for non-logic copy rule at prediction seal time.",
        },
        "holdout_images": images,
        "second_checkpoint": {
            "required": True,
            "resolution": "absent_in_repo",
            "substitute": "MI2_SPQ uses model/checkpoint_sparse (documented in holdout slot MI2_SPQ).",
        },
        "implementation_grid": {
            "widths_p": list(WIDTHS_P),
            "storage_styles": list(STORAGE_STYLES),
            "implementation_seeds": [IMPLEMENTATION_SEED],
            "planned_cells": PLANNED_CELLS,
        },
        "hypotheses": {
            "H1_non_logic_packed_reuse": {
                "criterion": "exact_triplet_match",
                "description": (
                    "For bram, dist (lutram), init_p, init_s each holdout image must match "
                    "the frozen prediction (T16 seed-7 packed triplet copy rule)."
                ),
            },
            "H2_logic_content_sensitive": {
                "criterion": "reject_exact_match",
                "description": (
                    "logic_inferred packed triplet must differ from frozen T16 baseline "
                    "prediction for the same (P, seed)."
                ),
            },
            "H_boundary_degenerate": {
                "criterion": "registered_only",
                "description": (
                    "MI2_DEG_Z may falsify H1 via constant folding; preregistered boundary "
                    "class — not a protocol violation."
                ),
                "images": ["MI2_DEG_Z"],
            },
        },
        "exclusions": {
            "prior_single_image_holdouts": [
                "T16 b0_q",
                "PR16 b1_q",
                "B2Q b2_q (geometry_reuse_corrected_v1)",
            ],
            "amendments_after_freeze": "disclosure_only",
        },
        "completeness_rule": {
            "required_gated_cells": PLANNED_CELLS,
            "scoring_status_when_incomplete": "awaiting_all_gated_targets",
            "blinding": "No score report until all target cells gated.",
        },
        "loaded_memory_archiving_rule": {
            "required": True,
            "description": (
                "Each published target receipt must have a loaded_memory_audit sidecar whose "
                "loaded_memory_parts is non-empty and whose archived_memory_files lists every "
                "literal synthesis memory artifact (path under memory_archives/ + sha256)."
            ),
            "archive_root": "results/matched_v2/prospective_v2/memory_archives",
            "forbidden": "Empty loaded_memory_parts on gated cells (geometry-reuse v1 gap 15/30).",
        },
        "toolchain": {
            "device": "xc7a200tsbg484",
            "chipdb_sha256": "3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224",
            "attestation": "ADR-130 nextpnr.log sha + device line at publish (when EDA starts).",
        },
        "analysis_script": str(ANALYSIS_SCRIPT.relative_to(ROOT)),
        "release_sequence": {
            "stage_1": "protocol + predictions + analysis script sha (this commit).",
            "stage_2": "target EDA only after seals pushed.",
            "stage_3": "score with frozen analysis script only.",
        },
    }
    body = dict(doc)
    body.pop("protocol_sha256", None)
    doc["protocol_sha256"] = sha256_bytes(canonical_json(body).encode())
    if ANALYSIS_SCRIPT.is_file():
        doc["analysis_script_sha256"] = sha256_file(ANALYSIS_SCRIPT)
    else:
        doc["analysis_script_sha256"] = "unverified"
    return doc


def write_protocol(path: Path) -> dict[str, Any]:
    import subprocess

    head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    doc = build_protocol_document(git_head=head)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return doc