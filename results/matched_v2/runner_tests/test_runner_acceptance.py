#!/usr/bin/env python3
"""WP03 acceptance tests (no full EDA required for input-isolation checks)."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.runner.cell import CellSpec  # noqa: E402

SHA = subprocess.run(
    ["git", "-C", str(ROOT), "rev-parse", "HEAD"],
    capture_output=True,
    text=True,
    check=True,
).stdout.strip()

OUT = ROOT / "results/matched_v2/runner_tests/acceptance"
LEDGER = OUT / "ledger.json"
MANIFEST = OUT / "dispatch_manifest.json"


def run_cli(*args: str) -> subprocess.CompletedProcess:
    cmd = [sys.executable, "-m", "fpga.matched_v2.runner.cli", *args]
    return subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, check=False)


def test_manifest_and_ledger() -> None:
    proc = run_cli("write-manifest", "--out", str(MANIFEST))
    assert proc.returncode == 0, proc.stderr
    doc = json.loads(Path(MANIFEST).read_text())
    assert doc["cell_count"] == 90
    proc = run_cli("ledger-init", "--ledger", str(LEDGER))
    assert proc.returncode == 0
    ledger = json.loads(Path(LEDGER).read_text())
    assert ledger["counts_by_state"]["planned"] == 90


def test_dev_fixture_skip_eda() -> None:
    proc = run_cli(
        "run-dev-fixture",
        "--source-sha",
        SHA,
        "--out-root",
        str(OUT / "dev_skip"),
        "--ledger",
        str(LEDGER),
        "--skip-eda",
    )
    assert proc.returncode == 0, proc.stderr
    report = json.loads((OUT / "dev_skip" / "dev_fixture_report.json").read_text())
    assert report["reproducibility_checks"]


def test_historical_ingest() -> None:
    receipt = ROOT / "results/p_storage_P8_bram_s7_t16_clean_v1.json"
    assert receipt.is_file()
    proc = run_cli(
        "ingest-historical",
        str(receipt),
        "--out-root",
        str(OUT / "historical"),
    )
    assert proc.returncode == 0, proc.stderr
    summary = OUT / "historical" / receipt.stem / "status_summary.json"
    assert summary.is_file()
    ev = json.loads(summary.read_text())
    assert ev["terminal_status"] == "qualified"


def test_failure_then_retry_preserves_evidence() -> None:
    """Simulate failed attempt retained; retry uses a new attempt id."""
    from fpga.matched_v2.runner.run_cell import run_cell

    cell = CellSpec.dev_fixture(closure="legacy")

    base = OUT / "failure_retry"
    run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=base,
        source_sha=SHA,
        attempt_id="failed_attempt",
        skip_eda=True,
    )
    run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=base,
        source_sha=SHA,
        attempt_id="retry_attempt",
        skip_eda=True,
    )
    failed = base / cell.cell_id.replace("::", "__") / "failed_attempt"
    retry = base / cell.cell_id.replace("::", "__") / "retry_attempt"
    assert failed.is_dir() and retry.is_dir()
    assert (failed / "status_summary.json").is_file()
    assert (retry / "status_summary.json").is_file()


def main() -> None:
    test_manifest_and_ledger()
    test_dev_fixture_skip_eda()
    test_historical_ingest()
    test_failure_then_retry_preserves_evidence()
    print("all acceptance tests passed")


if __name__ == "__main__":
    main()