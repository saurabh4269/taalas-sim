#!/usr/bin/env python3
"""Tests for PILOT7 pilot7_c6 summary + model fit (receipt parity)."""

from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

from eval.experiment_integrity import apply_integrity_fields, fit_eligibility  # noqa: E402
from eval.pilot7_c6_analysis import (  # noqa: E402
    ATTEMPT_SUFFIX,
    discover_pilot7_c6_receipt_paths,
    load_pilot7_c6_receipt,
    row_from_receipt,
    run_analysis,
)
from eval.receipts import load_receipt  # noqa: E402


class TestPilot7C6Analysis(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.results = ROOT / "results"
        cls.paths = discover_pilot7_c6_receipt_paths(cls.results)

    def test_canonical_receipt_count(self) -> None:
        self.assertEqual(len(self.paths), 42)

    def test_no_p8_seed1_in_canonical(self) -> None:
        for p in self.paths:
            self.assertFalse("P8" in p.name and "_s1_" in p.name)

    def test_row_matches_receipt_resources(self) -> None:
        for path in self.paths[:8]:
            raw = load_receipt(path)
            row = row_from_receipt(load_pilot7_c6_receipt(path))
            res = raw["resources"]
            self.assertEqual(row["lut_slice_lutx"], res.get("slice_lutx"))
            self.assertEqual(row["fmax_mhz"], res.get("routed_fmax_mhz"))
            self.assertEqual(row["ff"], res.get("ff"))
            self.assertEqual(row["attempt"], ATTEMPT_SUFFIX)

    def test_free_not_fit_eligible(self) -> None:
        free_paths = [p for p in self.paths if "_free_" in p.name]
        self.assertEqual(len(free_paths), 7)
        for path in free_paths:
            doc = apply_integrity_fields(json.loads(path.read_text()))
            ok, reason = fit_eligibility(doc)
            self.assertFalse(ok)
            self.assertIn(reason, ("pilot7_diagnostic_only", "pilot7_free_timing_unverified"))

    def test_fit_eligible_memory_families_p8_seed7(self) -> None:
        for fam in ("bram", "dist", "logic_inferred", "init_p", "init_s"):
            path = self.results / f"p_storage_P8_{fam}_s7_pilot7_c6.json"
            doc = load_pilot7_c6_receipt(path)
            self.assertTrue(doc["fit_eligible"], msg=fam)

    def test_summary_json_parity(self) -> None:
        summary_path = self.results / "pilot7_c6_full_summary.json"
        if not summary_path.is_file():
            run_analysis(results_dir=self.results, write_markdown=False)
        summary = json.loads(summary_path.read_text())
        self.assertEqual(summary["n_receipts"], 42)
        by_receipt = {r["receipt"]: r for r in summary["rows"]}
        self.assertEqual(len(by_receipt), 42)
        for path in self.paths:
            row = row_from_receipt(load_pilot7_c6_receipt(path))
            cached = by_receipt[path.name]
            for key in ("lut_slice_lutx", "fmax_mhz", "ff", "fit_eligible"):
                self.assertEqual(cached[key], row[key], msg=path.name)

    def test_model_fit_has_lopo_and_mapper(self) -> None:
        model_path = self.results / "pilot7_c6_model_fit.json"
        if not model_path.is_file():
            run_analysis(results_dir=self.results, write_markdown=False)
        model = json.loads(model_path.read_text())
        self.assertEqual(model["n_fit_points"], 35)
        lut_lopo = model["lopo"]["coordinates"]["slice_lutx"]
        self.assertEqual(lut_lopo["n"], 35)
        self.assertLess(lut_lopo["mape"], 0.25)
        mapper = model["automatic_mapper"]
        self.assertIn("lopo", mapper)
        self.assertEqual(len(mapper["per_P"]), 5)


if __name__ == "__main__":
    unittest.main()