#!/usr/bin/env python3
"""Static + golden checks for Nexys fallback board evidence (simulated)."""

from __future__ import annotations

import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))


class NexysFallbackTests(unittest.TestCase):
    def test_constraints_pins(self) -> None:
        xdc = (ROOT / "fpga/constraints/nexys_fallback.xdc").read_text()
        for needle in (
            "PACKAGE_PIN R4 [get_ports board_clk]",
            "PACKAGE_PIN G4 [get_ports cpu_resetn]",
            "PACKAGE_PIN V18 [get_ports uart_rx]",
            "PACKAGE_PIN AA19 [get_ports uart_tx]",
            "PACKAGE_PIN T14 [get_ports {status_led[0]}]",
            "create_clock -period 10.000",
            "create_clock -period 40.000",
        ):
            self.assertIn(needle, xdc)

    def test_program_script_volatile_only(self) -> None:
        sh = (ROOT / "fpga/host/nexys_fallback_program.sh").read_text()
        self.assertIn("openFPGALoader -b nexysVideo -m", sh)
        self.assertNotRegex(sh, r"openFPGALoader[^\n]*\s-f\b")

    def test_cloud_install_wrapper(self) -> None:
        sh = (ROOT / "fpga/cloud_nexys_toolchain_install.sh").read_text()
        self.assertIn("68a64b2137d6229599ae149f43c8dfa43235cd26", sh)
        self.assertIn("restore_box_toolchain.sh", sh)

    def test_cloud_nexys_prepare_and_flow(self) -> None:
        prep = (ROOT / "fpga/cloud_nexys_prepare.sh").read_text()
        flow = (ROOT / "fpga/cloud_nexys_full_flow.sh").read_text()
        verify = (ROOT / "fpga/cloud_nexys_verify_weights.sh").read_text()
        self.assertIn("compile/compile_tiny.py", prep)
        self.assertIn("sudo -n apt-get update", prep)
        self.assertIn("python3-venv", prep)
        self.assertIn("ensure_venv", prep)
        self.assertIn("964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b", verify)
        self.assertIn("83fe78f07fc4f5a32d93094580d0002a8ccd17a4697bc48f770f925e1810beaa", prep)
        self.assertIn("cloud_nexys_prepare.sh", flow)
        self.assertIn("cloud_nexys_verify_weights.sh", flow)
        self.assertNotRegex(flow, r'\bsh\s+"?\$ROOT/fpga/cloud_nexys_stop_check')
        self.assertNotRegex(flow, r'\bsh\s+"?\$ROOT/fpga/nexys_synth')
        self.assertIn("NEXYS_IMPL_SEED", flow)
        self.assertIn("--threads", flow)

    def test_fullchip_seed_run_script(self) -> None:
        sh = (ROOT / "fpga/cloud_nexys_fullchip_seed_run.sh").read_text()
        self.assertIn("write_nexys_fullchip_cloudvm_receipt.py", sh)
        seed_script = ROOT / "fpga/write_nexys_fullchip_cloudvm_receipt.py"
        self.assertTrue(seed_script.is_file())

    def test_golden_json(self) -> None:
        path = ROOT / "fpga/test_vectors/nexys_fallback_golden.json"
        if not path.is_file():
            subprocess.run(
                [sys.executable, str(ROOT / "fpga/nexys_fallback/gen_golden.py"), "--image", "t16", "--p", "16"],
                check=True,
                cwd=ROOT,
            )
        payload = json.loads(path.read_text())
        self.assertEqual(payload["image_id"], "T16")
        self.assertEqual(payload["p"], 16)
        self.assertGreaterEqual(len(payload["vectors"]), 8)

    def test_uart_checker_mock(self) -> None:
        fixture = ROOT / "fpga/test_vectors/nexys_fallback_uart_mock.txt"
        fixture.write_text(
            "FCCM-FB BID=fb160002\nRESULT pass=1 cycles=12345 vec=32\n"
        )
        out = subprocess.run(
            [
                sys.executable,
                str(ROOT / "fpga/host/nexys_fallback_uart_check.py"),
                "--mock-file",
                str(fixture),
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(out.returncode, 0, out.stderr)
        report = json.loads(out.stdout)
        self.assertTrue(report["ok"])
        self.assertEqual(report["cycles"], 12345)

    def test_write_synth_ys(self) -> None:
        out = ROOT / "runs/fpga/nexys_fallback/_test/synth.ys"
        subprocess.run(
            [
                sys.executable,
                str(ROOT / "fpga/nexys_fallback/write_synth_ys.py"),
                "--storage",
                "bram",
                "--p",
                "16",
                "--out",
                str(out),
            ],
            check=True,
            cwd=ROOT,
        )
        text = out.read_text()
        self.assertIn("nexys_fallback_core", text)
        self.assertIn("weight_unit_p.sv", text)
        self.assertIn("hierarchy -check -top", text)
        self.assertIn("synth_xilinx -top", text)


if __name__ == "__main__":
    unittest.main()