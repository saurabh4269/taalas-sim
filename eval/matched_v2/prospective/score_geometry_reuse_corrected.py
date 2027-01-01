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
from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    audit_record_matches_receipt,
    collect_published_audit_report,
    is_canonical_b2q_receipt,
    load_audit_sidecar,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.toolchain_parity import (
    load_reference_toolchain_pins,
    validate_target_toolchain_parity,
)
from eval.matched_v2.prospective.protocol_amendment_disclosure import (
    pre_amendment_exploratory_keys,
)
from eval.matched_v2.prospective.verify_protocol_amendment import verify_protocol_amendment

SCORE_DIR = ROOT / "results/matched_v2/prospective/score"
RUNS_ROOT = ROOT / "results/matched_v2/prospective/runs"
EXCLUDED_PATH_MARKERS = (
    "/_invalid_",
    "/_attempts/",
    "/disclosed_pre_amendment/",
)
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


def _path_excluded(path: Path) -> bool:
    s = str(path).replace("\\", "/")
    if "b2q_proof" in path.name:
        return True
    return any(marker in s for marker in EXCLUDED_PATH_MARKERS)


def _canonical_receipt_basename(p: int, style: str, seed: int) -> str:
    return f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"


def dedupe_receipt_paths(paths: list[Path]) -> list[Path]:
    best: dict[str, Path] = {}
    for path in paths:
        try:
            doc = json.loads(path.read_text())
        except json.JSONDecodeError:
            continue
        key = receipt_key(doc)
        if key is None:
            continue
        p = int(doc.get("read_parallelism_p") or doc.get("p"))
        seed = int((doc.get("seed") or {})["implementation"])
        style = str(doc.get("storage_style"))
        canon = _canonical_receipt_basename(p, style, seed)
        if key not in best:
            best[key] = path
            continue
        cur = best[key]
        if path.name == canon:
            best[key] = path
        elif cur.name != canon and len(path.name) < len(cur.name):
            best[key] = path
    return sorted(best.values(), key=lambda p: p.as_posix())


