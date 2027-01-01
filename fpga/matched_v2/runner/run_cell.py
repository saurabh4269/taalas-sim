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
from fpga.matched_v2.runner.cell import CLOSURE_LEGACY, CLOSURE_MATCHED_V2, CellSpec
from fpga.matched_v2.runner.evidence import (
    attach_stage,
    build_evidence_skeleton,
    finalize_evidence,
    git_head,
    maybe_archive_raw,
    write_status_summary,
)
from fpga.matched_v2.runner.ledger import Ledger, LedgerState
from fpga.matched_v2.runner.wp02_pin import (
    PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256,
    WP02_ACCEPTANCE_SHA,
    WP02_PROTOTYPE_RTL_SHA,
)
from fpga.matched_v2.runner.worktree import ensure_worktree

RUN_LEGACY = Path(__file__).resolve().parent / "run_legacy_cell.sh"
RUN_MATCHED = Path(__file__).resolve().parent / "run_matched_cell.sh"


def _coordinator_root(repo_root: Path) -> Path:
    raw = os.environ.get("COORDINATOR_ROOT")
    if raw:
        return Path(raw).resolve()
    return repo_root.resolve()


def run_cell(
    *,
    repo_root: Path,
    cell: CellSpec,
    output_root: Path,
    source_sha: str,
    attempt_id: str | None = None,
    ledger_path: Path | None = None,
    skip_eda: bool = False,
    prototype_rtl: bool = False,
) -> dict:
    attempt_id = attempt_id or f"{cell.attempt_label}::{uuid.uuid4().hex[:12]}"
    if cell.closure == CLOSURE_MATCHED_V2:
        if prototype_rtl:
            if source_sha != WP02_PROTOTYPE_RTL_SHA:
                raise ValueError(
                    f"prototype matched_v2 requires --source-sha {WP02_PROTOTYPE_RTL_SHA}; "
                    f"got {source_sha!r}"
                )
        elif source_sha != WP02_ACCEPTANCE_SHA:
            raise ValueError(
                f"matched_v2 runs require --source-sha {WP02_ACCEPTANCE_SHA} "
                f"(WP02 acceptance tree); got {source_sha!r}"
            )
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

    script = RUN_MATCHED if cell.closure == CLOSURE_MATCHED_V2 else RUN_LEGACY
    env = os.environ.copy()
    coordinator = _coordinator_root(repo_root)
    base_env = {
        "WORKTREE_ROOT": str(worktree),
        "COORDINATOR_ROOT": str(coordinator),
        "CELL_ATTEMPT_DIR": str(attempt_dir),
        "S0_IMAGE_ID": cell.image_id,
        "IMPLEMENTATION_SEED": str(cell.implementation_seed),
        "IMPLEMENTATION_ATTEMPT": attempt_id,
        "P": str(cell.p),
        "SOURCE_GIT_SHA": source_sha,
    }
    if cell.closure == CLOSURE_MATCHED_V2:
        base_env.update(
            {
                "MATCHED_IMAGE": cell.emit_image,
                "MATCHED_FAMILY": cell.family,
                "MATCHED_SKIP_LEGACY_VERIFY": "1",
            }
        )
        if cell.candidate_label:
            base_env["CANDIDATE_LABEL"] = cell.candidate_label
        if prototype_rtl:
            base_env["PROTOTYPE_RTL"] = "1"
            base_env["WP02_PIN_SHA"] = WP02_PROTOTYPE_RTL_SHA
            base_env["WP02_UNIT_SHA"] = PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256
    else:
        base_env.update(
            {
                "STYLE": cell.legacy_style,
                "S0_PARTITION": "development" if cell.series.endswith("dev_fixture") else "",
            }
        )
    env.update(base_env)
    for passthrough in (
        "MATCHED_V2_DEGENERATE_BRAM_BOUNDARY",
        "PROSPECTIVE_V2_PUBLISH",
        "PROSPECTIVE_V2_ARCHIVE_PUSH",
        "PROSPECTIVE_V2_LEDGER_COMMIT",
    ):
        if passthrough in os.environ:
            env[passthrough] = os.environ[passthrough]
    coord_python = repo_root / ".venv" / "bin" / "python"
    if coord_python.is_file():
        # Do not .resolve(): a symlink into /usr/bin would drop the venv site-packages.
        env["PYTHON"] = str(coord_python)
    elif "PYTHON" not in env:
        env["PYTHON"] = sys.executable
    py_path = f"{coordinator}:{repo_root.resolve()}"
    if os.environ.get("PYTHONPATH"):
        py_path = f"{py_path}:{os.environ['PYTHONPATH']}"
    env["PYTHONPATH"] = py_path
    # Forward toolchain PATH from coordinator (openXC7 is not in the worktree).
    for var in ("PATH", "CHIPDB", "NEXTPNR_XILINX_DIR", "PRJXRAY_DB_DIR", "FASM"):
        if var in os.environ:
            env[var] = os.environ[var]
    openxc7 = repo_root / "env" / "openxc7.sh"
    if openxc7.is_file():
        env["OPENXC7_ENV"] = str(openxc7)

    proc = subprocess.run(
        ["bash", str(script)],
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
    if receipt_lines and proc.returncode == 0:
        candidate = Path(receipt_lines[-1])
        if candidate.is_file() and (candidate.parent / "..").resolve():
            receipt_path = candidate

    meta_path = attempt_dir / "cell_meta.json"
    if not meta_path.is_file():
        meta_path = attempt_dir / "gen" / "cell_meta.json"
    if meta_path.is_file():
        evidence["wp02_cell_meta"] = json.loads(meta_path.read_text())
    if cell.candidate_label:
        evidence["candidate_label"] = cell.candidate_label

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
    ap.add_argument(
        "--closure",
        choices=(CLOSURE_LEGACY, CLOSURE_MATCHED_V2),
        default=CLOSURE_MATCHED_V2,
    )
    ap.add_argument("--legacy", action="store_true", help="Use production p_storage closure")
    ap.add_argument("--candidate-label", default=None)
    args = ap.parse_args()

    closure = CLOSURE_LEGACY if args.legacy else args.closure
    if args.dev_fixture:
        cell = CellSpec.dev_fixture(closure=closure)
    else:
        cell = CellSpec(
            image_id=args.image,
            family=args.family,
            p=args.p,
            implementation_seed=args.seed,
            closure=closure,
            candidate_label=args.candidate_label,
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