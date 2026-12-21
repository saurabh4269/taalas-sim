#!/usr/bin/env python3
"""Regression tests for post-synthesis OOC datapath verification."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_FREE,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
)
from fpga.p_storage.verify_ooc_datapath import (  # noqa: E402
    analyze_ooc_datapath,
    verify_netlist_file,
)


def _write_json(doc: dict) -> Path:
    f = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
    json.dump(doc, f)
    f.close()
    return Path(f.name)


def _pruned_weight_unit(extra_cells: dict | None = None) -> dict:
    """PR #63-style constant-folded weight_unit_p handshake and MAC outputs."""
    cells = {
        "gnd_ready": {"type": "GND", "connections": {"G": [10]}},
        "gnd_rsp": {"type": "GND", "connections": {"G": [11]}},
    }
    if extra_cells:
        cells.update(extra_cells)
    partial_bits = ["0"] * 32
    return {
        "ports": {
            "req_ready": {"direction": "output", "bits": [10]},
            "rsp_valid": {"direction": "output", "bits": [11]},
            "rsp_partial_op": {"direction": "output", "bits": partial_bits},
            "rsp_partial_ip": {"direction": "output", "bits": ["0", "0"]},
        },
        "cells": cells,
        "netnames": {},
    }


def _living_weight_unit(sig_base: int = 50) -> dict:
    cells = {}
    ports_sig: dict[str, list[int]] = {}
    pin = 100
    for idx, pname in enumerate(
        ("req_ready", "rsp_valid", "rsp_partial_op", "rsp_partial_ip")
    ):
        sig = sig_base + idx
        ports_sig[pname] = [sig]
        cells[f"drv_{pname}"] = {
            "type": "LUT6",
            "connections": {
                "O": [sig],
                "I0": [pin],
                "I1": [pin + 1],
                "I2": [pin + 2],
                "I3": [pin + 3],
                "I4": [pin + 4],
                "I5": [pin + 5],
            },
        }
        pin += 6
    return {
        "ports": {k: {"direction": "output", "bits": v} for k, v in ports_sig.items()},
        "cells": cells,
        "netnames": {},
    }


def _init_p_leaves() -> dict:
    cells = {}
    for group in range(8):
        for lane in range(8):
            cells[f"u_p{lane}_g{group}"] = {
                "type": "LUT6_2",
                "parameters": {"INIT": "64'h0123456789abcdef"},
            }
    return {
        "weight_init_p_read_p": {"cells": cells, "ports": {}, "netnames": {}},
    }


def _init_s_leaves(extra_logic_lut6: int = 0) -> dict:
    cells = {}
    for lane in range(8):
        for g in range(4):
            for plane in (0, 1):
                cells[f"u_s{lane}_g{g}_p{plane}"] = {
                    "type": "LUT6",
                    "parameters": {"INIT": "64'h0"},
                }
    for i in range(extra_logic_lut6):
        cells[f"logic_lut_{i}"] = {
            "type": "LUT6",
            "parameters": {"INIT": "64'hdeadbeefcafebabe"},
        }
    return {
        "weight_init_s_read_p": {"cells": cells, "ports": {}, "netnames": {}},
    }


class OocDatapathGateTests(unittest.TestCase):
    def test_rejects_pruned_logic_lutram_bram_free(self) -> None:
        styles = (
            (STYLE_LOGIC, {}),
            (STYLE_DIST, {}),
            (STYLE_BRAM, {"ram0": {"type": "RAMB18E1", "connections": {"ADDRARDADDR": ["0", "0", "0"]}}}),
            (STYLE_FREE, {}),
        )
        for style, extra in styles:
            doc = {
                "modules": {
                    "weight_unit_p": _pruned_weight_unit(extra),
                    "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
                }
            }
            path = _write_json(doc)
            try:
                with self.assertRaises(SystemExit):
                    verify_netlist_file(path, style=style, p=8)
            finally:
                path.unlink(missing_ok=True)

    def test_rejects_init_s_miscounted_leaves(self) -> None:
        # Only 32 named weight cells but 112 total LUT6 (PR #63 conflated totals with leaves).
        cells = {}
        for lane in range(8):
            for g in range(2):
                for plane in (0, 1):
                    cells[f"u_s{lane}_g{g}_p{plane}"] = {
                        "type": "LUT6",
                        "parameters": {"INIT": "64'h0"},
                    }
        for i in range(80):
            cells[f"logic_lut_{i}"] = {
                "type": "LUT6",
                "parameters": {"INIT": "64'hdeadbeefcafebabe"},
            }
        doc = {
            "modules": {
                "weight_init_s_read_p": {"cells": cells, "ports": {}, "netnames": {}},
                "weight_unit_p": _living_weight_unit(),
                "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
            }
        }
        path = _write_json(doc)
        try:
            report = analyze_ooc_datapath(doc, style=STYLE_INIT_S, p=8)
            self.assertFalse(report.ok)
            self.assertEqual(report.weight_init_leaves, 32)
            self.assertGreaterEqual(report.lut6_total, 32 + 80)
            self.assertTrue(any("weight_init_leaves" in e for e in report.errors))
        finally:
            path.unlink(missing_ok=True)

    def test_accepts_valid_init_p_and_init_s(self) -> None:
        for style, mod_extra in (
            (STYLE_INIT_P, _init_p_leaves()),
            (STYLE_INIT_S, _init_s_leaves()),
        ):
            doc = {
                "modules": {
                    **mod_extra,
                    "weight_unit_p": _living_weight_unit(),
                    "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
                }
            }
            path = _write_json(doc)
            try:
                report = verify_netlist_file(path, style=style, p=8)
                self.assertTrue(report.ok)
                self.assertEqual(report.weight_init_leaves, 64)
            finally:
                path.unlink(missing_ok=True)

    def test_rejects_bram_without_block_ram_primitives(self) -> None:
        doc = {
            "modules": {
                "weight_unit_p": _living_weight_unit(),
                "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
            }
        }
        path = _write_json(doc)
        try:
            report = analyze_ooc_datapath(doc, style=STYLE_BRAM, p=8)
            self.assertFalse(report.ok)
            self.assertTrue(any("RAMB18E1+RAMB36E1=0" in e for e in report.errors))
        finally:
            path.unlink(missing_ok=True)

    def test_rejects_dist_without_distributed_ram(self) -> None:
        doc = {
            "modules": {
                "weight_unit_p": _living_weight_unit(),
                "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
            }
        }
        path = _write_json(doc)
        try:
            report = analyze_ooc_datapath(doc, style=STYLE_DIST, p=8)
            self.assertFalse(report.ok)
            self.assertTrue(any("distributed-RAM primitives" in e for e in report.errors))
        finally:
            path.unlink(missing_ok=True)

    def test_accepts_bram_with_live_address_and_handshake(self) -> None:
        doc = {
            "modules": {
                "weight_unit_p": _living_weight_unit(),
                "ternary_mac_p": {"cells": {}, "ports": {}, "netnames": {}},
                "top": {
                    "cells": {
                        "u_ram": {
                            "type": "RAMB18E1",
                            "connections": {
                                "ADDRARDADDR": [200, 201, 202, 203],
                                "DOADO": [300],
                            },
                        }
                    },
                    "ports": {},
                    "netnames": {},
                },
            }
        }
        path = _write_json(doc)
        try:
            report = verify_netlist_file(path, style=STYLE_BRAM, p=8)
            self.assertTrue(report.ok)
        finally:
            path.unlink(missing_ok=True)


if __name__ == "__main__":
    unittest.main()