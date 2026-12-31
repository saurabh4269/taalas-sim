#!/usr/bin/env python3
"""CI gate for exact-path storage equivalence diagnosis (simulated)."""

from __future__ import annotations

import json
import os
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_equivalence_exact_path_v1_quick() -> None:
    if shutil.which("verilator") is None:
        return
    os.environ["EQUIV_EXACT_PATH_QUICK"] = "1"
    os.environ["EQUIV_EXACT_PATH_P"] = "8"
    from eval.equivalence_exact_path_v1 import run_matrix, write_results

    doc = run_matrix(p_values=(8,), quick=True)
    out = write_results(doc, ROOT / "results" / "equivalence_exact_path_v1.json")
    assert out.is_file()
    loaded = json.loads(out.read_text())
    assert loaded["label"] == "simulated"
    assert len(loaded["rows"]) == 5
    assert "verdict" in loaded
    assert loaded["verdict"]["functionally_matched_storage_families"] is False