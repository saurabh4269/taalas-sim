#!/usr/bin/env python3
"""Validate Vivado stage success and report presence (not report optimism)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any


class ReportValidationError(ValueError):
    pass


def run_state_ok(state: dict[str, Any]) -> bool:
    """True only when synth/impl runs report 100% progress and no failed status."""
    for stage in ("synth", "impl"):
        block = state.get(stage) or {}
        prog = str(block.get("progress", ""))
        status = str(block.get("status", ""))
        if prog != "100%":
            return False
        if re.search(r"failed", status, re.I):
            return False
    if not state.get("opened_implemented_design"):
        return False
    return True


def required_report_files(report_dir: Path) -> list[str]:
    return [
        "util.rpt",
        "timing_summary.rpt",
        "drc.rpt",
        "methodology.rpt",
        "clock_interaction.rpt",
        "pulse_width.rpt",
    ]


def validate_report_dir(report_dir: Path, *, run_state: dict[str, Any] | None = None) -> dict[str, Any]:
    if run_state is not None and not run_state_ok(run_state):
        raise ReportValidationError("run_state indicates incomplete or failed implementation")
    missing = [name for name in required_report_files(report_dir) if not (report_dir / name).is_file()]
    if missing:
        raise ReportValidationError(f"missing reports: {missing}")
    timing = (report_dir / "timing_summary.rpt").read_text(errors="replace")
    if "VIOLATED" in timing.upper() and "0 failing endpoints" not in timing:
        # Still valid report collection; timing closure is an outcome, not success bit.
        closure = "violations_present"
    elif "All user specified timing constraints are met" in timing:
        closure = "met"
    else:
        closure = "unclassified"
    ok = run_state is None or run_state_ok(run_state)
    return {
        "reports_present": True,
        "timing_closure_read": closure,
        "evidence_label": "measured_eda" if ok else "unverified",
        "measurement_kind": "vivado_postroute_sta" if ok else None,
    }


def load_run_state_fixture(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())