def iter_target_receipts(runs_root: Path, image_id: str = HOLDOUT_IMAGE_ID) -> list[Path]:
    paths: list[Path] = []
    if not runs_root.is_dir():
        return paths
    for path in sorted(runs_root.rglob("p_storage_*.json")):
        if not is_canonical_b2q_receipt(path):
            continue
        if _path_excluded(path):
            continue
        if f"/{image_id}/" not in str(path).replace("\\", "/"):
            continue
        paths.append(path)
    return dedupe_receipt_paths(paths)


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

    amendment_issues = verify_protocol_amendment()
    if amendment_issues:
        for i in amendment_issues:
            print(i, file=sys.stderr)
        return 2

    protocol = json.loads(args.protocol.read_text())
    predictions = load_predictions(args.predictions)
    assert_predictions_ordering(protocol, predictions)
    pred_by_key = {str(r["key"]): r for r in predictions["prediction_rows"]}
    toolchain_ref = load_reference_toolchain_pins()
    exploratory_keys, exploratory_registry = pre_amendment_exploratory_keys()

    rows: list[dict[str, Any]] = []
    invalid: list[dict[str, Any]] = []
    for path in iter_target_receipts(args.runs_root):
        doc = json.loads(path.read_text())
        key = receipt_key(doc)
        rel = str(path.relative_to(ROOT))
        if doc.get("image_id") != HOLDOUT_IMAGE_ID:
            invalid.append({"path": rel, "reason": "wrong_image_id"})
            continue
        bound_issues = validate_bound_core_receipt(doc)
        if bound_issues:
            invalid.append(
                {"path": rel, "reason": "bound_validation", "issues": bound_issues}
            )
            continue
        tool_issues = validate_target_toolchain_parity(
            doc, toolchain_ref, receipt_path=path
        )
        if tool_issues:
            invalid.append(
                {"path": rel, "reason": "toolchain_parity", "issues": tool_issues}
            )
            continue
        audit = load_audit_sidecar(path)
        if audit is None or not audit.get("gate_ok"):
            invalid.append(
                {
                    "path": rel,
                    "reason": "loaded_memory_gate",
                    "gate_ok": bool(audit and audit.get("gate_ok")),
                }
            )
            continue
        if not audit_record_matches_receipt(audit, doc):
            invalid.append(
                {"path": rel, "reason": "loaded_memory_audit_mismatch"}
            )
            continue
        if key is None or key not in pred_by_key:
            invalid.append({"path": rel, "reason": "key_missing", "key": key})
            continue
        pred_row = pred_by_key[key]
        style = doc.get("storage_style") or pred_row.get("storage_style")
        row = compare_row(
            key=key,
            predicted=pred_row,
            observed=doc,
            storage_style=str(style),
        )
        row["receipt_path"] = rel
        if key in exploratory_keys:
            row["scoring_tier"] = "exploratory_pre_amendment"
            row["confirmatory_eligible"] = False
        else:
            row["scoring_tier"] = "confirmatory"
            row["confirmatory_eligible"] = True
        row["loaded_memory_audit"] = {
            part["role"]: {
                "expected": part.get("expected_sha256"),
                "observed": part.get("observed_sha256"),
                "match": part.get("match"),
            }
            for part in audit.get("loaded_memory_parts", [])
        }
        rows.append(row)

    planned = len(WIDTHS_P_CORRECTED) * len(STORAGE_STYLES) * len(IMPLEMENTATION_SEEDS)
    memory_audit = collect_published_audit_report(args.runs_root)
    all_gated = memory_audit.get("cells_gated", 0) == planned
    exploratory_rows = [r for r in rows if r.get("key") in exploratory_keys]
    confirmatory_rows_all = [r for r in rows if r.get("confirmatory_eligible")]
    planned_confirmatory = planned - len(exploratory_keys)
    cohort_rows = (
        confirmatory_rows_all
        if all_gated
        and len(rows) == planned
        and len(confirmatory_rows_all) == planned_confirmatory
        else []
    )
    h1 = [
        r
        for r in cohort_rows
        if r["hypothesis"] == "H1_non_logic_packed_reuse" and r.get("confirmatory_eligible")
    ]
    h2 = [
        r
        for r in cohort_rows
        if r["hypothesis"] == "H2_logic_content_sensitive" and r.get("confirmatory_eligible")
    ]

    def build_table_iii_caption() -> dict[str, Any]:
        """P8 seed-tier table: confirmatory H2 logic (s13/s29) + exploratory pre-amendment bram s7."""
        p8_logic_primary = [
            r
            for r in rows
            if r["key"] in ("P8|logic_inferred|s13", "P8|logic_inferred|s29")
            and r.get("confirmatory_eligible")
        ]
        p8_exploratory = [r for r in rows if r.get("key") in exploratory_keys]
        primary_diff = sum(1 for r in p8_logic_primary if r.get("eligible"))
        exploratory_exact = sum(
            1 for r in p8_exploratory if r.get("h1_exact_reuse") or r.get("eligible")
        )
        caption = (
            f"{primary_diff}/{len(p8_logic_primary)} primary + "
            f"{exploratory_exact}/{len(p8_exploratory)} exploratory"
        )
        return {
            "caption": caption,
            "replaces_incorrect_label": "2/3 exact",
            "scope": "P8 H2 confirmatory logic (seeds 13/29) plus exploratory pre-amendment cells",
            "primary_h2_logic_keys": [r["key"] for r in p8_logic_primary],
            "exploratory_keys": [r["key"] for r in p8_exploratory],
        }

    if not rows:
        status = "awaiting_target_receipts"
    elif not all_gated or len(rows) < planned:
        status = "awaiting_all_gated_targets"
    else:
        status = "scored_cohort_complete"

    score: dict[str, Any] = {
        "schema": "geometry-reuse-corrected-v1-score",
        "cohort": CORRECTED_COHORT,
        "holdout_image_id": HOLDOUT_IMAGE_ID,
        "reference_image_id": REFERENCE_IMAGE_ID,
        "protocol_sha256": protocol.get("protocol_sha256"),
        "predictions_sha256": predictions.get("predictions_sha256"),
        "predictions_file_sha256": sha256_file(args.predictions),
        "timing_label": "nextpnr_timed measured_eda (routed placement)",
        "table_iii": build_table_iii_caption(),
        "scorer_history_disclosure": {
            "original_scorer_was_stub": True,
            "full_scorer_before_primary_200t_score": "commit introducing bound receipt scoring (~amendment 051500Z)",
            "xc7a100t_replication_available_before_primary": True,
            "xc7a100t_amendment": (
                "results/matched_v2/prospective/seals/"
                "geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T073000Z.json"
            ),
            "primary_scored_device": "xc7a200tsbg484-1",
        },
        "status": status,
        "planned_cells": planned,
        "target_receipts_gated": memory_audit.get("cells_gated", 0),
        "target_receipts_valid": len(rows),
        "target_receipts_invalid": len(invalid),
        "cohort_hypothesis_scoring_eligible": all_gated
        and len(rows) == planned
        and len(confirmatory_rows_all) == planned_confirmatory,
        "planned_confirmatory_cells": planned_confirmatory,
        "exploratory_pre_amendment": {
            "amendment": exploratory_registry[0]["amendment_path"]
            if exploratory_registry
            else None,
            "cells": exploratory_registry,
            "rows": exploratory_rows,
            "excluded_from_h1_h2_confirmatory_counts": True,
        },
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
        "loaded_memory_audit_summary": memory_audit,
        "toolchain_reference_pins": toolchain_ref,
        "rows": rows,
        "cohort_rows": cohort_rows,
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