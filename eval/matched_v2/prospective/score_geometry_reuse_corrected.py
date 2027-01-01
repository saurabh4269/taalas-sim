#!/usr/bin/env python3
"""Score corrected-series B2Q holdout against sealed protocol + prediction artifacts."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import packed_triplet, prediction_key
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORRECTED_COHORT,
    HOLDOUT_IMAGE_ID,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    REFERENCE_IMAGE_ID,
    ROOT,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
    IMPLEMENTATION_SEEDS,
    canonical_json,
    sha256_bytes,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

SCORE_DIR = ROOT / "results/matched_v2/prospective/score"
RUNS_ROOT = ROOT / "results/matched_v2/prospective/runs"
NON_LOGIC_STYLES = frozenset({"bram", "dist", "init_p", "init_s"})
LOGIC_STYLE = "logic_inferred"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def canonical_predictions_sha256(path: Path) -> str:
    doc = json.loads(path.read_text())
    body = dict(doc)
    body.pop("predictions_sha256", None)
    return sha256_bytes(canonical_json(body).encode())


def load_predictions(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("phase") != "predictions" or doc.get("status") != "frozen":
        raise SystemExit(f"{path} is not a frozen predictions seal")
    expected = doc.get("predictions_sha256")
    actual = canonical_predictions_sha256(path)
    if expected != actual:
        raise SystemExit("predictions canonical body sha256 mismatch")
    return doc


def assert_predictions_ordering(protocol: dict[str, Any], predictions: dict[str, Any]) -> None:
    expected_proto = predictions.get("protocol_sha256")
    actual_proto = protocol.get("protocol_sha256")
    if expected_proto != actual_proto:
        raise SystemExit("predictions seal protocol_sha256 mismatch")
    if predictions.get("created_before_target_eda") is not True:
        raise SystemExit("predictions seal must assert created_before_target_eda")


def iter_target_receipts(runs_root: Path, image_id: str = HOLDOUT_IMAGE_ID) -> list[Path]:
    paths: list[Path] = []
    if not runs_root.is_dir():
        return paths
    for path in sorted(runs_root.rglob("p_storage_*.json")):
        if "_invalid_" in str(path) or "/_attempts/" in str(path).replace("\\", "/"):
            continue
        if f"/{image_id}/" not in str(path).replace("\\", "/"):
            continue
        paths.append(path)
    return paths


def receipt_key(doc: dict[str, Any]) -> str | None:
    p = doc.get("read_parallelism_p") or doc.get("p")
    seed = (doc.get("seed") or {}).get("implementation")
    style = doc.get("storage_style")
    if p is None or seed is None or style is None:
        return None
    return prediction_key(p=int(p), style=str(style), seed=int(seed))


def compare_row(
    *,
    key: str,
    predicted: dict[str, Any],
    observed: dict[str, Any],
    storage_style: str,
) -> dict[str, Any]:
    pred_triplet = predicted.get("predicted") or {}
    obs_tuple = packed_triplet(observed)
    if obs_tuple is None:
        raise ValueError(f"cannot read packed triplet from observed receipt {key}")
    obs_triplet = {
        "slice_lutx": obs_tuple[0],
        "slice_ffx": obs_tuple[1],
        "ramb36_equiv": obs_tuple[2],
    }
    out: dict[str, Any] = {
        "key": key,
        "storage_style": storage_style,
        "predicted": pred_triplet,
        "observed": obs_triplet,
        "delta": {
            k: obs_triplet[k] - (pred_triplet.get(k) or 0)
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        },
    }
    if storage_style == LOGIC_STYLE:
        out["hypothesis"] = "H2_logic_content_sensitive"
        out["criterion"] = "reject_exact_match"
        out["h1_exact_reuse"] = False
        out["eligible"] = any(
            pred_triplet.get(k) != obs_triplet[k]
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        )
        out["verdict"] = "h2_any_difference" if out["eligible"] else "h2_failed_exact_match"
    else:
        out["hypothesis"] = "H1_non_logic_packed_reuse"
        out["criterion"] = "exact_triplet_match"
        out["h1_exact_reuse"] = all(
            pred_triplet.get(k) == obs_triplet[k]
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        )
        out["eligible"] = True
        out["verdict"] = "h1_match" if out["h1_exact_reuse"] else "h1_mismatch"
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description="Corrected prospective geometry-reuse scoring")
    ap.add_argument("--write-protocol", action="store_true")
    ap.add_argument("--protocol", type=Path, default=PROTOCOL_PATH)
    ap.add_argument("--predictions", type=Path, default=PREDICTIONS_PATH)
    ap.add_argument("--runs-root", type=Path, default=RUNS_ROOT)
    ap.add_argument("--score-out", type=Path, default=SCORE_DIR / "geometry_reuse_corrected_v1_score.json")
    args = ap.parse_args()

    if args.write_protocol:
        from eval.matched_v2.prospective.geometry_reuse_protocol import write_corrected_protocol

        out = write_corrected_protocol(args.protocol)
        print(f"wrote {out}")
        return 0

    if not args.predictions.is_file():
        print(f"missing predictions seal {args.predictions}", file=sys.stderr)
        return 2
    if not args.protocol.is_file():
        print(f"missing protocol {args.protocol}", file=sys.stderr)
        return 2

    protocol = json.loads(args.protocol.read_text())
    predictions = load_predictions(args.predictions)
    assert_predictions_ordering(protocol, predictions)
    pred_by_key = {str(r["key"]): r for r in predictions["prediction_rows"]}

    rows: list[dict[str, Any]] = []
    invalid: list[dict[str, Any]] = []
    for path in iter_target_receipts(args.runs_root):
        doc = json.loads(path.read_text())
        key = receipt_key(doc)
        if doc.get("image_id") != HOLDOUT_IMAGE_ID:
            invalid.append({"path": str(path.relative_to(ROOT)), "reason": "wrong image_id"})
            continue
        bound_issues = validate_bound_core_receipt(doc)
        if bound_issues:
            invalid.append(
                {"path": str(path.relative_to(ROOT)), "reason": "bound_validation", "issues": bound_issues}
            )
            continue
        if key is None or key not in pred_by_key:
            invalid.append({"path": str(path.relative_to(ROOT)), "reason": "key_missing", "key": key})
            continue
        pred_row = pred_by_key[key]
        style = doc.get("storage_style") or pred_row.get("storage_style")
        rows.append(
            compare_row(
                key=key,
                predicted=pred_row,
                observed=doc,
                storage_style=str(style),
            )
        )

    planned = len(WIDTHS_P_CORRECTED) * len(STORAGE_STYLES) * len(IMPLEMENTATION_SEEDS)
    h1 = [r for r in rows if r["hypothesis"] == "H1_non_logic_packed_reuse"]
    h2 = [r for r in rows if r["hypothesis"] == "H2_logic_content_sensitive"]

    score: dict[str, Any] = {
        "schema": "geometry-reuse-corrected-v1-score",
        "cohort": CORRECTED_COHORT,
        "holdout_image_id": HOLDOUT_IMAGE_ID,
        "reference_image_id": REFERENCE_IMAGE_ID,
        "protocol_sha256": protocol.get("protocol_sha256"),
        "predictions_sha256": predictions.get("predictions_sha256"),
        "predictions_file_sha256": sha256_file(args.predictions),
        "timing_label": "nextpnr_timed / post-synth measured_eda",
        "status": "scored" if rows else "awaiting_target_receipts",
        "planned_cells": planned,
        "target_receipts_valid": len(rows),
        "target_receipts_invalid": len(invalid),
        "logic_criterion_note": (
            "H2 (logic_inferred): eligible comparisons require observed packed triplets "
            "to differ from frozen predictions at the same (P, seed); exact match falsifies "
            "content-sensitivity for that cell only."
        ),
        "h1_non_logic": {
            "count": len(h1),
            "exact_matches": sum(1 for r in h1 if r.get("h1_exact_reuse")),
            "mismatches": sum(1 for r in h1 if not r.get("h1_exact_reuse")),
        },
        "h2_logic": {
            "count": len(h2),
            "any_difference": sum(1 for r in h2 if r.get("eligible")),
            "exact_match_failures": sum(1 for r in h2 if not r.get("eligible")),
        },
        "rows": rows,
        "invalid_targets": invalid,
    }
    args.score_out.parent.mkdir(parents=True, exist_ok=True)
    args.score_out.write_text(json.dumps(score, indent=2) + "\n")
    print(
        f"wrote {args.score_out} valid={len(rows)} invalid={len(invalid)} "
        f"h1_match={score['h1_non_logic']['exact_matches']} h2_diff={score['h2_logic']['any_difference']}"
    )
    return 0 if not invalid else 3


if __name__ == "__main__":
    raise SystemExit(main())