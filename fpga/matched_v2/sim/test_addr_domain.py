#!/usr/bin/env python3
"""ADDR_W vs DEPTH_WORDS: representable illegal index + non-power-of-two depth."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.codec import pack_lanes  # noqa: E402
from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: E402

CELL = ROOT / "runs" / "matched_v2" / "addr_test_cell"
DEPTH = 1000
ADDR_W = 10  # encodes 0..1023; last legal word 999; 1000 representable and illegal


def _word(i: int) -> int:
    # Eight base-three digits distinguish all 1000 addresses without code 11.
    return pack_lanes([(i // (3**lane)) % 3 for lane in range(8)])


def _prepare_cell() -> None:
    CELL.mkdir(parents=True, exist_ok=True)
    (CELL / "weight_words.hex").write_text(
        "".join(f"{_word(i):04X}\n" for i in range(DEPTH))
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

    def _run(self, commands: str, cwd: Path = CELL) -> list[list[str]]:
        out = subprocess.run(
            [str(self.exe)],
            cwd=cwd,
            input=f"RESET\n{commands}\nQUIT\n",
            text=True,
            capture_output=True,
            check=True,
            timeout=10,
        ).stdout
        return [line.split() for line in out.splitlines() if line.startswith(("RSP ", "STATE "))]

    def test_last_word_ok(self) -> None:
        for last in (0, 1):
            with self.subTest(last=last):
                (rsp,) = self._run(f"REQ 999 1 5 0 {last}\nPOLL 40")
                self.assertEqual(rsp[:5], ["RSP", "1", "1", "0", "0"])
                self.assertEqual(int(rsp[5], 16), _word(999))

    def test_representable_illegal_errors(self) -> None:
        rsp, recovery = self._run("REQ 1000 2 1 0 0\nPOLL 48\nREQ 999 3 5 0 1\nPOLL 40")
        self.assertEqual(rsp[:7], ["RSP", "1", "2", "1", "0", "0", "0"])
        self.assertEqual(recovery[:5], ["RSP", "1", "3", "0", "0"])
        self.assertEqual(int(recovery[5], 16), _word(999))

    def test_illegal_stored_code_latches_fatal(self) -> None:
        # Isolate the original failing word from the legal address fixture.
        with tempfile.TemporaryDirectory() as tmp:
            words = (CELL / "weight_words.hex").read_text().splitlines()
            words[999] = "0BB5"
            (Path(tmp) / "weight_words.hex").write_text("\n".join(words) + "\n")
            rsp, held, reset = self._run(
                "REQ 999 1 5 0 1\nPOLL 40\nTICK 1\nPEEK\nRESET\nPEEK", Path(tmp)
            )
        # A fatal notification, if present, must never look like a normal result.
        if rsp[1] == "1":
            self.assertEqual(rsp[:5], ["RSP", "1", "1", "1", "1"])
        else:
            self.assertEqual(rsp[:2], ["RSP", "0"])
        self.assertEqual(held, ["STATE", "0", "0", "0", "1"])
        self.assertEqual(reset, ["STATE", "1", "0", "0", "0"])

    def test_power_of_two_depth_not_assumed(self) -> None:
        self.assertNotEqual(DEPTH & (DEPTH - 1), 0)
        meta = json.loads((CELL / "cell_meta.json").read_text())
        self.assertEqual(meta["depth_words"], 1000)


if __name__ == "__main__":
    unittest.main()
