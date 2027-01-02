"""Tests for P64 arbiter shard tile/key identity checks."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from fpga.matched_v2.reuse.p64_arbiter_shard_identity import (
    check_shard_dict,
    fasm_errors,
)


class TestP64ArbiterShardIdentity(unittest.TestCase):
    def test_top_tile_mismatch(self) -> None:
        doc = {"tile": "BRAM_R_X51Y125", "key": "INIT_50", "probe_counts": {"n_probes": 256}}
        errs = check_shard_dict(
            doc,
            expected_tile="BRAM_R_X51Y130",
            expected_key="INIT_50",
            label="t",
            check_fasm=False,
        )
        self.assertTrue(any("tile=" in e for e in errs))

    def test_fasm_tile_mismatch(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            work = root / "work" / "BRAM_R_X51Y130_INIT_50" / "probe_INIT_50_000"
            work.mkdir(parents=True)
            (work / "routed.fasm").write_text("BRAM_R_X51Y125.BRAM_IMUX.foo\n")
            errs = fasm_errors(root, "BRAM_R_X51Y130", "INIT_50", label="x")
            self.assertEqual(len(errs), 1)
            self.assertIn("lack", errs[0])

    def test_matching_fasm_ok(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            work = root / "work" / "BRAM_R_X51Y130_INIT_48" / "probe_INIT_48_001"
            work.mkdir(parents=True)
            (work / "routed.fasm").write_text("BRAM_R_X51Y130.BRAM_IMUX.foo\n")
            self.assertEqual(
                fasm_errors(root, "BRAM_R_X51Y130", "INIT_48", label="x"),
                [],
            )


if __name__ == "__main__":
    unittest.main()