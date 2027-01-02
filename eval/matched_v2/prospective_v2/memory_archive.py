"""Loaded-memory audit + literal file archiving (v2)."""

from __future__ import annotations

import hashlib
import json
import shutil
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import ARCHIVE_ROOT, ROOT

AUDIT_SUFFIX = ".loaded_memory_audit.json"


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def audit_sidecar_path(receipt_path: Path) -> Path:
    return receipt_path.parent / f"{receipt_path.stem}{AUDIT_SUFFIX}"


def load_audit(receipt_path: Path) -> dict[str, Any] | None:
    side = audit_sidecar_path(receipt_path)
    if not side.is_file():
        return None
    return json.loads(side.read_text())


def validate_memory_audit(audit: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    if not audit.get("gate_ok"):
        issues.append("gate_ok false")
    parts = audit.get("loaded_memory_parts") or []
    if not parts:
        issues.append("loaded_memory_parts empty")
    archived = audit.get("archived_memory_files") or []
    if not archived:
        issues.append("archived_memory_files empty")
    for entry in archived:
        rel = entry.get("repo_rel")
        if not rel:
            issues.append("archived entry missing repo_rel")
            continue
        p = ROOT / rel
        if not p.is_file():
            issues.append(f"missing archived file {rel}")
            continue
        expected = entry.get("sha256")
        actual = sha256_file(p)
        if expected and actual != expected:
            issues.append(f"archive sha mismatch {rel}")
    for part in parts:
        if not part.get("match"):
            issues.append(f"loaded_memory part mismatch role={part.get('role')}")
    return issues


def archive_memory_file(
    *,
    src: Path,
    image_id: str,
    family: str,
    p: int,
    seed: int,
    role: str,
) -> dict[str, Any]:
    if not src.is_file():
        raise FileNotFoundError(src)
    dest_dir = ARCHIVE_ROOT / image_id / family / f"P{p}" / f"s{seed}"
    dest_dir.mkdir(parents=True, exist_ok=True)
    dest = dest_dir / f"{role}__{src.name}"
    shutil.copy2(src, dest)
    rel = dest.relative_to(ROOT)
    digest = sha256_file(dest)
    return {"role": role, "repo_rel": str(rel), "sha256": digest, "source": str(src)}


def build_audit_record(
    *,
    image_id: str,
    family: str,
    p: int,
    seed: int,
    parts: list[dict[str, Any]],
    archived: list[dict[str, Any]],
) -> dict[str, Any]:
    gate_ok = bool(parts) and bool(archived) and all(p.get("match") for p in parts)
    return {
        "schema": "prospective-multi-image-v2-loaded-memory-audit",
        "image_id": image_id,
        "family": family,
        "p": p,
        "seed": seed,
        "loaded_memory_parts": parts,
        "archived_memory_files": archived,
        "gate_ok": gate_ok,
    }


def write_audit_sidecar(receipt_path: Path, record: dict[str, Any]) -> Path:
    out = audit_sidecar_path(receipt_path)
    out.write_text(json.dumps(record, indent=2) + "\n")
    return out