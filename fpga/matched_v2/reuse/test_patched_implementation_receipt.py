#!/usr/bin/env python3
"""Receipt integrity: overall_pass must gate every calibration arm."""

from __future__ import annotations

import json
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

from fpga.matched_v2.reuse.patched_implementation_receipt import (  # noqa: E402
    assert_overall_matches_audit,
    audit_overall_pass,
    calibration_all_arms_pass,
)


class PatchedImplementationReceiptTests(unittest.TestCase):
    def test_committed_receipt_overall_gates_calibration(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        doc = json.loads(path.read_text())
        for row in doc.get("rows", []):
            assert_overall_matches_audit(row)
            cal = row.get("stall_calibration") or {}
            all_ok, arms = calibration_all_arms_pass(cal)
            if not all_ok and row.get("overall_pass"):
                self.fail(f"{row.get('family')} P{row.get('p')}: overall pass with cal {arms}")

    def test_render_table_calibration_label_matches_arms(self) -> None:
        subprocess.run(
            [str(ROOT / ".venv/bin/python"), "-m", "fpga.matched_v2.reuse.render_patched_implementation_sim"],
            cwd=str(ROOT),
            check=True,
        )
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        doc = json.loads(path.read_text())
        table = (ROOT / "docs/matched_v2/patched_implementation_sim_table.md").read_text()
        for row in doc.get("rows", []):
            fam, p = row["family"], row["p"]
            all_ok, arms = calibration_all_arms_pass(row.get("stall_calibration") or {})
            arm_s = "/".join("pass" if v else "fail" for v in arms.values())
            line = [ln for ln in table.splitlines() if ln.startswith(f"| {fam} | {p} |")][0]
            self.assertIn(f"({arm_s})", line)
            if all_ok:
                self.assertIn("pass (pass/pass/pass)", line.replace("**", ""))
            else:
                self.assertIn("**fail**", line)

    def test_synthetic_failing_arm_blocks_overall(self) -> None:
        row = {
            "reconstruction": {"decode_ok": True},
            "positive_simulation": {
                "exhaustive_mac_scoreboard": {"pass": True},
                "stall_backpressure_reset": {"pass": True},
            },
            "stall_calibration": {
                "patched_decode_b2q_golden": {"pass": False},
                "rtl_emit_b2q_no_patch": {"pass": True},
                "unpatched_parent_t16": {"pass": True},
            },
            "negative_controls": {"neg_flip_coeff_bit": {"negative_control_pass": True}},
        }
        overall, audit = audit_overall_pass(row)
        self.assertFalse(overall)
        self.assertFalse(audit["stall_calibration_all"])


class OracleRegressionTests(unittest.TestCase):
    def test_harness_regression_tests_pass(self) -> None:
        proc = subprocess.run(
            [
                str(ROOT / ".venv/bin/python"),
                "-m",
                "pytest",
                "fpga/matched_v2/sim/test_oracle_cosim_harness.py",
                "eval/matched_v2/oracle/test_scoreboard_protocol.py",
                "-q",
            ],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)


if __name__ == "__main__":
    unittest.main()