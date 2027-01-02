#!/usr/bin/env python3
"""Independent numeric checks for FCCM committed tables (not byte-identity)."""

from __future__ import annotations

import json
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.paper_table_metrics import (
    extended_rollup,
    incremental_lutram_medians,
    supplementary_wp02_exact_counts,
)
from fpga.matched_v2.reuse.patched_implementation_receipt import (
    REQUIRED_NEGATIVE_CONTROL_KEYS,
    REQUIRED_POSITIVE_SIM_KEYS,
    audit_overall_pass,
)

ROOT = Path(__file__).resolve().parents[3]


class PaperTableMetricsTests(unittest.TestCase):
    def test_supplementary_wp02_triplet_rollups(self) -> None:
        supp = json.loads(
            (
                ROOT
                / "results/matched_v2/prospective_v2/score/prospective_multi_image_v2_wp02_supplementary.json"
            ).read_text()
        )
        counts = supplementary_wp02_exact_counts(supp)
        self.assertEqual(counts["dist"], (10, 10))
        self.assertEqual(counts["init_s"], (10, 10))
        self.assertEqual(counts["init_p"], (10, 10))
        self.assertEqual(counts["bram"], (7, 10))
        self.assertEqual(counts["logic_inferred"], (10, 10))

    def test_extended_deduped_rollup(self) -> None:
        ext = json.loads(
            (ROOT / "results/matched_v2/reuse/committed/verified_extended_fixed_template_update.json").read_text()
        )
        roll = extended_rollup(ext)
        self.assertEqual(roll["raw_executions"], 50)
        self.assertEqual(roll["distinct_cases"], 40)
        self.assertEqual(roll["decode_zero"], 40)
        self.assertEqual(roll["composite_pass"], 38)
        self.assertEqual(roll["new_image_count"], 3)
        self.assertEqual(roll["functional_sim_skipped"], 50)  # all 50 raw executions

    def test_lutram_incremental_medians(self) -> None:
        incr = json.loads(
            (ROOT / "results/matched_v2/reuse/committed/incremental_benefit_measure.json").read_text()
        )
        med = incremental_lutram_medians(incr)
        self.assertAlmostEqual(med[8]["full_median"], 50.8, places=1)
        self.assertAlmostEqual(med[8]["incr_median"], 0.66, places=1)
        self.assertAlmostEqual(med[64]["full_median"], 220.7, places=1)
        self.assertAlmostEqual(med[64]["incr_median"], 3.1, places=1)

    def test_audit_rejects_missing_exhaustive_mac(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        row = json.loads(path.read_text())["rows"][0]
        row = json.loads(json.dumps(row))
        del row["positive_simulation"]["exhaustive_mac_scoreboard"]
        overall, audit = audit_overall_pass(row)
        self.assertFalse(overall)
        self.assertFalse(audit["positive_simulation"])

    def test_audit_rejects_missing_flip_control(self) -> None:
        path = ROOT / "results/matched_v2/reuse/committed/patched_implementation_sim.json"
        row = json.loads(path.read_text())["rows"][0]
        row = json.loads(json.dumps(row))
        del row["negative_controls"]["neg_flip_coeff_bit"]
        overall, audit = audit_overall_pass(row)
        self.assertFalse(overall)
        self.assertFalse(audit["negative_controls"])

    def test_required_key_lists_complete(self) -> None:
        self.assertEqual(len(REQUIRED_POSITIVE_SIM_KEYS), 2)
        self.assertEqual(len(REQUIRED_NEGATIVE_CONTROL_KEYS), 3)

    def test_verified_independent_update_eight_rows_only(self) -> None:
        doc = json.loads(
            (ROOT / "results/matched_v2/reuse/committed/verified_independent_update.json").read_text()
        )
        self.assertEqual(len(doc.get("rows") or []), 8)


class PaperExt2RendererSchemaTests(unittest.TestCase):
    def test_render_fails_on_missing_steps(self) -> None:
        from fpga.matched_v2.reuse import render_paper_ext2_tables as r

        bad = {"rows": [{"family": "lutram", "p": 8}]}
        with self.assertRaises(Exception):
            r._verified_rows(bad)


if __name__ == "__main__":
    unittest.main()