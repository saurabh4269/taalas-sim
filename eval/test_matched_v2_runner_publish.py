#!/usr/bin/env python3
"""Publish gate: failed EDA must not leave receipt_publish."""

from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.runner.publish_gate import (  # noqa: E402
    archive_failed_attempt,
    publish_blockers,
    strip_unpublished_receipts,
)


class RunnerSourceClosureHexTests(unittest.TestCase):
    def test_basename_hex_resolves_under_gen_dir(self) -> None:
        import tempfile

        from fpga.matched_v2.runner.source_closure import (
            collect_synthesis_files,
            resolve_readmem_hex_path,
        )

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            gen = root / ".matched_v2_gen" / "attempt_a"
            gen.mkdir(parents=True)
            (gen / "weight_words_P8.hex").write_text("deadbeef\n")
            (gen / "word_hex.svh").write_text('`define MATCHED_V2_WORD_HEX "weight_words.hex"\n')
            (gen / "weight_words.hex").write_text("deadbeef\n")
            got = resolve_readmem_hex_path(
                "weight_words.hex", gen_dir=gen, checkout_root=root
            )
            self.assertEqual(got, gen / "weight_words.hex")
            man = {
                "rtl": [],
                "generated": [],
                "include_dirs": [gen.relative_to(root).as_posix()],
            }
            files = collect_synthesis_files(
                checkout_root=root,
                gen_dir=gen,
                manifest=man,
                synth_ys=gen / "synth.ys",
                ooc_xdc=None,
                family="lutram",
                p=8,
            )
            rels = {p.relative_to(root).as_posix() for p in files}
            self.assertIn(".matched_v2_gen/attempt_a/weight_words_P8.hex", rels)


class RunnerPublishGateTests(unittest.TestCase):
    def test_nextpnr_failure_blocks_publish(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            ad = Path(tmp)
            (ad / "netlist.json").write_text("{}")
            (ad / "nextpnr.log").write_text("ERROR: failed\n")
            pub = ad / "receipt_publish"
            pub.mkdir()
            (pub / "fake.json").write_text("{}")
            issues = publish_blockers(attempt_dir=ad, yosys_exit=0, nextpnr_exit=1)
            self.assertTrue(issues)
            archive_failed_attempt(ad, classification="nextpnr", issues=issues)
            self.assertFalse(pub.exists())
            self.assertTrue((ad / "publish_blocked.json").is_file())

    def test_success_path_has_no_blockers(self) -> None:
        fixture = ROOT / "eval/fixtures/physical_census/minimal_routed"
        if not (fixture / "nextpnr.log").is_file():
            self.skipTest("fixture missing")
        issues = publish_blockers(
            attempt_dir=fixture,
            yosys_exit=0,
            nextpnr_exit=0,
        )
        self.assertEqual(issues, [])

    def test_strip_removes_receipt_dir(self) -> None:
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            ad = Path(tmp)
            (ad / "receipt_publish" / "x.json").parent.mkdir(parents=True)
            (ad / "receipt_publish" / "x.json").write_text("{}")
            (ad / "resolved_sources.json").write_text("{}")
            strip_unpublished_receipts(ad)
            self.assertFalse((ad / "receipt_publish").exists())
            self.assertFalse((ad / "resolved_sources.json").is_file())


if __name__ == "__main__":
    unittest.main()