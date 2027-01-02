"""Synthesis / simulation fileset manifest for one matched_v2 cell."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.op_layout import OpLayout

ROOT = Path(__file__).resolve().parents[3]
RTL = ROOT / "fpga" / "matched_v2" / "rtl"
SHARED = ROOT / "fpga" / "rtl"


def build_manifest(
    *,
    family: str,
    p: int,
    out_dir: Path,
    layout: OpLayout,
    verilator_defs: list[str],
    synth_defs: list[str],
    synth_profile: str = "canonical",
) -> dict[str, Any]:
    rtl_dir = ROOT / "fpga" / "matched_v2" / "rtl"
    shared_dir = ROOT / "fpga" / "rtl"
    gen_files: list[Path] = [out_dir / f"top_{family}_P{p}.sv"]
    if family == "init_p":
        gen_files.append(out_dir / f"weight_init_p_P{p}.sv")
    elif family == "init_s":
        gen_files.append(out_dir / f"weight_init_s_P{p}.sv")
    elif family == "logic":
        gen_files.append(out_dir / f"weight_logic_inferred_P{p}.sv")
    if family in ("bram", "lutram"):
        gen_files.extend([out_dir / "word_hex.svh", out_dir / f"weight_words_P{p}.hex"])

    static = [
        rtl_dir / "matched_weight_unit.sv",
        rtl_dir / "matched_weight_storage.sv",
        shared_dir / "lut6_trit_cell.sv",
        shared_dir / "ternary_mac_p.sv",
    ]

    return {
        "schema": "matched_v2_synthesis_manifest_v1",
        "family": family,
        "p": p,
        "layout": "S0_OP",
        "n_trits": layout.n_trits,
        "depth_words": layout.depth_words,
        "addr_w": layout.addr_w,
        "generated": [str(pth) for pth in gen_files],
        "rtl": [str(pth) for pth in static],
        "include_dirs": [str(out_dir)],
        "verilator_defines": verilator_defs,
        "synthesis_defines": synth_defs,
        "synthesis_profile": synth_profile,
        "ooc_top_module": f"matched_v2_{family}_P{p}",
        "ooc_dynready_top_module": f"matched_v2_{family}_P{p}_dynready",
    }