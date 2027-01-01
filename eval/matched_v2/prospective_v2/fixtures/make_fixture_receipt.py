#!/usr/bin/env python3
"""Build minimal gated receipts for scorer unit tests (not for EDA)."""

from __future__ import annotations

import json
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import COHORT, ROOT
from eval.matched_v2.prospective_v2.memory_archive import (
    build_audit_record,
    write_audit_sidecar,
)
from eval.matched_v2.prospective_v2.receipt_io import canonical_receipt_name, family_from_style

FIXTURE_ROOT = Path(__file__).resolve().parent


def _receipt_doc(
    *,
    image_id: str,
    p: int,
    style: str,
    seed: int,
    lutx: int,
    ffx: int,
    bram: float,
) -> dict:
    return {
        "schema": "taalas-experiment-v2",
        "cohort": COHORT,
        "image_id": image_id,
        "read_parallelism_p": p,
        "storage_style": style,
        "seed": {"implementation": seed},
        "resources": {
            "routed_physical_bels": {
                "slice_lutx": lutx,
                "slice_ffx": ffx,
                "ramb36e1": bram,
            }
        },
    }


def write_fixture(
    name: str,
    *,
    image_id: str,
    p: int,
    style: str,
    lutx: int,
    ffx: int,
    bram: float,
) -> Path:
    seed = 7
    fam = family_from_style(style)
    arch_dir = FIXTURE_ROOT / "archives" / image_id / fam / f"P{p}" / f"s{seed}"
    arch_dir.mkdir(parents=True, exist_ok=True)
    mem = arch_dir / "weight_words.hex"
    mem.write_text("@0\n00000000\n")
    digest = __import__("hashlib").sha256(mem.read_bytes()).hexdigest()
    rec_dir = FIXTURE_ROOT / "receipts"
    rec_dir.mkdir(parents=True, exist_ok=True)
    rec_path = rec_dir / canonical_receipt_name(p, style, seed).replace(
        f"_{COHORT}.json", f"_{name}_{COHORT}.json"
    )
    doc = _receipt_doc(
        image_id=image_id,
        p=p,
        style=style,
        seed=seed,
        lutx=lutx,
        ffx=ffx,
        bram=bram,
    )
    rec_path.write_text(json.dumps(doc, indent=2) + "\n")
    archived = [
        {
            "role": "weight_words",
            "repo_rel": str(mem.relative_to(ROOT)),
            "sha256": digest,
        }
    ]
    parts = [
        {
            "role": "weight_words",
            "expected_sha256": digest,
            "observed_sha256": digest,
            "match": True,
        }
    ]
    audit = build_audit_record(
        image_id=image_id,
        family=fam,
        p=p,
        seed=seed,
        parts=parts,
        archived=archived,
    )
    write_audit_sidecar(rec_path, audit)
    return rec_path


if __name__ == "__main__":
    write_fixture(
        "pass_h1",
        image_id="MI2_B0K",
        p=8,
        style="bram",
        lutx=1114,
        ffx=1156,
        bram=1.0,
    )
    write_fixture(
        "fail_h1",
        image_id="MI2_B0K",
        p=64,
        style="bram",
        lutx=9999,
        ffx=1156,
        bram=1.0,
    )
    write_fixture(
        "pass_h2",
        image_id="MI2_B0K",
        p=8,
        style="logic_inferred",
        lutx=4000,
        ffx=1204,
        bram=0.0,
    )
    write_fixture(
        "fail_h2",
        image_id="MI2_B0K",
        p=8,
        style="logic_inferred",
        lutx=3247,
        ffx=1204,
        bram=0.0,
    )
    print("fixtures written under", FIXTURE_ROOT)