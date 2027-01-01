#!/usr/bin/env python3
"""Full matched_v2 matrix: 5 families x P x {T16,PR16} (simulated)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.continuous_req_stress import run_one as run_continuous_stress  # noqa: E402
from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: E402

SIM_DIR = ROOT / "fpga" / "matched_v2" / "sim"
RUN_VERILATOR = SIM_DIR / "run_verilator.py"
ORACLE_COSIM = SIM_DIR / "oracle_cosim.py"
MATRIX_ROOT = ROOT / "runs" / "matched_v2" / "matrix"

FAMILIES = ("lutram", "bram", "init_p", "init_s", "logic")
P_VALUES = (8, 16, 32, 64)
IMAGES = ("t16", "pr16")
STRESS_SEEDS = (41, 7, 99)
# Prototype decision campaigns: export WP02_MATRIX_SHA=bfaa8c9… so stress uses the worktree RTL.
WP02_MATRIX_SHA = os.environ.get("WP02_MATRIX_SHA", "HEAD")

ORACLE_OK = (ROOT / "eval" / "matched_v2" / "oracle" / "scoreboard.py").is_file()


def _cell(image: str, p: int, family: str) -> Path:
    d = MATRIX_ROOT / f"{image}_P{p}_{family}"
    if not (d / "cell_meta.json").is_file():
        emit_one_cell(image=image, p=p, family=family, out_dir=d, source_commit="matrix")
    return d


@unittest.skipUnless(shutil.which("verilator"), "verilator required")
@unittest.skipUnless(ORACLE_OK, "WP01 eval/matched_v2/oracle required")
class TestFullMatrix(unittest.TestCase):
    results_path = MATRIX_ROOT / "sim_matrix_results.json"

    @classmethod
    def setUpClass(cls) -> None:
        MATRIX_ROOT.mkdir(parents=True, exist_ok=True)
        cls.rows: list[dict] = []
        if cls.results_path.is_file():
            cls.rows = json.loads(cls.results_path.read_text())

    def tearDown(self) -> None:
        self.__class__.results_path.write_text(json.dumps(self.__class__.rows, indent=2) + "\n")

    @classmethod
    def tearDownClass(cls) -> None:
        cls.results_path.write_text(json.dumps(cls.rows, indent=2) + "\n")

    def _row_fresh(self, row: dict) -> bool:
        lats = row.get("latency_cycles") or {}
        lat_vals = {int(v) for v in lats.values()} if isinstance(lats, dict) else set()
        return (
            row.get("stall_qualification") == "pass"
            and row.get("rtl_rsp_handshake") == "v2"
            and row.get("continuous_req_stress") == "pass"
            and lat_vals == {6}
        )

    def _run_one(self, image: str, p: int, family: str) -> None:
        for row in self.__class__.rows:
            if row.get("image") == image and row.get("p") == p and row.get("family") == family:
                if self._row_fresh(row):
                    return
                break
        cell = _cell(image, p, family)
        ex = subprocess.run(
            [
                sys.executable,
                str(RUN_VERILATOR),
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
        self.assertEqual(ex.returncode, 0, msg=ex.stderr[-2000:])

        exe = build_cosim(cell_dir=cell, family=family, p=p)
        sc = subprocess.run(
            [
                sys.executable,
                str(ORACLE_COSIM),
                "--exe",
                str(exe),
                "--cell-dir",
                str(cell),
                "--image",
                image,
                "--p",
                str(p),
                "--exhaustive",
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=1800,
        )
        self.assertEqual(sc.returncode, 0, msg=sc.stdout + sc.stderr)

        stall = subprocess.run(
            [
                sys.executable,
                str(ORACLE_COSIM),
                "--exe",
                str(exe),
                "--cell-dir",
                str(cell),
                "--image",
                image,
                "--p",
                str(p),
                "--stall-suite",
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=600,
        )
        self.assertEqual(stall.returncode, 0, msg=stall.stdout + stall.stderr)

        lat = subprocess.run(
            [
                sys.executable,
                str(ORACLE_COSIM),
                "--exe",
                str(exe),
                "--cell-dir",
                str(cell),
                "--image",
                image,
                "--p",
                str(p),
                "--latency-only",
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
        )
        lats = json.loads(lat.stdout)
        latency_set = set(lats.values())
        self.assertEqual(
            len(latency_set),
            1,
            msg=f"unequal latency across probe words: {lats}",
        )

        for seed in STRESS_SEEDS:
            st = run_continuous_stress(
                image=image, p=p, family=family, seed=seed, wp02_sha=WP02_MATRIX_SHA
            )
            self.assertTrue(
                st.passed,
                msg=(
                    f"continuous_req_stress seed={seed} "
                    f"errors={st.errors} lost={st.lost_rsp_pulse}"
                ),
            )

        self.assertEqual(
            latency_set,
            {6},
            msg=f"expected latency 6 cycles, got {lats}",
        )

        for i, row in enumerate(self.__class__.rows):
            if row.get("image") == image and row.get("p") == p and row.get("family") == family:
                self.__class__.rows[i] = {
                    **row,
                    "exhaustive_words": "pass",
                    "scoreboard_exhaustive": "pass",
                    "stall_qualification": "pass",
                    "rtl_rsp_handshake": "v2",
                    "continuous_req_stress": "pass",
                    "latency_cycles": lats,
                    "label": "simulated",
                }
                return
        self.__class__.rows.append(
            {
                "image": image,
                "p": p,
                "family": family,
                "exhaustive_words": "pass",
                "scoreboard_exhaustive": "pass",
                "stall_qualification": "pass",
                "rtl_rsp_handshake": "v2",
                "continuous_req_stress": "pass",
                "latency_cycles": lats,
                "label": "simulated",
            }
        )

    def test_matrix(self) -> None:
        for image in IMAGES:
            for p in P_VALUES:
                for family in FAMILIES:
                    with self.subTest(image=image, p=p, family=family):
                        self._run_one(image, p, family)


if __name__ == "__main__":
    unittest.main()