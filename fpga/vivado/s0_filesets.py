#!/usr/bin/env python3
"""Exact Vivado source closures for S0 workloads (no RTL globs, no simulation ROM)."""

from __future__ import annotations

import hashlib
from pathlib import Path
from typing import Any

from fpga.box_queue.clock_manifest import target_mhz_from_period_ns

ROOT = Path(__file__).resolve().parents[2]
RTL = ROOT / "fpga" / "rtl"
GEN = ROOT / "fpga" / "gen"
CONSTRAINTS = ROOT / "fpga" / "constraints"
P_GEN = GEN / "p_storage"

# Behavioral weight ROM for Verilator only — must never enter vendor synthesis filesets.
FORBIDDEN_SOURCE_BASENAMES = frozenset(
    {
        "weight_rom_mem.sv",
    }
)

PRIMARY_PART = "xc7a200tsbg484-1"
SECONDARY_PART_E22 = "xc7a100tcsg324-1"
WRONG_PART_FBG676 = "xc7a200tfbg676-1"

# S0 storage_realization → emit/style key for OOC tops under fpga/gen/p_storage/.
STORAGE_TO_EMIT_STYLE: dict[str, str] = {
    "INIT-P": "init_p",
    "INIT-S": "init_s",
    "LOGIC": "logic_inferred",
    "LUTRAM": "dist",
    "BRAM": "bram",
    "FREE": "free",
}


def _assert_allowed(paths: list[Path]) -> list[str]:
    out: list[str] = []
    for p in paths:
        if p.name in FORBIDDEN_SOURCE_BASENAMES:
            raise ValueError(f"forbidden simulation-only source: {p}")
        if not p.is_file():
            raise FileNotFoundError(p)
        out.append(str(p.resolve()))
    return out


def integrated_nexys_sources(*, rom_sv: Path | None = None) -> dict[str, Any]:
    """Manifest closure for chip_top_nexys_video (integrated INIT LUT ROM)."""
    rom = rom_sv or (GEN / "weight_rom_lut.sv")
    verilog = _assert_allowed(
        [
            RTL / "q16_div.sv",
            RTL / "q16_sqrt.sv",
            RTL / "chip_core.sv",
            RTL / "nexys_clk_shell.sv",
            RTL / "nexys_reset_ctrl.sv",
            RTL / "uart_phy.sv",
            RTL / "taalas_counters.sv",
            RTL / "taalas_protocol_v2.sv",
            RTL / "uart_axis.sv",
            RTL / "uart_axis_rearm.sv",
            RTL / "reset_sync.sv",
            RTL / "chip_top_nexys_video.sv",
            rom,
        ]
    )
    return {
        "top": "chip_top_nexys_video",
        "part": PRIMARY_PART,
        "board_part": "digilentinc.com:nexys_video:part0:1.1",
        "sources_verilog": verilog,
        "include_dirs": [str(RTL.resolve()), str(GEN.resolve())],
        "constraints": [str((CONSTRAINTS / "nexys_video.xdc").resolve())],
        "verilog_defines": [],
        "generics": {},
    }


def bringup_sources(*, build_id: str = "32'h2026_1213") -> dict[str, Any]:
    return {
        "top": "nexys_bringup_board",
        "part": PRIMARY_PART,
        "board_part": "digilentinc.com:nexys_video:part0:1.1",
        "sources_verilog": _assert_allowed(
            [
                RTL / "nexys_clk_shell.sv",
                RTL / "nexys_reset_ctrl.sv",
                RTL / "nexys_bringup_top.sv",
                RTL / "nexys_bringup_board.sv",
            ]
        ),
        "include_dirs": [str(RTL.resolve())],
        "constraints": [str((CONSTRAINTS / "nexys_bringup.xdc").resolve())],
        "verilog_defines": [],
        "generics": {"BUILD_ID": build_id},
    }


def _clock_constraints(period_ns: float = 10.0) -> dict[str, Any]:
    template = CONSTRAINTS / "p_storage_ooc.xdc"
    meta = {
        "period_ns": float(period_ns),
        "target_mhz": target_mhz_from_period_ns(period_ns),
        "template_path": str(template.resolve()),
        "template_sha256": None,
        "resolved_period_ns": None,
        "resolved_target_mhz": None,
    }
    if template.is_file():
        meta["template_sha256"] = hashlib.sha256(template.read_bytes()).hexdigest()
        meta["resolved_period_ns"] = meta["period_ns"]
        meta["resolved_target_mhz"] = meta["target_mhz"]
    return meta


