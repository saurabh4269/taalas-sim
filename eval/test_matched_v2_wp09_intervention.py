#!/usr/bin/env python3
"""WP09 intervention: loaded memory must differ from control and match rearranged manifest."""

from __future__ import annotations

import inspect
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

INTERVENTION_MANIFEST = ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
CODES = ROOT / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes"


def _emit_supports_intervention() -> bool:
    from fpga.matched_v2.generator.emit_cell import emit_one_cell

    return "intervention_variant" in inspect.signature(emit_one_cell).parameters


@unittest.skipUnless(
    _emit_supports_intervention(),
    "WP02 generator on main (0a5d430) omits intervention_variant; INIT-P receipts are frozen",
)
class Wp09InterventionTests(unittest.TestCase):
    def test_rearranged_codes_change_loaded_init_s_rom(self) -> None:
        from fpga.matched_v2.generator.emit_cell import emit_one_cell

        with tempfile.TemporaryDirectory() as td:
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
            self.assertEqual(
                t_meta["loaded_memory_sha256"],
                rearr["loaded_memory_sha256"]["init_s_P8"],
            )

    def test_intervention_gate_fails_when_rom_equals_control(self) -> None:
        from fpga.matched_v2.runner.post_synth_gates import run_gates

        with tempfile.TemporaryDirectory() as td:
            gen = Path(td) / "gen"
            gen.mkdir()
            from fpga.matched_v2.generator.emit_cell import emit_one_cell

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
        from fpga.matched_v2.runner.post_synth_gates import run_gates
        from fpga.matched_v2.generator.emit_cell import emit_one_cell

        with tempfile.TemporaryDirectory() as td:
            gen = Path(td) / "gen"
            attempt = Path(td) / "attempt"
            attempt.mkdir()
            (attempt / "yosys.log").write_text("hierarchy ok\n")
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
                cell_meta=meta,
            )
            self.assertEqual(issues, [])
            self.assertTrue(gates["treatment_ne_control_digest"])


if __name__ == "__main__":
    unittest.main()