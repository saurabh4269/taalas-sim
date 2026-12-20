#!/usr/bin/env python3
"""Defect E: seed-safe attempt dirs and S0 Vivado storage fileset identity."""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
FIXTURES = ROOT / "eval" / "fixtures" / "nextpnr"


def _emit_p8() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--p", "8", "--styles", "lut", "free"]
    )


def test_attempt_dirs_preserve_distinct_seeds() -> None:
    from fpga.p_storage.experiment_paths import receipt_path, run_dir
    from fpga.p_storage.write_receipt import build_receipt

    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for seed in (1, 2):
            for attempt, rc in (("1", 0), ("2_timeout", 137)):
                run = run_dir(root, p=8, style="lut", seed=seed, attempt=attempt)
                run.mkdir(parents=True)
                stamp = f"seed{seed}_{attempt}"
                (run / "yosys.log").write_text(f"seed {stamp}\n   Number of cells: 1\n")
                if rc == 0:
                    (run / "netlist.json").write_text('{"modules": {}}\n')
                (run / "outcome.txt").write_text(stamp + "\n")
                dest = receipt_path(root, p=8, style="lut", seed=seed, attempt=attempt)
                rec = build_receipt(
                    style="lut",
                    p=8,
                    dest=dest,
                    out_dir=run,
                    synth_exit=rc,
                    nextpnr_exit=None if rc != 0 else 0,
                    period_ns=10.0,
                    implementation_seed=seed,
                    image_id="T16",
                    partition="calibration",
                    failure_class="routing_failure" if rc == 137 else None,
                )
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_text(json.dumps(rec, indent=2) + "\n")

        seed1_run = run_dir(root, p=8, style="lut", seed=1, attempt="1")
        seed2_fail = run_dir(root, p=8, style="lut", seed=2, attempt="2_timeout")
        assert seed1_run.joinpath("outcome.txt").read_text().strip() == "seed1_1"
        assert seed2_fail.joinpath("outcome.txt").read_text().strip() == "seed2_2_timeout"
        r1 = json.loads(
            receipt_path(root, p=8, style="lut", seed=1, attempt="1").read_text()
        )
        r2 = json.loads(
            receipt_path(root, p=8, style="lut", seed=2, attempt="2_timeout").read_text()
        )
        assert r1["seed"]["implementation"] == 1
        assert r2["seed"]["implementation"] == 2
        assert r1["failure_class"] is None or r1["synth_completed"]
        assert r2["failure_class"] == "routing_failure"
        assert r1["image_id"] == "T16"
        assert r1["partition"] == "calibration"


def test_routing_valid_requires_verified_legal_route() -> None:
    from fpga.p_storage.write_receipt import build_receipt

    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        out_dir = td_path / "run"
        out_dir.mkdir()
        (out_dir / "yosys.log").write_text("Yosys 0.71\n   Number of cells: 1\n")
        (out_dir / "netlist.json").write_text('{"modules": {}}\n')
        (out_dir / "nextpnr.log").write_text((FIXTURES / "timing_miss_routed.log").read_text())
        (out_dir / "routed.json").write_text('{"overutilized": 0}\n')
        rec = build_receipt(
            style="lut",
            p=8,
            dest=td_path / "dest.json",
            out_dir=out_dir,
            synth_exit=0,
            nextpnr_exit=1,
            period_ns=10.0,
            image_id="T2",
            partition="development",
        )
        assert rec["route_legal"] is True
        assert rec["stages"]["routing"]["valid"] is True

        illegal_dir = td_path / "illegal"
        illegal_dir.mkdir()
        (illegal_dir / "yosys.log").write_text("Yosys\n")
        (illegal_dir / "netlist.json").write_text('{"modules": {}}\n')
        (illegal_dir / "nextpnr.log").write_text((FIXTURES / "illegal_route.log").read_text())
        (illegal_dir / "routed.json").write_text('{"overutilized": 1}\n')
        bad = build_receipt(
            style="lut",
            p=8,
            dest=td_path / "bad.json",
            out_dir=illegal_dir,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T2",
            partition="development",
        )
        assert bad["route_legal"] is False
        assert bad["stages"]["routing"]["valid"] is False


def test_distinct_vivado_filesets_init_p_init_s_free() -> None:
    _emit_p8()
    from fpga.vivado.s0_filesets import p_storage_ooc_sources

    init_p = p_storage_ooc_sources("INIT-P", 8)
    init_s = p_storage_ooc_sources("INIT-S", 8)
    free = p_storage_ooc_sources("FREE", 8)
    assert init_p["storage_realization"] == "INIT-P"
    assert init_s["storage_realization"] == "INIT-S"
    assert free["storage_realization"] == "FREE"
    p_sources = {Path(p).name for p in init_p["sources_verilog"]}
    s_sources = {Path(p).name for p in init_s["sources_verilog"]}
    f_sources = {Path(p).name for p in free["sources_verilog"]}
    assert "weight_lut_read_P8.sv" in p_sources
    assert "weight_init_s_read_P8.sv" in s_sources
    assert "weight_lut_read_P8.sv" not in s_sources
    assert "weight_free_read_p.sv" in f_sources
    assert "WEIGHT_STORAGE_USE_GEN_LUT" in init_p["verilog_defines"]
    assert "WEIGHT_STORAGE_USE_GEN_INIT_S" in init_s["verilog_defines"]
    assert init_p["verilog_defines"] != init_s["verilog_defines"]
    assert free["top"] == "p_storage_free_P8"


def main() -> None:
    test_attempt_dirs_preserve_distinct_seeds()
    test_routing_valid_requires_verified_legal_route()
    test_distinct_vivado_filesets_init_p_init_s_free()
    print("experiment receipt integrity checks passed")


if __name__ == "__main__":
    main()