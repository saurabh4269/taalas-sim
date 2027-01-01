#!/usr/bin/env python3
"""Pinned checkpoint guard tests."""

from __future__ import annotations

import unittest
from pathlib import Path

from model.checkpoint_pin import (
    PRIMARY_CHECKPOINT_DIR,
    assert_primary_checkpoint_model,
    inspect_primary_checkpoint_model,
    resolve_training_out_dir,
)
from model.s0_golden_corpus import PRIMARY_MODEL_SHA256


class CheckpointPinTests(unittest.TestCase):
    def test_primary_checkpoint_matches_pin(self) -> None:
        info = inspect_primary_checkpoint_model()
        if info.get("skip_reason"):
            self.skipTest(info["skip_reason"])
        self.assertEqual(info["sha256"], PRIMARY_MODEL_SHA256)
        self.assertGreater(info["bytes"] or 0, 10_000)
        self.assertFalse(info["is_git_lfs_pointer"])
        assert_primary_checkpoint_model()

    def test_training_refuses_primary_without_flag(self) -> None:
        with self.assertRaises(SystemExit):
            resolve_training_out_dir(PRIMARY_CHECKPOINT_DIR, overwrite_pinned=False)

    def test_training_allows_non_primary_dir(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "export"
            resolve_training_out_dir(out, overwrite_pinned=False)
            self.assertTrue(out.is_dir())


if __name__ == "__main__":
    unittest.main()