#!/usr/bin/env python3
"""make artifact-quick driver: fast AE checks with per-stage receipts (<1 h laptop)."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(SCRIPTS))

from receipt_lib import ReceiptWriter, run_stage  # noqa: E402

PY = sys.executable


def _must(stage: str, argv: list[str], **kw) -> None:
    rc = run_stage(stage, argv, **kw)
    if rc != 0:
        raise SystemExit(f"stage {stage} failed with exit {rc}")


def main() -> None:
    w = ReceiptWriter("artifact_quick_start")
    w.set_command([PY, str(ROOT / "scripts" / "artifact_quick.py")])
    w.add_input("toolchain/pins.json")
    start = w.finish(exit_code=0)

    tests = [
        ([PY, str(ROOT / "model" / "test_reference.py")], ["model/checkpoint/model.safetensors"], []),
        ([PY, str(ROOT / "model" / "test_logit_agreement.py")], ["model/checkpoint/model.safetensors"], []),
        ([PY, str(ROOT / "physical" / "test_hier.py")], [], []),
        ([PY, str(ROOT / "eval" / "test_efficiency.py")], [], []),
        ([PY, str(ROOT / "eval" / "test_scaling.py")], [], ["results/scaling.json"]),
        ([PY, str(ROOT / "eval" / "test_pack_study.py")], ["results/pack_study.json"], []),
        ([PY, str(ROOT / "eval" / "test_box_queue.py")], [], []),
    ]
    for idx, (argv, ins, outs) in enumerate(tests):
        _must(
            f"artifact_quick_test_{idx}",
            argv,
            inputs=ins,
            outputs=[(o, None) for o in outs],
            parent=start,
        )

    _must(
        "artifact_quick_compile",
        [PY, str(ROOT / "compile" / "compile_tiny.py")],
        inputs=["model/checkpoint/model.safetensors"],
        outputs=[("runs/tiny/bundle/b0_gate/r0_c0.wmat", "wmat")],
        parent=start,
    )
    _must(
        "artifact_quick_rtl",
        [PY, str(ROOT / "model" / "test_rtl_logit_match.py")],
        inputs=["model/checkpoint/model.safetensors"],
        outputs=[("results/logit_bitexact_ci.json", "logit_ci")],
        parent=start,
    )
    _must(
        "artifact_quick_gen_lut",
        [PY, str(ROOT / "fpga" / "gen_model.py"), "--lut"],
        inputs=["runs/tiny/bundle/b0_gate/r0_c0.wmat"],
        outputs=[
            ("fpga/gen/weights.hex", "weights"),
            ("fpga/gen/weight_rom_lut.sv", "lut_rom"),
        ],
        parent=start,
    )
    if (ROOT / "fpga" / "gen" / "weight_rom_lut.sv").is_file():
        _must(
            "artifact_quick_lut_check",
            [
                PY,
                str(ROOT / "scripts" / "decode_init.py"),
                "--lut",
                "fpga/gen/weight_rom_lut.sv",
                "--check",
            ],
            inputs=["fpga/gen/weight_rom_lut.sv", "fpga/gen/weights.hex"],
            outputs=[],
            parent=start,
        )

    # OOC smoke: Yosys synthesis of the pack-study ROM when available.
    if subprocess.run(["which", "yosys"], check=False).returncode == 0:
        _must(
            "artifact_quick_ooc_yosys",
            [
                "yosys",
                "-p",
                "read_verilog -sv fpga/pack_study/rom4.sv; synth_xilinx -top rom4_vcc; stat",
            ],
            inputs=["fpga/pack_study/rom4.sv"],
            outputs=[],
            parent=start,
        )

    _must(
        "artifact_quick_manifest",
        [PY, str(ROOT / "fpga" / "box_queue" / "manifest.py"), "--write", "results/artifact_manifest.json"],
        inputs=["model/checkpoint/train_meta.json"],
        outputs=[("results/artifact_manifest.json", "manifest")],
        parent=start,
    )
    _must(
        "artifact_quick_storage_model",
        [PY, str(ROOT / "eval" / "storage_model.py")],
        inputs=["results/fpga_full_pack_seqdiv.json"],
        outputs=[("results/storage_model.json", "storage_model")],
        parent=start,
    )
    _must(
        "artifact_quick_figs",
        [PY, str(ROOT / "paper" / "figs" / "paper_pipeline.py")],
        inputs=["results/storage_model.json"],
        outputs=[("paper/figs/util.pdf", "fig")],
        parent=start,
    )
    rc = run_stage(
        "artifact_quick_verify",
        [PY, str(ROOT / "scripts" / "verify_receipts.py"), "--quick"],
        inputs=["results/artifact_manifest.json"],
        outputs=[],
        parent=start,
    )
    if rc != 0:
        raise SystemExit(rc)
    print("artifact-quick: ok")


if __name__ == "__main__":
    main()