#!/usr/bin/env python3
"""Dry-run prospective finalize: validate matched_v2 core receipts vs draft."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import (
    T16_LOGICAL_TRITS_SHA256,
    packed_triplet,
    prediction_key,
)
from eval.matched_v2.prospective import build_predictions_seal as bps
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORE_FAMILY_BY_STORAGE_STYLE,
    IMPLEMENTATION_SEEDS,
    REFERENCE_IMAGE_ID,
    WIDTHS_P_CORRECTED,
    WP02_ACCEPTANCE_COMMIT,
    load_protocol,
    load_wp02_acceptance_record,
)
from eval.matched_v2.prospective.build_predictions_seal import load_draft
from eval.matched_v2.prospective.source_closure import validate_bound_resolved_sources
from eval.receipts import SCHEMA_V2, validate_receipt

ROOT = Path(__file__).resolve().parents[3]
REQUIRED_TOP_FIELDS = (
    "schema_version",
    "image_id",
    "storage_style",
    "read_parallelism_p",
    "seed",
    "inputs",
    "resources",
)


def canonical_publish_receipts(root: Path) -> list[Path]:
    """Published p_storage receipts (exclude nested shadow artifacts)."""
    base = root / "results/matched_v2/core"
    if not base.is_dir():
        return []
    out: list[Path] = []
    for path in sorted(base.rglob("p_storage_P*_*.json")):
        if "_shadow" in path.name:
            continue
        rel = path.relative_to(base)
        parts = rel.parts
        if len(parts) < 5:
            continue
        if parts[-2] != REFERENCE_IMAGE_ID:
            continue
        out.append(path)
    return out


def shadow_sibling_receipts(root: Path) -> list[Path]:
    """Extra p_storage files co-located with canonical publish (relay to shadows)."""
    base = root / "results/matched_v2/core"
    if not base.is_dir():
        return []
    return sorted(
        p
        for p in base.rglob("p_storage_P*_*.json")
        if "_shadow" in p.name and p.parent.name == REFERENCE_IMAGE_ID
    )


def validate_one(path: Path, wp02: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    try:
        doc = json.loads(path.read_text())
    except json.JSONDecodeError as e:
        return [f"{path}: invalid JSON ({e})"]
    if doc.get("schema_version") != SCHEMA_V2:
        issues.append(f"schema_version expected {SCHEMA_V2!r}, got {doc.get('schema_version')!r}")
    for field in REQUIRED_TOP_FIELDS:
        if field not in doc:
            issues.append(f"missing top-level {field}")
    try:
        validate_receipt(doc, path=path)
    except Exception as e:
        issues.append(f"validate_receipt: {e}")
    if doc.get("image_id") != REFERENCE_IMAGE_ID:
        issues.append(f"image_id expected T16, got {doc.get('image_id')!r}")
    lt = doc.get("logical_trits_sha256") or doc.get("image_sha256")
    if lt and lt != T16_LOGICAL_TRITS_SHA256:
        issues.append(f"T16 logical_trits_sha256 mismatch ({lt[:16]}…)")
    if not bps.receipt_matches_wp02(doc, wp02):
        inputs = doc.get("inputs") or {}
        issues.append(
            f"wp02 pin fail: inputs.git_head={inputs.get('git_head')!r} "
            f"expected {WP02_ACCEPTANCE_COMMIT}"
        )
    if packed_triplet(doc) is None:
        res = doc.get("resources") or {}
        rb = res.get("routed_physical_bels") or {}
        issues.append(
            "packed_triplet missing (need resources.routed_physical_bels "
            f"slice_lutx/slice_ffx/ramb36*: got rb keys {sorted(rb.keys())[:8]})"
        )
    if doc.get("route_completed") is not True:
        issues.append("route_completed (top-level) not true")
    res = doc.get("resources") or {}
    wo = res.get("wire_overuse")
    rb = res.get("routed_physical_bels") or {}
    if wo is None:
        wo = rb.get("wire_overuse")
    if wo not in (0, 0.0):
        issues.append(f"wire_overuse expected 0, got {wo!r}")
    dg = res.get("datapath_gate_ok")
    if dg is not True:
        issues.append(f"resources.datapath_gate_ok expected true, got {dg!r}")
    issues.extend(validate_bound_resolved_sources(doc))
    return issues


def main() -> int:
    ap = argparse.ArgumentParser(description="Validate core receipts for WP10 finalize")
    ap.add_argument(
        "--root",
        type=Path,
        default=ROOT,
        help="repo root containing results/matched_v2/core",
    )
    ap.add_argument("--dry-run-finalize", action="store_true")
    args = ap.parse_args()
    wp02 = load_wp02_acceptance_record()
    draft = load_draft()
    protocol = load_protocol()
    if draft["protocol_sha256"] != protocol["protocol_sha256"]:
        print("WARNING: draft protocol_sha256 != frozen protocol file", file=sys.stderr)

    paths = canonical_publish_receipts(args.root)
    print(f"canonical p_storage receipts under core: {len(paths)}")
    extras = shadow_sibling_receipts(args.root)
    if extras:
        print(
            f"WARNING: {len(extras)} *_shadow* p_storage files under …/T16/ "
            f"(exclude from publish dir; wp02 pin often wrong):"
        )
        for p in extras[:12]:
            print(f"  {p.relative_to(args.root)}")
        if len(extras) > 12:
            print(f"  … and {len(extras) - 12} more")
    all_issues: dict[str, list[str]] = {}
    for path in paths:
        rel = path.relative_to(args.root)
        iss = validate_one(path, wp02)
        if iss:
            all_issues[str(rel)] = iss

    indexed = bps.index_corrected_sources(args.root, wp02)
    logic_keys = [
        prediction_key(p=p, style="logic_inferred", seed=s)
        for p in WIDTHS_P_CORRECTED
        for s in IMPLEMENTATION_SEEDS
    ]
    print("\nLOGIC draft keys vs indexed:")
    for key in logic_keys:
        hit = indexed.get(key)
        status = "OK" if hit else "MISSING"
        print(f"  {key}: {status}")
        if hit:
            trip = packed_triplet(hit[1])
            print(f"    -> {hit[0].relative_to(args.root)} predicted={trip}")

    expected_dirs = {
        r["key"]: r["expected_core_receipt_dir"]
        for r in draft["prediction_rows"]
        if r["storage_style"] == "logic_inferred"
    }
    for key, exp_dir in expected_dirs.items():
        p = args.root / exp_dir
        pub = list(p.glob("p_storage_*.json")) if p.is_dir() else []
        if len(pub) != 1:
            all_issues.setdefault(exp_dir, []).append(
                f"expected exactly one p_storage_*.json, found {len(pub)}"
            )

    if all_issues:
        print("\nFIELD / LAYOUT ISSUES:")
        for rel, iss in sorted(all_issues.items()):
            for line in iss:
                print(f"  {rel}: {line}")
    else:
        print("\nNo field issues on canonical receipts.")

    if args.dry_run_finalize:
        missing_logic = [k for k in logic_keys if k not in indexed]
        try:
            doc = bps.build_predictions_document(
                args.root, protocol, wp02, draft=draft
            )
            missing = [r for r in doc["prediction_rows"] if "predicted" not in r]
            print(
                f"\nDry-run finalize: {len(doc['prediction_rows'])} rows, "
                f"{len(missing)} missing predictions"
            )
            for row in missing:
                print(f"  missing {row['key']}")
        except SystemExit as e:
            print(f"\nDry-run finalize aborted: {e}", file=sys.stderr)
            return 2
        if missing_logic:
            return 1
    return 1 if all_issues else 0


if __name__ == "__main__":
    raise SystemExit(main())