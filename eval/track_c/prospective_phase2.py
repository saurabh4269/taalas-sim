#!/usr/bin/env python3
"""Phase-2 prospective_v1 receipt rollup (counts only; no prediction scoring)."""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from eval.track_c.model import FAMILY_ORDER
from eval.track_c.prospective_v1 import (
    ATTEMPT_TAG,
    IMAGE_ID,
    LOGICAL_TRITS_SHA256,
    WIDTHS_P,
)

ROOT = Path(__file__).resolve().parents[2]
SELECT_FAMILIES = frozenset(FAMILY_ORDER)
INIT_STYLES = frozenset({"init_p", "init_s", "lut"})


def _init_gate_ok(doc: dict[str, Any]) -> bool:
    style = str(doc.get("storage_style") or "").lower()
    if style not in INIT_STYLES:
        return True
    fc = str(doc.get("failure_class") or "")
    if fc in ("mapping_failure", "datapath_pruned"):
        return False
    return bool(doc.get("synth_completed"))


def scoring_denominator_eligible(doc: dict[str, Any], *, receipt_name: str) -> tuple[bool, str]:
    if str(doc.get("image_id") or "").upper() != IMAGE_ID:
        return False, "image_id"
    if doc.get("logical_trits_sha256") != LOGICAL_TRITS_SHA256:
        return False, "logical_trits_sha256"
    src = str(doc.get("source") or "")
    if ATTEMPT_TAG not in receipt_name and ATTEMPT_TAG not in src:
        return False, "attempt_tag"
    style = str(doc.get("storage_style") or "").lower()
    if style not in SELECT_FAMILIES:
        return False, "storage_style_not_select"
    if not doc.get("route_completed"):
        return False, "route_incomplete"
    if doc.get("route_legal") is not True:
        return False, "route_not_legal"
    res = doc.get("resources") or {}
    wo = res.get("wire_overuse")
    if wo != 0:
        return False, "wire_overuse"
    if res.get("datapath_gate_ok") is not True:
        return False, "datapath_gate"
    if not _init_gate_ok(doc):
        return False, "init_gate"
    part = str(doc.get("partition") or "")
    if part != "holdout_content":
        return False, "partition"
    return True, "eligible"


def summarize_receipt_dir(
    receipt_dir: Path,
    *,
    implementation_seed: int,
) -> dict[str, Any]:
    glob_suffix = f"_s{implementation_seed}_{ATTEMPT_TAG}.json"
    paths = sorted(receipt_dir.glob(f"p_storage_P*{glob_suffix}"))
    per_corner: list[dict[str, Any]] = []
    routed = 0
    timing_met = 0
    scoring_eligible = 0
    excluded = 0
    exclusion_reasons: dict[str, int] = {}

    for path in paths:
        doc = json.loads(path.read_text())
        p = int(doc.get("read_parallelism_p") or 0)
        style = str(doc.get("storage_style") or "")
        is_routed = bool(doc.get("route_completed")) and doc.get("route_legal") is True
        if is_routed:
            routed += 1
        if doc.get("timing_met") is True:
            timing_met += 1
        ok, reason = scoring_denominator_eligible(doc, receipt_name=path.name)
        if ok:
            scoring_eligible += 1
        else:
            excluded += 1
            exclusion_reasons[reason] = exclusion_reasons.get(reason, 0) + 1
        per_corner.append(
            {
                "receipt": path.name,
                "p": p,
                "storage_style": style,
                "route_completed": doc.get("route_completed"),
                "route_legal": doc.get("route_legal"),
                "timing_met": doc.get("timing_met"),
                "scoring_denominator": ok,
                "exclusion_reason": None if ok else reason,
            }
        )

    expected = len(WIDTHS_P) * (len(SELECT_FAMILIES) + 1)  # + FREE diagnostic
    prereg_sha = (receipt_dir / "preregistered_manifest.sha256").read_text().strip()
    return {
        "schema": "taalas-prospective-v1-phase2-rollup",
        "cohort": "prospective_v1",
        "image_id": IMAGE_ID,
        "logical_trits_sha256": LOGICAL_TRITS_SHA256,
        "implementation_seed": implementation_seed,
        "attempt_tag": ATTEMPT_TAG,
        "preregistered_manifest_sha256": prereg_sha,
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "expected_corners": expected,
        "receipt_files_found": len(paths),
        "counts": {
            "routed": routed,
            "timing_met": timing_met,
            "scoring_denominator_eligible": scoring_eligible,
            "excluded_from_scoring_denominator": excluded,
        },
        "exclusion_reason_histogram": dict(sorted(exclusion_reasons.items())),
        "corners": per_corner,
        "notes": (
            "FREE swept but excluded from primary scoring denominator per manifest; "
            "timing_miss rows are counted in excluded, not silently dropped."
        ),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Roll up prospective_v1 phase-2 sealed receipts")
    ap.add_argument("--receipt-dir", type=Path, default=ROOT / "sealed/prospective_v1/seed7")
    ap.add_argument("--implementation-seed", type=int, default=7)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    receipt_dir = args.receipt_dir if args.receipt_dir.is_absolute() else ROOT / args.receipt_dir
    doc = summarize_receipt_dir(receipt_dir, implementation_seed=args.implementation_seed)
    out = args.out or (receipt_dir / "exclusion_summary.json")
    out.write_text(json.dumps(doc, indent=2) + "\n")
    c = doc["counts"]
    print(
        f"prospective_v1 seed{args.implementation_seed}: "
        f"routed={c['routed']} timing_met={c['timing_met']} "
        f"excluded={c['excluded_from_scoring_denominator']} "
        f"(scoring_eligible={c['scoring_denominator_eligible']})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())