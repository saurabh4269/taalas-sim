"""Tests for Vivado post-synth and WP02 acceptance gates."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.vivado.parse_reports import VivadoUtilization
from fpga.vivado.post_synth_datapath_gate import check_utilization, is_empty_shell
from fpga.vivado.s0_filesets import p_storage_ooc_sources


def test_empty_shell_signature() -> None:
    util = VivadoUtilization(3, 9, 0, 0, 0, 0, {})
    assert is_empty_shell(util)
    assert check_utilization(util, family="bram")  # empty_shell errors


def test_bram_requires_ramb() -> None:
    util = VivadoUtilization(40, 20, 0, 0, 0, 0, {})
    errs = check_utilization(util, family="bram")
    assert any("bram_primitive" in e for e in errs)


def test_parse_synth_util_slice_luts_star() -> None:
    from fpga.vivado.parse_reports import parse_utilization
    from tempfile import NamedTemporaryFile

    body = """
| Slice LUTs*             |  929 |     0 |          0 |    134600 |  0.69 |
| Slice Registers         | 1077 |     0 |          0 |    269200 |  0.40 |
"""
    with NamedTemporaryFile("w", suffix=".rpt", delete=False) as f:
        f.write(body)
        path = Path(f.name)
    u = parse_utilization(path)
    assert u.slice_luts == 929
    assert u.slice_ff == 1077
    path.unlink()


def test_word_hex_svh_is_absolute() -> None:
    doc = p_storage_ooc_sources("BRAM", 16)
    assert doc.get("memory_files")
    assert doc["memory_files"][0].startswith("/")


if __name__ == "__main__":
    test_empty_shell_signature()
    test_bram_requires_ramb()
    test_parse_synth_util_slice_luts_star()
    test_word_hex_svh_is_absolute()
    print("ok")