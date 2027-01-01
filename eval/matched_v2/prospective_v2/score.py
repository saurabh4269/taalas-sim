#!/usr/bin/env python3
"""Score prospective_multi_image_v2 against frozen protocol + predictions."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import (
    ANALYSIS_SCRIPT,
    COHORT,
    LOGIC_STYLE,
    NON_LOGIC_STYLES,
    PLANNED_CELLS,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    ROOT,
    RUNS_ROOT,
    SCHEMA_SCORE,
    SCORE_DIR,
)
from eval.matched_v2.prospective_v2.hash_ledger import reroute_integrity_records
from eval.matched_v2.prospective_v2.memory_archive import load_audit, validate_memory_audit
from eval.matched_v2.prospective_v2.receipt_archive_paths import parse_cell_key
from eval.matched_v2.prospective_v2.receipt_io import (
    is_canonical_target_receipt,
    packed_triplet,
    prediction_key,
    triplet_dict,
)


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def canonical_predictions_body_sha(path: Path) -> str:
    doc = json.loads(path.read_text())
    body = dict(doc)
    body.pop("predictions_sha256", None)
    return hashlib.sha256(
        json.dumps(body, sort_keys=True, separators=(",", ":")).encode()
    ).hexdigest()


def verify_protocol_pins(protocol: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    expected = protocol.get("analysis_script_sha256")
    if not ANALYSIS_SCRIPT.is_file():
        issues.append("analysis_script missing")
        return issues
    actual = sha256_file(ANALYSIS_SCRIPT)
    if expected and expected != "unverified" and actual != expected:
        issues.append(f"analysis_script_sha256 expected {expected}, got {actual}")
    return issues


def load_predictions(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("phase") != "predictions" or doc.get("status") != "frozen":
        raise SystemExit("predictions not frozen")
    expected = doc.get("predictions_sha256")
    actual = canonical_predictions_body_sha(path)
    if expected != actual:
        raise SystemExit("predictions_sha256 mismatch")
    return doc


def iter_target_receipts(runs_root: Path) -> list[Path]:
    if not runs_root.is_dir():
        return []
    out: list[Path] = []
    for path in sorted(runs_root.rglob("p_storage_*.json")):
        if not is_canonical_target_receipt(path):
            continue
        if AUDIT_SUFFIX_NAME in path.name:
            continue
        out.append(path)
    return out


AUDIT_SUFFIX_NAME = ".loaded_memory_audit.json"


def receipt_key_from_doc(doc: dict[str, Any]) -> str | None:
    img = doc.get("image_id")
    p = doc.get("read_parallelism_p") or doc.get("p")
    seed = (doc.get("seed") or {}).get("implementation")
    style = doc.get("storage_style")
    if img is None or p is None or seed is None or style is None:
        return None
    return prediction_key(image_id=str(img), p=int(p), style=str(style), seed=int(seed))


def compare_row(
    *,
    key: str,
    predicted: dict[str, Any],
    observed_triplet: tuple[int, int, float],
    storage_style: str,
    image_id: str,
    boundary: bool,
) -> dict[str, Any]:
    pred_triplet = predicted.get("predicted") or {}
    obs = triplet_dict(observed_triplet)
    delta = {k: obs[k] - (pred_triplet.get(k) or 0) for k in obs}
    row: dict[str, Any] = {
        "key": key,
        "image_id": image_id,
        "storage_style": storage_style,
        "predicted": pred_triplet,
        "observed": obs,
        "delta": delta,
        "boundary_image": boundary,
    }
    if storage_style == LOGIC_STYLE:
        row["hypothesis"] = "H2_logic_content_sensitive"
        row["eligible"] = any(pred_triplet.get(k) != obs[k] for k in obs)
        row["verdict"] = "h2_any_difference" if row["eligible"] else "h2_failed_exact_match"
    else:
        row["hypothesis"] = "H1_non_logic_packed_reuse"
        row["h1_exact_reuse"] = all(pred_triplet.get(k) == obs[k] for k in obs)
        row["verdict"] = "h1_match" if row["h1_exact_reuse"] else "h1_mismatch"
    return row


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--protocol", type=Path, default=PROTOCOL_PATH)
    ap.add_argument("--predictions", type=Path, default=PREDICTIONS_PATH)
    ap.add_argument("--runs-root", type=Path, default=RUNS_ROOT)
    ap.add_argument("--score-out", type=Path, default=SCORE_DIR / "prospective_multi_image_v2_score.json")
    ap.add_argument("--fixtures-only", action="store_true")
    ap.add_argument("--fixture-receipt", type=Path, action="append", default=[])
    args = ap.parse_args()

    protocol = json.loads(args.protocol.read_text())
    pin_issues = verify_protocol_pins(protocol)
    if pin_issues:
        for i in pin_issues:
            print(i, file=sys.stderr)
        return 2

    predictions = load_predictions(args.predictions)
    if predictions.get("protocol_sha256") != protocol.get("protocol_sha256"):
        raise SystemExit("protocol_sha256 mismatch between seals")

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

    pred_by_key = {str(r["key"]): r for r in predictions["prediction_rows"]}
    boundary_images = {
        img["image_id"]
        for img in protocol.get("holdout_images", [])
        if img.get("falsification_boundary")
    }

    paths = args.fixture_receipt if args.fixtures_only else iter_target_receipts(args.runs_root)
    rows: list[dict[str, Any]] = []
    invalid: list[dict[str, Any]] = []
    gated = 0

    for path in paths:
        doc = json.loads(path.read_text())
        key = receipt_key_from_doc(doc)
        rel = str(path.relative_to(ROOT)) if path.is_relative_to(ROOT) else str(path)
        if key is None or key not in pred_by_key:
            invalid.append({"path": rel, "reason": "key_missing", "key": key})
            continue
        audit = load_audit(path)
        if audit is None:
            invalid.append({"path": rel, "reason": "missing_audit"})
            continue
        mem_issues = validate_memory_audit(audit)
        if mem_issues:
            invalid.append({"path": rel, "reason": "memory_audit", "issues": mem_issues})
            continue
        gated += 1
        trip = packed_triplet(doc)
        if trip is None:
            invalid.append({"path": rel, "reason": "no_packed_triplet"})
            continue
        pred_row = pred_by_key[key]
        style = str(doc.get("storage_style"))
        image_id = str(doc.get("image_id"))
        row = compare_row(
            key=key,
            predicted=pred_row,
            observed_triplet=trip,
            storage_style=style,
            image_id=image_id,
            boundary=image_id in boundary_images,
        )
        row["receipt_path"] = rel
        if key in reroute_by_pred_key:
            rec = reroute_by_pred_key[key]
            row["rerouted"] = True
            row["reroute_reason"] = rec.get("reroute_reason")
            row["prior_ledger_receipt_sha256"] = rec.get(
                "prior_ledger_receipt_sha256"
            )
        rows.append(row)

    h1 = [r for r in rows if r["hypothesis"] == "H1_non_logic_packed_reuse" and not r.get("boundary_image")]
    h1_boundary = [r for r in rows if r["hypothesis"] == "H1_non_logic_packed_reuse" and r.get("boundary_image")]
    h2 = [r for r in rows if r["hypothesis"] == "H2_logic_content_sensitive"]

    all_gated = gated == PLANNED_CELLS and len(rows) == PLANNED_CELLS and not invalid
    if not rows:
        status = "awaiting_target_receipts"
    elif not all_gated:
        status = "awaiting_all_gated_targets"
    else:
        status = "scored_cohort_complete"

    score: dict[str, Any] = {
        "schema": SCHEMA_SCORE,
        "cohort": COHORT,
        "status": status,
        "planned_cells": PLANNED_CELLS,
        "target_receipts_gated": gated,
        "target_receipts_valid": len(rows),
        "target_receipts_invalid": len(invalid),
        "protocol_sha256": protocol.get("protocol_sha256"),
        "predictions_sha256": predictions.get("predictions_sha256"),
        "analysis_script_sha256": protocol.get("analysis_script_sha256"),
        "h1_non_logic": {
            "count": len(h1),
            "exact_matches": sum(1 for r in h1 if r.get("h1_exact_reuse")),
            "mismatches": sum(1 for r in h1 if not r.get("h1_exact_reuse")),
        },
        "h1_boundary_degenerate": {
            "count": len(h1_boundary),
            "exact_matches": sum(1 for r in h1_boundary if r.get("h1_exact_reuse")),
            "mismatches": sum(1 for r in h1_boundary if not r.get("h1_exact_reuse")),
        },
        "h2_logic": {
            "count": len(h2),
            "any_difference": sum(1 for r in h2 if r.get("eligible")),
            "exact_match_failures": sum(1 for r in h2 if not r.get("eligible")),
        },
        "rows": rows,
        "invalid_targets": invalid,
        "rerouted_cells": reroute_report,
        "rerouted_cells_scored": sum(1 for r in rows if r.get("rerouted")),
    }
    args.score_out.parent.mkdir(parents=True, exist_ok=True)
    args.score_out.write_text(json.dumps(score, indent=2) + "\n")
    print(
        f"wrote {args.score_out} status={status} valid={len(rows)} "
        f"h1={score['h1_non_logic']} h2={score['h2_logic']}"
    )
    return 0 if (all_gated or args.fixtures_only) and not invalid else 3


if __name__ == "__main__":
    raise SystemExit(main())