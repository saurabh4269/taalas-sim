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


def test_logic_fileset_uses_logic_inferred_not_const() -> None:
    _emit_p8()
    from fpga.vivado.s0_filesets import p_storage_ooc_sources, validate_fileset

    logic = p_storage_ooc_sources("LOGIC", 8)
    validate_fileset(logic)
    assert logic["emit_style"] == "logic_inferred"
    assert logic["storage_realization"] == "LOGIC"
    names = {Path(p).name for p in logic["sources_verilog"]}
    assert "weight_logic_inferred_P8.sv" in names
    assert "top_logic_inferred_P8.sv" in names
    assert "weight_const_fold_P8.sv" not in names
    assert logic["clock_constraints"]["resolved_target_mhz"] == 100.0


def test_init_s_top_module_distinct_from_init_p() -> None:
    _emit_p8()
    from fpga.vivado.s0_filesets import p_storage_ooc_sources, validate_fileset

    init_p = p_storage_ooc_sources("INIT-P", 8)
    init_s = p_storage_ooc_sources("INIT-S", 8)
    validate_fileset(init_s)
    assert init_p["top"] == "p_storage_init_p_P8"
    assert init_s["top"] == "p_storage_init_s_P8"
    assert Path(init_s["sources_verilog"][-1]).name == "top_init_s_P8.sv"


def test_build_receipt_sets_config_digest_and_fit_gate() -> None:
    from eval.experiment_integrity import fit_eligibility
    from fpga.p_storage.write_receipt import build_receipt

    with tempfile.TemporaryDirectory() as td:
        out_dir = Path(td) / "run"
        out_dir.mkdir()
        (out_dir / "yosys.log").write_text(
            "Yosys\n   Number of cells: 1\n     LUT6 200\n     LUT6_2 64\n"
        )
        (out_dir / "netlist.json").write_text('{"modules": {}}\n')
        (out_dir / "nextpnr.log").write_text((FIXTURES / "timing_pass_routed.log").read_text())
        (out_dir / "routed.json").write_text('{"overutilized": 0}\n')
        rec = build_receipt(
            style="lut",
            p=8,
            dest=Path(td) / "receipt.json",
            out_dir=out_dir,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T16",
            partition="calibration",
        )
        assert rec["config_digest"]
        assert rec["configuration_sha256"] == rec["config_digest"]
        assert rec["pack_completed"] is True
        assert rec["synth_completed"] is True
        eligible, _ = fit_eligibility(rec)
        assert eligible is True


def test_pilot7_pruned_receipts_rejected() -> None:
    from eval.experiment_integrity import annotate_pilot7_invalid_receipt

    root = ROOT / "results"
    logic_path = root / "p_storage_P8_logic_inferred_s1_pilot7_c6.json"
    if not logic_path.is_file():
        return
    doc = json.loads(logic_path.read_text())
    out = annotate_pilot7_invalid_receipt(doc)
    assert out["fit_eligible"] is False
    assert out["fit_rejection_reason"] in ("pilot7_pruned_datapath", "pruned_weight_datapath")
    assert out.get("diagnostic_only") is True


def test_track_c_matrix_frozen() -> None:
    from eval.track_c.analysis import load_receipt_strict
    from eval.track_c.matrix import TRACK_C_WIDTHS, frozen_matrix

    matrix = frozen_matrix()
    assert len(matrix) == len(TRACK_C_WIDTHS) * 6
    assert matrix[0]["schema_version"] == "taalas-experiment-v2"

    with tempfile.TemporaryDirectory() as td:
        bad = Path(td) / "p_storage_P8_logic_inferred_s1_x.json"
        bad.write_text(
            json.dumps(
                {
                    "schema_version": "taalas-experiment-v2",
                    "series_id": "openxc7_sbg484_p_sweep",
                    "experiment_id": "E01",
                    "configuration_id": "p_sweep_ooc_P8_logic_inferred",
                    "attempt_id": "t",
                    "partition": "development",
                    "exit_code": 0,
                    "route_completed": False,
                    "route_legal": None,
                    "timing_met": None,
                    "failure_class": None,
                    "resources": {"slice_lutx": 3},
                    "read_parallelism_p": 8,
                    "storage_style": "logic_inferred",
                    "fit_eligible": False,
                }
            )
        )
        try:
            load_receipt_strict(bad)
            raised = False
        except ValueError:
            raised = True
        assert raised


def test_receipt_dest_immutable_without_force() -> None:
    from fpga.p_storage.experiment_paths import assert_receipt_dest_unused

    with tempfile.TemporaryDirectory() as td:
        dest = Path(td) / "r.json"
        dest.write_text("{}\n")
        try:
            assert_receipt_dest_unused(dest)
            raised = False
        except FileExistsError:
            raised = True
        assert raised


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
    assert "weight_init_p_P8.sv" in p_sources
    assert "weight_lut_read_P8.sv" not in p_sources
    assert "weight_init_s_read_P8.sv" in s_sources
    assert "weight_lut_read_P8.sv" not in s_sources
    assert "weight_free_read_p.sv" in f_sources
    assert "WEIGHT_STORAGE_USE_GEN_INIT_P" in init_p["verilog_defines"]
    assert "weight_init_s_P8.sv" in s_sources
    logic = p_storage_ooc_sources("LOGIC", 8)
    assert "weight_logic_trit_read_P8.sv" in {Path(p).name for p in logic["sources_verilog"]}
    assert "WEIGHT_STORAGE_USE_GEN_INIT_S" in init_s["verilog_defines"]
    assert init_p["verilog_defines"] != init_s["verilog_defines"]
    assert free["top"] == "p_storage_free_P8"
    assert init_s["top"] == "p_storage_init_s_P8"


def main() -> None:
    test_attempt_dirs_preserve_distinct_seeds()
    test_routing_valid_requires_verified_legal_route()
    test_logic_fileset_uses_logic_inferred_not_const()
    test_init_s_top_module_distinct_from_init_p()
    test_build_receipt_sets_config_digest_and_fit_gate()
    test_pilot7_pruned_receipts_rejected()
    test_track_c_matrix_frozen()
    test_receipt_dest_immutable_without_force()
    test_distinct_vivado_filesets_init_p_init_s_free()
    print("experiment receipt integrity checks passed")


if __name__ == "__main__":
    main()