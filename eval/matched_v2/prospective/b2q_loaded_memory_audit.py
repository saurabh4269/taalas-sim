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
AUDIT_SIDECAR = "b2q_loaded_memory_audit.json"
STYLE_TO_FAMILY = {
    "bram": "bram",
    "dist": "lutram",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
}


def resolve_attempt_run_dir(
    *,
    attempt_root: Path,
    image: str,
    family: str,
    p: int,
    seed: int,
    attempt_id: str,
) -> Path:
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
    return resolve_attempt_run_dir(
        attempt_root=attempt_root,
        image=image,
        family=family,
        p=p,
        seed=seed,
        attempt_id=attempt_id,
    ) / "worktree" / ".matched_v2_gen" / attempt_id


def build_audit_record(
    *,
    gen_dir: Path,
    family: str,
    p: int,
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
    gate_ok = all(row["match"] for row in parts_out) and cell_meta.get("op_stream_digest") == op_expected
    return {
        "p": p,
        "family": fam,
        "image": cell_meta.get("image"),
        "rowmajor_logical_digest": cell_meta.get("rowmajor_logical_digest"),
        "op_stream_digest": cell_meta.get("op_stream_digest"),
        "op_stream_audit_expected": op_expected,
        "op_stream_match": cell_meta.get("op_stream_digest") == op_expected,
        "loaded_memory_sha256": fp.get("loaded_memory_sha256"),
        "loaded_memory_parts": parts_out,
        "gate_ok": gate_ok,
    }


def write_audit_sidecar(dest_receipt: Path, record: dict[str, Any]) -> Path:
    sidecar = dest_receipt.with_name(AUDIT_SIDECAR)
    sidecar.write_text(json.dumps(record, indent=2) + "\n")
    return sidecar


def load_audit_sidecar(receipt_path: Path) -> dict[str, Any] | None:
    sidecar = receipt_path.parent / AUDIT_SIDECAR
    if not sidecar.is_file():
        return None
    return json.loads(sidecar.read_text())


def collect_published_audit_report(runs_root: Path = RUNS_ROOT) -> dict[str, Any]:
    """Aggregate sidecars under runs/B2Q (excludes quarantine / disclosed trees)."""
    cells: list[dict[str, Any]] = []
    for sidecar in sorted(runs_root.rglob(AUDIT_SIDECAR)):
        rel = str(sidecar.relative_to(ROOT))
        if any(
            x in rel
            for x in (
                "/_invalid_",
                "/disclosed_pre_amendment/",
                "/_attempts/",
            )
        ):
            continue
        if "/B2Q/" not in rel.replace("\\", "/"):
            continue
        rec = json.loads(sidecar.read_text())
        rec["sidecar_path"] = rel
        cells.append(rec)
    gated = sum(1 for c in cells if c.get("gate_ok"))
    return {
        "schema": "b2q-loaded-memory-audit-report",
        "cells_reported": len(cells),
        "cells_gated": gated,
        "planned_cells": 30,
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
    args = ap.parse_args()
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