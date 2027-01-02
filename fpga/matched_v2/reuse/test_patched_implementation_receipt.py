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
    negative_control_mac_mismatches,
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

    def test_negative_controls_require_mac_mismatches(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        doc = json.loads(path.read_text())
        for row in doc.get("rows", []):
            fam, p = row["family"], row["p"]
            negs = row.get("negative_controls") or {}
            for key, nc in negs.items():
                if not isinstance(nc, dict) or not nc.get("negative_control_pass"):
                    continue
                dut = nc.get("dut_cosim") or nc
                if dut.get("status") in ("blocked", "skipped"):
                    continue
                mm = negative_control_mac_mismatches(nc)
                sb_mm = int(dut.get("mismatch_count") or dut.get("scoreboard_mismatches") or 0)
                self.assertTrue(
                    mm > 0 or sb_mm > 0,
                    f"{fam} P{p} {key}: negative_control_pass with mac_mm=0 and sb_mm=0",
                )

    def test_audit_requires_complete_positive_and_negative_keys(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        row = json.loads(path.read_text())["rows"][0]
        partial = json.loads(json.dumps(row))
        del partial["positive_simulation"]["exhaustive_mac_scoreboard"]
        overall, _audit = audit_overall_pass(partial)
        self.assertFalse(overall)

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
        from eval.matched_v2.oracle import test_scoreboard_protocol
        from fpga.matched_v2.sim import test_oracle_cosim_harness

        loader = unittest.TestLoader()
        combined = unittest.TestSuite(
            [
                loader.loadTestsFromModule(test_oracle_cosim_harness),
                loader.loadTestsFromModule(test_scoreboard_protocol),
            ]
        )
        res = unittest.TextTestRunner(verbosity=0).run(combined)
        self.assertEqual(res.errors, [])
        self.assertEqual(res.failures, [])


if __name__ == "__main__":
    unittest.main()