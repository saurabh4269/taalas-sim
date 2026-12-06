#!/usr/bin/env python3
"""Storage model geometry and LUT-vs-BRAM dominance analysis."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.storage_model import (  # noqa: E402
    FULL_MODEL_TRITS,
    MACRO_TRITS,
    P_SWEEP_BOX,
    TRITS_PER_LUT6_2_ROW,
    analyze_lut_vs_bram,
    bram_sdp_ramb36_equiv,
    build_document,
    lut6_2_leaf_positions,
    predict,
    write_json,
)


def test_lut_leaf_positions() -> None:
    assert lut6_2_leaf_positions(FULL_MODEL_TRITS) == FULL_MODEL_TRITS // TRITS_PER_LUT6_2_ROW
    assert lut6_2_leaf_positions(MACRO_TRITS) == 64


def test_macro_review_anchors() -> None:
    p1_lut = predict("lut_init", 1, n_trits=MACRO_TRITS)
    p1_bram = predict("bram", 1, n_trits=MACRO_TRITS)
    p64_lut = predict("lut_init", 64, n_trits=MACRO_TRITS)
    p64_bram = predict("bram", 64, n_trits=MACRO_TRITS)
    assert p1_lut["lut_sites"] == 72
    assert p1_lut["lut_storage_sites"] == 64
    assert p1_lut["lut_read_sites"] == 0
    assert p1_lut["muxf7_8_read_equiv_projected"] == 126
    assert p1_bram["lut_sites"] == 12
    assert p1_bram["ramb36_equiv"] >= 1.0
    assert p64_lut["lut_sites"] == 840
    assert p64_bram["lut_sites"] == 24
    assert p64_bram["ramb36_equiv"] >= 2.0


def test_p64_bram_needs_two_ramb36() -> None:
    eq = bram_sdp_ramb36_equiv(MACRO_TRITS, 64)
    assert eq >= 2.0


def test_macro_not_reported_as_crossover_at_p1() -> None:
    macro = analyze_lut_vs_bram(MACRO_TRITS, P_SWEEP_BOX)
    assert macro["first_sign_change_lut_minus_bram"] is None
    assert 1 in macro["dominance_bram_lut_sites_lower"]
    assert 1 not in macro.get("dominance_lut_init_lut_sites_lower", [])


def test_labels_projected() -> None:
    doc = build_document()
    assert doc["label"] == "projected"
    assert "crossover_lut_vs_bram_p" not in doc
    assert all(r["label"] == "projected" for r in doc["predictions"])


def test_write_json_temp() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "storage_model.json"
        write_json(out)
        on_disk = json.loads(out.read_text())
        assert "first_sign_change_lut_minus_bram" in on_disk["lut_vs_bram_lut_sites"]
        assert "macro_tile_lut_vs_bram" in on_disk


def main() -> None:
    test_lut_leaf_positions()
    test_macro_review_anchors()
    test_p64_bram_needs_two_ramb36()
    test_macro_not_reported_as_crossover_at_p1()
    test_labels_projected()
    test_write_json_temp()
    print("storage_model checks passed")


if __name__ == "__main__":
    main()