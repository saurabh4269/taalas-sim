#!/usr/bin/env python3
"""Run one isolated implementation cell and write matched_v2 evidence."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.receipt_check.validate_attempt import (  # noqa: E402
    classify_terminal,
    validate_attempt_artifacts,
)
from fpga.matched_v2.runner.cell import CellSpec
from fpga.matched_v2.runner.evidence import (
    attach_stage,
    build_evidence_skeleton,
    finalize_evidence,
    git_head,
    maybe_archive_raw,
    write_status_summary,
)
from fpga.matched_v2.runner.ledger import Ledger, LedgerState
from fpga.matched_v2.runner.worktree import ensure_worktree

RUN_SCRIPT = Path(__file__).resolve().parent / "run_legacy_cell.sh"


def run_cell(
    *,
    repo_root: Path,
    cell: CellSpec,
    output_root: Path,
    source_sha: str,
    attempt_id: str | None = None,
    ledger_path: Path | None = None,
    skip_eda: bool = False,
) -> dict:
    attempt_id = attempt_id or f"{cell.attempt_label}::{uuid.uuid4().hex[:12]}"
    attempt_dir = (output_root / cell.cell_id.replace("::", "__") / attempt_id).resolve()
    attempt_dir.mkdir(parents=True, exist_ok=True)

    worktree = ensure_worktree(repo_root, source_sha=source_sha, dest=attempt_dir / "worktree")

    evidence = build_evidence_skeleton(
        cell,
        attempt_id=attempt_id,
        source_sha=source_sha,
        attempt_dir=attempt_dir,
        worktree_root=worktree,
    )
    write_status_summary(attempt_dir, evidence)

    if ledger_path:
        Ledger(ledger_path).record(
            cell, state=LedgerState.DISPATCHED, attempt_id=attempt_id, evidence_path=attempt_dir
        )

    if skip_eda:
        evidence = finalize_evidence(
            evidence,
            terminal_status="skipped",
            terminal_classification="synth_skipped_no_toolchain",
            integrity_checks=[{"check": "skip_eda", "ok": True}],
            artifact_index={},
        )
        write_status_summary(attempt_dir, evidence)
        if ledger_path:
            Ledger(ledger_path).record(
                cell, state=LedgerState.INVALID, attempt_id=attempt_id, evidence_path=attempt_dir
            )
        return evidence

    env = os.environ.copy()
    env.update(
        {
            "WORKTREE_ROOT": str(worktree),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "S0_IMAGE_ID": cell.image_id,
            "IMPLEMENTATION_SEED": str(cell.implementation_seed),
            "IMPLEMENTATION_ATTEMPT": attempt_id,
            "P": str(cell.p),
            "STYLE": cell.legacy_style,
            "S0_PARTITION": "development" if cell.series.endswith("dev_fixture") else "",
        }
    )
    # Forward toolchain PATH from coordinator (openXC7 is not in the worktree).
    for var in ("PATH", "CHIPDB", "NEXTPNR_XILINX_DIR", "PRJXRAY_DB_DIR", "FASM"):
        if var in os.environ:
            env[var] = os.environ[var]

    proc = subprocess.run(
        ["bash", str(RUN_SCRIPT)],
        env=env,
        cwd=str(worktree),
        capture_output=True,
        text=True,
        check=False,
    )
    (attempt_dir / "runner_stdout.log").write_text(proc.stdout)
    (attempt_dir / "runner_stderr.log").write_text(proc.stderr)

    yrc = 0
    if (attempt_dir / "yosys.log").is_file():
        # Runner script exit is nextpnr; yosys success implied if netlist exists.
        yrc = 0 if (attempt_dir / "netlist.json").is_file() else 1
    nprc = proc.returncode
    attach_stage(evidence, "yosys", yrc, attempt_dir / "yosys.time")
    attach_stage(evidence, "nextpnr", nprc, attempt_dir / "nextpnr.time")

    checks = validate_attempt_artifacts(attempt_dir, cell=cell, expected_seed=cell.implementation_seed)
    terminal_status, terminal_class = classify_terminal(nprc, checks)

    receipt_path = None
    receipt_lines = [ln.strip() for ln in proc.stdout.splitlines() if ln.strip().endswith(".json")]
    if receipt_lines:
        receipt_path = Path(receipt_lines[-1])

    maybe_archive_raw(attempt_dir, evidence)
    evidence = finalize_evidence(
        evidence,
        terminal_status=terminal_status,
        terminal_classification=terminal_class,
        integrity_checks=checks,
        artifact_index=evidence.get("artifact_index", {}),
        receipt_path=receipt_path,
    )
    write_status_summary(attempt_dir, evidence)

    if ledger_path:
        state = LedgerState.QUALIFIED if terminal_status == "qualified" else LedgerState.FAILED
        if terminal_status in ("invalid", "skipped"):
            state = LedgerState.INVALID
        Ledger(ledger_path).record(
            cell, state=state, attempt_id=attempt_id, evidence_path=attempt_dir
        )
    return evidence


def main() -> None:
    ap = argparse.ArgumentParser(description="Run one matched_v2 implementation cell")
    ap.add_argument("--source-sha", required=True)
    ap.add_argument("--image", required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--out-root", type=Path, required=True)
    ap.add_argument("--attempt-id", default=None)
    ap.add_argument("--ledger", type=Path, default=None)
    ap.add_argument("--dev-fixture", action="store_true")
    ap.add_argument("--skip-eda", action="store_true")
    args = ap.parse_args()

    cell = CellSpec.dev_fixture() if args.dev_fixture else CellSpec(
        image_id=args.image,
        family=args.family,
        p=args.p,
        implementation_seed=args.seed,
    )
    evidence = run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=args.out_root,
        source_sha=args.source_sha,
        attempt_id=args.attempt_id,
        ledger_path=args.ledger,
        skip_eda=args.skip_eda,
    )
    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    main()