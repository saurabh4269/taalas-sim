#!/usr/bin/env python3
"""ADDR_W vs DEPTH_WORDS: representable illegal index + non-power-of-two depth."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: E402

CELL = ROOT / "runs" / "matched_v2" / "addr_test_cell"
DEPTH = 1000
ADDR_W = 10  # encodes 0..1023; last legal word 999; 1000 representable and illegal


def _legal_packed_word(index: int, *, lanes: int = 8) -> int:
    """Packed word with only ternary codes 00/01/10 (no 11) per lane."""
    w = 0
    codes = (0b00, 0b01, 0b10)
    for k in range(lanes):
        w |= codes[(index + k) % 3] << (2 * k)
    return w


def _prepare_cell() -> None:
    CELL.mkdir(parents=True, exist_ok=True)
    words = [_legal_packed_word(i) for i in range(DEPTH)]
    hexw = 4
    (CELL / "weight_words.hex").write_text(
        "\n".join(f"{w:0{hexw}X}" for w in words) + "\n"
    )
    meta = {
        "p": 8,
        "n_trits": DEPTH * 8,
        "depth_words": DEPTH,
        "addr_w": ADDR_W,
    }
    (CELL / "cell_meta.json").write_text(json.dumps(meta) + "\n")


@unittest.skipUnless(shutil.which("verilator"), "verilator required")
class TestAddrDomain(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        _prepare_cell()
        cls.exe = build_cosim(
            cell_dir=CELL, family="lutram", p=8, addr_w=ADDR_W, depth_words=DEPTH
        )

    def _cmd(self, line: str) -> list[str]:
        proc = subprocess.Popen(
            [str(self.exe)],
            cwd=CELL,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            text=True,
            bufsize=1,
        )
        assert proc.stdin and proc.stdout
        for ln in [line, "QUIT\n"]:
            proc.stdin.write(ln if ln.endswith("\n") else ln + "\n")
            proc.stdin.flush()
        out = proc.stdout.read().splitlines()
        proc.wait(timeout=10)
        return out[-2].split() if len(out) >= 2 else []

    def test_last_word_ok(self) -> None:
        subprocess.run(
            [str(self.exe)],
            cwd=CELL,
            input="RESET\nREQ 999 1 5 0 0\nPOLL 40\nQUIT\n",
            text=True,
            capture_output=True,
            check=False,
        )
        lines = subprocess.run(
            [str(self.exe)],
            cwd=CELL,
            input="RESET\nREQ 999 1 5 0 1\nPOLL 40\nQUIT\n",
            text=True,
            capture_output=True,
        ).stdout.splitlines()
        rsp = [ln for ln in lines if ln.startswith("RSP")][-1].split()
        self.assertEqual(rsp[1], "1")
        self.assertEqual(rsp[3], "0")

    def test_representable_illegal_errors(self) -> None:
        lines = subprocess.run(
            [str(self.exe)],
            cwd=CELL,
            input="RESET\nREQ 1000 2 1 0 0\nPOLL 48\nQUIT\n",
            text=True,
            capture_output=True,
        ).stdout.splitlines()
        rsp = [ln for ln in lines if ln.startswith("RSP")][-1].split()
        self.assertEqual(rsp[1], "1")
        self.assertEqual(rsp[3], "1", msg="illegal index must assert rsp_error")

    def test_power_of_two_depth_not_assumed(self) -> None:
        self.assertNotEqual(DEPTH & (DEPTH - 1), 0)
        meta = json.loads((CELL / "cell_meta.json").read_text())
        self.assertEqual(meta["depth_words"], 1000)


if __name__ == "__main__":
    unittest.main()