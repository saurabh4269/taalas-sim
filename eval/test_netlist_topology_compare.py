#!/usr/bin/env python3
"""Unit tests for tools/netlist_topology_compare.py (fixture netlists)."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tools.netlist_topology_compare import (  # noqa: E402
    compare_netlists,
    content_params_digest,
    coefficient_image_stats,
    logic_family_hierarchy_audit,
    topology_multiset_hash,
)


def _write_pair(tmp: Path, init_a: int, init_b: int, extra_cell: bool = False) -> tuple[Path, Path]:
    def doc(init: int, with_extra: bool) -> dict:
        cells = {
            "u0": {
                "type": "LUT6_2",
                "connections": {"I0": ["\\a"], "I1": ["\\b"], "O5": ["\\y"]},
                "parameters": {"INIT": f"64'h{init:016x}"},
            },
            "u_mac": {
                "type": "LUT4",
                "connections": {"I0": ["\\y"], "I1": ["1"]},
            },
        }
        if with_extra:
            cells["u_opt"] = {"type": "LUT6", "connections": {"I0": ["\\a"]}}
        return {"modules": {"top": {"cells": cells}}}

    left = tmp / "left.json"
    right = tmp / "right.json"
    left.write_text(json.dumps(doc(init_a, False)))
    right.write_text(json.dumps(doc(init_b, extra_cell)))
    return left, right


def test_topology_same_when_only_init_differs() -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        left, right = _write_pair(tmp, 0x1111, 0x2222)
        assert topology_multiset_hash(json.loads(left.read_text())) == topology_multiset_hash(
            json.loads(right.read_text())
        )
        assert content_params_digest(json.loads(left.read_text())) != content_params_digest(
            json.loads(right.read_text())
        )
        pair = compare_netlists(left, right)
        assert pair["topology_identical"]
        assert not pair["content_digest_identical"]


def test_topology_diff_when_logic_restructures() -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        left, right = _write_pair(tmp, 0x1111, 0x1111, extra_cell=True)
        assert topology_multiset_hash(json.loads(left.read_text())) != topology_multiset_hash(
            json.loads(right.read_text())
        )


def test_logic_audit_no_bram_paramod() -> None:
    logic = ROOT / "runs/fpga/netlist_topology_v1/T16_P16_logic_inferred_s7/netlist.json"
    if not logic.is_file():
        return
    audit = logic_family_hierarchy_audit(logic, p=16)
    assert not audit["bram_family_present"]


def test_coefficient_stats_len() -> None:
    stats = coefficient_image_stats()
    assert stats["n_trits"] == 16384
    assert stats["fraction_differ"] is not None


def main() -> None:
    test_logic_audit_no_bram_paramod()
    test_topology_same_when_only_init_differs()
    test_topology_diff_when_logic_restructures()
    test_coefficient_stats_len()
    print("eval/test_netlist_topology_compare.py: ok")


if __name__ == "__main__":
    main()