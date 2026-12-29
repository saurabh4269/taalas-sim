#!/usr/bin/env python3
"""Parse Nexys fallback UART banner + RESULT lines (host-side; not board-measured)."""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
from pathlib import Path

try:
    import serial
except ImportError:
    serial = None  # type: ignore


RESULT_RE = re.compile(
    r"RESULT\s+pass=(?P<pass>[01])\s+cycles=(?P<cycles>\d+)\s+vec=(?P<vec>\d+)"
)
BANNER_RE = re.compile(r"^FCCM-FB\s+P=\d+\s+ST=\d+")


def read_lines_mock(path: Path) -> list[str]:
    return path.read_text().splitlines()


def read_lines_serial(port: str, baud: int, timeout_s: float) -> list[str]:
    if serial is None:
        raise SystemExit("pyserial required for live UART (pip install pyserial)")
    lines: list[str] = []
    deadline = time.monotonic() + timeout_s
    with serial.Serial(port, baud, timeout=0.25) as ser:
        buf = ""
        while time.monotonic() < deadline and len(lines) < 32:
            chunk = ser.read(256)
            if not chunk:
                continue
            buf += chunk.decode("utf-8", errors="replace")
            while "\n" in buf:
                line, buf = buf.split("\n", 1)
                lines.append(line.strip())
    return lines


def parse_report(lines: list[str]) -> dict:
    banner = next((ln for ln in lines if BANNER_RE.match(ln)), None)
    result_line = next((ln for ln in lines if ln.startswith("RESULT ")), None)
    if not result_line:
        return {
            "ok": False,
            "reason": "missing_RESULT_line",
            "banner": banner,
            "lines": lines,
            "board_measured": False,
        }
    m = RESULT_RE.match(result_line)
    if not m:
        return {
            "ok": False,
            "reason": "malformed_RESULT",
            "banner": banner,
            "lines": lines,
            "board_measured": False,
        }
    return {
        "ok": m.group("pass") == "1",
        "pass": m.group("pass") == "1",
        "cycles": int(m.group("cycles")),
        "vec": int(m.group("vec")),
        "banner": banner,
        "board_measured": serial is not None,
        "evidence": "measured_board" if serial is not None else "simulated_fixture",
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="Nexys fallback UART checker")
    ap.add_argument("--port", default="/dev/ttyUSB0")
    ap.add_argument("--baud", type=int, default=115200)
    ap.add_argument("--timeout", type=float, default=30.0)
    ap.add_argument("--mock-file", type=Path, help="newline-delimited UART capture for CI")
    args = ap.parse_args()
    if args.mock_file:
        lines = read_lines_mock(args.mock_file)
    else:
        lines = read_lines_serial(args.port, args.baud, args.timeout)
    report = parse_report(lines)
    print(json.dumps(report, indent=2))
    sys.exit(0 if report.get("ok") else 1)


if __name__ == "__main__":
    main()