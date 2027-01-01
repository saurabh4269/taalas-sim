#!/usr/bin/env python3
"""OOC top TAG_W must match matched_weight_unit_p default (16)."""

from __future__ import annotations

import re
import unittest
from pathlib import Path

from fpga.matched_v2.generator.emit_ooc import emit_ooc_top_sv

RTL = Path(__file__).resolve().parents[1] / "rtl/matched_weight_unit.sv"


class EmitOocTagWTests(unittest.TestCase):
    def test_tagw_param_and_hookup(self) -> None:
        src = emit_ooc_top_sv(family="lutram", p=8, depth_words=2048, addr_w=11, n_trits=16384)
        self.assertIn("localparam int TAG_W = 16", src)
        self.assertIn(".TAG_W(TAG_W)", src)
        self.assertNotIn("req_tag[6:0]", src)
        self.assertIn("req_tag[TAG_W-2:0]", src)
        m = re.search(r"parameter int TAG_W = (\d+)", RTL.read_text())
        self.assertIsNotNone(m)
        self.assertEqual(m.group(1), "16")

    def test_dynready_keeps_tagw(self) -> None:
        src = emit_ooc_top_sv(
            family="logic",
            p=8,
            depth_words=2048,
            addr_w=11,
            n_trits=16384,
            dynamic_rsp_ready=True,
        )
        self.assertIn("assign rsp_ready = req_ready & ~fatal_error", src)
        self.assertIn(".TAG_W(TAG_W)", src)


if __name__ == "__main__":
    unittest.main()