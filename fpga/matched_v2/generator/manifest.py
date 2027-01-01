"""Synthesis / simulation fileset manifest for one matched_v2 cell."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.op_layout import OpLayout

ROOT = Path(__file__).resolve().parents[3]
RTL = ROOT / "fpga" / "matched_v2" / "rtl"
SHARED = ROOT / "fpga" / "rtl"


def _rel(path: Path, repo_root: Path) -> str:
    path = path.resolve()
    repo_root = repo_root.resolve()
    return path.relative_to(repo_root).as_posix()


def build_manifest(
    *,
    family: str,
    p: int,
    out_dir: Path,
    layout: OpLayout,
    verilator_defs: list[str],
    synth_defs: list[str],
    repo_root: Path | None = None,
) -> dict[str, Any]:
    repo_root = (repo_root or ROOT).resolve()
    rtl_dir = repo_root / "fpga" / "matched_v2" / "rtl"
    shared_dir = repo_root / "fpga" / "rtl"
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
        "generated": [_rel(pth, repo_root) for pth in gen_files],
        "rtl": [_rel(pth, repo_root) for pth in static],
        "include_dirs": [_rel(out_dir, repo_root)],
        "verilator_defines": verilator_defs,
        "synthesis_defines": synth_defs,
        "ooc_top_module": f"matched_v2_{family}_P{p}",
        "ooc_dynready_top_module": f"matched_v2_{family}_P{p}_dynready",
    }