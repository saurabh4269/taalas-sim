#!/usr/bin/env python3
"""Validate B2Q device-replication receipts and loaded-memory gate sidecars."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import eval.matched_v2.prospective.source_closure as source_closure
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective.toolchain_parity import (
    nextpnr_log_device_from_doc,
    validate_target_toolchain_parity,
)

STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}
SEEDS = (7, 13, 29)
PS = (8, 64)
FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")


def receipt_path(runs_root: Path, p: int, seed: int, family: str) -> Path:
    style = STYLE_MAP[family]
    return (
        runs_root
        / "B2Q"
        / f"P{p}"
        / f"s{seed}"
        / "B2Q"
        / f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"
    )


def audit_path(receipt: Path) -> Path:
    return receipt.parent / "b2q_loaded_memory_audit.json"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--runs-root",
        type=Path,
        default=ROOT / "results/matched_v2/device_replication/b2q_target",
    )
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    runs_root = args.runs_root.resolve()
    out = args.out or runs_root / "bound_receipt_validation.json"

    summary_rows = []
    validation_cells = []
    failed = 0

    for seed in SEEDS:
        for p in PS:
            for family in FAMILIES:
                rp = receipt_path(runs_root, p, seed, family)
                apath = audit_path(rp)
                cell_id = f"B2Q {family} P{p} s{seed}"
                row = {
                    "image": "B2Q",
                    "family": family,
                    "p": p,
                    "seed": seed,
                    "receipt_path": str(rp) if rp.is_file() else None,
                }
                rec_val = {"cell": cell_id, "receipt_path": str(rp)}
                issues: list[str] = []

                if not rp.is_file():
                    issues.append("missing receipt")
                else:
                    doc = json.loads(rp.read_text())
                    if doc.get("device") != "xc7a100t-csg324-1":
                        issues.append(f"device={doc.get('device')!r} expected xc7a100t-csg324-1")
                    bound_issues = validate_bound_core_receipt(doc)
                    issues.extend(bound_issues)

                if not apath.is_file():
                    issues.append("missing b2q_loaded_memory_audit.json")
                else:
                    audit = json.loads(apath.read_text())
                    if not audit.get("gate_ok"):
                        issues.append("loaded_memory gate_ok false")
                    row["op_stream_digest"] = audit.get("op_stream_digest")
                    row["audit_hex_digest"] = audit.get("hex_digest")
                    rec_val["gate_ok"] = audit.get("gate_ok")
                if rp.is_file():
                    mc = json.loads(rp.read_text()).get("b2q_memory_closure")
                    if not mc:
                        issues.append("missing b2q_memory_closure on receipt")
                    elif not mc.get("target_loaded_memory_gate_ok"):
                        issues.append("b2q_memory_closure.target_loaded_memory_gate_ok false")
                    elif not mc.get("loaded_memory_sha256"):
                        issues.append("missing loaded_memory_sha256")
                    elif not mc.get("model_checkpoint_sha256"):
                        issues.append("missing model_checkpoint_sha256 in b2q_memory_closure")
                    tv = doc.get("toolchain_verification") or {}
                    if tv.get("evidence") != "nextpnr_log_parse":
                        issues.append("toolchain_verification.evidence != nextpnr_log_parse")
                    elif nextpnr_log_device_from_doc(doc) != "xc7a100tcsg324":
                        issues.append(
                            f"toolchain nextpnr_log_device {nextpnr_log_device_from_doc(doc)!r}"
                        )
                    tool_issues = validate_target_toolchain_parity(doc, receipt_path=rp)
                    if tool_issues:
                        issues.extend(tool_issues)

                ok = not issues
                row["ok"] = ok
                rec_val["ok"] = ok
                rec_val["issues"] = issues
                if not ok:
                    failed += 1
                if rp.is_file():
                    doc = json.loads(rp.read_text())
                    row["fmax_mhz"] = doc.get("fmax_mhz")
                    row["lut"] = doc.get("lut")
                summary_rows.append(row)
                validation_cells.append(rec_val)

    summary_path = runs_root / "matrix_summary.json"
    summary_path.write_text(json.dumps(summary_rows, indent=2) + "\n")

    report = {
        "validated": len(summary_rows) - failed,
        "failed": failed,
        "total": len(summary_rows),
        "runs_root": str(runs_root),
        "label": "measured_eda / nextpnr_timed",
        "device": "xc7a100t-csg324-1",
        "validator_module": str(Path(source_closure.__file__).resolve()),
        "validate_bound_core_receipt": "eval.matched_v2.prospective.source_closure.validate_bound_core_receipt",
        "cells": validation_cells,
    }
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"validated": report["validated"], "failed": failed, "total": len(summary_rows)}))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())