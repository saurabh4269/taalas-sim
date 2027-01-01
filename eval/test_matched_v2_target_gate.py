#!/usr/bin/env python3
import json
import shutil
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURE_B2Q_P8_BRAM = ROOT / "eval/fixtures/b2q_wp02_p8_bram_gate"
FIXTURE_B2Q_P8_LOGIC = ROOT / "eval/fixtures/b2q_wp02_p8_logic_gate"


def _checkpoint_status_message() -> str:
    from model.checkpoint_pin import inspect_primary_checkpoint_model

    info = inspect_primary_checkpoint_model()
    parts = [
        f"model/checkpoint/model.safetensors present={info['present']}",
        f"bytes={info.get('bytes')}",
        f"sha256={info.get('sha256')}",
        f"pinned={info['pinned_sha256']}",
        f"lfs_pointer={info['is_git_lfs_pointer']}",
    ]
    if info.get("skip_reason"):
        parts.append(f"skip_reason={info['skip_reason']}")
    return "; ".join(parts)


class TargetLoadedMemoryGateTests(unittest.TestCase):
    def test_b2q_gate_accepts_wp02_p8_bram_fixture(self) -> None:
        from eval.matched_v2.prospective.target_loaded_memory_gate import (
            t16_part_digests_for,
            validate_b2q_target_loaded_memory,
        )

        gen = ROOT / ".matched_v2_gen" / "test_gate_b2q_p8_bram"
        if gen.exists():
            shutil.rmtree(gen)
        shutil.copytree(FIXTURE_B2Q_P8_BRAM, gen)
        meta = json.loads((gen / "cell_meta.json").read_text())
        t16 = t16_part_digests_for(p=8, family="bram")
        issues = validate_b2q_target_loaded_memory(
            gen_dir=gen, family="bram", p=8, cell_meta=meta, t16_reference_digests=t16
        )
        self.assertEqual(issues, [])

    def test_b2q_gate_accepts_emitter_b2q_p8_bram(self) -> None:
        from fpga.matched_v2.generator.emit_cell import emit_one_cell
        from eval.matched_v2.prospective.target_loaded_memory_gate import (
            t16_part_digests_for,
            validate_b2q_target_loaded_memory,
        )
        from model.checkpoint_pin import inspect_primary_checkpoint_model

        info = inspect_primary_checkpoint_model()
        print(_checkpoint_status_message())
        if info.get("skip_reason"):
            self.skipTest(info["skip_reason"])
        gen = ROOT / ".matched_v2_gen" / "test_gate_live_b2q_p8_bram"
        if gen.exists():
            shutil.rmtree(gen)
        meta = emit_one_cell(
            image="b2q", p=8, family="bram", out_dir=gen, source_commit="0a5d430", repo_root=ROOT
        )
        self.assertEqual(meta["checkpoint_model_sha256"], info["sha256"])
        t16 = t16_part_digests_for(p=8, family="bram")
        issues = validate_b2q_target_loaded_memory(
            gen_dir=gen, family="bram", p=8, cell_meta=meta, t16_reference_digests=t16
        )
        self.assertEqual(issues, [], msg="\n".join(issues))

    def test_t16_payload_with_b2q_metadata_fails(self) -> None:
        from fpga.matched_v2.generator.emit_cell import emit_one_cell
        from eval.matched_v2.prospective.target_loaded_memory_gate import (
            t16_part_digests_for,
            validate_b2q_target_loaded_memory,
        )
        from model.checkpoint_pin import inspect_primary_checkpoint_model

        info = inspect_primary_checkpoint_model()
        if info.get("skip_reason"):
            self.skipTest(info["skip_reason"])
        gen = ROOT / ".matched_v2_gen" / "test_gate_t16_labeled_b2q"
        if gen.exists():
            shutil.rmtree(gen)
        emit_one_cell(
            image="t16", p=8, family="bram", out_dir=gen, source_commit="0a5d430", repo_root=ROOT
        )
        meta = json.loads((gen / "cell_meta.json").read_text())
        meta["image"] = "B2Q"
        meta["rowmajor_logical_digest"] = "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
        t16 = t16_part_digests_for(p=8, family="bram")
        issues = validate_b2q_target_loaded_memory(
            gen_dir=gen, family="bram", p=8, cell_meta=meta, t16_reference_digests=t16
        )
        self.assertTrue(issues)

    def test_swapped_logic_bank_fails_audit(self) -> None:
        from eval.matched_v2.prospective.target_loaded_memory_gate import (
            t16_part_digests_for,
            validate_b2q_target_loaded_memory,
        )

        gen = ROOT / ".matched_v2_gen" / "test_gate_swap_banks"
        if gen.exists():
            shutil.rmtree(gen)
        shutil.copytree(FIXTURE_B2Q_P8_LOGIC, gen)
        b0 = gen / "weight_words_P8_logic_bank0.hex"
        b1 = gen / "weight_words_P8_logic_bank1.hex"
        b0_text, b1_text = b0.read_text(), b1.read_text()
        b0.write_text(b1_text)
        b1.write_text(b0_text)
        meta = json.loads((gen / "cell_meta.json").read_text())
        t16 = t16_part_digests_for(p=8, family="logic")
        issues = validate_b2q_target_loaded_memory(
            gen_dir=gen, family="logic", p=8, cell_meta=meta, t16_reference_digests=t16
        )
        self.assertTrue(any("audit digest" in i for i in issues))


if __name__ == "__main__":
    unittest.main()