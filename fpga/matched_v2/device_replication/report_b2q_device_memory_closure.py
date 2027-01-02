#!/usr/bin/env python3
"""Per-cell B2Q memory-closure report (no timing/resource metrics)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

DEFAULT_RUNS = ROOT / "results/matched_v2/device_replication/b2q_target"


def cell_row(receipt_path: Path) -> dict:
    doc = json.loads(receipt_path.read_text())
    mc = doc.get("b2q_memory_closure") or {}
    bound_issues = validate_bound_core_receipt(doc)
    return {
        "receipt_path": str(receipt_path.relative_to(ROOT)),
        "image": doc.get("image_id"),
        "family": doc.get("storage_style") or doc.get("style"),
        "p": doc.get("read_parallelism_p"),
        "seed": doc.get("seed", {}).get("implementation"),
        "device": doc.get("device"),
        "geometry_pr144_emitter_gate_minimum_valid_commit": mc.get(
            "geometry_pr144_emitter_gate_minimum_valid_commit"
        ),
        "geometry_pr144_selective_import_ref": mc.get("geometry_pr144_selective_import_ref"),
        "coordinator_emitter_gate_module_sha256": mc.get(
            "coordinator_emitter_gate_module_sha256"
        ),
        "emitter_gate_meets_minimum": mc.get("emitter_gate_meets_minimum"),
        "target_loaded_memory_gate_ok": mc.get("target_loaded_memory_gate_ok"),
        "target_loaded_memory_gate_issues": mc.get("target_loaded_memory_gate_issues", []),
        "loaded_memory_sha256": mc.get("loaded_memory_sha256") or doc.get("loaded_memory_sha256"),
        "op_stream_digest": mc.get("op_stream_digest"),
        "op_stream_audit_expected": mc.get("op_stream_audit_expected"),
        "op_stream_match": mc.get("op_stream_match"),
        "audit_loaded_memory_parts": mc.get("audit_loaded_memory_parts", []),
        "model_checkpoint_sha256": mc.get("model_checkpoint_sha256"),
        "rtl_worktree_git_head": mc.get("rtl_worktree_git_head"),
        "validate_bound_core_receipt_ok": not bound_issues,
        "validate_bound_core_receipt_issues": bound_issues,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs-root", type=Path, default=DEFAULT_RUNS)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    runs = args.runs_root.resolve()
    out = args.out or runs / "memory_closure_report.json"
    receipts = sorted(runs.rglob("p_storage_*_geometry_reuse_corrected_v1.json"))
    cells = [cell_row(p) for p in receipts]
    gate_ok = sum(1 for c in cells if c.get("target_loaded_memory_gate_ok"))
    bound_ok = sum(1 for c in cells if c.get("validate_bound_core_receipt_ok"))
    report = {
        "schema": "b2q_device_memory_closure_report_v1",
        "runs_root": str(runs.relative_to(ROOT)),
        "cells_total": len(cells),
        "target_loaded_memory_gate_ok": gate_ok,
        "validate_bound_core_receipt_ok": bound_ok,
        "note": "No fmax/LUT/area or prediction scoring in this report (200T prospective still sealed).",
        "cells": cells,
    }
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"cells": len(cells), "gate_ok": gate_ok, "bound_ok": bound_ok, "out": str(out)}))
    return 0 if gate_ok == len(cells) == 30 and bound_ok == 30 else 1


if __name__ == "__main__":
    raise SystemExit(main())