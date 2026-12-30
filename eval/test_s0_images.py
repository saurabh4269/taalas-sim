#!/usr/bin/env python3
"""S0 trained images T2/T16: determinism, digests, partition and fit eligibility."""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))


def test_t2_t16_t32_deterministic_digests() -> None:
    from fpga.p_storage.layout import digest_trits
    from fpga.p_storage.memory import (
        PRIMARY_WEIGHTS_HEX_SHA256,
        T16_N,
        T32_N,
        T2_N,
        PR16_N,
        pr16_digest,
        pr16_trits,
        t16_digest,
        t16_trits,
        t32_digest,
        t32_trits,
        t2_digest,
        t2_trits,
        write_pr16_hex,
        write_t16_hex,
        write_t32_hex,
        write_t2_hex,
    )

    assert t2_trits() == t2_trits()
    assert len(t2_trits()) == T2_N == 2048
    assert t2_digest() == digest_trits(t2_trits())
    assert t16_trits() == t16_trits()
    assert len(t16_trits()) == T16_N == 16_384
    assert t16_digest() == digest_trits(t16_trits())
    assert pr16_trits() == pr16_trits()
    assert len(pr16_trits()) == PR16_N == 16_384
    assert pr16_digest() == digest_trits(pr16_trits())
    assert (
        pr16_digest()
        == "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
    )
    assert pr16_digest() != t16_digest()
    assert t32_trits() == t32_trits()
    assert len(t32_trits()) == T32_N == 32_768
    assert t32_digest() == digest_trits(t32_trits())
    from fpga.p_storage.memory import (
        PR16_LOGICAL_TRITS_SHA256,
        PR16_N,
        pr16_digest,
        pr16_trits,
        write_pr16_hex,
    )

    assert pr16_trits() == pr16_trits()
    assert len(pr16_trits()) == PR16_N == 16_384
    assert pr16_digest() == PR16_LOGICAL_TRITS_SHA256
    with tempfile.TemporaryDirectory() as td:
        m2 = write_t2_hex(Path(td) / "t2.hex")
        m16 = write_t16_hex(Path(td) / "t16.hex")
        m32 = write_t32_hex(Path(td) / "t32.hex")
        mpr = write_pr16_hex(Path(td) / "pr16.hex")
        assert m2["sha256"] == t2_digest()
        assert m16["sha256"] == t16_digest()
        assert m32["sha256"] == t32_digest()
        assert mpr["sha256"] == pr16_digest()
        assert m32["controller_weights_hex_sha256"] == PRIMARY_WEIGHTS_HEX_SHA256


def test_emit_t16_image_cli() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--image", "t16", "--p", "8"]
    )
    manifest = json.loads((ROOT / "fpga" / "gen" / "p_storage" / "manifest.json").read_text())
    assert manifest["image_id"] == "T16"
    assert manifest["trits"] == 16_384


def test_emit_t2_image_cli() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--image", "t2", "--p", "8"]
    )
    manifest = json.loads((ROOT / "fpga" / "gen" / "p_storage" / "manifest.json").read_text())
    assert manifest["image_id"] == "T2"
    assert manifest["trits"] == 2048


def test_emit_pr16_image_cli() -> None:
    from fpga.p_storage.memory import PR16_LOGICAL_TRITS_SHA256

    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--image", "pr16", "--p", "8"]
    )
    manifest = json.loads((ROOT / "fpga" / "gen" / "p_storage" / "manifest.json").read_text())
    assert manifest["image_id"] == "PR16"
    assert manifest["trits"] == 16_384
    assert manifest["projection"] == "b1_q"
    assert manifest["sha256"] == PR16_LOGICAL_TRITS_SHA256


def test_emit_t32_image_cli() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--image", "t32", "--p", "8"]
    )
    manifest = json.loads((ROOT / "fpga" / "gen" / "p_storage" / "manifest.json").read_text())
    assert manifest["image_id"] == "T32"
    assert manifest["trits"] == 32768
    assert manifest["projection"] == "b1_gate"


def test_partition_and_fit_eligibility_pr16() -> None:
    from eval.s0_matrix import matrix_fit_eligible, resolve_partition

    assert resolve_partition(image_id="PR16", p=8) == "holdout_content"
    assert matrix_fit_eligible(image_id="PR16", partition="holdout_content", p=8) is False


