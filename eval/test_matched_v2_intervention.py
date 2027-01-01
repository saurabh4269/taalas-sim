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
    def test_init_s_rearranged_fails_when_word_hex_matches_control(self) -> None:
        from eval.matched_v2.intervention_validation import (
            INIT_S_CONTROL_LOADED_MEMORY_SHA256,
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
        self.assertIn(INIT_S_CONTROL_LOADED_MEMORY_SHA256[:12], joined)
        self.assertIn("treatment_ne_control_digest", joined)
        self.assertIn("rearranged", joined.lower())

    def test_rearranged_passes_with_wp04_packed_digest_in_files(self) -> None:
        from eval.matched_v2.intervention_validation import (
            load_intervention_manifest,
            validate_intervention_receipt,
        )

        manifest = load_intervention_manifest()
        treat_packed = manifest["variants"]["rearranged_synthetic"]["packed_words_sha256"]
        treat_sched = manifest["variants"]["rearranged_synthetic"]["scheduled_stream_sha256"]
        doc = {
            "inputs": {
                "resolved_sources": {
                    "gates": {
                        "treatment_ne_control_digest": True,
                        "loaded_memory_sha256": "8a876510606040d5114e8408adba21870f529df80de3b174ae9c32af68d66022",
                    },
                    "files": [
                        {
                            "path": "weight_words_P8.hex",
                            "sha256": treat_packed,
                        },
                        {
                            "path": "t16_p8_op_rearranged_synthetic.codes",
                            "sha256": treat_sched,
                        },
                    ],
                }
            }
        }
        path = Path(
            "results/matched_v2/intervention_runs/init_s/x/rearranged_synthetic/r.json"
        )
        self.assertEqual(validate_intervention_receipt(doc, path=path, manifest=manifest), [])

    def test_live_init_s_wp09_receipt_fails_until_runner_fixed(self) -> None:
        ref = "origin/cursor/fccm-matched-v2-shadow-init_s-single-slot-3d90"
        rel = (
            "results/matched_v2/intervention_runs/init_s/matched_v2_accepted/"
            "rearranged_synthetic/p_storage_P8_init_s_s7_matched_v2_accepted__intervention.json"
        )
        try:
            raw = subprocess.check_output(["git", "show", f"{ref}:{rel}"], text=True)
        except subprocess.CalledProcessError:
            self.skipTest("INIT-S branch receipt unavailable")
        from eval.matched_v2.intervention_validation import validate_intervention_receipt

        doc = json.loads(raw)
        issues = validate_intervention_receipt(doc, path=Path(rel))
        self.assertTrue(issues, "expected failure until loaded memory matches WP04 rearranged")


if __name__ == "__main__":
    unittest.main()