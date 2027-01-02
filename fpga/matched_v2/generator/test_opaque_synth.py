#!/usr/bin/env python3
"""Opaque synth profile: cross-image post-synth fingerprints match at P8."""

from __future__ import annotations

import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.reuse.structural import CROSS_IMAGE_EXCLUDE_CELLS, fingerprints_match

IMAGES = ("t16", "b2q", "rearranged_synthetic")
FAMILIES = ("init_p", "lutram", "bram")
P = 8


def _yosys_netlist(gen_dir: Path) -> Path:
    ys = gen_dir / "synth.ys"
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.write_synth_ys",
            "--manifest",
            str(gen_dir / "synthesis_manifest.json"),
            "--out",
            str(ys),
        ],
        check=True,
        cwd=str(ROOT),
    )
    out = gen_dir / "netlist.json"
    subprocess.run(["yosys", "-q", "-s", str(ys)], cwd=str(gen_dir), check=True)
    return out


@unittest.skipUnless(
    subprocess.run(["which", "yosys"], capture_output=True).returncode == 0,
    "yosys not installed",
)
class OpaqueSynthFingerprintTests(unittest.TestCase):
    def test_opaque_fingerprints_match_t16_b2q_rearranged(self) -> None:
        base: Path | None = None
        for family in FAMILIES:
            for image in IMAGES:
                gen = Path(f"/tmp/test_opaque_{family}_{image}")
                gen.mkdir(parents=True, exist_ok=True)
                emit_one_cell(
                    image=image,
                    p=P,
                    family=family,
                    out_dir=gen,
                    source_commit="test",
                    synth_profile="opaque",
                )
                nl = _yosys_netlist(gen)
                if image == "t16":
                    base = nl
                    continue
                self.assertIsNotNone(base)
                match, _, _ = fingerprints_match(base, nl, exclude_cells=CROSS_IMAGE_EXCLUDE_CELLS)
                self.assertTrue(match, f"{family} {image} opaque fingerprint mismatch")


if __name__ == "__main__":
    unittest.main()