#!/usr/bin/env python3
"""Post-score integrity annotations (not part of frozen analysis_script_sha256)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.hash_ledger import reroute_integrity_records
from eval.matched_v2.prospective_v2.receipt_archive_paths import parse_cell_key
from eval.matched_v2.prospective_v2.receipt_io import prediction_key


FROZEN_ANALYSIS_SHA256 = (
    "5824116d33cb7b0881a1418edced3d0af050d2523feba83d38b22a4b8622468b"
)
BOUNDARY_IMAGE = "MI2_DEG_Z"


def annotate_score(doc: dict[str, Any]) -> dict[str, Any]:
    reroute_records = reroute_integrity_records()
    reroute_by_pred_key: dict[str, dict[str, Any]] = {}
    reroute_report: list[dict[str, Any]] = []
    for rec in reroute_records:
        ck = rec["cell_key"]
        image, p, seed, style = parse_cell_key(ck)
        pk = prediction_key(image_id=image, p=p, style=style, seed=seed)
        reroute_by_pred_key[pk] = rec
        reroute_report.append(
            {
                "cell_key": ck,
                "prediction_key": pk,
                "reroute_reason": rec.get("reroute_reason"),
                "prior_ledger_receipt_sha256": rec.get("prior_ledger_receipt_sha256"),
                "prior_ledger_nextpnr_log_sha256": rec.get(
                    "prior_ledger_nextpnr_log_sha256"
                ),
            }
        )
    rows = doc.get("rows") or []
    for row in rows:
        key = str(row.get("key", ""))
        if key in reroute_by_pred_key:
            rec = reroute_by_pred_key[key]
            row["rerouted"] = True
            row["reroute_reason"] = rec.get("reroute_reason")
            row["prior_ledger_receipt_sha256"] = rec.get(
                "prior_ledger_receipt_sha256"
            )
    doc["rerouted_cells"] = reroute_report
    doc["rerouted_cells_scored"] = sum(1 for r in rows if r.get("rerouted"))
    doc["integrity_sidecar_schema"] = "prospective-multi-image-v2-score-integrity-v1"
    doc["frozen_analysis_script_sha256"] = FROZEN_ANALYSIS_SHA256
    doc["prediction_reference_mismatch_disclosed"] = True
    doc["prediction_reference_note"] = (
        "Frozen predictions: historical linear t16_clean_v1 T16 triplets; "
        "target EDA: matched WP02 @ 0a5d430. See "
        "docs/matched_v2/prospective_v2_prediction_reference_mismatch.md."
    )
    deg_rows = [r for r in rows if r.get("image_id") == BOUNDARY_IMAGE]
    doc["boundary_degenerate_image_id"] = BOUNDARY_IMAGE
    doc["boundary_degenerate_rows"] = deg_rows
    doc["boundary_degenerate_report"] = {
        "count": len(deg_rows),
        "excluded_from_h1_non_logic_primary_counts": True,
        "note": "All-zero DEG_Z predictions reported here, not merged into holdout H1 tallies.",
    }
    doc["scorer_integrity_amendment"] = (
        "results/matched_v2/prospective_v2/seals/"
        "prospective_multi_image_v2_protocol_amendment_2027-01-01T150000Z.json"
    )
    return doc


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--score-in", type=Path, required=True)
    ap.add_argument("--score-out", type=Path, default=None)
    args = ap.parse_args()
    doc = json.loads(args.score_in.read_text())
    out_path = args.score_out or args.score_in
    out_path.write_text(json.dumps(annotate_score(doc), indent=2) + "\n")
    print(f"wrote {out_path} rerouted_cells={len(doc.get('rerouted_cells', []))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())