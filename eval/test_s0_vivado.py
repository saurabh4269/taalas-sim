#!/usr/bin/env python3
"""Static tests for S0 manifest-driven Vivado flows (no Vivado execution)."""

from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
import sys

sys.path.insert(0, str(ROOT))
FIXTURES = ROOT / "fpga" / "vivado" / "fixtures"


class TestS0Vivado(unittest.TestCase):
    def test_e12_inventory_counts(self) -> None:
        from fpga.vivado.s0_manifest import E12_PRIMARY_ATTEMPTS, e12_inventory_counts

        inv = e12_inventory_counts()
        self.assertEqual(inv["e01_aligned_o5"], 120)
        self.assertEqual(inv["e01_shared_free"], 8)
        self.assertEqual(inv["e05a_larger_depth_o5"], 30)
        self.assertEqual(inv["e03_unaligned_o5"], 15)
        self.assertEqual(inv["integrated_o4"], 8)
        self.assertEqual(inv["integrated_candidate"], 1)
        self.assertEqual(inv["non_smoke_total"], 182)
        self.assertEqual(inv["primary_external_attempts_projected"], 569)
        self.assertEqual(E12_PRIMARY_ATTEMPTS, 182 * 3 + 3 + 20)

    def test_e22_e24_counts(self) -> None:
        from fpga.vivado.s0_manifest import iter_e22_configs, iter_e24_configs

        self.assertEqual(len(list(iter_e22_configs())), 48)
        self.assertEqual(len(list(iter_e24_configs())), 144)

    def test_primary_part_not_fbg676(self) -> None:
        from fpga.vivado.s0_filesets import PRIMARY_PART, WRONG_PART_FBG676, integrated_nexys_sources

        self.assertNotEqual(PRIMARY_PART, WRONG_PART_FBG676)
        fs = integrated_nexys_sources(rom_sv=FIXTURES / "weight_rom_lut_stub.sv")
        self.assertEqual(fs["part"], PRIMARY_PART)

    def test_integrated_excludes_behavioral_rom(self) -> None:
        from fpga.vivado.s0_filesets import integrated_nexys_sources

        fs = integrated_nexys_sources(rom_sv=FIXTURES / "weight_rom_lut_stub.sv")
        names = {Path(p).name for p in fs["sources_verilog"]}
        self.assertNotIn("weight_rom_mem.sv", names)
        self.assertIn("weight_rom_lut_stub.sv", names)

    def test_seal_blocks_holdout_before_release(self) -> None:
        from fpga.vivado.s0_filesets import integrated_nexys_sources
        from fpga.vivado.s0_manifest import _base_manifest, seal_allows_execution

        fs = integrated_nexys_sources(rom_sv=FIXTURES / "weight_rom_lut_stub.sv")
        m = _base_manifest(**fs, partition="holdout_tool", experiment_id="E12")
        self.assertFalse(
            seal_allows_execution(m, open_flow_sealed=False, tool_transfer_sealed=False)
        )
        self.assertTrue(
            seal_allows_execution(m, open_flow_sealed=True, tool_transfer_sealed=True)
        )

    def test_emit_tclvars_roundtrip(self) -> None:
        from fpga.vivado.s0_manifest import manifest_bringup_smoke

        man_path = FIXTURES / "manifest_bringup.json"
        man_path.parent.mkdir(parents=True, exist_ok=True)
        man_path.write_text(json.dumps(manifest_bringup_smoke(), indent=2) + "\n")
        out = FIXTURES / "_tclvars_test.tcl"
        subprocess.check_call(
            ["python3", str(ROOT / "fpga/vivado/emit_tclvars.py"), str(man_path), str(out)]
        )
        text = out.read_text()
        self.assertIn("xc7a200tsbg484-1", text)
        self.assertIn("nexys_bringup_board", text)
        self.assertIn("M_BITSTREAM_ALLOWED 0", text)

    def test_report_validator_missing_run(self) -> None:
        from fpga.vivado.validate_reports import ReportValidationError, validate_report_dir

        with self.assertRaises(ReportValidationError):
            validate_report_dir(FIXTURES / "reports_missing", run_state={"synth": {"progress": "50%", "status": "running"}})

    def test_wrong_checkpoint_fixture_detected(self) -> None:
        path = FIXTURES / "manifest_bad_logic_lut.json"
        self.assertTrue(path.is_file())
        from fpga.vivado.s0_manifest import load_manifest

        with self.assertRaises(ValueError):
            load_manifest(path)

    def test_golden_inventory_fixture(self) -> None:
        golden = json.loads((FIXTURES / "inventory_e12_projected.json").read_text())
        from fpga.vivado.s0_manifest import e12_inventory_counts

        self.assertEqual(golden["e12"]["non_smoke_total"], e12_inventory_counts()["non_smoke_total"])

    def test_manifest_ooc_free_storage(self) -> None:
        subprocess.check_call(
            [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--p", "8", "--styles", "lut", "free"]
        )
        from fpga.vivado.s0_manifest import manifest_p_storage_ooc

        man = manifest_p_storage_ooc("FREE", 8, image_id="FREE", partition="calibration")
        self.assertEqual(man["storage_realization"], "FREE")
        self.assertEqual(man["image_id"], "FREE")
        self.assertEqual(man["partition"], "calibration")


if __name__ == "__main__":
    unittest.main()