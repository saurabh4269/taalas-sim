#!/usr/bin/env python3
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROTO = ROOT / "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json"


class MatchedV2ProspectiveTests(unittest.TestCase):
    def test_protocol_amendment_matches_scorer(self) -> None:
        from eval.matched_v2.prospective.verify_protocol_amendment import (
            verify_protocol_amendment,
        )

        self.assertEqual(verify_protocol_amendment(), [])

    def test_corrected_protocol_has_no_predictions(self) -> None:
        import tempfile

        from eval.matched_v2.prospective.geometry_reuse_protocol import write_corrected_protocol

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "protocol.json"
            write_corrected_protocol(out)
            doc = json.loads(out.read_text())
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
        empty_root = Path(tempfile.mkdtemp())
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

    def test_qualified_bound_receipt_and_failed_route_negative(self) -> None:
        from eval.matched_v2.prospective.source_closure import (
            EMIT_OOC_PY_SHA256,
            EMIT_OOC_REL,
            MATCHED_WEIGHT_UNIT_REL,
            MATCHED_WEIGHT_UNIT_SHA256,
            WP02_ACCEPTANCE_SHA,
            validate_bound_core_receipt,
            validate_bound_resolved_sources,
        )

        rs = {
            "run_checkout_root": "/agent/repos/taalas-sim",
            "clean_tree": True,
            "wp02_acceptance_sha": WP02_ACCEPTANCE_SHA,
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
        good = {
            "terminal_status": "qualified",
            "route_completed": True,
            "exit_code": 0,
            "wp02_acceptance_sha": WP02_ACCEPTANCE_SHA,
            "stages": {
                "synthesis": {"exit_code": 0},
                "routing": {"exit_code": 0},
            },
            "inputs": {"git_dirty": False},
            "resolved_sources": rs,
            "resources": {
                "routed_fmax_mhz": 140.5,
                "wire_overuse": 0,
                "routed_physical_bels": {"slice_lutx": 2225, "wire_overuse": 0},
            },
        }
        self.assertEqual(validate_bound_core_receipt(good), [])
        # Source closure alone would pass a failed-route proof (WP03 gap).
        stub = dict(good)
        stub["terminal_status"] = "qualified"
        stub["route_completed"] = True
        stub["stages"] = {"synthesis": {"exit_code": 0}, "routing": {"exit_code": 1}}
        stub["exit_code"] = 1
        stub["resources"]["routed_fmax_mhz"] = None
        stub["resources"]["routed_physical_bels"]["slice_lutx"] = 0
        self.assertEqual(validate_bound_resolved_sources(stub), [])
        self.assertTrue(validate_bound_core_receipt(stub))

        fixture = ROOT / "eval/matched_v2/prospective/fixtures/bound_receipt_failed_route.json"
        failed = json.loads(fixture.read_text())
        fail_issues = validate_bound_core_receipt(failed)
        self.assertTrue(validate_bound_resolved_sources(failed) == [])
        self.assertGreater(len(fail_issues), 4)
        joined = " ".join(fail_issues)
        self.assertIn("nextpnr exit_code", joined)
        self.assertIn("terminal_status", joined)
        self.assertIn("slice_lutx", joined)
        self.assertIn("routed_fmax_mhz", joined)

    def test_gated_b2q_receipts_record_pinned_checkpoint(self) -> None:
        from model.s0_golden_corpus import PRIMARY_MODEL_SHA256

        runs = ROOT / "results/matched_v2/prospective/runs/B2Q"
        if not runs.is_dir():
            self.skipTest("no B2Q prospective runs tree")
        audits = list(runs.rglob("b2q_loaded_memory_audit.json"))
        gated = []
        for path in audits:
            audit = json.loads(path.read_text())
            if not audit.get("gate_ok"):
                continue
            gated.append(path.parent)
        if not gated:
            self.skipTest("no gated B2Q cells yet")
        for cell_dir in gated:
            audit = json.loads((cell_dir / "b2q_loaded_memory_audit.json").read_text())
            if audit.get("checkpoint_model_sha256") is not None:
                self.assertEqual(
                    audit["checkpoint_model_sha256"], PRIMARY_MODEL_SHA256, cell_dir
                )
            receipts = list(cell_dir.glob("p_storage_*.json"))
            self.assertTrue(receipts, cell_dir)
            doc = json.loads(receipts[0].read_text())
            inputs = doc.get("inputs") or {}
            top_sha = inputs.get("primary_checkpoint_model_sha256")
            if top_sha is not None:
                self.assertEqual(top_sha, PRIMARY_MODEL_SHA256, cell_dir)
            rec_sha = None
            for row in inputs.get("files") or []:
                if row.get("path") == "model/checkpoint/model.safetensors":
                    rec_sha = row.get("sha256")
            self.assertEqual(rec_sha, PRIMARY_MODEL_SHA256, cell_dir)


if __name__ == "__main__":
    unittest.main()