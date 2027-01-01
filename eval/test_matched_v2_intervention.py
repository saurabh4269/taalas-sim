#!/usr/bin/env python3
import json
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = (
    ROOT
    / "eval/matched_v2/prospective/fixtures/init_s_rearranged_intervention_bad_memory.json"
)
MANIFEST = ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"


class InterventionReceiptValidationTests(unittest.TestCase):
    def test_init_s_rearranged_fails_when_loaded_memory_gate_false(self) -> None:
        from eval.matched_v2.intervention_validation import (
            load_intervention_manifest,
            validate_intervention_receipt,
        )

        doc = json.loads(FIXTURE.read_text())
        path = Path(
            "results/matched_v2/intervention_runs/init_s/matched_v2_accepted/"
            "rearranged_synthetic/p_storage_fixture.json"
        )
        manifest = load_intervention_manifest()
        issues = validate_intervention_receipt(doc, path=path, manifest=manifest)
        self.assertTrue(issues)
        joined = " ".join(issues)
        self.assertIn("treatment_ne_control", joined)

    def test_rearranged_passes_with_loaded_memory_gate(self) -> None:
        from eval.matched_v2.intervention_validation import (
            load_intervention_manifest,
            validate_intervention_receipt,
        )

        manifest = load_intervention_manifest()
        treat_packed = manifest["variants"]["rearranged_synthetic"]["packed_words_sha256"]
        treat_sched = manifest["variants"]["rearranged_synthetic"]["scheduled_stream_sha256"]
        loaded = manifest["variants"]["rearranged_synthetic"]["loaded_memory_sha256"]["init_s_P8"]
        control_loaded = manifest["variants"]["original"]["loaded_memory_sha256"]["init_s_P8"]
        doc = {
            "inputs": {
                "word_digest": treat_packed,
                "op_stream_digest": treat_sched,
                "loaded_memory_sha256": loaded,
                "resolved_sources": {
                    "gates": {
                        "treatment_ne_control_loaded_memory": True,
                        "treatment_ne_control_digest": True,
                        "loaded_memory_sha256": loaded,
                        "control_loaded_memory_sha256": control_loaded,
                        "wp04_rearranged_word_digest_ok": True,
                        "wp04_rearranged_stream_digest_ok": True,
                    },
                },
            }
        }
        path = Path(
            "results/matched_v2/intervention_runs/init_s/x/rearranged_synthetic/r.json"
        )
        self.assertEqual(validate_intervention_receipt(doc, path=path, manifest=manifest), [])

    def test_legacy_shadow_receipt_fails_old_metadata_gate(self) -> None:
        ref = "origin/cursor/fccm-matched-v2-shadow-init_s-single-slot-3d90"
        rel = (
            "results/matched_v2/intervention_runs/init_s/matched_v2_accepted/"
            "rearranged_synthetic/p_storage_P8_init_s_s7_matched_v2_accepted__intervention.json"
        )
        try:
            raw = subprocess.check_output(["git", "show", f"b741714:{rel}"], text=True)
        except subprocess.CalledProcessError:
            self.skipTest("pre-fix INIT-S receipt unavailable")
        from eval.matched_v2.intervention_validation import validate_intervention_receipt

        doc = json.loads(raw)
        issues = validate_intervention_receipt(doc, path=Path(rel))
        self.assertTrue(issues, "pre-fb3fe9d receipt lacked loaded-memory gate")


if __name__ == "__main__":
    unittest.main()