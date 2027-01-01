#!/usr/bin/env python3
"""Publish bound T16 geometry_reuse_corrected receipt (100T device replication)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    resolve_attempt_gen_dir,
    resolve_attempt_run_dir,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.toolchain_parity import (
    inject_toolchain_verification,
    validate_target_toolchain_parity,
)

ROOT = Path(__file__).resolve().parents[3]
STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}


def find_receipt(attempt_root: Path, attempt_id: str) -> Path:
    for att in sorted(attempt_root.rglob(attempt_id)):
        if not att.is_dir() or att.name != attempt_id:
            continue
        pub = att / "receipt_publish"
        if not pub.is_dir():
            continue
        jsons = sorted(pub.glob("p_storage_*.json"))
        if jsons:
            return jsons[-1]
    raise SystemExit(f"no receipt under {attempt_root} for attempt_id={attempt_id!r}")


def publish_one(
    *,
    attempt_root: Path,
    attempt_id: str,
    family: str,
    p: int,
    seed: int,
    runs_root: Path,
) -> Path:
    src = find_receipt(attempt_root, attempt_id)
    doc = json.loads(src.read_text())
    issues = validate_bound_core_receipt(doc)
    if issues:
        raise SystemExit(f"bound receipt: {issues}")
    if doc.get("image_id") != "T16":
        raise SystemExit(f"expected image_id T16, got {doc.get('image_id')!r}")

    run_dir = resolve_attempt_run_dir(
        attempt_root=attempt_root,
        image="T16",
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    )
    gen_dir = resolve_attempt_gen_dir(
        attempt_root=attempt_root,
        image="T16",
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    )
    if not (gen_dir / "cell_meta.json").is_file():
        raise SystemExit(f"missing gen cell_meta {gen_dir / 'cell_meta.json'}")

    style = STYLE_MAP[family]
    rel_dir = runs_root / "T16" / f"P{p}" / f"s{seed}" / "T16"
    rel_dir.mkdir(parents=True, exist_ok=True)
    dest = rel_dir / f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"

    tool_issues = validate_target_toolchain_parity(
        doc,
        attempt_dir=run_dir,
        receipt_path=dest,
    )
    if tool_issues:
        raise SystemExit(f"toolchain: {tool_issues}")

    stamped, stamp_err = inject_toolchain_verification(doc, attempt_dir=run_dir)
    if stamp_err:
        raise SystemExit(stamp_err)

    post_tool = validate_target_toolchain_parity(
        stamped,
        attempt_dir=run_dir,
        receipt_path=dest,
    )
    if post_tool:
        raise SystemExit(f"toolchain after stamp: {post_tool}")

    stamped["reference_cohort"] = "geometry_reuse_corrected_v1"
    stamped["device_replication_role"] = "T16_reference_100t"
    dest.write_text(json.dumps(stamped, indent=2) + "\n")
    return dest


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-root", type=Path, required=True)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--runs-root", type=Path, required=True)
    args = ap.parse_args()

    dest = publish_one(
        attempt_root=args.attempt_root.resolve(),
        attempt_id=args.attempt_id,
        family=args.family,
        p=args.p,
        seed=args.seed,
        runs_root=args.runs_root.resolve(),
    )
    print(str(dest.relative_to(ROOT)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())