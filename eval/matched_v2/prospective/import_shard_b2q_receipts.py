#!/usr/bin/env python3
"""Merge shard-agent B2Q receipts into runs/B2Q with coordinator re-validation.

Shard PRs contribute canonical ``p_storage_*.json`` plus loaded-memory audit
sidecars (per-receipt ``*.loaded_memory_audit.json``, or legacy shared
``b2q_loaded_memory_audit.json`` when family matches).

Does not score; use ``score_geometry_reuse_corrected.py`` at 30/30 gated.
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    LEGACY_AUDIT_SIDECAR,
    LOADED_MEMORY_AUDIT_SUFFIX,
    audit_record_matches_receipt,
    audit_sidecar_path,
    canonical_receipt_basename,
    discover_receipt_audit_pairs,
    family_from_receipt_doc,
    is_canonical_b2q_receipt,
    normalize_cell_dir_audits,
    verify_planned_gated_audits,
    write_audit_sidecar,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    B2Q_OP_STREAM_DIGEST,
    FAMILY_ALIASES,
    _audit_roles_for,
)
from eval.matched_v2.prospective.toolchain_parity import (
    inject_toolchain_verification,
    load_reference_toolchain_pins,
    validate_target_toolchain_parity,
)
from model.s0_golden_corpus import PRIMARY_MODEL_SHA256

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_RUNS = ROOT / "results/matched_v2/prospective/runs"

FAMILY_TO_STYLE = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}


def _receipt_model_sha(doc: dict) -> str | None:
    for row in (doc.get("inputs") or {}).get("files") or []:
        if row.get("path") == "model/checkpoint/model.safetensors":
            return row.get("sha256")
    return None


def validate_audit_sidecar(audit: dict, *, p: int, family: str, seed: int) -> list[str]:
    issues: list[str] = []
    fam = FAMILY_ALIASES.get(family, family)
    if not audit.get("gate_ok"):
        issues.append("audit gate_ok is false")
    if int(audit.get("p", -1)) != p:
        issues.append("audit p mismatch")
    if audit.get("seed") is not None and int(audit.get("seed")) != seed:
        issues.append("audit seed mismatch")
    if str(audit.get("family")) != fam:
        issues.append(f"audit family {audit.get('family')!r} != {fam!r}")
    expected_op = B2Q_OP_STREAM_DIGEST.get(p)
    if audit.get("op_stream_digest") != expected_op:
        issues.append("audit op_stream_digest != protocol audit constant")
    for part in audit.get("loaded_memory_parts") or []:
        if not part.get("match"):
            issues.append(f"audit part {part.get('role')!r} match=false")
    ck = audit.get("checkpoint_model_sha256")
    if ck is not None and ck != PRIMARY_MODEL_SHA256:
        issues.append(f"audit checkpoint sha {ck} != pin")
    if audit.get("rowmajor_logical_digest") and audit["rowmajor_logical_digest"] != (
        "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
    ):
        issues.append("audit rowmajor_logical_digest != B2Q pin")
    roles = _audit_roles_for(p=p, family=fam)
    roles_in_audit = {p.get("role") for p in audit.get("loaded_memory_parts") or []}
    missing = set(roles) - roles_in_audit
    if missing:
        issues.append(f"audit missing roles {sorted(missing)}")
    return issues


def _dest_paths(doc: dict) -> tuple[Path, str]:
    p = int(doc.get("read_parallelism_p") or doc.get("p"))
    seed = int((doc.get("seed") or {})["implementation"])
    fam = family_from_receipt_doc(doc)
    style = FAMILY_TO_STYLE[fam]
    rel = Path("B2Q") / f"P{p}" / f"s{seed}" / "B2Q"
    canon = canonical_receipt_basename(p, style, seed)
    return rel, canon


def import_tree(*, src: Path, dest_root: Path, dry_run: bool) -> int:
    issues_total: list[str] = []
    imported = 0
    toolchain_ref = load_reference_toolchain_pins()
    src_b2q = src / "B2Q"
    if not src_b2q.is_dir():
        print(f"missing {src_b2q}", file=sys.stderr)
        return 1

    seen_cells: set[tuple[int, str, int]] = set()
    for cell_dir in sorted(src_b2q.rglob("B2Q")):
        if not cell_dir.is_dir():
            continue
        for receipt_path, audit_path in discover_receipt_audit_pairs(cell_dir):
            if not is_canonical_b2q_receipt(receipt_path):
                continue
            doc = json.loads(receipt_path.read_text())
            p, fam, seed = int(doc.get("read_parallelism_p") or doc.get("p")), family_from_receipt_doc(
                doc
            ), int((doc.get("seed") or {})["implementation"])
            cell_key = (p, fam, seed)
            if cell_key in seen_cells:
                continue
            seen_cells.add(cell_key)

            rel, canon = _dest_paths(doc)
            doc, stamp_err = inject_toolchain_verification(doc, receipt_path=receipt_path)
            if stamp_err:
                issues_total.append(f"{rel}/{canon}: {stamp_err}")
                continue
            dest_dir = dest_root / rel
            dest_receipt = dest_dir / canon
            dest_audit = audit_sidecar_path(dest_receipt)

            bound_issues = validate_bound_core_receipt(doc)
            if bound_issues:
                issues_total.append(f"{rel}/{canon}: bound_validation: {bound_issues}")
                continue
            tool_issues = validate_target_toolchain_parity(
                doc, toolchain_ref, receipt_path=receipt_path
            )
            if tool_issues:
                issues_total.append(f"{rel}/{canon}: toolchain_parity: {tool_issues}")
                continue
            model_sha = _receipt_model_sha(doc)
            if model_sha != PRIMARY_MODEL_SHA256:
                issues_total.append(f"{rel}/{canon}: model.safetensors sha {model_sha!r}")
                continue
            audit = json.loads(audit_path.read_text())
            if not audit_record_matches_receipt(audit, doc):
                issues_total.append(f"{rel}/{canon}: audit does not match receipt family/p/seed")
                continue
            audit_issues = validate_audit_sidecar(audit, p=p, family=fam, seed=seed)
            if audit_issues:
                issues_total.append(f"{rel}/{canon}: audit: {audit_issues}")
                continue

            if not dry_run:
                dest_dir.mkdir(parents=True, exist_ok=True)
                src_receipt = receipt_path.resolve()
                dst_receipt = dest_receipt.resolve()
                if src_receipt != dst_receipt:
                    dest_receipt.write_text(json.dumps(doc, indent=2) + "\n")
                record = dict(audit)
                record.setdefault("seed", seed)
                write_audit_sidecar(dest_receipt, record)
                legacy = dest_dir / LEGACY_AUDIT_SIDECAR
                if legacy.is_file() and legacy.resolve() != audit_path.resolve():
                    legacy.unlink(missing_ok=True)
            imported += 1
            print(f"ok {rel}/{canon} ({fam} P{p} s{seed})")

    if not dry_run:
        dest_b2q = dest_root / "B2Q"
        if dest_b2q.is_dir():
            for cell_dir in sorted(dest_b2q.rglob("B2Q")):
                normalize_cell_dir_audits(cell_dir)

    gated, cohort_issues = verify_planned_gated_audits(dest_root)
    for line in issues_total:
        print(line, file=sys.stderr)
    for line in cohort_issues:
        print(f"cohort: {line}", file=sys.stderr)
    print(f"imported {imported} cells; cohort gated {gated}/30", file=sys.stderr)
    return 1 if issues_total else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--src", type=Path, required=True, help="Tree containing runs/B2Q/...")
    ap.add_argument("--dest", type=Path, default=DEFAULT_RUNS)
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    src = args.src.resolve()
    if not (src / "B2Q").is_dir() and (src / "results/matched_v2/prospective/runs/B2Q").is_dir():
        src = src / "results/matched_v2/prospective/runs"
    return import_tree(src=src, dest_root=args.dest.resolve(), dry_run=args.dry_run)


if __name__ == "__main__":
    raise SystemExit(main())