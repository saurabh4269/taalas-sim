#!/usr/bin/env python3
"""CI smoke: one cell post-synthesis netlist cosim when verilator+yosys available."""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def test_post_synth_lutram_p8_smoke() -> None:
    if shutil.which("verilator") is None:
        return
    if shutil.which("yosys") is None and not Path("/home/ubuntu/taalas-ws/yosys-nix/bin/yosys").is_file():
        return
    if not (ROOT / "model" / "checkpoint").is_dir():
        return
    env = dict(os.environ)
    env["PATH"] = f"/home/ubuntu/taalas-ws/yosys-nix/bin:{env.get('PATH', '')}"
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "eval.matched_v2.qualification.run_post_synth_matrix",
            "--image",
            "t16",
            "--p",
            "8",
            "--family",
            "lutram",
            "--jobs",
            "1",
        ],
        cwd=ROOT,
        env={**env, "PYTHONPATH": str(ROOT)},
        capture_output=True,
        text=True,
        timeout=600,
    )
    assert proc.returncode == 0, (proc.stderr or proc.stdout)[-2500:]
    summary = ROOT / "results/matched_v2/qualification/post_synth_matrix_summary.json"
    assert summary.is_file()


def test_bram_init_audit_fixture() -> None:
    """INIT decode vs weight_words.hex on committed t16 P8 BRAM synth witness (no EDA)."""
    from eval.matched_v2.qualification.bram_post_synth import audit_bram_init_vs_weight_hex

    cell = ROOT / "runs/matched_v2/qualification_cells/t16_P8_bram"
    netlist = cell / "netlist.json"
    wh = cell / "weight_words.hex"
    if not netlist.is_file() or not wh.is_file():
        return
    rep = audit_bram_init_vs_weight_hex(
        netlist_json=netlist, weight_hex=wh, p=8, depth_words=2048
    )
    assert rep["mismatch_count"] == 0
    assert rep["read_width_a"] == 18