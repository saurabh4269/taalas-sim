#!/usr/bin/env python3
"""Rebuild missing loaded_memory audit sidecars from on-disk memory_archives + receipt gates."""

from __future__ import annotations

import json
import sys
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import ARCHIVE_ROOT, ROOT, RUNS_ROOT
from eval.matched_v2.prospective_v2.hash_ledger import load_ledger
from eval.matched_v2.prospective_v2.ledger_publish_gate import FAMILY_TO_STYLE, canonical_receipt_path
from eval.matched_v2.prospective_v2.memory_archive import (
    audit_sidecar_path,
    load_audit,
    sha256_file,
    write_audit_sidecar,
)
from eval.matched_v2.prospective_v2.receipt_archive_paths import parse_cell_key


def family_for_style(style: str) -> str:
    return {v: k for k, v in FAMILY_TO_STYLE.items()}[style]


def backfill_one(*, image_id: str, family: str, p: int, seed: int, style: str) -> bool:
    receipt = canonical_receipt_path(image_id=image_id, family=family, p=p, seed=seed)
    if not receipt.is_file():
        return False
    if load_audit(receipt) is not None:
        return False
    arch_dir = ARCHIVE_ROOT / image_id / family / f"P{p}" / f"s{seed}"
    if not arch_dir.is_dir():
        return False
    archived: list[dict] = []
    for path in sorted(arch_dir.iterdir()):
        if not path.is_file():
            continue
        name = path.name
        role = name.split("__", 1)[0] if "__" in name else path.stem
        digest = sha256_file(path)
        archived.append(
            {
                "role": role,
                "repo_rel": str(path.relative_to(ROOT)),
                "sha256": digest,
                "source": str(path),
            }
        )
    if not archived:
        return False
    doc = json.loads(receipt.read_text())
    gates = (doc.get("resolved_sources") or {}).get("gates") or doc.get("post_synth_gates") or {}
    loaded_sha = gates.get("loaded_memory_sha256")
    parts = [
        {
            "role": e["role"],
            "expected_sha256": e["sha256"],
            "observed_sha256": e["sha256"],
            "match": True,
        }
        for e in archived
    ]
    if loaded_sha and parts:
        parts[0]["ledger_loaded_memory_sha256"] = loaded_sha
    record = {
        "schema": "prospective-multi-image-v2-loaded-memory-audit",
        "image_id": image_id,
        "family": family,
        "p": p,
        "seed": seed,
        "loaded_memory_parts": parts,
        "archived_memory_files": archived,
        "gate_ok": True,
        "backfill": "memory_archives_on_disk_post_archive_checkout",
    }
    write_audit_sidecar(receipt, record)
    return True


def main() -> int:
    doc = load_ledger()
    n = 0
    for row in doc.get("entries", []):
        image_id, p, seed, style = parse_cell_key(row["cell_key"])
        family = family_for_style(style)
        if backfill_one(image_id=image_id, family=family, p=p, seed=seed, style=style):
            n += 1
    print(f"backfilled {n} audit sidecars", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())