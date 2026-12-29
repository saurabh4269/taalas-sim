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


def test_t2_t16_deterministic_digests() -> None:
    from fpga.p_storage.layout import digest_trits
    from fpga.p_storage.memory import (
        T16_N,
        T2_N,
        t16_digest,
        t16_trits,
        t2_digest,
        t2_trits,
        write_t16_hex,
        write_t2_hex,
    )

    assert t2_trits() == t2_trits()
    assert len(t2_trits()) == T2_N == 2048
    assert t2_digest() == digest_trits(t2_trits())
    assert t16_trits() == t16_trits()
    assert len(t16_trits()) == T16_N == 16_384
    assert t16_digest() == digest_trits(t16_trits())
    with tempfile.TemporaryDirectory() as td:
        m2 = write_t2_hex(Path(td) / "t2.hex")
        m16 = write_t16_hex(Path(td) / "t16.hex")
        assert m2["sha256"] == t2_digest()
        assert m16["sha256"] == t16_digest()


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


def main() -> None:
    test_t2_t16_deterministic_digests()
    test_emit_t16_image_cli()
    test_emit_t2_image_cli()
    test_partition_and_fit_eligibility_t2()
    print("s0 image tests passed")


if __name__ == "__main__":
    main()