#!/usr/bin/env python3
import json
import unittest
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import load_audit_sidecar
from eval.matched_v2.prospective.toolchain_parity import (
    load_reference_toolchain_pins,
    nextpnr_log_device_from_doc,
    resolve_nextpnr_log_device,
    validate_target_toolchain_parity,
)

ROOT = Path(__file__).resolve().parents[1]


class ToolchainParityTests(unittest.TestCase):
    def test_t16_references_uniform_sbg484(self) -> None:
        core = ROOT / "results/matched_v2/core"
        paths = list(core.glob("**/T16/p_storage_*.json")) if core.is_dir() else []
        if len(paths) != 30:
            self.skipTest(f"need 30 T16 core reference receipts, found {len(paths)}")
        ref = load_reference_toolchain_pins()
        self.assertEqual(ref["reference_receipt_count"], 30)
        self.assertTrue(ref["chipdb_path"].endswith("xc7a200tsbg484.bin"))
        self.assertEqual(len(ref["chipdb_sha256"]), 64)

    def test_gated_b2q_targets_match_reference(self) -> None:
        core = ROOT / "results/matched_v2/core"
        paths = list(core.glob("**/T16/p_storage_*.json")) if core.is_dir() else []
        if len(paths) != 30:
            self.skipTest(f"need 30 T16 core reference receipts, found {len(paths)}")
        ref = load_reference_toolchain_pins()
        runs = ROOT / "results/matched_v2/prospective/runs/B2Q"
        checked = 0
        for rec in runs.rglob("p_storage_*_geometry_reuse_corrected_v1.json"):
            if rec.name.count("_geometry_reuse_corrected_v1") > 1:
                continue
            audit = load_audit_sidecar(rec)
            if not audit or not audit.get("gate_ok"):
                continue
            doc = json.loads(rec.read_text())
            issues = validate_target_toolchain_parity(doc, ref, receipt_path=rec)
            chip_issues = [
                i
                for i in issues
                if not i.startswith("nextpnr.log device check")
            ]
            self.assertEqual(chip_issues, [], msg=str(rec))
            if resolve_nextpnr_log_device(doc, receipt_path=rec):
                self.assertEqual(issues, [], msg=str(rec))
            else:
                self.assertTrue(
                    nextpnr_log_device_from_doc(doc) is None,
                    msg=f"expected attestation or log for {rec}",
                )
            checked += 1
        if checked == 0:
            self.skipTest("no gated B2Q receipts yet")

    def test_device_replication_b2q_log_attestation(self) -> None:
        runs = ROOT / "results/matched_v2/device_replication/b2q_target/B2Q"
        if not runs.is_dir():
            self.skipTest("no device replication b2q_target tree")
        recs = sorted(runs.rglob("p_storage_*_geometry_reuse_corrected_v1.json"))
        self.assertEqual(len(recs), 30)
        for rec in recs:
            doc = json.loads(rec.read_text())
            issues = validate_target_toolchain_parity(doc, receipt_path=rec)
            self.assertEqual(issues, [], msg=str(rec))
            self.assertEqual(nextpnr_log_device_from_doc(doc), "xc7a100tcsg324")


if __name__ == "__main__":
    unittest.main()