#!/usr/bin/env python3
"""CI: host UART mock-test against frozen goldens (exact int32 logits)."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    py = ROOT / ".venv" / "bin" / "python"
    if not py.is_file():
        py = Path(sys.executable)
    harness = ROOT / "runs" / "fpga" / "chip_obj" / "chip_sim"
    if not harness.is_file():
        sys.path.insert(0, str(ROOT))
        from fpga.test_chip import build

        build()
    r = subprocess.run(
        [str(py), str(ROOT / "fpga" / "host" / "chip_uart_host.py"), "mock-test", "--repeats", "3"],
        cwd=ROOT,
    )
    if r.returncode != 0:
        raise SystemExit(r.returncode)
    print("host uart mock ok")


if __name__ == "__main__":
    main()