#!/usr/bin/env python3
"""Unit tests for content-independent BRAM INIT perm (no P&R)."""

from __future__ import annotations

import unittest

from fpga.matched_v2.reuse.bram_fasm_decode import _init_row_ybits_from_linear, _learn_subseq_perm
from fpga.matched_v2.reuse.bram_independent_perm import _perm_from_onehot_fasm_probes
from fpga.matched_v2.reuse.bram_prjxray_map import _fasm_init_keys, _zipped_y0_y1_bits
from fpga.matched_v2.reuse.ram_post_route import _yosys_unslice_init_params, yosys_bram_init_params_from_words


def _walking_one_pmap(tile: str) -> dict[str, str]:
    """Synthetic FASM: one hot per INIT half-bit (unique per row for greedy perm)."""
    pmap: dict[str, str] = {}
    prefix = tile + "."
    for half in (0, 1):
        for row in range(64):
            for parity in (False, True):
                kind = "INITP" if parity else "INIT"
                row_hex = f"{row:02X}"
                bits = ["0"] * 256
                bits[half * 128 + (row % 128)] = "1"
                lit = "".join(bits[::-1])
                y = half
                key = f"{prefix}RAMB18_Y{y}.{kind}_{row_hex}"
                pmap[key] = f"256'b{lit}"
    return pmap


class BramIndependentPermTests(unittest.TestCase):
    TILE = "BRAM_L_X10Y20"

    def test_onehot_probe_perm_matches_greedy_on_sample_keys(self) -> None:
        pmap = _walking_one_pmap(self.TILE)
        depth = 512
        p = 8
        words = [(i * 31 + 7) & 0xFFFF for i in range(depth)]
        linear = _yosys_unslice_init_params(yosys_bram_init_params_from_words(words, p=p))
        keys = _fasm_init_keys(pmap, self.TILE)
        for idx in (0,):
            key = f"INIT_{idx:02X}"
            y = _init_row_ybits_from_linear(linear, idx)
            spec = _perm_from_onehot_fasm_probes(
                pmap,
                keys,
                tile=self.TILE,
                key=key,
                depth_words=depth,
                read_width=18,
                store_width=16,
            )
            self.assertIsNotNone(spec, key)
            zipped = _zipped_y0_y1_bits(
                pmap, keys, init_row=int(spec["fasm_row"]), parity=False
            )
            seg = int(spec["seg_start"])
            f_seg = "".join(str(b) for b in zipped[seg : seg + 256][::-1])
            learned = _learn_subseq_perm(y, f_seg)
            self.assertIsNotNone(spec["perm"])
            if learned is not None:
                self.assertEqual(learned, spec["perm"], key)
            else:
                self.assertNotEqual(y, f_seg, msg="greedy failed on ambiguous parent INIT")

    def test_greedy_ambiguity_duplicate_bits(self) -> None:
        self.assertIsNone(_learn_subseq_perm("11", "10"))

if __name__ == "__main__":
    unittest.main()