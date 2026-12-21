#!/usr/bin/env python3
"""Regression tests for OOC P-storage Yosys script generation."""

from __future__ import annotations

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    ooc_verilator_defines,
)
from fpga.p_storage.write_synth_ys import _xilinx_lib_read_verilog  # noqa: E402


class WriteSynthYsTests(unittest.TestCase):
    def test_init_p_script_uses_map_luts_and_xilinx_libs(self) -> None:
        from fpga.p_storage.write_synth_ys import main as write_main
        import argparse

        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "synth.ys"
            argv = [
                "write_synth_ys.py",
                "--style",
                STYLE_INIT_P,
                "--p",
                "8",
                "--out",
                str(out),
                "--read-cmd",
                "read_slang",
                "--slang-top",
                "--top p_storage_init_p_P8",
                "--top",
                "p_storage_init_p_P8",
            ]
            old = sys.argv
            try:
                sys.argv = argv
                write_main()
            finally:
                sys.argv = old
            text = out.read_text()
            self.assertIn("begin:map_luts", text)
            self.assertIn("abc -lut 6", text)
            self.assertNotIn("-flatten", text)
            self.assertIn("read_verilog -sv", text)
            self.assertIn("WEIGHT_STORAGE_YOSYS_PRIM", text)
            self.assertIn("WEIGHT_STORAGE_YOSYS_OOC", text)
            self.assertIn("read_verilog -sv", text)
            self.assertNotIn("read_slang", text)
            self.assertIn("WEIGHT_STORAGE_USE_GEN_LUT", text)
            self.assertIn("weight_lut_read_P8.sv", text)
            lib = _xilinx_lib_read_verilog()
            self.assertIn("cells_sim", lib)
            self.assertIn("cells_xtra", lib)

    def test_init_s_defines_include_use_gen_init_s(self) -> None:
        defs = ooc_verilator_defines(STYLE_INIT_S)
        self.assertIn("-DWEIGHT_STORAGE_USE_GEN_INIT_S", defs)
        from fpga.p_storage.write_synth_ys import _synth_defines

        self.assertIn("-DWEIGHT_STORAGE_YOSYS_PRIM", _synth_defines(STYLE_INIT_S))

    def test_bram_script_protects_ramb_from_abc(self) -> None:
        from fpga.p_storage.write_synth_ys import main as write_main

        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "synth.ys"
            argv = [
                "write_synth_ys.py",
                "--style",
                STYLE_BRAM,
                "--p",
                "8",
                "--out",
                str(out),
                "--read-cmd",
                "read_verilog -sv",
                "--top",
                "p_storage_bram_P8",
            ]
            old = sys.argv
            try:
                sys.argv = argv
                write_main()
            finally:
                sys.argv = old
            text = out.read_text()
            self.assertIn("RAMB18E1", text)
            self.assertIn("RAMB36E1", text)
            self.assertIn("%n", text)

    def test_dist_script_protects_lutram_from_abc(self) -> None:
        from fpga.p_storage.write_synth_ys import main as write_main

        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "synth.ys"
            argv = [
                "write_synth_ys.py",
                "--style",
                STYLE_DIST,
                "--p",
                "8",
                "--out",
                str(out),
                "--read-cmd",
                "read_verilog -sv",
                "--top",
                "p_storage_dist_P8",
            ]
            old = sys.argv
            try:
                sys.argv = argv
                write_main()
            finally:
                sys.argv = old
            text = out.read_text()
            self.assertIn("RAM32M", text)
            self.assertIn("RAM64X1D", text)

    def test_logic_uses_map_luts_not_flatten_abc9(self) -> None:
        from fpga.p_storage.write_synth_ys import main as write_main

        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "synth.ys"
            argv = [
                "write_synth_ys.py",
                "--style",
                STYLE_LOGIC,
                "--p",
                "8",
                "--out",
                str(out),
                "--read-cmd",
                "read_verilog -sv",
                "--top",
                "p_storage_logic_inferred_P8",
            ]
            old = sys.argv
            try:
                sys.argv = argv
                write_main()
            finally:
                sys.argv = old
            text = out.read_text()
            self.assertIn("begin:map_luts", text)
            self.assertIn("abc -lut 6", text)
            self.assertNotIn("-abc9", text)
            self.assertNotIn("-flatten", text)


class InitDecodePStorageTests(unittest.TestCase):
    def test_flat_trits_from_fixture(self) -> None:
        import json
        from fpga.init_decode import flat_trits_from_p_storage_netlist

        rom_init = 0x0123456789ABCDEF
        doc = {
            "modules": {
                "weight_init_p_read_p": {
                    "cells": {
                        "u_p0_g0": {
                            "type": "LUT6_2",
                            "parameters": {"INIT": f"64'h{rom_init:016x}"},
                        }
                    }
                }
            }
        }
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
            json.dump(doc, f)
            path = Path(f.name)
        try:
            flat = flat_trits_from_p_storage_netlist(path, "init_p", p=1, n_trits=32)
        finally:
            path.unlink(missing_ok=True)
        self.assertEqual(len(flat), 32)
        self.assertEqual(flat[0], 3)  # both O5/O6 bits set in fixture INIT


if __name__ == "__main__":
    unittest.main()