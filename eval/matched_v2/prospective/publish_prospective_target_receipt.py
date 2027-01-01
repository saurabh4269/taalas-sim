#!/usr/bin/env python3
"""Copy a bound B2Q attempt receipt into the prospective runs tree."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    build_audit_record,
    resolve_attempt_gen_dir,
    resolve_attempt_run_dir,
    write_audit_sidecar,
)
from eval.matched_v2.prospective.b2q_memory_closure import attach_memory_closure_to_receipt
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT,
    t16_part_digests_for,
    validate_b2q_target_loaded_memory,
)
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
    image: str,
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

    run_dir = resolve_attempt_run_dir(
        attempt_root=attempt_root,
        image=image,
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    )
    gen_dir = resolve_attempt_gen_dir(
        attempt_root=attempt_root,
        image=image,
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    )
    meta_path = gen_dir / "cell_meta.json"
    if not meta_path.is_file():
        raise SystemExit(f"missing gen cell_meta {meta_path}")
    cell_meta = json.loads(meta_path.read_text())

    style = STYLE_MAP[family]
    rel_dir = runs_root / image / f"P{p}" / f"s{seed}" / "B2Q"
    rel_dir.mkdir(parents=True, exist_ok=True)
    dest = rel_dir / f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"

    tool_issues = validate_target_toolchain_parity(
        doc,
        attempt_dir=run_dir,
        receipt_path=dest,
    )
    if tool_issues:
        raise SystemExit(f"toolchain: {tool_issues}")

    t16 = t16_part_digests_for(p=p, family=family)
    gate_issues = validate_b2q_target_loaded_memory(
        gen_dir=gen_dir,
        family=family,
        p=p,
        cell_meta=cell_meta,
        t16_reference_digests=t16,
    )
    if gate_issues:
        raise SystemExit(f"loaded_memory_gate: {gate_issues}")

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

    audit_record = build_audit_record(
        gen_dir=gen_dir, family=family, p=p, cell_meta=cell_meta
    )
    audit_record["attempt_id"] = attempt_id
    audit_record["git_head_at_publish"] = doc.get("inputs", {}).get("git_head")
    audit_record["target_loaded_memory_gate_issues"] = gate_issues
    audit_record["geometry_pr144_coordinator_toolchain_commit"] = GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT

    published = attach_memory_closure_to_receipt(
        stamped,
        audit_record=audit_record,
        gate_issues=gate_issues,
        repo_root=ROOT,
    )
    mc = published.get("b2q_memory_closure") or {}
    mc["geometry_pr144_toolchain_parity_commit"] = "4ef0deb2a590f38b0bfed672eca61e11730f631c"
    published["b2q_memory_closure"] = mc

    dest.write_text(json.dumps(published, indent=2) + "\n")
    write_audit_sidecar(dest, audit_record)
    return dest


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-root", type=Path, required=True)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--image", default="B2Q")
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--runs-root", type=Path, default=ROOT / "results/matched_v2/prospective/runs")
    args = ap.parse_args()

    dest = publish_one(
        attempt_root=args.attempt_root.resolve(),
        attempt_id=args.attempt_id,
        image=args.image,
        family=args.family,
        p=args.p,
        seed=args.seed,
        runs_root=args.runs_root.resolve(),
    )
    print(str(dest.relative_to(ROOT)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())