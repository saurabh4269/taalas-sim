#!/usr/bin/env python3
import json
import tempfile
import unittest
from pathlib import Path

from eval.matched_v2.prospective.toolchain_parity import (
    inject_toolchain_verification,
    resolve_nextpnr_log_device,
)

ROOT = Path(__file__).resolve().parents[1]
SAMPLE_LINE = "Info: Using uarch 'xilinx' for device 'xc7a200tsbg484'\n"


class NextpnrAttestationTests(unittest.TestCase):
    def test_inject_refuses_without_log(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            adir = Path(tmp)
            doc: dict = {"device": "xc7a200t-sbg484-1"}
            out, err = inject_toolchain_verification(doc, attempt_dir=adir)
            self.assertIsNotNone(err)
            self.assertIn("nextpnr.log missing", err or "")
            self.assertNotIn("toolchain_verification", out)

    def test_inject_stamps_sha_from_log(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            adir = Path(tmp)
            (adir / "nextpnr.log").write_text(SAMPLE_LINE)
            doc: dict = {"device": "xc7a200t-sbg484-1"}
            out, err = inject_toolchain_verification(doc, attempt_dir=adir)
            self.assertIsNone(err)
            tv = out["toolchain_verification"]
            self.assertEqual(tv["nextpnr_log_device"], "xc7a200tsbg484")
            self.assertEqual(len(tv["nextpnr_log_sha256"]), 64)
            dev = resolve_nextpnr_log_device(out, attempt_dir=adir)
            self.assertEqual(dev, "xc7a200tsbg484")


if __name__ == "__main__":
    unittest.main()