#!/usr/bin/env python3
"""Executable WP05 acceptance: harness self-test + optional live T16 P8 matrix."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.oracle_audit import verify_manifest_closure  # noqa: E402
from eval.matched_v2.qualification.pins import WP02_RTL_SHA  # noqa: E402


def test_pins_module_loads() -> None:
    from eval.matched_v2.qualification import pins

    assert len(pins.WP01_ORACLE_SHA) == 40


def test_run_matrix_help() -> None:
    proc = subprocess.run(
        [sys.executable, "-m", "eval.matched_v2.qualification.run_matrix", "--help"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert proc.returncode == 0


def test_oracle_audit_on_emitted_lutram_p8() -> None:
    if not (ROOT / "model" / "checkpoint").is_dir():
        raise SystemExit("skip: no checkpoint")
    if shutil.which("verilator") is None:
        raise SystemExit("skip: verilator required for emit+audit integration")
    cell = ROOT / "runs" / "matched_v2" / "qualification_test_cell"
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.generate",
            "--image",
            "t16",
            "--p",
            "8",
            "--family",
            "lutram",
            "--out-dir",
            str(cell),
            "--source-commit",
            WP02_RTL_SHA,
        ],
        cwd=ROOT,
        check=True,
    )
    r = verify_manifest_closure(cell_dir=cell, family="lutram")
    assert r.passed, r.detail


def test_live_p8_verdict_smoke() -> None:
    """Optional heavy check: one family end-to-end."""
    import os

    if os.environ.get("WP05_SKIP_LIVE") == "1":
        return
    if shutil.which("verilator") is None:
        return
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "eval.matched_v2.qualification.run_matrix",
            "--p8-verdict",
            "--skip-netlist",
            "--family",
            "lutram",
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
        timeout=600,
    )
    assert proc.returncode == 0, proc.stderr[-2000:]
    summary = json.loads((ROOT / "results" / "matched_v2" / "qualification" / "matrix_summary.json").read_text())
    assert summary["overall"] == "pass"


if __name__ == "__main__":
    import pytest

    raise SystemExit(pytest.main([__file__, "-q"]))