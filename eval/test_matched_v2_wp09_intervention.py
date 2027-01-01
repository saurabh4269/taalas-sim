#!/usr/bin/env python3
"""WP09 intervention: loaded memory must differ from regenerated control."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

INTERVENTION_MANIFEST = ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
GEN_TMP_PARENT = ROOT / ".matched_v2_gen" / "_wp09_test_tmp"


class Wp09InterventionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        GEN_TMP_PARENT.mkdir(parents=True, exist_ok=True)

    def _tmp(self) -> tempfile.TemporaryDirectory[str]:
        return tempfile.TemporaryDirectory(dir=GEN_TMP_PARENT)

    def test_rearranged_codes_change_loaded_init_s_rom(self) -> None:
        from fpga.matched_v2.generator.emit_cell import emit_one_cell

        with self._tmp() as td:
            base = Path(td)
            c_out = base / "control"
            t_out = base / "treatment"
            emit_one_cell(image="t16", p=8, family="init_s", out_dir=c_out, source_commit="test")
            emit_one_cell(
                image="t16",
                p=8,
                family="init_s",
                out_dir=t_out,
                source_commit="test",
                intervention_variant="rearranged_synthetic",
            )
            c_meta = json.loads((c_out / "cell_meta.json").read_text())
            t_meta = json.loads((t_out / "cell_meta.json").read_text())
            self.assertNotEqual(
                c_meta["loaded_memory_sha256"],
                t_meta["loaded_memory_sha256"],
            )
            man = json.loads(INTERVENTION_MANIFEST.read_text())
            rearr = man["variants"]["rearranged_synthetic"]
            self.assertEqual(t_meta["op_stream_digest"], rearr["scheduled_stream_sha256"])
            self.assertEqual(t_meta["word_digest"], rearr["packed_words_sha256"])
            family_key = "init_s_P8"
            if rearr.get("loaded_memory_sha256"):
                self.assertEqual(
                    t_meta["loaded_memory_sha256"],
                    rearr["loaded_memory_sha256"][family_key],
                )

    def test_intervention_gate_fails_when_rom_equals_control(self) -> None:
        from fpga.matched_v2.runner.post_synth_gates import run_gates

        with self._tmp() as td:
            gen = Path(td) / "gen"
            control = Path(td) / "control"
            from fpga.matched_v2.generator.emit_cell import emit_one_cell

            emit_one_cell(
                image="t16", p=8, family="init_s", out_dir=gen, source_commit="test"
            )
            emit_one_cell(
                image="t16", p=8, family="init_s", out_dir=control, source_commit="test"
            )
            meta = json.loads((gen / "cell_meta.json").read_text())
            meta["intervention_variant"] = "rearranged_synthetic"
            meta["op_stream_digest"] = "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c"
            meta["word_digest"] = "e04a1c396bf4ede20bf894123b8c0ec24898b160030250f80ba39c0ebef1e530"
            attempt = Path(td) / "attempt"
            attempt.mkdir()
            gates, issues = run_gates(
                attempt_dir=attempt,
                family="init_s",
                p=8,
                gen_dir=gen,
                control_gen_dir=control,
                cell_meta=meta,
            )
            self.assertFalse(gates["treatment_ne_control_loaded_memory"])
            self.assertTrue(any("equals matched control" in i for i in issues))

    def test_intervention_gate_passes_for_rearranged_generation(self) -> None:
        from fpga.matched_v2.runner.post_synth_gates import run_gates
        from fpga.matched_v2.generator.emit_cell import emit_one_cell

        with self._tmp() as td:
            control = Path(td) / "control"
            gen = Path(td) / "gen"
            attempt = Path(td) / "attempt"
            attempt.mkdir()
            (attempt / "yosys.log").write_text("hierarchy ok\n")
            emit_one_cell(
                image="t16", p=8, family="init_s", out_dir=control, source_commit="test"
            )
            meta = emit_one_cell(
                image="t16",
                p=8,
                family="init_s",
                out_dir=gen,
                source_commit="test",
                intervention_variant="rearranged_synthetic",
            )
            gates, issues = run_gates(
                attempt_dir=attempt,
                family="init_s",
                p=8,
                gen_dir=gen,
                control_gen_dir=control,
                cell_meta=meta,
            )
            self.assertEqual(issues, [])
            self.assertTrue(gates["treatment_ne_control_loaded_memory"])
            self.assertTrue(gates["treatment_ne_control_digest"])


if __name__ == "__main__":
    unittest.main()