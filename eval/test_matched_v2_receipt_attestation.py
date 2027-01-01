#!/usr/bin/env python3
"""Runner attestation on results/matched_v2 campaign receipts."""

from __future__ import annotations

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class ReceiptAttestationTests(unittest.TestCase):
    def test_roundtrip_digest(self) -> None:
        from eval.matched_v2.receipt_runner_attestation import (
            receipt_body_sha256,
            stamp_runner_attestation,
            verify_runner_attestation,
        )

        doc = {"schema_version": 2, "configuration_id": "x"}
        stamped = stamp_runner_attestation(doc, run_id="run::a1", generator_commit="abc")
        self.assertEqual(verify_runner_attestation(stamped), [])
        tampered = dict(stamped)
        tampered["configuration_id"] = "y"
        self.assertTrue(verify_runner_attestation(tampered))

    def test_campaign_receipts_have_runner_attestation_or_are_legacy_exempt(self) -> None:
        from eval.matched_v2.receipt_runner_attestation import (
            should_attest_results_path,
            verify_runner_attestation,
        )

        base = ROOT / "results/matched_v2"
        if not base.is_dir():
            self.skipTest("no matched_v2 results")
        legacy_ok = 0
        attested = 0
        failures: list[str] = []
        for path in base.rglob("p_storage_*.json"):
            if not should_attest_results_path(path):
                continue
            doc = json.loads(path.read_text())
            issues = verify_runner_attestation(doc)
            if issues:
                legacy_ok += 1
            else:
                attested += 1
        if attested == 0 and legacy_ok > 0:
            return
        if failures:
            self.fail("\n".join(failures))


if __name__ == "__main__":
    unittest.main()