#!/usr/bin/env python3
import json
import tempfile
import unittest
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    LEGACY_AUDIT_SIDECAR,
    LOADED_MEMORY_AUDIT_SUFFIX,
    audit_sidecar_path,
    discover_receipt_audit_pairs,
    load_audit_sidecar,
    write_audit_sidecar,
)

ROOT = Path(__file__).resolve().parents[1]


class AuditSidecarTests(unittest.TestCase):
    def test_legacy_pairs_only_matching_family(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            cell = Path(tmp)
            receipt_a = cell / "p_storage_P8_dist_s7_geometry_reuse_corrected_v1.json"
            receipt_b = cell / "p_storage_P8_logic_inferred_s7_geometry_reuse_corrected_v1.json"
            base_doc = {
                "read_parallelism_p": 8,
                "seed": {"implementation": 7},
                "storage_style": "dist",
            }
            receipt_a.write_text(
                json.dumps({**base_doc, "storage_style": "dist"}) + "\n"
            )
            receipt_b.write_text(
                json.dumps({**base_doc, "storage_style": "logic_inferred"}) + "\n"
            )
            (cell / LEGACY_AUDIT_SIDECAR).write_text(
                json.dumps({"p": 8, "family": "logic", "gate_ok": True}) + "\n"
            )
            pairs = discover_receipt_audit_pairs(cell)
            self.assertEqual(len(pairs), 1)
            self.assertEqual(pairs[0][0].name, receipt_b.name)
            self.assertIsNone(load_audit_sidecar(receipt_a))

    def test_per_cell_sidecars_independent(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            cell = Path(tmp)
            r1 = cell / "p_storage_P8_dist_s7_geometry_reuse_corrected_v1.json"
            r2 = cell / "p_storage_P8_logic_inferred_s7_geometry_reuse_corrected_v1.json"
            r1.write_text(json.dumps({"read_parallelism_p": 8, "seed": {"implementation": 7}, "storage_style": "dist"}) + "\n")
            r2.write_text(json.dumps({"read_parallelism_p": 8, "seed": {"implementation": 7}, "storage_style": "logic_inferred"}) + "\n")
            write_audit_sidecar(r1, {"p": 8, "seed": 7, "family": "lutram", "gate_ok": True})
            write_audit_sidecar(r2, {"p": 8, "seed": 7, "family": "logic", "gate_ok": True})
            self.assertEqual(len(discover_receipt_audit_pairs(cell)), 2)
            self.assertTrue(load_audit_sidecar(r1)["gate_ok"])
            self.assertTrue(load_audit_sidecar(r2)["gate_ok"])
            self.assertTrue(audit_sidecar_path(r1).name.endswith(LOADED_MEMORY_AUDIT_SUFFIX))


if __name__ == "__main__":
    unittest.main()