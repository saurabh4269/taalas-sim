#!/usr/bin/env python3
"""Supplementary comparison: WP02-routed holdouts vs WP02-matched T16 reference (not primary)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import NON_LOGIC_STYLES, packed_triplet
from eval.matched_v2.prospective.build_predictions_seal import index_corrected_sources
from eval.matched_v2.prospective.geometry_reuse_protocol import load_wp02_acceptance_record
from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.receipt_io import triplet_dict

SUPPLEMENTARY_SCHEMA = "prospective-multi-image-v2-wp02-matched-supplementary-v1"
WP02_REFERENCE_MANIFEST = (
    ROOT
    / "results/matched_v2/prospective_v2/seals/"
    "wp02_t16_s7_reference_receipt_manifest.json"
)
OUT_DEFAULT = (
    ROOT
    / "results/matched_v2/prospective_v2/score/prospective_multi_image_v2_wp02_supplementary.json"
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--primary-score", type=Path, required=True)
    ap.add_argument("--score-out", type=Path, default=OUT_DEFAULT)
    args = ap.parse_args()
    primary = json.loads(args.primary_score.read_text())
    wp02 = load_wp02_acceptance_record()
    indexed = index_corrected_sources(ROOT, wp02)
    rows_out: list[dict[str, Any]] = []
    for row in primary.get("rows") or []:
        key = str(row.get("key", ""))
        parts = key.split("|")
        if len(parts) != 4:
            continue
        image_id, p_s, style, seed_s = parts
        p = int(p_s[1:])
        seed = int(seed_s[1:])
        from eval.geometry_reuse_v1_lib import prediction_key as t16_key_fn

        ref_key = t16_key_fn(p=p, style=style, seed=seed)
        ref_entry = indexed.get(ref_key)
        resolution = "direct"
        if ref_entry is None and style in NON_LOGIC_STYLES:
            ref_entry = indexed.get(t16_key_fn(p=p, style=style, seed=7))
            resolution = "seed7_fallback"
        obs = row.get("observed") or {}
        frozen_pred = row.get("predicted") or {}
        supplementary: dict[str, Any] = {
            "v2_key": key,
            "image_id": image_id,
            "p": p,
            "storage_style": style,
            "seed": seed,
            "observed_wp02_holdout": obs,
            "frozen_t16_clean_prediction": frozen_pred,
            "primary_verdict": row.get("verdict"),
            "boundary_image": row.get("boundary_image"),
        }
        if ref_entry is None:
            supplementary["wp02_matched_reference_status"] = "missing"
            rows_out.append(supplementary)
            continue
        ref_path, ref_doc = ref_entry
        trip = packed_triplet(ref_doc)
        supplementary["wp02_matched_reference_status"] = "ok"
        supplementary["wp02_matched_reference_resolution"] = resolution
        supplementary["wp02_matched_t16_receipt"] = str(ref_path.relative_to(ROOT))
        if trip is not None:
            ref_t = triplet_dict(trip)
            supplementary["wp02_matched_t16_triplet"] = ref_t
            supplementary["delta_observed_minus_wp02_t16"] = {
                k: (obs.get(k) or 0) - ref_t[k] for k in ref_t
            }
            supplementary["delta_frozen_pred_minus_wp02_t16"] = {
                k: (frozen_pred.get(k) or 0) - ref_t[k] for k in ref_t
            }
            supplementary["holdout_matches_wp02_t16_geometry"] = all(
                obs.get(k) == ref_t[k] for k in ref_t
            )
        rows_out.append(supplementary)
    manifest_doc: dict[str, Any] | None = None
    if WP02_REFERENCE_MANIFEST.is_file():
        manifest_doc = json.loads(WP02_REFERENCE_MANIFEST.read_text())
    ok_rows = sum(1 for r in rows_out if r.get("wp02_matched_reference_status") == "ok")
    doc: dict[str, Any] = {
        "schema": SUPPLEMENTARY_SCHEMA,
        "label": "SUPPLEMENTARY/post-hoc — not part of frozen H1/H2 primary analysis",
        "wp02_acceptance_git_head": wp02.get("git_head"),
        "wp02_reference_manifest": (
            str(WP02_REFERENCE_MANIFEST.relative_to(ROOT))
            if WP02_REFERENCE_MANIFEST.is_file()
            else None
        ),
        "wp02_reference_manifest_summary": manifest_doc,
        "prediction_reference_note": (
            "Primary score uses frozen predictions copied from historical linear t16_clean_v1; "
            "this file compares WP02-routed holdout observations to WP02-matched T16 core "
            "receipts (seed 7, P8/P64 only)."
        ),
        "rows_compared": ok_rows,
        "rows_missing_reference": len(rows_out) - ok_rows,
        "rows": rows_out,
    }
    args.score_out.parent.mkdir(parents=True, exist_ok=True)
    args.score_out.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"wrote {args.score_out} rows={len(rows_out)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())