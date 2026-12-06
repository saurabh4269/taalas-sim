#!/usr/bin/env python3
"""Unit tests for fpga/box_queue/attribute.py (fixture netlists only)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BOX = ROOT / "fpga" / "box_queue"
sys.path.insert(0, str(BOX))

from attribute import attribute_design, classify, slice_site_key  # noqa: E402


def test_classify_rules() -> None:
    assert classify("u/u_core/u_div/lut0", "q16_div", "LUT4") == "divider"
    assert classify("u/u_core/u_w/mux0", "weight_rom", "MUXF7") == "selector"
    assert classify("u/u_core/u_w/u_000/romlut", "wmacro_000", "LUT6_2") == "rom"
    assert classify("u/u_uart/fd0", "uart_axis", "FDRE") == "uart"
    assert classify("u/u_core/kmem", "chip_core", "RAMB36E1") == "kv_cache"
    assert classify("u/u_core/alu", "chip_core", "LUT6") == "datapath"
    assert classify("u/ib", "chip_top_fpga_io", "IBUF") == "io_pad"


def test_mini_fixture() -> None:
    design = json.loads((BOX / "fixtures" / "mini_hier.json").read_text())
    rep = attribute_design(design, top="chip_top_fpga_io")
    b = rep["by_bucket"]
    assert b["divider"]["lut_cells"] == 1
    assert b["selector"]["muxf_cells"] == 1
    assert b["selector"]["lut_cells"] == 0
    assert b["rom"]["lut_cells"] == 1
    assert b["uart"]["ff_cells"] == 1
    assert b["kv_cache"]["bram_cells"] == 1
    assert b["datapath"]["lut_cells"] == 1
    assert b["divider"]["lut_cells"] == 1
    assert b["rom"]["unique_slice_half_sites"] == 1
    assert rep["totals"]["lut_cells"] == 3


def test_slice_site_key() -> None:
    cell = {"attributes": {"SITE": "SLICE_X1Y1", "BEL": "A6LUT"}}
    assert slice_site_key(cell) == "SLICE_X1Y1/A6LUT"
    cell2 = {"attributes": {"NEXTPNR_BEL": "SLICE_X2Y3/C5LUT"}}
    assert slice_site_key(cell2) == "SLICE_X2Y3/C"


def test_rom4_corner_top() -> None:
    design = {
        "modules": {
            "rom4_literal": {
                "cells": {
                    "u0": {"type": "LUT6_2"},
                    "u1": {"type": "LUT6_2"},
                }
            }
        }
    }
    rep = attribute_design(design)
    assert rep["top"] == "rom4_literal"
    assert rep["by_bucket"]["rom"]["lut_cells"] == 2


def main() -> None:
    test_classify_rules()
    test_mini_fixture()
    test_slice_site_key()
    test_rom4_corner_top()
    print("attribute checks passed")


if __name__ == "__main__":
    main()