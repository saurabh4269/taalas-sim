#!/usr/bin/env python3
"""Synthesis manifest and immutable receipt overwrite guards."""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))


def _emit_p8() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "fpga" / "p_storage" / "emit.py"), "--p", "8", "--styles", "bram"]
    )


def test_write_synth_ys_emits_manifest_matching_sources() -> None:
    _emit_p8()
    from fpga.p_storage.write_synth_ys import main as write_main
    from fpga.p_storage.synthesis_manifest import assert_sources_match_manifest, load_manifest

    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "synth.ys"
        argv = [
            "write_synth_ys.py",
            "--style",
            "bram",
            "--p",
            "8",
            "--out",
            str(out),
            "--read-cmd",
            "read_verilog -sv",
            "--top",
            "p_storage_bram_P8",
        ]
        old = sys.argv
        try:
            sys.argv = argv
            write_main()
        finally:
            sys.argv = old
        manifest = load_manifest(out.parent / "synthesis_manifest.json")
        assert manifest is not None
        assert manifest["style"] == "bram"
        paths = {row["path"] for row in manifest["sources"]}
        assert "fpga/rtl/weight_free_read_p.sv" in paths
        assert_sources_match_manifest(manifest, root=ROOT)
        assert manifest["git_head"]


def test_receipt_write_refuses_overwrite_without_force() -> None:
    from fpga.p_storage.experiment_paths import receipt_path, assert_receipt_dest_unused

    with tempfile.TemporaryDirectory() as td:
        dest = receipt_path(Path(td), p=8, style="bram", seed=1, attempt="x")
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text("{}\n")
        try:
            assert_receipt_dest_unused(dest)
            raised = False
        except FileExistsError:
            raised = True
        assert raised

    with tempfile.TemporaryDirectory() as td:
        dest = Path(td) / "r.json"
        out_dir = Path(td) / "run"
        out_dir.mkdir()
        dest.write_text("{}\n")
        proc = subprocess.run(
            [
                sys.executable,
                str(ROOT / "fpga/p_storage/write_receipt.py"),
                "--out-dir",
                str(out_dir),
                "--dest",
                str(dest),
                "--style",
                "bram",
                "--p",
                "8",
                "--image-id",
                "T16",
                "--partition",
                "development",
                "--synth-exit",
                "1",
            ],
            capture_output=True,
            text=True,
            check=False,
            cwd=str(ROOT),
        )
        assert proc.returncode != 0
        assert "already exists" in (proc.stderr + proc.stdout)


def test_build_receipt_honors_synthesis_manifest() -> None:
    _emit_p8()
    from fpga.p_storage.write_synth_ys import main as write_main
    from fpga.p_storage.write_receipt import build_receipt

    FIXTURES = ROOT / "eval" / "fixtures" / "nextpnr"
    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        out = td_path / "run"
        out.mkdir()
        synth = out / "synth.ys"
        sys.argv = [
            "write_synth_ys.py",
            "--style",
            "bram",
            "--p",
            "8",
            "--out",
            str(synth),
            "--read-cmd",
            "read_verilog -sv",
            "--top",
            "p_storage_bram_P8",
        ]
        write_main()
        (out / "yosys.log").write_text("Yosys\n   Number of cells: 1\n     LUT6 1\n")
        (out / "netlist.json").write_text('{"modules": {}}\n')
        (out / "nextpnr.log").write_text((FIXTURES / "timing_pass_routed.log").read_text())
        (out / "routed.json").write_text('{"overutilized": 0}\n')
        rec = build_receipt(
            style="bram",
            p=8,
            dest=td_path / "dest.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="PILOT7",
            partition="development",
        )
        closure = (rec.get("configuration") or {}).get("source_closure") or []
        names = {Path(row["path"]).name for row in closure}
        assert "weight_free_read_p.sv" in names
        assert rec.get("synthesis_manifest", {}).get("sha256")
        assert rec.get("git_dirty") is not None


def main() -> None:
    test_write_synth_ys_emits_manifest_matching_sources()
    test_receipt_write_refuses_overwrite_without_force()
    test_build_receipt_honors_synthesis_manifest()
    print("synthesis provenance checks passed")


if __name__ == "__main__":
    main()