def test_partition_and_fit_eligibility_t2() -> None:
    from eval.experiment_integrity import fit_eligibility
    from eval.s0_matrix import matrix_fit_eligible, resolve_partition
    from fpga.p_storage.write_receipt import build_receipt

    assert resolve_partition(image_id="T2", p=8) == "calibration"
    assert resolve_partition(image_id="T2", p=4) == "holdout_width"
    assert matrix_fit_eligible(image_id="T2", partition="calibration", p=8) is True
    assert matrix_fit_eligible(image_id="T2", partition="holdout_width", p=4) is False

    fixtures = ROOT / "eval" / "fixtures" / "nextpnr"
    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "run"
        out.mkdir()
        (out / "yosys.log").write_text("Yosys\n   Number of cells: 1\n     LUT6 200\n")
        (out / "netlist.json").write_text('{"modules": {}}\n')
        (out / "nextpnr.log").write_text((fixtures / "timing_pass_routed.log").read_text())
        (out / "routed.json").write_text('{"overutilized": 0}\n')
        cal = build_receipt(
            style="init_p",
            p=8,
            dest=Path(td) / "cal.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T2",
            partition="calibration",
            macro_trits=2048,
        )
        hold = build_receipt(
            style="init_p",
            p=4,
            dest=Path(td) / "hold.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T2",
            partition="holdout_width",
            macro_trits=2048,
        )
        assert cal["logical_trits_sha256"] == "0bc84773c25f990ad19e742083b28ccc638ab65ca353af1106e979f144f7adf2"
        assert cal["configuration_id"] == "T2_OP_init_p_P8"
        assert fit_eligibility(cal)[0] is True
        ok_hold, reason = fit_eligibility(hold)
        assert ok_hold is False and reason == "holdout_partition"


def test_partition_holdout_content_pr16() -> None:
    from eval.experiment_integrity import fit_eligibility
    from eval.s0_matrix import matrix_fit_eligible
    from fpga.p_storage.memory import pr16_digest
    from fpga.p_storage.write_receipt import build_receipt

    assert matrix_fit_eligible(image_id="PR16", partition="holdout_content", p=8) is False
    fixtures = ROOT / "eval" / "fixtures" / "nextpnr"
    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "run"
        out.mkdir()
        (out / "yosys.log").write_text("Yosys\n   Number of cells: 1\n     LUT6 200\n")
        (out / "netlist.json").write_text('{"modules": {}}\n')
        (out / "nextpnr.log").write_text((fixtures / "timing_pass_routed.log").read_text())
        (out / "routed.json").write_text('{"overutilized": 0}\n')
        hold = build_receipt(
            style="bram",
            p=8,
            dest=Path(td) / "hold.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="PR16",
            partition="holdout_content",
            macro_trits=16384,
        )
        assert hold["logical_trits_sha256"] == pr16_digest()
        assert hold["configuration_id"] == "PR16_OP_bram_P8"
        ok, reason = fit_eligibility(hold)
        assert ok is False and reason == "holdout_partition"


def test_partition_holdout_size_t32() -> None:
    from eval.experiment_integrity import fit_eligibility
    from eval.s0_matrix import matrix_fit_eligible, resolve_partition
    from fpga.p_storage.memory import t32_digest

    assert resolve_partition(image_id="T32", p=32) == "holdout_size"
    assert matrix_fit_eligible(image_id="T32", partition="holdout_size", p=32) is False
    # Receipt fixture shape only (no EDA).
    from fpga.p_storage.write_receipt import build_receipt

    fixtures = ROOT / "eval" / "fixtures" / "nextpnr"
    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "run"
        out.mkdir()
        (out / "yosys.log").write_text("Yosys\n   Number of cells: 1\n     LUT6 200\n")
        (out / "netlist.json").write_text('{"modules": {}}\n')
        (out / "nextpnr.log").write_text((fixtures / "timing_pass_routed.log").read_text())
        (out / "routed.json").write_text('{"overutilized": 0}\n')
        hold = build_receipt(
            style="bram",
            p=32,
            dest=Path(td) / "hold.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T32",
            partition="holdout_size",
            macro_trits=32768,
        )
        assert hold["logical_trits_sha256"] == t32_digest()
        assert hold["configuration_id"] == "T32_OP_bram_P32"
        ok, reason = fit_eligibility(hold)
        assert ok is False and reason == "holdout_partition"


def main() -> None:
    test_t2_t16_t32_deterministic_digests()
    test_emit_t16_image_cli()
    test_emit_t2_image_cli()
    test_emit_pr16_image_cli()
    test_emit_t32_image_cli()
    test_partition_and_fit_eligibility_t2()
    test_partition_holdout_content_pr16()
    test_partition_holdout_size_t32()
    print("s0 image tests passed")


if __name__ == "__main__":
    main()