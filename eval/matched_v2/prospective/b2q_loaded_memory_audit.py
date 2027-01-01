#!/usr/bin/env python3
"""Per-cell B2Q loaded-memory digests vs Codex audit expectations."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective.target_loaded_memory_gate import (
    B2Q_OP_STREAM_DIGEST,
    FAMILY_ALIASES,
    _audit_roles_for,
    _role_key,
)
from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory

ROOT = Path(__file__).resolve().parents[3]
RUNS_ROOT = ROOT / "results/matched_v2/prospective/runs"
LOADED_MEMORY_AUDIT_SUFFIX = ".loaded_memory_audit.json"
LEGACY_AUDIT_SIDECAR = "b2q_loaded_memory_audit.json"
AUDIT_SIDECAR = LEGACY_AUDIT_SIDECAR  # deprecated shared name; use per-receipt sidecars
STYLE_TO_FAMILY = {
    "bram": "bram",
    "dist": "lutram",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
}
FAMILY_TO_STYLE = {v: k for k, v in STYLE_TO_FAMILY.items()}
EXCLUDED_RUN_MARKERS = (
    "/_invalid_",
    "/disclosed_pre_amendment/",
    "/_attempts/",
)


def canonical_receipt_basename(p: int, style: str, seed: int) -> str:
    return f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"


def family_from_receipt_doc(doc: dict[str, Any]) -> str:
    style = str(doc.get("storage_style") or "")
    return STYLE_TO_FAMILY.get(style, style)


def cell_triplet_from_doc(doc: dict[str, Any]) -> tuple[int, str, int]:
    p = int(doc.get("read_parallelism_p") or doc.get("p"))
    seed = int((doc.get("seed") or {})["implementation"])
    fam = family_from_receipt_doc(doc)
    return p, fam, seed


def audit_record_matches_receipt(audit: dict[str, Any], doc: dict[str, Any]) -> bool:
    p, fam, seed = cell_triplet_from_doc(doc)
    audit_seed = audit.get("seed")
    if audit_seed is not None and int(audit_seed) != seed:
        return False
    return int(audit.get("p")) == p and str(audit.get("family")) == fam


def audit_sidecar_path(receipt_path: Path) -> Path:
    return receipt_path.parent / f"{receipt_path.stem}{LOADED_MEMORY_AUDIT_SUFFIX}"


def is_canonical_b2q_receipt(path: Path) -> bool:
    name = path.name
    if not name.startswith("p_storage_") or not name.endswith("_geometry_reuse_corrected_v1.json"):
        return False
    # Skip double-suffix accident names ( ..._v1_P8_bram_s7_... )
    tail = name[len("p_storage_") : -len("_geometry_reuse_corrected_v1.json")]
    if "_geometry_reuse_corrected_v1" in tail:
        return False
    return True


def resolve_attempt_run_dir(
    *,
    attempt_root: Path,
    image: str,
    family: str,
    p: int,
    seed: int,
    attempt_id: str,
) -> Path:
    """Directory holding nextpnr.log, routed.json, and receipt_publish/."""
    return attempt_root / f"{image}_OP_{family}_P{p}__seed{seed}" / attempt_id


def resolve_attempt_gen_dir(
    *,
    attempt_root: Path,
    image: str,
    family: str,
    p: int,
    seed: int,
    attempt_id: str,
) -> Path:
    cell_bucket = resolve_attempt_run_dir(
        attempt_root=attempt_root,
        image=image,
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    )
    return cell_bucket / "worktree" / ".matched_v2_gen" / attempt_id


def build_audit_record(
    *,
    gen_dir: Path,
    family: str,
    p: int,
    seed: int,
    cell_meta: dict[str, Any],
) -> dict[str, Any]:
    fam = FAMILY_ALIASES.get(family, family)
    fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=fam, p=p)
    audit_roles = _audit_roles_for(p=p, family=fam)
    parts_out: list[dict[str, Any]] = []
    observed_by_role: dict[str, str] = {}
    for part in fp["loaded_memory_parts"]:
        role = _role_key(part["role"])
        observed_by_role[role] = part["sha256"]
    for role, expected in sorted(audit_roles.items()):
        parts_out.append(
            {
                "role": role,
                "expected_sha256": expected,
                "observed_sha256": observed_by_role.get(role),
                "match": observed_by_role.get(role) == expected,
            }
        )
    op_expected = B2Q_OP_STREAM_DIGEST.get(p)
    return {
        "p": p,
        "seed": seed,
        "family": fam,
        "image": cell_meta.get("image"),
        "checkpoint_model_sha256": cell_meta.get("checkpoint_model_sha256"),
        "checkpoint_model_bytes": cell_meta.get("checkpoint_model_bytes"),
        "pinned_checkpoint_model_sha256": cell_meta.get("pinned_checkpoint_model_sha256"),
        "rowmajor_logical_digest": cell_meta.get("rowmajor_logical_digest"),
        "op_stream_digest": cell_meta.get("op_stream_digest"),
        "op_stream_audit_expected": op_expected,
        "op_stream_match": cell_meta.get("op_stream_digest") == op_expected,
        "loaded_memory_parts": parts_out,
        "gate_ok": all(row["match"] for row in parts_out)
        and cell_meta.get("op_stream_digest") == op_expected,
    }


def write_audit_sidecar(dest_receipt: Path, record: dict[str, Any]) -> Path:
    sidecar = audit_sidecar_path(dest_receipt)
    sidecar.write_text(json.dumps(record, indent=2) + "\n")
    return sidecar


def load_audit_sidecar(receipt_path: Path) -> dict[str, Any] | None:
    per = audit_sidecar_path(receipt_path)
    if per.is_file():
        audit = json.loads(per.read_text())
        doc = json.loads(receipt_path.read_text())
        if audit_record_matches_receipt(audit, doc):
            return audit
        return None
    legacy = receipt_path.parent / LEGACY_AUDIT_SIDECAR
    if legacy.is_file():
        audit = json.loads(legacy.read_text())
        doc = json.loads(receipt_path.read_text())
        if audit_record_matches_receipt(audit, doc):
            return audit
    return None


def _path_excluded(rel: str) -> bool:
    return any(marker in rel for marker in EXCLUDED_RUN_MARKERS)


def discover_receipt_audit_pairs(cell_dir: Path) -> list[tuple[Path, Path]]:
    """Pair canonical receipts with per-cell or legacy (family-matched) audits."""
    pairs: list[tuple[Path, Path]] = []
    receipts: dict[str, Path] = {}
    for receipt in sorted(cell_dir.glob("p_storage_*.json")):
        if not is_canonical_b2q_receipt(receipt):
            continue
        doc = json.loads(receipt.read_text())
        fam = family_from_receipt_doc(doc)
        p, _, seed = cell_triplet_from_doc(doc)
        style = FAMILY_TO_STYLE[fam]
        canon = canonical_receipt_basename(p, style, seed)
        if receipt.name != canon:
            continue
        receipts[fam] = receipt

    for fam, receipt in receipts.items():
        per = audit_sidecar_path(receipt)
        if per.is_file():
            pairs.append((receipt, per))
            continue
        legacy = cell_dir / LEGACY_AUDIT_SIDECAR
        if legacy.is_file():
            audit = json.loads(legacy.read_text())
            if str(audit.get("family")) == fam:
                pairs.append((receipt, legacy))

    return pairs


def planned_b2q_cells() -> list[tuple[int, str, int]]:
    from eval.matched_v2.prospective.geometry_reuse_protocol import (
        IMPLEMENTATION_SEEDS,
        STORAGE_STYLES,
        WIDTHS_P_CORRECTED,
    )

    out: list[tuple[int, str, int]] = []
    for p in WIDTHS_P_CORRECTED:
        for style in STORAGE_STYLES:
            fam = STYLE_TO_FAMILY[style]
            for seed in IMPLEMENTATION_SEEDS:
                out.append((p, fam, seed))
    return out


def verify_planned_gated_audits(
    runs_root: Path = RUNS_ROOT,
    *,
    image: str = "B2Q",
) -> tuple[int, list[str]]:
    """Count cells with a dedicated gate_ok audit sidecar matching the receipt."""
    issues: list[str] = []
    gated = 0
    for p, fam, seed in planned_b2q_cells():
        style = FAMILY_TO_STYLE[fam]
        rel_dir = runs_root / image / f"P{p}" / f"s{seed}" / image
        canon = canonical_receipt_basename(p, style, seed)
        receipt = rel_dir / canon
        label = f"P{p}/{fam}/s{seed}"
        if not receipt.is_file():
            issues.append(f"{label}: missing receipt {canon}")
            continue
        doc = json.loads(receipt.read_text())
        per = audit_sidecar_path(receipt)
        if not per.is_file():
            issues.append(f"{label}: missing per-cell audit {per.name}")
            continue
        audit = json.loads(per.read_text())
        if not audit.get("gate_ok"):
            issues.append(f"{label}: gate_ok false")
            continue
        if not audit_record_matches_receipt(audit, doc):
            issues.append(f"{label}: audit family/p/seed mismatch")
            continue
        gated += 1
    return gated, issues


def normalize_cell_dir_audits(cell_dir: Path, *, dry_run: bool = False) -> int:
    """Write per-cell audit files; remove legacy sidecar when all pairs migrated."""
    moved = 0
    for receipt, audit_path in discover_receipt_audit_pairs(cell_dir):
        dest = audit_sidecar_path(receipt)
        if dest == audit_path and dest.is_file():
            moved += 1
            continue
        if not dry_run:
            record = json.loads(audit_path.read_text())
            doc = json.loads(receipt.read_text())
            if record.get("seed") is None:
                record["seed"] = cell_triplet_from_doc(doc)[2]
            dest.write_text(json.dumps(record, indent=2) + "\n")
        moved += 1
    legacy = cell_dir / LEGACY_AUDIT_SIDECAR
    if not dry_run and legacy.is_file():
        legacy_pairs = discover_receipt_audit_pairs(cell_dir)
        if all(audit_sidecar_path(r).is_file() for r, _ in legacy_pairs):
            legacy.unlink()
    return moved


def collect_published_audit_report(runs_root: Path = RUNS_ROOT) -> dict[str, Any]:
    """Aggregate per-cell sidecars under runs/B2Q (excludes quarantine / disclosed trees)."""
    cells: list[dict[str, Any]] = []
    seen: set[tuple[int, str, int]] = set()
    b2q_root = runs_root / "B2Q"
    if b2q_root.is_dir():
        for cell_dir in sorted(b2q_root.rglob("B2Q")):
            if not cell_dir.is_dir():
                continue
            rel_base = str(cell_dir.relative_to(ROOT))
            if _path_excluded(rel_base):
                continue
            for receipt, audit_path in discover_receipt_audit_pairs(cell_dir):
                doc = json.loads(receipt.read_text())
                key = cell_triplet_from_doc(doc)
                if key in seen:
                    continue
                seen.add(key)
                rec = json.loads(audit_path.read_text())
                rec["sidecar_path"] = str(audit_sidecar_path(receipt).relative_to(ROOT))
                rec["receipt_path"] = str(receipt.relative_to(ROOT))
                cells.append(rec)
    gated = sum(1 for c in cells if c.get("gate_ok"))
    return {
        "schema": "b2q-loaded-memory-audit-report",
        "cells_reported": len(cells),
        "cells_gated": gated,
        "planned_cells": len(planned_b2q_cells()),
        "cells": cells,
    }


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser(description="B2Q loaded-memory audit report")
    ap.add_argument("--runs-root", type=Path, default=RUNS_ROOT)
    ap.add_argument(
        "--out",
        type=Path,
        default=ROOT / "results/matched_v2/prospective/b2q_loaded_memory_audit_report.json",
    )
    ap.add_argument(
        "--normalize",
        action="store_true",
        help="Migrate legacy shared b2q_loaded_memory_audit.json to per-receipt sidecars",
    )
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    if args.normalize:
        b2q = args.runs_root / "B2Q"
        total = 0
        for cell_dir in sorted(b2q.rglob("B2Q")) if b2q.is_dir() else []:
            total += normalize_cell_dir_audits(cell_dir, dry_run=args.dry_run)
        gated, issues = verify_planned_gated_audits(args.runs_root)
        for line in issues:
            print(line)
        print(f"normalized_pairs={total} gated={gated}/30")
        return 1 if issues and gated < 30 else 0
    report = collect_published_audit_report(args.runs_root)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(
        f"wrote {args.out} gated={report['cells_gated']}/{report['planned_cells']} "
        f"reported={report['cells_reported']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())