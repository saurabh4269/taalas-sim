#!/usr/bin/env python3
"""Merge shard-agent B2Q receipts into runs/B2Q with coordinator re-validation.

Shard PRs contribute only canonical ``p_storage_*.json`` plus
``b2q_loaded_memory_audit.json`` under ``results/matched_v2/prospective/runs/B2Q/``.
Does not score; use ``score_geometry_reuse_corrected.py`` at 30/30 gated.
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import AUDIT_SIDECAR, STYLE_TO_FAMILY

FAMILY_TO_STYLE = {v: k for k, v in STYLE_TO_FAMILY.items()}
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    B2Q_OP_STREAM_DIGEST,
    FAMILY_ALIASES,
    _audit_roles_for,
)
from eval.matched_v2.prospective.toolchain_parity import (
    load_reference_toolchain_pins,
    validate_target_toolchain_parity,
)
from model.s0_golden_corpus import PRIMARY_MODEL_SHA256

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_RUNS = ROOT / "results/matched_v2/prospective/runs"


def _receipt_model_sha(doc: dict) -> str | None:
    for row in (doc.get("inputs") or {}).get("files") or []:
        if row.get("path") == "model/checkpoint/model.safetensors":
            return row.get("sha256")
    return None


def validate_audit_sidecar(audit: dict, *, p: int, family: str) -> list[str]:
    issues: list[str] = []
    fam = FAMILY_ALIASES.get(family, family)
    if not audit.get("gate_ok"):
        issues.append("audit gate_ok is false")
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


def infer_cell(audit_path: Path) -> tuple[int, str, int]:
    audit = json.loads(audit_path.read_text())
    p = int(audit["p"])
    fam = str(audit["family"])
    receipt_dir = audit_path.parent
    receipts = list(receipt_dir.glob("p_storage_*.json"))
    if not receipts:
        raise SystemExit(f"no receipt beside {audit_path}")
    doc = json.loads(receipts[0].read_text())
    seed = int((doc.get("seed") or {})["implementation"])
    return p, fam, seed


def import_tree(*, src: Path, dest_root: Path, dry_run: bool) -> int:
    issues_total: list[str] = []
    imported = 0
    toolchain_ref = load_reference_toolchain_pins()
    for audit_path in sorted(src.rglob(AUDIT_SIDECAR)):
        if "/B2Q/" not in audit_path.as_posix().replace("\\", "/"):
            continue
        try:
            p, family, seed = infer_cell(audit_path)
        except (KeyError, SystemExit) as exc:
            issues_total.append(f"{audit_path}: {exc}")
            continue
        style = FAMILY_TO_STYLE[family]
        rel = Path("B2Q") / f"P{p}" / f"s{seed}" / "B2Q"
        canon = f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"
        src_receipts = list(audit_path.parent.glob("p_storage_*.json"))
        if not src_receipts:
            issues_total.append(f"{audit_path}: missing receipt json")
            continue
        src_receipt = src_receipts[0]
        for path in (src_receipt, audit_path):
            if path.name != canon and path == src_receipt and canon in [x.name for x in src_receipts]:
                src_receipt = audit_path.parent / canon
                break

        dest_dir = dest_root / rel
        dest_receipt = dest_dir / canon
        dest_audit = dest_dir / AUDIT_SIDECAR

        doc = json.loads(src_receipt.read_text())
        bound_issues = validate_bound_core_receipt(doc)
        if bound_issues:
            issues_total.append(f"{rel}: bound_validation: {bound_issues}")
            continue
        tool_issues = validate_target_toolchain_parity(doc, toolchain_ref)
        if tool_issues:
            issues_total.append(f"{rel}: toolchain_parity: {tool_issues}")
            continue
        model_sha = _receipt_model_sha(doc)
        if model_sha != PRIMARY_MODEL_SHA256:
            issues_total.append(f"{rel}: model.safetensors sha {model_sha!r}")
            continue
        audit = json.loads(audit_path.read_text())
        audit_issues = validate_audit_sidecar(audit, p=p, family=family)
        if audit_issues:
            issues_total.append(f"{rel}: audit: {audit_issues}")
            continue

        if not dry_run:
            dest_dir.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src_receipt, dest_receipt)
            shutil.copy2(audit_path, dest_audit)
        imported += 1
        print(f"ok {rel} ({family} P{p} s{seed})")

    for line in issues_total:
        print(line, file=sys.stderr)
    print(f"imported {imported} gated cells", file=sys.stderr)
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