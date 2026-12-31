"""Unit tests for nextpnr-himbaechel FASM parsing and legacy metric replicates."""

from pathlib import Path

from eval.matched_v2.topology.fasm_adjudication import (
    ext2_strip_line,
    parse_fasm_lines,
    wp11_noninit_keys,
)


def test_parse_himbaechel_init_line() -> None:
    line = (
        "CLBLM_R_X3Y175.SLICEM_X0.CLUT.INIT[63:0] = "
        "64'b0011001100110011001100110011001100110011001100110011001100110011"
    )
    feats = parse_fasm_lines(line)
    assert len(feats) == 1
    assert feats[0].category() == "lut_init"
    assert ".INIT[63:0]" in feats[0].key


def test_parse_routing_mux_line() -> None:
    line = "CLBLM_R_X3Y175.SLICEM_X0.COUTMUX.O5"
    feats = parse_fasm_lines(line)
    assert len(feats) == 1
    assert feats[0].category() in ("routing_pip", "site_bel_config")


def test_ext2_does_not_strip_suffix_init() -> None:
    line = (
        "CLBLM_R_X3Y175.SLICEM_X0.CLUT.INIT[63:0] = "
        "64'b0011001100110011001100110011001100110011001100110011001100110011"
    )
    stripped = ext2_strip_line(line)
    assert stripped == line.strip()


def test_wp11_excludes_init_keys(tmp_path: Path) -> None:
    f = tmp_path / "t.fasm"
    f.write_text(
        "CLBLM_R_X3Y175.SLICEM_X0.CLUT.INIT[63:0] = 64'b0\n"
        "CLBLM_R_X3Y175.SLICEM_X0.COUTMUX.O5\n"
    )
    keys = wp11_noninit_keys(f)
    assert len(keys) == 1
    assert "COUTMUX" in next(iter(keys))