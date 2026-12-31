"""Tests for coefficient-aware structural classification (agent D)."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))

from eval.matched_v2.topology.structural import classify_pair, negative_control_mutations  # noqa: E402
from tools import netlist_topology_compare as ntc

def _tiny_doc(init: int, *, extra_cell: bool = False) -> dict:
    cells = {
        "u0": {
            "type": "LUT6_2",
            "connections": {"I0": ["\\a"], "I1": ["\\b"], "O5": ["\\y"]},
            "parameters": {"INIT": f"64'h{init:016x}"},
        },
        "u_mac": {"type": "LUT4", "connections": {"I0": ["\\y"], "I1": ["1"]}},
    }
    if extra_cell:
        cells["u_opt"] = {"type": "LUT6", "connections": {"I0": ["\\a"]}}
    return {"modules": {"top": {"cells": cells}}}


def test_classify_payload_only_non_logic() -> None:
    pair = {
        "topology_identical": True,
        "content_digest_identical": False,
    }
    v = classify_pair(pair, storage_style=ntc.STYLE_BRAM)
    assert v.reuse_class == "payload_only"
    assert v.structural_reuse_allowed is True


def test_classify_logic_topology_change() -> None:
    pair = {"topology_identical": False, "content_digest_identical": False}
    v = classify_pair(pair, storage_style=ntc.STYLE_LOGIC)
    assert v.reuse_class == "logic_restructure"
    assert v.structural_reuse_allowed is False


def test_negative_controls_on_tiny_netlist() -> None:
    checks = negative_control_mutations(_tiny_doc(0x1111))
    assert checks["connectivity_mutation_changes_topology"]
    assert checks["init_mutation_changes_content_digest"]


def test_wl_topology_masks_init_only() -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        left = tmp / "left.json"
        right = tmp / "right.json"
        left.write_text(json.dumps(_tiny_doc(0x1111)))
        right.write_text(json.dumps(_tiny_doc(0x2222)))
        c = ntc.compare_netlists(left, right)
        assert c["topology_identical"]
        assert not c["content_digest_identical"]


def test_historical_bram_sample_negative_controls() -> None:
    sample = ROOT / "runs/fpga/netlist_topology_v1/T16_P16_bram_s7/netlist.json"
    if not sample.is_file():
        pytest.skip("historical netlist not built")
    checks = negative_control_mutations(ntc.load_netlist(sample))
    assert checks["connectivity_mutation_changes_topology"]


def main() -> None:
    test_classify_payload_only_non_logic()
    test_classify_logic_topology_change()
    test_negative_controls_on_tiny_netlist()
    test_wl_topology_masks_init_only()
    try:
        test_historical_bram_sample_negative_controls()
    except pytest.skip.Exception:
        pass
    print("eval/matched_v2/topology/test_structural.py: ok")


if __name__ == "__main__":
    main()