def p_storage_ooc_sources(
    storage_or_style: str,
    p: int,
    *,
    part: str = PRIMARY_PART,
    period_ns: float = 10.0,
) -> dict[str, Any]:
    """OOC P-storage macro after fpga/p_storage/emit.py has run.

    Accepts either a sweep style (`lut`, `dist`, …) or an S0 `storage_realization`
    (`INIT-P`, `INIT-S`, `FREE`, …).
    """
    key = storage_or_style.strip()
    style_key = STORAGE_TO_EMIT_STYLE.get(key, key.lower())
    if style_key == "free":
        top = f"p_storage_free_P{p}"
        gen_top = P_GEN / f"top_free_P{p}.sv"
        defines: list[str] = ["WEIGHT_STORAGE_SLICE"]
        vlist = [
            RTL / "lut6_trit_cell.sv",
            RTL / "ternary_mac_p.sv",
            RTL / "weight_free_read_p.sv",
            RTL / "weight_unit_p.sv",
            RTL / "weight_storage_mem_p.sv",
            P_GEN / f"weight_const_fold_P{p}.sv",
            gen_top,
        ]
        return {
            "top": top,
            "part": part,
            "board_part": None,
            "sources_verilog": _assert_allowed(vlist),
            "include_dirs": [str(RTL.resolve()), str(P_GEN.resolve())],
            "constraints": [str((CONSTRAINTS / "p_storage_ooc.xdc").resolve())],
            "clock_constraints": _clock_constraints(period_ns),
            "verilog_defines": defines,
            "generics": {},
            "emit_style": style_key,
            "storage_realization": "FREE",
            "read_parallelism_p": p,
        }

    if style_key not in ("lut", "init_p", "dist", "bram", "const", "init_s", "logic_inferred"):
        raise ValueError(f"unknown storage or emit style {storage_or_style!r}")

    storage_realization = key if key in STORAGE_TO_EMIT_STYLE else None
    if storage_realization is None:
        rev = {v: k for k, v in STORAGE_TO_EMIT_STYLE.items()}
        storage_realization = rev.get(style_key, key.upper())

    top = f"p_storage_{style_key}_P{p}"
    gen_top = P_GEN / f"top_{style_key}_P{p}.sv"

    defines = ["WEIGHT_STORAGE_SLICE", "WEIGHT_STORAGE_YOSYS_OOC"]
    if style_key == "bram":
        defines.append("WEIGHT_STORAGE_FORCE_BLOCK_RAM")
    if style_key in ("lut", "init_p", "init_s"):
        defines.append("WEIGHT_STORAGE_YOSYS_PRIM")
    vlist: list[Path] = [
        RTL / "lut6_trit_cell.sv",
        RTL / "ternary_mac_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "weight_storage_mem_p.sv",
    ]
    if style_key == "lut":
        defines.append("WEIGHT_STORAGE_USE_GEN_LUT")
        vlist.append(P_GEN / f"weight_lut_read_P{p}.sv")
        vlist.extend([P_GEN / f"weight_const_fold_P{p}.sv", gen_top])
    elif style_key == "init_p":
        defines.append("WEIGHT_STORAGE_USE_GEN_INIT_P")
        vlist.append(P_GEN / f"weight_init_p_P{p}.sv")
        vlist.extend([P_GEN / f"weight_const_fold_P{p}.sv", gen_top])
    elif style_key == "init_s":
        defines.append("WEIGHT_STORAGE_USE_GEN_INIT_S")
        vlist.extend(
            [
                P_GEN / f"weight_init_s_P{p}.sv",
                P_GEN / f"weight_init_s_read_P{p}.sv",
                P_GEN / f"weight_const_fold_P{p}.sv",
                gen_top,
            ]
        )
    elif style_key == "logic_inferred":
        defines.append("WEIGHT_STORAGE_USE_GEN_LOGIC")
        vlist.extend(
            [
                P_GEN / f"weight_logic_inferred_P{p}.sv",
                P_GEN / f"weight_logic_trit_read_P{p}.sv",
                gen_top,
            ]
        )
    else:
        vlist.extend([P_GEN / f"weight_const_fold_P{p}.sv", gen_top])
    word_hex = P_GEN / f"weight_words_P{p}.hex"
    if word_hex.is_file():
        hdr = P_GEN / "word_hex.svh"
        want = chr(96) + 'define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%d.hex"' % p + "\n"
        if not hdr.is_file() or hdr.read_text() != want:
            hdr.write_text(want)
        defines.extend(["WEIGHT_STORAGE_USE_WORD_HEX", "WEIGHT_STORAGE_SLICE"])
    return {
        "top": top,
        "part": part,
        "board_part": None,
        "sources_verilog": _assert_allowed(vlist),
        "include_dirs": [str(RTL.resolve()), str(P_GEN.resolve())],
        "constraints": [str((CONSTRAINTS / "p_storage_ooc.xdc").resolve())],
        "clock_constraints": _clock_constraints(period_ns),
        "verilog_defines": defines,
        "generics": {},
        "emit_style": style_key,
        "storage_realization": storage_realization,
        "read_parallelism_p": p,
    }


def validate_fileset(doc: dict[str, Any]) -> None:
    part = str(doc.get("part", ""))
    if part == WRONG_PART_FBG676:
        raise ValueError(f"accidental FBG676 target {part}")
    for key in ("sources_verilog", "sources"):
        if key not in doc:
            continue
        paths = doc[key]
        if isinstance(paths, list):
            for raw in paths:
                base = Path(str(raw)).name
                if base in FORBIDDEN_SOURCE_BASENAMES:
                    raise ValueError(f"behavioral ROM in fileset: {raw}")
    if doc.get("storage_realization") == "LOGIC" and doc.get("emit_style") in ("lut", "const"):
        raise ValueError("LOGIC treatment must not use INIT LUT macro or const-fold closure")
    if doc.get("storage_realization") == "INIT-S" and doc.get("top", "").startswith("p_storage_lut_"):
        raise ValueError("INIT-S treatment must not reuse INIT-P top module name")
    if "clock_constraints" in doc:
        clocks = doc.get("clock_constraints") or {}
        if clocks.get("resolved_target_mhz") is None or clocks.get("resolved_period_ns") is None:
            raise ValueError("clock_constraints must include resolved period and target MHz")
    if doc.get("top") == "chip_top_nexys_video":
        names = {Path(p).name for p in doc.get("sources_verilog", [])}
        if "weight_rom_mem.sv" in names:
            raise ValueError("integrated Nexys fileset includes simulation ROM")