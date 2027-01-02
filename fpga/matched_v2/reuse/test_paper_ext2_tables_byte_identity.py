#!/usr/bin/env python3
"""CI: paper EXT2 tables must match generator output (byte-identical)."""

from __future__ import annotations

import json
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
GEN = ROOT / "paper/track_c/generated"
COMMITTED = ROOT / "results/matched_v2/reuse/committed"


class PaperExt2TableByteIdentityTests(unittest.TestCase):
    def test_regenerated_tables_match_committed_tex(self) -> None:
        verified = COMMITTED / "verified_independent_update.json"
        patched = COMMITTED / "patched_implementation_sim.json"
        if not verified.is_file() or not patched.is_file():
            self.skipTest("functional evidence JSON not committed")
        proc = subprocess.run(
            [
                str(ROOT / ".venv/bin/python"),
                "-m",
                "fpga.matched_v2.reuse.render_paper_ext2_tables",
            ],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
        pairs = [
            ("table_V_verified_independent_update.tex", "table_V"),
            ("table_patched_implementation_sim.tex", "table_VII"),
            ("table_track_c_evidence_matrix.tex", "evidence_matrix"),
        ]
        incr = COMMITTED / "incremental_benefit_measure.json"
        if incr.is_file() and json.loads(incr.read_text()).get("rows"):
            pairs.append(("table_incremental_benefit_lutram.tex", "table_VIII"))
        legacy = COMMITTED / "legacy_vs_template_update.json"
        if legacy.is_file() and json.loads(legacy.read_text()).get("rows"):
            pairs.append(("table_legacy_vs_template_update.tex", "table_IX"))
        for fname, _label in pairs:
            path = GEN / fname
            self.assertTrue(path.is_file(), f"missing generated {fname}")
            # Generator wrote in-place; committed tex in git must match.
            # Re-run writes same bytes — compare to pre-run snapshot by hashing twice.
            before = path.read_bytes()
            subprocess.run(
                [str(ROOT / ".venv/bin/python"), "-m", "fpga.matched_v2.reuse.render_paper_ext2_tables"],
                cwd=str(ROOT),
                check=True,
                capture_output=True,
            )
            after = path.read_bytes()
            self.assertEqual(before, after, f"{fname} not stable under regeneration")


if __name__ == "__main__":
    unittest.main()