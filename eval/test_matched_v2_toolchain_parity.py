#!/usr/bin/env python3
import json
import unittest
from pathlib import Path

from eval.matched_v2.prospective.toolchain_parity import (
    load_reference_toolchain_pins,
    validate_target_toolchain_parity,
)

ROOT = Path(__file__).resolve().parents[1]


class ToolchainParityTests(unittest.TestCase):
    def test_t16_references_uniform_sbg484(self) -> None:
        ref = load_reference_toolchain_pins()
        self.assertEqual(ref["reference_receipt_count"], 30)
        self.assertTrue(ref["chipdb_path"].endswith("xc7a200tsbg484.bin"))
        self.assertEqual(len(ref["chipdb_sha256"]), 64)

    def test_gated_b2q_targets_match_reference(self) -> None:
        ref = load_reference_toolchain_pins()
        runs = ROOT / "results/matched_v2/prospective/runs/B2Q"
        checked = 0
        for audit in runs.rglob("b2q_loaded_memory_audit.json"):
            if not json.loads(audit.read_text()).get("gate_ok"):
                continue
            for rec in audit.parent.glob("p_storage_*.json"):
                doc = json.loads(rec.read_text())
                issues = validate_target_toolchain_parity(doc, ref)
                self.assertEqual(issues, [], msg=str(rec))
                checked += 1
        if checked == 0:
            self.skipTest("no gated B2Q receipts yet")


if __name__ == "__main__":
    unittest.main()