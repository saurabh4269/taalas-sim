#!/usr/bin/env python3
"""Post-score integrity annotations (not part of frozen analysis_script_sha256)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.duplicate_qualified_receipts import (
    scan_archive_duplicate_qualified,
)
from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.hash_ledger import reroute_integrity_records
from eval.matched_v2.prospective_v2.receipt_archive_paths import parse_cell_key
from eval.matched_v2.prospective_v2.receipt_io import (
    observation_stage,
    packed_bram_equiv,
    prediction_key,
)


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
    h1_boundary_rows = [
        r
        for r in deg_rows
        if r.get("hypothesis") == "H1_non_logic_packed_reuse" and r.get("boundary_image")
    ]
    h2_boundary_rows = [
        r for r in deg_rows if r.get("hypothesis") == "H2_logic_content_sensitive"
    ]
    frozen_h1_boundary_count = (doc.get("h1_boundary_degenerate") or {}).get("count")
    doc["boundary_degenerate_image_id"] = BOUNDARY_IMAGE
    doc["boundary_degenerate_rows"] = deg_rows
    doc["boundary_degenerate_report"] = {
        "all_mi2_deg_z_scored_rows": len(deg_rows),
        "h1_boundary_non_logic_rows": len(h1_boundary_rows),
        "h2_boundary_logic_rows": len(h2_boundary_rows),
        "frozen_primary_h1_boundary_degenerate_count": frozen_h1_boundary_count,
        "excluded_from_h1_non_logic_primary_counts": True,
        "note": (
            "Primary h1_boundary_degenerate.count equals H1 non-logic rows with "
            "boundary_image=true only (8). Sidecar boundary_degenerate_rows lists all "
            "10 MI2_DEG_Z scored rows, including 2 H2 logic_inferred boundary rows."
        ),
    }
    doc["h1_boundary_degenerate_reconciliation"] = {
        "frozen_primary_field": "h1_boundary_degenerate.count",
        "frozen_primary_value": frozen_h1_boundary_count,
        "sidecar_all_deg_z_rows": len(deg_rows),
        "explanation": (
            "8 = MI2_DEG_Z × {bram,dist,init_p,init_s} × {P8,P64} under H1 with "
            "boundary_image; 10 = those 8 plus MI2_DEG_Z logic_inferred P8 and P64 "
            "(H2 boundary, not counted in h1_boundary_degenerate)."
        ),
        "h2_boundary_logic_keys": [r.get("key") for r in h2_boundary_rows],
    }
    deg_bram_stage: list[dict[str, Any]] = []
    for row in deg_rows:
        if row.get("storage_style") != "bram":
            continue
        rel = row.get("receipt_path")
        stage = "unknown"
        disclose = {}
        if rel:
            rp = ROOT / str(rel)
            if rp.is_file():
                rcpt = json.loads(rp.read_text())
                stage = observation_stage(rcpt)
                disclose = {
                    "terminal_status": rcpt.get("terminal_status"),
                    "route_completed": rcpt.get("route_completed"),
                    "receipt_label": rcpt.get("label"),
                }
        deg_bram_stage.append(
            {
                "key": row.get("key"),
                "observation_stage": stage,
                "ledger_disclosure": (
                    "Synth-only Yosys boundary receipt; not a nextpnr-routed utilization."
                ),
                **disclose,
            }
        )
    doc["mi2_deg_z_bram_synth_only_disclosure"] = deg_bram_stage
    doc["ledger_wording_amendment"] = (
        "results/matched_v2/prospective_v2/seals/"
        "prospective_multi_image_v2_ledger_wording_amendment_2027-01-01T180000Z.json"
    )
    spq_disclosure = (
        ROOT
        / "results/matched_v2/prospective_v2/seals/"
        "spq_p64_bram_ramb36_packed_triplet_disclosure_2027-01-01T180000Z.json"
    )
    if spq_disclosure.is_file():
        doc["spq_p64_bram_ramb36_disclosure"] = json.loads(spq_disclosure.read_text())
        spq_key = "MI2_SPQ|P64|bram|s7"
        for row in rows:
            if row.get("key") != spq_key:
                continue
            rel = row.get("receipt_path")
            if rel:
                rp = ROOT / str(rel)
                if rp.is_file():
                    rcpt = json.loads(rp.read_text())
                    alt = packed_bram_equiv(rcpt)
                    if alt is not None:
                        row["post_hoc_observed_ramb36_equiv"] = alt
                        row["post_hoc_ramb36_note"] = (
                            "Frozen primary observed.ramb36_equiv uses packed_triplet "
                            "(ramb36e1 only); receipt has 3× RAMB18E1 → 1.5 equiv."
                        )
    doc["scorer_integrity_amendment"] = (
        "results/matched_v2/prospective_v2/seals/"
        "prospective_multi_image_v2_protocol_amendment_2027-01-01T150000Z.json"
    )
    dup_report = scan_archive_duplicate_qualified()
    doc["duplicate_qualified_receipts"] = dup_report
    doc["duplicate_qualified_route_determinism"] = [
        {
            "cell_key": row["cell_key"],
            "canonical_receipt_sha256": row.get("canonical_receipt_sha256"),
            "variant_count": row.get("variant_count"),
            "route_metrics_materially_differ": row.get(
                "route_metrics_materially_differ"
            ),
        }
        for row in dup_report
    ]
    doc["duplicate_qualified_disclosure"] = {
        "MI2_DEG_Z/P64/s7/logic_inferred": {
            "canonical_receipt_sha256": "3ff2dd6f14705d5f0cb3d5fb189e9e48b28619bba99aea1e198e3ab4860f0e32",
            "superseded_receipt_sha256": "7eea83f611f1c736064b8a9ad07dd35d966b100751f7251f1cc6cc85b091a9d2",
            "manifest": (
                "results/matched_v2/prospective_v2/superseded_gated_receipts/"
                "MI2_DEG_Z/P64/s7/logic_inferred/manifest.json"
            ),
            "route_metrics_materially_differ": False,
            "note": (
                "Parallel qualified routes; packed triplet and fmax match; "
                "ledger first-gated hash retained on archive branch HEAD."
            ),
        }
    }
    b3q_gap = (
        ROOT
        / "results/matched_v2/prospective_v2/seals/"
        "b3q_p8_bram_archive_integrity_2027-01-01.json"
    )
    if b3q_gap.is_file():
        doc["b3q_p8_bram_archive_integrity"] = json.loads(b3q_gap.read_text())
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