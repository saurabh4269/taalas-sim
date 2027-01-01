"""Regression: logic readmemh paths are worktree-relative from gen_dir."""

from __future__ import annotations

from pathlib import Path

from fpga.matched_v2.generator.loaded_memory import _readmemh_targets


def test_readmemh_resolves_worktree_relative_hex(tmp_path: Path) -> None:
    worktree = tmp_path / "worktree"
    gen_dir = worktree / ".matched_v2_gen" / "attempt_a"
    gen_dir.mkdir(parents=True)
    hex_path = gen_dir / "weight_words_P64.hex"
    hex_path.write_text("// 1\nAB\n")
    sv = gen_dir / "weight_logic_inferred_P64.sv"
    rel = gen_dir.relative_to(worktree).as_posix()
    sv.write_text(f'$readmemh("{rel}/weight_words_P64.hex", rom);\n')
    targets = _readmemh_targets(gen_dir, sv)
    assert targets == [hex_path.resolve()]