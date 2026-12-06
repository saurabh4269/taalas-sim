#!/usr/bin/env python3
"""The four-LUT pack is a measurement. The full-chip 2x2 is not."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    doc = json.loads((ROOT / "results" / "pack_study.json").read_text())
    assert doc["same_tool_as_archived_130044"] is False
    assert doc["yosys"].startswith("Yosys 0.33")
    assert doc["archived_yosys_0_62"]["combo_literal_lut_sites"] == 130044
    assert doc["archived_yosys_0_62"]["combo_literal_slice_lutx"] == 281221
    assert doc["archived_yosys_0_62"]["seq_vcc_slice_lutx"] == 100787
    assert "chip_seq_vcc" not in doc["corners"]
    for name in ("rom4_vcc", "rom4_literal"):
        row = doc["corners"][name]
        assert row["label"] == "measured"
        assert row["lut6_2"] == 4
        assert row["lut6_2_split"] == 4
        assert row["slice_lutx_used"] == 10
    script = (ROOT / "fpga" / "pack_study" / "run_study.sh").read_text()
    assert "runs/fpga/full" in script
    assert "run_study.sh chip" in script
    paper = (ROOT / "paper" / "main.tex").read_text()
    assert "sign off a SKY130" not in paper
    assert "brought the pack under" not in paper
    assert "\\def\\ANON" not in paper or "\\ifdefined\\ANON" in paper
    assert "dataflow.pdf" in paper
    print("pack-study checks passed")


if __name__ == "__main__":
    main()
