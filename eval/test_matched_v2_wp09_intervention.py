#!/usr/bin/env python3
"""WP09 intervention: loaded memory must differ from control and match rearranged manifest."""

from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

INTERVENTION_MANIFEST = ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
CODES = ROOT / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes"
GEN_TMP_PARENT = ROOT / ".matched_v2_gen" / "_wp09_test_tmp"


class Wp09InterventionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        GEN_TMP_PARENT.mkdir(parents=True, exist_ok=True)

    def _tmp(self) -> tempfile.TemporaryDirectory[str]:
        return tempfile.TemporaryDirectory(dir=GEN_TMP_PARENT)
    def test_rearranged_codes_change_loaded_init_s_rom(self) -> None:
        from eval.matched_v2.intervention.manifest_io import load_manifest, load_variant_scheduled_stream
        from eval.matched_v2.intervention.wp09_emit import emit_init_s_p8_from_scheduled_stream
        from fpga.matched_v2.generator.emit_cell import emit_one_cell
        from fpga.matched_v2.runner.loaded_memory import loaded_memory_sha256

        manifest = load_manifest(INTERVENTION_MANIFEST)
        stream = load_variant_scheduled_stream(ROOT, manifest, "rearranged_synthetic")

        with self._tmp() as td:
            base = Path(td)
            c_out = base / "control"
            t_out = base / "treatment"
            emit_one_cell(image="t16", p=8, family="init_s", out_dir=c_out, source_commit="test")
            t_meta = emit_init_s_p8_from_scheduled_stream(stream, t_out, source_commit="test")
            c_loaded = loaded_memory_sha256(family="init_s", gen_dir=c_out, p=8)
            t_loaded = loaded_memory_sha256(family="init_s", gen_dir=t_out, p=8)
            self.assertNotEqual(c_loaded, t_loaded)
            rearr = manifest["variants"]["rearranged_synthetic"]
            self.assertEqual(t_meta["op_stream_digest"], rearr["scheduled_stream_sha256"])
            self.assertEqual(t_meta["word_digest"], rearr["packed_words_sha256"])

    def test_intervention_gate_fails_when_rom_equals_control(self) -> None:
        from fpga.matched_v2.runner.post_synth_gates import run_gates
        from fpga.matched_v2.generator.emit_cell import emit_one_cell

        with self._tmp() as td:
            gen = Path(td) / "gen"
            gen.mkdir()
            meta = emit_one_cell(
                image="t16", p=8, family="init_s", out_dir=gen, source_commit="test"
            )
            meta["intervention_variant"] = "rearranged_synthetic"
            meta["scheduled_codes_file"] = str(CODES)
            attempt = Path(td) / "attempt"
            attempt.mkdir()
            gates, issues = run_gates(
                attempt_dir=attempt,
                family="init_s",
                p=8,
                gen_dir=gen,
                cell_meta=meta,
            )
            self.assertFalse(gates["treatment_ne_control_digest"])
            self.assertTrue(any("equals control" in i for i in issues))

    def test_intervention_gate_passes_for_rearranged_generation(self) -> None:
        from eval.matched_v2.intervention.manifest_io import load_manifest, load_variant_scheduled_stream
        from eval.matched_v2.intervention.wp09_emit import emit_init_s_p8_from_scheduled_stream
        from fpga.matched_v2.runner.post_synth_gates import run_gates

        manifest = load_manifest(INTERVENTION_MANIFEST)
        stream = load_variant_scheduled_stream(ROOT, manifest, "rearranged_synthetic")

        with self._tmp() as td:
            gen = Path(td) / "gen"
            attempt = Path(td) / "attempt"
            attempt.mkdir()
            (attempt / "yosys.log").write_text("hierarchy ok\n")
            meta = emit_init_s_p8_from_scheduled_stream(stream, gen, source_commit="test")
            gates, issues = run_gates(
                attempt_dir=attempt,
                family="init_s",
                p=8,
                gen_dir=gen,
                cell_meta=meta,
            )
            self.assertEqual(issues, [])
            self.assertTrue(gates["treatment_ne_control_digest"])


if __name__ == "__main__":
    unittest.main()