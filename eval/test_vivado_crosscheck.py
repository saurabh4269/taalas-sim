#!/usr/bin/env python3
"""Tests for Vivado report parsing and E12 cross-check (no Vivado binary)."""

from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
import sys

if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))
FIX = ROOT / "fpga" / "vivado" / "fixtures" / "reports_sample"


class TestVivadoCrosscheck(unittest.TestCase):
    def test_parse_utilization_fixture(self) -> None:
        from fpga.vivado.parse_reports import parse_utilization

        u = parse_utilization(FIX / "util.rpt")
        self.assertEqual(u.slice_luts, 1105)
        self.assertEqual(u.slice_ff, 512)
        self.assertEqual(u.ramb18, 1)

    def test_parse_timing_fixture(self) -> None:
        from fpga.vivado.parse_reports import parse_timing_fmax_mhz

        t = parse_timing_fmax_mhz(FIX / "timing_summary.rpt")
        self.assertTrue(t["timing_met"])
        self.assertGreater(t["postroute_fmax_mhz"], 120.0)
        self.assertEqual(t["label"], "vivado_timed")

    def test_spearman_perfect(self) -> None:
        from eval.vivado_crosscheck import spearman_rho

        xs = [1.0, 2.0, 3.0, 4.0, 5.0]
        self.assertAlmostEqual(spearman_rho(xs, xs), 1.0)

    def test_crosscheck_summary_t2_openxc7_only(self) -> None:
        from eval.vivado_crosscheck import build_summary

        summary = build_summary(
            images=["T2"],
            p_widths=[8],
            seed=7,
            attempt_by_image={"T2": "t2_clean_v1"},
            vivado_runs_dir=Path("/nonexistent"),
        )
        self.assertEqual(summary["openxc7_timing_label"], "nextpnr_timed")
        self.assertEqual(summary["vivado_timing_label"], "vivado_timed")
        comps = [r for r in summary["comparisons"] if r.get("storage_realization")]
        self.assertEqual(len(comps), 5)
        self.assertTrue(any(c["openxc7"] for c in comps))
        self.assertEqual(summary["vivado_runs_found"], 0)

    def test_manifest_image_partition(self) -> None:
        from fpga.vivado.s0_manifest import manifest_p_storage_ooc

        # Fileset validation needs emitted RTL; use FREE (const-fold only) after pilot7 emit.
        subprocess = __import__("subprocess")
        try:
            subprocess.check_call(
                [
                    sys.executable,
                    str(ROOT / "fpga" / "p_storage" / "emit.py"),
                    "--image",
                    "pilot7",
                    "--p",
                    "8",
                    "--styles",
                    "free",
                ]
            )
        except subprocess.CalledProcessError:
            self.skipTest("emit requires project venv/checkpoint")
        doc = manifest_p_storage_ooc("BRAM", 8, image_id="T2", partition=None)
        self.assertEqual(doc["image_id"], "T2")
        self.assertEqual(doc["partition"], "calibration")


if __name__ == "__main__":
    unittest.main()