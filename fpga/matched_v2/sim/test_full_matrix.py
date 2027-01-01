#!/usr/bin/env python3
"""Full matched_v2 matrix: 5 families x P x {T16,PR16} (simulated)."""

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

ORACLE_OK = (ROOT / "eval" / "matched_v2" / "oracle" / "scoreboard.py").is_file()


def _cell(image: str, p: int, family: str) -> Path:
    d = MATRIX_ROOT / f"{image}_P{p}_{family}"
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
        # Results belong to this invocation only, even if it is interrupted.
        cls.results_path.write_text("[]\n")

    @classmethod
    def tearDownClass(cls) -> None:
        cls.results_path.write_text(json.dumps(cls.rows, indent=2) + "\n")

    def _run_one(self, image: str, p: int, family: str) -> None:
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
        self.assertEqual(ex.returncode, 0, msg=(ex.stdout + ex.stderr)[-2000:])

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
        self.assertEqual(lat.returncode, 0, msg=lat.stderr)
        lats = json.loads(lat.stdout)
        latency_set = set(lats.values())
        self.assertEqual(
            latency_set,
            {6},
            msg=f"expected six cycles across probe words: {lats}",
        )

        stress_runs = []
        for seed in STRESS_SEEDS:
            st = run_continuous_stress(image=image, p=p, family=family, seed=seed)
            self.assertTrue(
                st.passed and st.accepted == st.drained == 128 and not st.lost_rsp_pulse,
                msg=f"continuous_req_stress seed={seed} {st}",
            )
            stress_runs.append({
                "seed": seed, "accepted": st.accepted, "drained": st.drained,
                "errors": st.errors, "lost_rsp_pulse": st.lost_rsp_pulse,
            })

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
                "stress_runs": stress_runs,
                "stall_report": json.loads(stall.stdout),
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
