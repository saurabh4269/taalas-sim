#!/usr/bin/env python3
import json
import unittest
from pathlib import Path

from eval.matched_v2.receipt_check.validate_attempt import validate_seed_in_logs


class ReceiptSeedValidationTests(unittest.TestCase):
    def test_ignores_sealed_worktree_receipts(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            attempt = Path(tmp)
            (attempt / "nextpnr.log").write_text("Info: done\n")
            pub = attempt / "receipt_publish"
            pub.mkdir()
            (pub / "p_storage_P64_dist_s7_x.json").write_text(
                json.dumps({"seed": {"implementation": 7}})
            )
            sealed = attempt / "worktree" / "sealed" / "t32_clean_v1" / "seed13"
            sealed.mkdir(parents=True)
            (sealed / "p_storage_P8_dist_s13_t32.json").write_text(
                json.dumps({"seed": {"implementation": 13}})
            )
            checks = validate_seed_in_logs(attempt, 7)
            self.assertEqual(len(checks), 1)
            self.assertTrue(checks[0]["ok"])


if __name__ == "__main__":
    unittest.main()