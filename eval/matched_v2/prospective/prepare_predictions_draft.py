#!/usr/bin/env python3
"""Stage 2a: commit predictions skeleton pinned to WP02 before source receipts land."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import prediction_key
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORRECTED_COHORT,
    CORE_FAMILY_BY_STORAGE_STYLE,
    HOLDOUT_IMAGE_ID,
    HOLDOUT_PROJECTION,
    IMPLEMENTATION_SEEDS,
    PREDICTIONS_DRAFT_PATH,
    PRIMARY_WEIGHTS_HEX_SHA256,
    PROTOCOL_PATH,
    ROOT,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
    WP02_ACCEPTANCE_COMMIT,
    WP02_ACCEPTANCE_RECORD_PATH,
    canonical_json,
    load_protocol,
    load_wp02_acceptance_record,
    sha256_bytes,
    sha256_file,
)


def skeleton_rows() -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for p in WIDTHS_P_CORRECTED:
        for style in STORAGE_STYLES:
            family = CORE_FAMILY_BY_STORAGE_STYLE[style]
            for seed in IMPLEMENTATION_SEEDS:
                rows.append(
                    {
                        "key": prediction_key(p=p, style=style, seed=seed),
                        "p": p,
                        "storage_style": style,
                        "core_family": family,
                        "implementation_seed": seed,
                        "expected_core_receipt_dir": (
                            f"results/matched_v2/core/{family}/P{p}/s{seed}/T16/"
                        ),
                    }
                )
    return rows


def build_draft_document(
    root: Path,
    protocol: dict[str, Any],
    wp02: dict[str, Any],
) -> dict[str, Any]:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    holdout = protocol["holdout_candidate"]
    body: dict[str, Any] = {
        "schema": "taalas-matched-v2-prospective-predictions-v1",
        "phase": "predictions",
        "status": "pending_source_observations",
        "cohort": CORRECTED_COHORT,
        "draft_created_at_utc": now,
        "finalize_step": (
            "Run: make geometry-reuse-corrected-predictions "
            "(build_predictions_seal.py --finalize-draft) after "
            "30/30 WP02-pinned T16 core receipts exist; commits "
            "geometry_reuse_corrected_v1_predictions.json + .sha256 only."
        ),
        "protocol_sha256": protocol["protocol_sha256"],
        "protocol_path": str(PROTOCOL_PATH.relative_to(root)),
        "wp02_acceptance": {
            "acceptance_commit": WP02_ACCEPTANCE_COMMIT,
            "acceptance_record_path": str(WP02_ACCEPTANCE_RECORD_PATH.relative_to(root)),
            "acceptance_record_sha256": sha256_file(WP02_ACCEPTANCE_RECORD_PATH),
            "required_inputs_git_head": wp02["git_head"],
            "artifact_sha256": wp02["artifact_sha256"],
            "adr": wp02.get("adr"),
        },
        "holdout_locked": {
            "image_id": HOLDOUT_IMAGE_ID,
            "projection": HOLDOUT_PROJECTION,
            "logical_trits_sha256": holdout["logical_trits_sha256"],
            "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
            "must_not_observe_before_predictions_frozen": True,
        },
        "source_population": "corrected_matched_v2_T16_only",
        "forbidden_sources": protocol["corrected_reference_rule"]["forbidden_sources"],
        "analysis_script_sha256": protocol["analysis_script_sha256"],
        "prediction_rows": skeleton_rows(),
        "required_source_receipt_count": len(WIDTHS_P_CORRECTED)
        * len(STORAGE_STYLES)
        * len(IMPLEMENTATION_SEEDS),
    }
    skeleton_for_hash = dict(body)
    body["draft_skeleton_sha256"] = sha256_bytes(
        canonical_json(skeleton_for_hash).encode()
    )
    body["predictions_sha256"] = None
    return body


def main() -> int:
    ap = argparse.ArgumentParser(description="Write WP10 predictions draft skeleton")
    ap.add_argument("--out", type=Path, default=PREDICTIONS_DRAFT_PATH)
    args = ap.parse_args()
    protocol = load_protocol()
    wp02 = load_wp02_acceptance_record()
    doc = build_draft_document(ROOT, protocol, wp02)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    (args.out.parent / f"{args.out.stem}.sha256").write_text(
        doc["draft_skeleton_sha256"] + "\n"
    )
    print(
        f"wrote {args.out} rows={len(doc['prediction_rows'])} "
        f"skeleton={doc['draft_skeleton_sha256'][:12]}…"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())