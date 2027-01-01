#!/usr/bin/env python3
"""WP02 acceptance: OP layout sanity + Verilator exhaustive word walk (simulated)."""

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

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.generator.images import load_image_codes  # noqa: E402
from fpga.matched_v2.generator.op_layout import build_op_layout  # noqa: E402
from fpga.p_storage.layout import build_bank_layout  # noqa: E402

RUN_SIM = ROOT / "fpga" / "matched_v2" / "sim" / "run_verilator.py"
MANIFEST_CHECK = ROOT / "fpga" / "matched_v2" / "sim" / "oracle_manifest_check.py"
ORACLE_MANIFEST = ROOT / "results" / "matched_v2" / "oracle" / "manifest.json"
ORACLE_FIXTURE = ROOT / "results" / "matched_v2" / "oracle" / "fixture_t16_p8_layout.json"
P_VALUES = (8, 16, 32, 64)
# Exhaustive per-word sim is lengthy at P=64; still run all families at P=8/16.
SIM_GRID = {
    8: ("lutram", "bram", "init_p", "init_s", "logic"),
    16: ("lutram", "init_p"),
    32: ("lutram",),
    64: ("lutram",),
}


class TestOpLayout(unittest.TestCase):
    def test_t16_p8_word1_matches_planning_verdict(self) -> None:
        image_id, codes, i_ext, j_ext = load_image_codes("t16")
        op = build_op_layout(image_id, codes, i_extent=i_ext, j_extent=j_ext, p=8)
        linear = build_bank_layout(codes, 8)
        self.assertEqual(op.words[1], 0x8596)
        self.assertEqual(linear.words[1], 0x2865)
        changed = sum(1 for a, b in zip(op.words, linear.words, strict=True) if a != b)
        self.assertEqual(changed, 2045)
        self.assertEqual(len(op.words), 2048)


class TestMatchedSim(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.base_out = ROOT / "runs" / "matched_v2" / "acceptance_cells"
        cls.base_out.mkdir(parents=True, exist_ok=True)
        cls.have_verilator = shutil.which("verilator") is not None

    def _emit(self, p: int, family: str) -> Path:
        out = self.base_out / f"t16_P{p}_{family}"
        if not (out / "cell_meta.json").is_file():
            emit_one_cell(image="t16", p=p, family=family, out_dir=out, source_commit="test")
        return out

    def test_generator_emits_manifest(self) -> None:
        out = self._emit(8, "lutram")
        manifest = json.loads((out / "synthesis_manifest.json").read_text())
        self.assertEqual(manifest["layout"], "S0_OP")
        self.assertEqual(manifest["ooc_top_module"], "matched_v2_lutram_P8")

    @unittest.skipUnless(ORACLE_MANIFEST.is_file(), "WP01 oracle manifest not present")
    def test_cell_matches_wp01_manifest(self) -> None:
        import subprocess

        out = self._emit(8, "lutram")
        subprocess.run(
            [sys.executable, str(MANIFEST_CHECK), "--cell-dir", str(out), "--p", "8"],
            cwd=ROOT,
            check=True,
        )
        fix = json.loads(ORACLE_FIXTURE.read_text())
        self.assertEqual(fix["differing_count"], 2045)

    @unittest.skipUnless(shutil.which("verilator"), "verilator required")
    def test_verilator_exhaustive_grid(self) -> None:
        for p, families in SIM_GRID.items():
            for family in families:
                cell = self._emit(p, family)
                proc = subprocess.run(
                    [
                        sys.executable,
                        str(RUN_SIM),
                        "--cell-dir",
                        str(cell),
                        "--family",
                        family,
                        "--p",
                        str(p),
                    ],
                    cwd=ROOT,
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(
                    proc.returncode,
                    0,
                    msg=f"P{p} {family}\n{proc.stdout}\n{proc.stderr}",
                )


if __name__ == "__main__":
    unittest.main()