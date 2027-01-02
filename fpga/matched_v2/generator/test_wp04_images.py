#!/usr/bin/env python3
"""Digest gates for WP04 rearranged synthetic and B2Q study images."""

from __future__ import annotations

import unittest

from eval.matched_v2.oracle.digests import scheduled_op_code_stream_sha256
from fpga.matched_v2.generator.images import B2Q_IMAGE_ID, build_rearranged_op_layout, load_image_codes
from fpga.matched_v2.generator.op_layout import build_op_layout, digest_scheduled_op_stream_canonical


class Wp04ImageTests(unittest.TestCase):
    def test_rearranged_p8_scheduled_op_digest(self) -> None:
        layout = build_rearranged_op_layout(8)
        d = digest_scheduled_op_stream_canonical(layout.op_stream)
        self.assertEqual(d, "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c")
        _, codes, ie, je = load_image_codes("t16", p=8)
        t16_layout = build_op_layout("T16", codes, i_extent=ie, j_extent=je, p=8)
        changed = sum(a != b for a, b in zip(layout.op_stream, t16_layout.op_stream))
        self.assertEqual(changed, 10515)

    def test_b2q_p8_scheduled_op_digest(self) -> None:
        _, codes, ie, je = load_image_codes("b2q", p=8)
        layout = build_op_layout(B2Q_IMAGE_ID, codes, i_extent=ie, j_extent=je, p=8)
        d = scheduled_op_code_stream_sha256(list(layout.op_stream))
        self.assertTrue(d.startswith("a2423158"))


if __name__ == "__main__":
    unittest.main()