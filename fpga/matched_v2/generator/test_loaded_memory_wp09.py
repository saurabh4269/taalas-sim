"""WP09: rearranged_synthetic must load different INIT/hex bytes than trained control."""

from __future__ import annotations

import tempfile
from pathlib import Path

from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory


def test_rearranged_synthetic_loaded_memory_differs_from_control_t16_p8_init_s() -> None:
    codes = Path("results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes")
    assert codes.is_file(), f"missing {codes}"
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        control_dir = root / "control"
        treat_dir = root / "treatment"
        emit_one_cell(
            image="t16",
            p=8,
            family="init_s",
            out_dir=control_dir,
            source_commit="test",
        )
        emit_one_cell(
            image="t16",
            p=8,
            family="init_s",
            out_dir=treat_dir,
            source_commit="test",
            scheduled_codes_file=codes.resolve(),
            intervention_variant="rearranged_synthetic",
        )
        c_fp = fingerprint_loaded_memory(gen_dir=control_dir, family="init_s", p=8)
        t_fp = fingerprint_loaded_memory(gen_dir=treat_dir, family="init_s", p=8)
        assert c_fp["loaded_memory_sha256"] != t_fp["loaded_memory_sha256"]
        t_meta = __import__("json").loads((treat_dir / "cell_meta.json").read_text())
        assert t_meta["word_digest"] == "e04a1c396bf4ede20bf894123b8c0ec24898b160030250f80ba39c0ebef1e530"
        assert t_meta["op_stream_digest"] == "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c"
        assert t_meta["loaded_memory_sha256"] == t_fp["loaded_memory_sha256"]