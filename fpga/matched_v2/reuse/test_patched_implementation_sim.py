#!/usr/bin/env python3
"""Light tests for patched implementation sim (no full EDA)."""

from __future__ import annotations

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

from eval.matched_v2.oracle.checkpoint import load_b2_q
from eval.matched_v2.oracle.streams import pack_op_words
from fpga.matched_v2.reuse.patched_implementation_reconstruct import (
    attempt_fasm2bels_netlist,
    probe_fasm2bels,
)
from fpga.matched_v2.reuse.run_patched_implementation_sim import _scoreboard_only


class PatchedImplementationSimTests(unittest.TestCase):
    def test_fasm2bels_probe_shape(self) -> None:
        rep = probe_fasm2bels()
        self.assertIn("available", rep)
        self.assertIn("label", rep)

    def test_fasm2bels_refuses_missing_db_root(self) -> None:
        import os
        import tempfile
        from unittest import mock

        with tempfile.TemporaryDirectory() as td:
            work = Path(td)
            fake = work / "x.fasm"
            fake.write_text("# fake\n")
            fake_bin = work / "fasm2bels"
            fake_bin.write_text("#!/bin/sh\nexit 0\n")
            fake_bin.chmod(0o755)
            env_backup = os.environ.copy()
            os.environ.pop("PRJXRAY_DB_ROOT", None)
            os.environ.pop("XRAY_DB_DIR", None)
            try:
                with mock.patch(
                    "fpga.matched_v2.reuse.patched_implementation_reconstruct.probe_fasm2bels",
                    return_value={"available": True, "binary": str(fake_bin), "label": "derived"},
                ), mock.patch(
                    "fpga.matched_v2.reuse.patched_implementation_reconstruct.install_fasm2bels_probe",
                    return_value={"status": "skipped", "invoke": str(fake_bin)},
                ):
                    out = attempt_fasm2bels_netlist(
                        patched_fasm=fake,
                        work=work / "w",
                    )
            finally:
                os.environ.clear()
                os.environ.update(env_backup)
        self.assertEqual(out.get("status"), "unavailable")
        self.assertIn("PRJXRAY_DB_ROOT", out.get("error", ""))

    def test_scoreboard_mismatch_on_wrong_words(self) -> None:
        p = 8
        words = pack_op_words(load_b2_q(ROOT / "model" / "checkpoint"), p)
        bad = [w ^ 1 for w in words]
        good = _scoreboard_only(p=p, words=words, n_txn=32)
        bad_rep = _scoreboard_only(p=p, words=bad, n_txn=32)
        self.assertTrue(good["ok"])
        self.assertFalse(bad_rep["ok"])


if __name__ == "__main__":
    unittest.main()