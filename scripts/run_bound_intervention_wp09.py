#!/usr/bin/env python3
"""Bound WP09 LOGIC intervention: rearranged op stream @ WP02 worktree + matched_cell."""
from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.receipt_check.validate_attempt import classify_terminal, validate_attempt_artifacts
from fpga.matched_v2.runner.cell import CLOSURE_MATCHED_V2, CellSpec
from fpga.matched_v2.runner.evidence import (
    attach_stage,
    build_evidence_skeleton,
    finalize_evidence,
    maybe_archive_raw,
    write_status_summary,
)
from fpga.matched_v2.runner.run_cell import RUN_MATCHED
from fpga.matched_v2.runner.wp02_pin import WP02_ACCEPTANCE_SHA
from fpga.matched_v2.runner.worktree import ensure_worktree
sys.path.insert(0, str(ROOT / "scripts"))
from bound_intervention_gen import CONTROL_OP_DIGEST, DEFAULT_CODES, emit_intervention_gen, load_op_stream

OUT_ROOT = ROOT / "results/matched_v2/intervention_runs/logic"
ATTEMPT_ID = os.environ.get("ATTEMPT_ID", "bound_intervention_s7")
P = 8
SEED = 7


def main() -> int:
    codes = Path(os.environ.get("INTERVENTION_CODES", str(DEFAULT_CODES)))
    if not codes.is_file():
        print(f"missing {codes}", file=sys.stderr)
        return 2

    cell = CellSpec(
        image_id="T16",
        family="logic",
        p=P,
        implementation_seed=SEED,
        series="matched_v2_intervention",
        attempt_label=ATTEMPT_ID,
        closure=CLOSURE_MATCHED_V2,
    )
    attempt_dir = (OUT_ROOT / cell.cell_id.replace("::", "__") / ATTEMPT_ID).resolve()
    attempt_dir.mkdir(parents=True, exist_ok=True)
    worktree = ensure_worktree(ROOT, source_sha=WP02_ACCEPTANCE_SHA, dest=attempt_dir / "worktree")
    gen_dir = worktree / f".matched_v2_gen/{ATTEMPT_ID}"
    digests = emit_intervention_gen(gen_dir, load_op_stream(codes), checkout_root=worktree)

    evidence = build_evidence_skeleton(
        cell,
        attempt_id=ATTEMPT_ID,
        source_sha=WP02_ACCEPTANCE_SHA,
        attempt_dir=attempt_dir,
        worktree_root=worktree,
    )
    evidence["intervention"] = {
        "intervention_id": "histogram_preserving_regularity_v1",
        "variant": "rearranged_synthetic",
        "codes_path": str(codes),
        "control_op_stream_digest": CONTROL_OP_DIGEST,
        **digests,
    }
    write_status_summary(attempt_dir, evidence)

    env = os.environ.copy()
    env.update(
        {
            "WORKTREE_ROOT": str(worktree),
            "COORDINATOR_ROOT": str(ROOT.resolve()),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "S0_IMAGE_ID": "T16",
            "IMPLEMENTATION_SEED": str(SEED),
            "IMPLEMENTATION_ATTEMPT": ATTEMPT_ID,
            "P": str(P),
            "SOURCE_GIT_SHA": WP02_ACCEPTANCE_SHA,
            "MATCHED_IMAGE": "t16",
            "MATCHED_FAMILY": "logic",
            "MATCHED_SKIP_GENERATE": "1",
            "MATCHED_SKIP_LEGACY_VERIFY": "1",
            "PYTHONPATH": str(ROOT.resolve()),
        }
    )
    if (ROOT / "env/openxc7.sh").is_file():
        env["OPENXC7_ENV"] = str(ROOT / "env/openxc7.sh")

    proc = subprocess.run(
        ["bash", str(RUN_MATCHED)],
        env=env,
        cwd=worktree,
        capture_output=True,
        text=True,
        check=False,
    )
    (attempt_dir / "runner_stdout.log").write_text(proc.stdout)
    (attempt_dir / "runner_stderr.log").write_text(proc.stderr)
    yrc = 0 if (attempt_dir / "netlist.json").is_file() else 1
    attach_stage(evidence, "yosys", yrc, attempt_dir / "yosys.time")
    attach_stage(evidence, "nextpnr", proc.returncode, attempt_dir / "nextpnr.time")
    checks = validate_attempt_artifacts(attempt_dir, cell=cell, expected_seed=SEED)
    terminal_status, terminal_class = classify_terminal(proc.returncode, checks)
    receipt_lines = [ln.strip() for ln in proc.stdout.splitlines() if ln.strip().endswith(".json")]
    receipt_path = Path(receipt_lines[-1]) if receipt_lines else None
    maybe_archive_raw(attempt_dir, evidence)
    evidence = finalize_evidence(
        evidence,
        terminal_status=terminal_status,
        terminal_classification=terminal_class,
        integrity_checks=checks,
        artifact_index=evidence.get("artifact_index", {}),
        receipt_path=receipt_path if receipt_path and receipt_path.is_file() else None,
    )
    write_status_summary(attempt_dir, evidence)
    print(json.dumps(evidence, indent=2))
    return 0 if proc.returncode == 0 and receipt_path else proc.returncode or 1


if __name__ == "__main__":
    raise SystemExit(main())