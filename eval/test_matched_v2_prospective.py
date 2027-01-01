#!/usr/bin/env python3
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROTO = ROOT / "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json"


class MatchedV2ProspectiveTests(unittest.TestCase):
    def test_corrected_protocol_has_no_predictions(self) -> None:
        from eval.matched_v2.prospective.geometry_reuse_protocol import write_corrected_protocol

        write_corrected_protocol(PROTO)
        doc = json.loads(PROTO.read_text())
        self.assertEqual(doc["phase"], "protocol")
        self.assertFalse(doc["predictions_policy"]["included_in_this_file"])
        self.assertNotIn("prediction_rows", doc)
        self.assertEqual(doc["implementation_grid"]["widths_p"], [8, 64])
        self.assertEqual(doc["implementation_grid"]["planned_attempts"], 30)

    def test_build_predictions_seal_refuses_without_source(self) -> None:
        import tempfile

        from eval.matched_v2.prospective import build_predictions_seal as bps
        from eval.matched_v2.prospective.geometry_reuse_protocol import (
            load_wp02_acceptance_record,
        )

        wp02 = load_wp02_acceptance_record()
        protocol = json.loads(PROTO.read_text())
        with tempfile.TemporaryDirectory() as td:
            empty_root = Path(td)
            with self.assertRaises(SystemExit):
                bps.build_predictions_document(empty_root, protocol, wp02)

    def test_predictions_draft_has_30_rows_and_no_numbers(self) -> None:
        from eval.matched_v2.prospective.prepare_predictions_draft import (
            build_draft_document,
        )
        from eval.matched_v2.prospective.geometry_reuse_protocol import (
            WP02_ACCEPTANCE_COMMIT,
            load_protocol,
            load_wp02_acceptance_record,
        )

        doc = build_draft_document(
            ROOT, load_protocol(), load_wp02_acceptance_record()
        )
        self.assertEqual(doc["status"], "held_pending_bound_rerun")
        self.assertTrue(doc["seal_held"])
        self.assertEqual(len(doc["prediction_rows"]), 30)
        self.assertIsNone(doc["predictions_sha256"])
        self.assertEqual(
            doc["wp02_acceptance"]["acceptance_commit"], WP02_ACCEPTANCE_COMMIT
        )
        for row in doc["prediction_rows"]:
            self.assertNotIn("predicted", row)


    def test_bound_resolved_sources_validation(self) -> None:
        from eval.matched_v2.prospective.source_closure import (
            EMIT_OOC_PY_SHA256,
            MATCHED_WEIGHT_UNIT_SHA256,
            MATCHED_WEIGHT_UNIT_REL,
            EMIT_OOC_REL,
            validate_bound_resolved_sources,
        )

        good_rs = {
            "run_checkout_root": "/agent/repos/taalas-sim",
            "clean_tree": True,
            "files": [
                {"path": MATCHED_WEIGHT_UNIT_REL, "sha256": MATCHED_WEIGHT_UNIT_SHA256},
                {"path": EMIT_OOC_REL, "sha256": EMIT_OOC_PY_SHA256},
            ],
            "tools": {
                "yosys": {"sha256": "a" * 64},
                "nextpnr_xilinx": {"sha256": "b" * 64},
                "chipdb": {"sha256": "c" * 64},
            },
            "gates": {
                "tag_resize_detected": False,
                "family_primitive_check": {"passed": True},
            },
        }
        self.assertEqual(validate_bound_resolved_sources({"resolved_sources": good_rs}), [])
        bad = dict(good_rs)
        bad["files"] = [
            {
                "abs_path": "/agent/repos/taalas-sim-wp03/fpga/matched_v2/rtl/matched_weight_unit.sv",
                "sha256": MATCHED_WEIGHT_UNIT_SHA256,
            }
        ]
        issues = validate_bound_resolved_sources({"resolved_sources": bad})
        self.assertTrue(any("foreign" in i or "missing" in i for i in issues))


if __name__ == "__main__":
    unittest.main()