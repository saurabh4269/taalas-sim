#!/usr/bin/env python3
"""Smoke test for pack factorial analysis (synthetic receipts)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "fpga" / "box_queue"))

from analyze_pack_factorial import analyze  # noqa: E402


def main() -> None:
    receipts = {
        "seq_vcc": {"pack_util": {"slice_lutx_used": 100}},
        "seq_literal": {"pack_util": {"slice_lutx_used": 90}},
        "combo_vcc": {"pack_util": {"slice_lutx_used": 281}},
        "combo_literal": {"pack_util": {"slice_lutx_used": 130}},
        "rom_vcc": {"pack_util": {"slice_lutx_used": 50}},
        "weightless_seq": {"pack_util": {"slice_lutx_used": 10}},
    }
    doc = analyze(receipts)
    row = doc["effects"][0]
    assert row["metric"] == "slice_lutx_used"
    assert row["interaction_vcc_minus_literal_of_seq_minus_combo"] == -141.0
    assert row["control_rom_vcc"] == 50
    print("pack-factorial analysis checks passed")


if __name__ == "__main__":
    main()