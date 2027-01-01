#!/usr/bin/env python3
import json
import unittest

from eval.geometry_reuse_v1_lib import prediction_key
from eval.matched_v2.prospective.protocol_amendment_disclosure import (
    pre_amendment_exploratory_keys,
)

ROOT = __import__("pathlib").Path(__file__).resolve().parents[1]


class ScorerExploratoryTests(unittest.TestCase):
    def test_p8_bram_s7_in_051500_exploratory_registry(self) -> None:
        keys, reg = pre_amendment_exploratory_keys()
        key = prediction_key(p=8, style="bram", seed=7)
        self.assertIn(key, keys)
        self.assertEqual(len(reg), 1)
        self.assertEqual(reg[0]["read_parallelism_p"], 8)


if __name__ == "__main__":
    unittest.main()