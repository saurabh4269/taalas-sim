#!/usr/bin/env python3
"""Unit tests for geometry_reuse_v1 preregistration and scoring (synthetic receipts)."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from eval.geometry_reuse_v1_lib import (
    IMPLEMENTATION_ATTEMPT,
    REFERENCE_ATTEMPT,
    ROOT,
    build_predictions,
    holdout_receipt_path,
    packed_triplet,
)
from eval.score_geometry_reuse_v1 import build_prereg_document, score_holdout


def _synth_receipt(*, lutx: int, ffx: int, bram: float) -> dict:
    return {
        "image_id": "B2Q",
        "route_completed": True,
        "routing": {"completed": True},
        "resources": {
            "datapath_gate_ok": True,
            "wire_overuse": 0,
            "slice_lutx": lutx,
            "ff": ffx,
            "ramb36_equiv": bram,
            "routed_physical_bels": {
                "slice_lutx": lutx,
                "slice_ffx": ffx,
                "ramb36e1": bram,
            },
        },
    }


class GeometryReuseV1Tests(unittest.TestCase):
    def test_build_predictions_has_seed7_p8_bram(self) -> None:
        preds = build_predictions(ROOT)
        keys = {r["key"]: r for r in preds["prediction_rows"]}
        row = keys["P8|bram|s7"]
        self.assertEqual(row["reference_resolution"], "direct_receipt")
        self.assertIn("predicted", row)
        self.assertEqual(row["predicted"]["slice_lutx"], 1114)

    def test_packed_triplet_from_receipt(self) -> None:
        path = ROOT / "results/p_storage_P8_bram_s7_t16_clean_v1.json"
        doc = json.loads(path.read_text())
        trip = packed_triplet(doc)
        self.assertIsNotNone(trip)
        self.assertEqual(trip[0], 1114)

    def test_score_synthetic_pass_non_logic(self) -> None:
        prereg = build_prereg_document(ROOT)
        pred_row = next(
            r
            for r in prereg["predictions"]["prediction_rows"]
            if r["key"] == "P8|bram|s7"
        )
        pred = pred_row["predicted"]
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "preregistered").mkdir()
            (root / "sealed/geometry_reuse_v1/seed7").mkdir(parents=True)
            prereg_path = root / "preregistered/geometry_reuse_v1.json"
            prereg_path.write_text(json.dumps(prereg))
            dest = holdout_receipt_path(root, p=8, style="bram", seed=7)
            dest.write_text(
                json.dumps(
                    _synth_receipt(
                        lutx=int(pred["slice_lutx"]),
                        ffx=int(pred["slice_ffx"]),
                        bram=float(pred["ramb36_equiv"]),
                    )
                )
            )
            # point scoring at copied prereg only; holdout paths under tmp
            import eval.geometry_reuse_v1_lib as lib
            import eval.score_geometry_reuse_v1 as score_mod

            old_root = lib.ROOT
            lib.ROOT = root
            score_mod.ROOT = root
            try:
                pr = json.loads(prereg_path.read_text())
                out = score_holdout(root, pr)
                bram_row = next(
                    o for o in out["outcomes"] if o["key"] == "P8|bram|s7"
                )
                self.assertEqual(bram_row["status"], "pass")
            finally:
                lib.ROOT = old_root
                score_mod.ROOT = old_root


if __name__ == "__main__":
    unittest.main()