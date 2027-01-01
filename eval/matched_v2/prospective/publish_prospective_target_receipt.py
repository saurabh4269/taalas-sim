#!/usr/bin/env python3
"""Copy a bound B2Q attempt receipt into the prospective runs tree."""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    build_audit_record,
    resolve_attempt_gen_dir,
    resolve_attempt_run_dir,
    write_audit_sidecar,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    t16_part_digests_for,
    validate_b2q_target_loaded_memory,
)
from eval.matched_v2.prospective.toolchain_parity import (
    inject_toolchain_verification,
    load_reference_toolchain_pins,
    validate_target_toolchain_parity,
)
from model.checkpoint_pin import inspect_primary_checkpoint_model
from model.s0_golden_corpus import PRIMARY_MODEL_SHA256

ROOT = Path(__file__).resolve().parents[3]
STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}


def _receipt_model_sha256(doc: dict) -> tuple[str | None, int | None]:
    for row in (doc.get("inputs") or {}).get("files") or []:
        if row.get("path") == "model/checkpoint/model.safetensors":
            return row.get("sha256"), row.get("bytes")
    return None, None


def _assert_receipt_checkpoint(doc: dict, cell_meta: dict) -> list[str]:
    issues: list[str] = []
    rec_sha, rec_bytes = _receipt_model_sha256(doc)
    meta_sha = cell_meta.get("checkpoint_model_sha256")
    if rec_sha != PRIMARY_MODEL_SHA256:
        issues.append(
            f"receipt model.safetensors sha256 {rec_sha!r} != pinned {PRIMARY_MODEL_SHA256}"
        )
    if meta_sha and meta_sha != PRIMARY_MODEL_SHA256:
        issues.append(
            f"cell_meta.checkpoint_model_sha256 {meta_sha!r} != pinned {PRIMARY_MODEL_SHA256}"
        )
    if meta_sha and rec_sha and meta_sha != rec_sha:
        issues.append(
            f"cell_meta checkpoint sha {meta_sha} != receipt model.safetensors {rec_sha}"
        )
    live = inspect_primary_checkpoint_model()
    if live.get("sha256") and rec_sha and live["sha256"] != rec_sha:
        issues.append("receipt model.safetensors does not match workspace checkpoint at publish")
    if rec_bytes is not None and live.get("bytes") is not None and rec_bytes != live["bytes"]:
        issues.append(
            f"receipt model.safetensors bytes {rec_bytes} != workspace {live['bytes']}"
        )
    return issues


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

    attempt_root = args.attempt_root.resolve()
    src = find_receipt(attempt_root, args.attempt_id)
    doc = json.loads(src.read_text())
    issues = validate_bound_core_receipt(doc)
    if issues:
        for i in issues:
            print(i, file=sys.stderr)
        return 4

    run_dir = resolve_attempt_run_dir(
        attempt_root=attempt_root,
        image=args.image,
        family=args.family,
        p=args.p,
        seed=args.seed,
        attempt_id=args.attempt_id,
    )
    gen_dir = resolve_attempt_gen_dir(
        attempt_root=attempt_root,
        image=args.image,
        family=args.family,
        p=args.p,
        seed=args.seed,
        attempt_id=args.attempt_id,
    )
    meta_path = gen_dir / "cell_meta.json"
    if not meta_path.is_file():
        print(f"missing gen cell_meta {meta_path}", file=sys.stderr)
        return 5
    cell_meta = json.loads(meta_path.read_text())
    ckpt_issues = _assert_receipt_checkpoint(doc, cell_meta)
    if ckpt_issues:
        for i in ckpt_issues:
            print(i, file=sys.stderr)
        return 5
    tool_issues = validate_target_toolchain_parity(
        doc,
        load_reference_toolchain_pins(),
        attempt_dir=run_dir,
    )
    if tool_issues:
        for i in tool_issues:
            print(i, file=sys.stderr)
        return 5
    t16 = t16_part_digests_for(p=args.p, family=args.family)
    gate_issues = validate_b2q_target_loaded_memory(
        gen_dir=gen_dir,
        family=args.family,
        p=args.p,
        cell_meta=cell_meta,
        t16_reference_digests=t16,
    )
    if gate_issues:
        for i in gate_issues:
            print(i, file=sys.stderr)
        return 5
    audit_record = build_audit_record(
        gen_dir=gen_dir,
        family=args.family,
        p=args.p,
        seed=args.seed,
        cell_meta=cell_meta,
    )
    audit_record["attempt_id"] = args.attempt_id
    audit_record["git_head_at_publish"] = doc.get("inputs", {}).get("git_head")

    style = STYLE_MAP[args.family]
    rel_dir = (
        args.runs_root
        / args.image
        / f"P{args.p}"
        / f"s{args.seed}"
        / "B2Q"
    )
    rel_dir.mkdir(parents=True, exist_ok=True)
    dest = rel_dir / f"p_storage_P{args.p}_{style}_s{args.seed}_geometry_reuse_corrected_v1.json"
    stamped, stamp_err = inject_toolchain_verification(doc, attempt_dir=run_dir)
    if stamp_err:
        print(stamp_err, file=sys.stderr)
        return 5
    commit_path = dest.parent / f"{dest.stem}.nextpnr.log"
    log_src = run_dir / "nextpnr.log"
    if not log_src.is_file():
        print(f"missing {log_src} for nextpnr_log_commit sidecar", file=sys.stderr)
        return 5
    shutil.copy2(log_src, commit_path)
    tv = stamped.setdefault("toolchain_verification", {})
    tv["nextpnr_log_commit"] = str(commit_path.relative_to(ROOT))
    dest.write_text(json.dumps(stamped, indent=2) + "\n")
    write_audit_sidecar(dest, audit_record)
    print(str(dest.relative_to(ROOT)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())