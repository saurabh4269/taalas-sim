#!/usr/bin/env python3
"""Static Nexys Video constraint checks (simulated / file inspection)."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
XDC = ROOT / "fpga" / "constraints" / "nexys_video.xdc"


def test_nexys_pins() -> None:
    text = XDC.read_text()
    assert 'PACKAGE_PIN R4 [get_ports board_clk]' in text
    assert 'PACKAGE_PIN G4 [get_ports cpu_resetn]' in text
    assert 'PACKAGE_PIN V18 [get_ports uart_rx]' in text
    assert 'PACKAGE_PIN AA19 [get_ports uart_tx]' in text
    assert "create_clock -period 10.000" in text


def test_uartDivisors_documented() -> None:
    shell = (ROOT / "fpga" / "rtl" / "nexys_clk_shell.sv").read_text()
    assert "217" in shell and "174" in shell and "109" in shell
    assert "SIM_HALF_DIV_B25" in shell and "SIM_HALF_DIV_B25   = 2" in shell


def main() -> None:
    test_nexys_pins()
    test_uartDivisors_documented()
    print("nexys constraints ok")


if __name__ == "__main__":
    main()