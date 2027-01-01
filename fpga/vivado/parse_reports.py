#!/usr/bin/env python3
"""Extract utilization and timing from Vivado post-route reports."""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Any


@dataclass(frozen=True)
class VivadoUtilization:
    slice_luts: int
    slice_ff: int
    ramb36: int
    ramb18: int
    lut_as_memory: int
    distributed_ram_cells: int
    raw_lines: dict[str, int]


def _int_after(label: str, text: str) -> int | None:
    # Vivado post-synth table may suffix labels with '*' (e.g. Slice LUTs*).
    esc = re.escape(label).replace(r"\*", r"\*?")
    m = re.search(rf"\|\s*{esc}\s*\|\s*(\d+)\s*\|", text, re.I)
    if m:
        return int(m.group(1))
    m = re.search(rf"{re.escape(label)}[:\s]+(\d+)", text, re.I)
    return int(m.group(1)) if m else None


def parse_utilization(path: Path) -> VivadoUtilization:
    text = path.read_text(errors="replace")
    slice_luts = (
        _int_after("Slice LUTs*", text)
        or _int_after("Slice LUTs", text)
        or _int_after("CLB LUTs", text)
        or 0
    )
    slice_ff = _int_after("Slice Registers", text) or _int_after("CLB Registers", text) or 0
    ramb36 = _int_after("Block RAM Tile", text) or _int_after("RAMB36/FIFO", text) or 0
    ramb18 = _int_after("RAMB18", text) or 0
    lut_mem = _int_after("LUT as Memory", text) or 0
    dist = 0
    for name in ("RAMD64E", "RAMD32M", "RAMD16", "RAMS64E", "RAMS32", "RAMS16"):
        dist += _int_after(name, text) or 0
    raw: dict[str, int] = {}
    for m in re.finditer(r"\|\s*([A-Za-z0-9 /]+?)\s*\|\s*(\d+)\s*\|", text):
        key = m.group(1).strip()
        if key and key not in raw:
            raw[key] = int(m.group(2))
    return VivadoUtilization(
        slice_luts=slice_luts,
        slice_ff=slice_ff,
        ramb36=ramb36,
        ramb18=ramb18,
        lut_as_memory=lut_mem,
        distributed_ram_cells=dist,
        raw_lines=raw,
    )


def parse_timing_fmax_mhz(path: Path, *, default_period_ns: float = 10.0) -> dict[str, Any]:
    text = path.read_text(errors="replace")
    period_ns = default_period_ns
    wns_ns: float | None = None
    for line in text.splitlines():
        # Post-route summary table row: clk  WNS  TNS  ...
        if re.match(r"^clk\s+-?\d", line):
            parts = line.split()
            try:
                wns_ns = float(parts[1])
                break
            except (IndexError, ValueError):
                continue
    for line in text.splitlines():
        if "u_unit.clk" in line:
            parts = line.split()
            nums = [p for p in parts if re.match(r"^-?\d+\.?\d*$", p)]
            if len(nums) >= 1:
                try:
                    period_ns = float(nums[0])
                    break
                except ValueError:
                    continue
    m_period = re.search(r"period=([\d.]+)ns", text)
    if m_period:
        period_ns = float(m_period.group(1))
    if wns_ns is None:
        m = re.search(r"WNS\(ns\)\s+(-?\d+\.?\d*)", text)
        if m:
            wns_ns = float(m.group(1))
        m2 = re.search(r"Required Time\s+(-?\d+\.?\d*)ns", text)
        if m2 and period_ns == default_period_ns:
            period_ns = float(m2.group(1))
    if wns_ns is None:
        return {
            "postroute_fmax_mhz": None,
            "wns_ns": None,
            "period_ns": period_ns,
            "timing_met": None,
            "label": "vivado_timed",
        }
    achieved_period = period_ns - wns_ns
    fmax = (1000.0 / achieved_period) if achieved_period > 0 else None
    return {
        "postroute_fmax_mhz": round(fmax, 2) if fmax is not None else None,
        "wns_ns": wns_ns,
        "period_ns": period_ns,
        "timing_met": wns_ns >= 0,
        "label": "vivado_timed",
    }


def _parse_timing_path_blocks(text: str) -> list[dict[str, Any]]:
    """Parse Vivado report_timing path sections (slack, delay, logic levels)."""
    blocks = re.split(r"(?=^\d+\s*\|)", text, flags=re.MULTILINE)
    paths: list[dict[str, Any]] = []
    for blk in blocks:
        if "Data Path Delay" not in blk and "Slack" not in blk:
            continue
        entry: dict[str, Any] = {}
        m = re.search(r"Slack\s*\((MET|VIOLATED)\)\s*:\s*(-?[\d.]+)\s*ns", blk)
        if m:
            entry["slack_ns"] = float(m.group(2))
            entry["timing_met"] = m.group(1) == "MET"
        m = re.search(r"Data Path Delay:\s*([\d.]+)\s*ns", blk)
        if m:
            entry["data_path_delay_ns"] = float(m.group(1))
        m = re.search(r"Logic Levels:\s*(\d+)", blk)
        if m:
            entry["logic_levels"] = int(m.group(1))
        m = re.search(r"Source:\s+(\S+)", blk)
        if m:
            entry["source"] = m.group(1)
        m = re.search(r"Destination:\s+(\S+)", blk)
        if m:
            entry["destination"] = m.group(1)
        if entry:
            paths.append(entry)
    return paths


def parse_stall_backpressure_reports(report_dir: Path) -> dict[str, Any]:
    """Parse stall_bp_* reports from matched_v2_write_stall_backpressure_reports."""
    through_p = report_dir / "stall_bp_through_req_ready.rpt"
    rsp_through_p = report_dir / "stall_bp_through_rsp_and_req.rpt"
    wns_p = report_dir / "stall_bp_wns_path.rpt"
    evidence_p = report_dir / "stall_bp_netlist_evidence.rpt"
    endpoints_p = report_dir / "stall_bp_from_launch_endpoints.rpt"
    if not through_p.is_file() and not evidence_p.is_file():
        return {"present": False}
    through_text = through_p.read_text(errors="replace") if through_p.is_file() else ""
    rsp_through_text = rsp_through_p.read_text(errors="replace") if rsp_through_p.is_file() else ""
    wns_text = wns_p.read_text(errors="replace") if wns_p.is_file() else ""
    evidence = evidence_p.read_text(errors="replace") if evidence_p.is_file() else ""
    through_paths = _parse_timing_path_blocks(through_text)
    rsp_through_paths = _parse_timing_path_blocks(rsp_through_text)
    primary_report = "stall_bp_through_req_ready.rpt"
    if rsp_through_paths:
        through_paths = rsp_through_paths
        primary_report = "stall_bp_through_rsp_and_req.rpt"
    elif through_paths:
        primary_report = "stall_bp_through_req_ready.rpt"
    wns_paths = _parse_timing_path_blocks(wns_text)
    wns_slack = wns_paths[0].get("slack_ns") if wns_paths else None
    wns_dest = wns_paths[0].get("destination") if wns_paths else None
    best = max(through_paths, key=lambda p: p.get("slack_ns", -1e9), default=None)
    is_wns = bool(
        best
        and wns_slack is not None
        and best.get("slack_ns") is not None
        and abs(float(best["slack_ns"]) - float(wns_slack)) < 0.02
    )
    stim_ff = "rsp_ready_reg" in evidence
    comb_rsp = "primitive=LUT" in evidence or "primitive=BD" in evidence or not stim_ff
    out: dict[str, Any] = {
        "present": True,
        "probe": "launch_through_req_ready_to_handshake_regs",
        "primary_timing_report": primary_report,
        "rsp_and_req_through_paths": rsp_through_paths[:3] if rsp_through_paths else [],
        "paths_through_req_ready": len(through_paths),
        "best_through_path": best,
        "wns_slack_ns": wns_slack,
        "through_path_is_wns": is_wns if through_paths else None,
        "netlist_evidence_excerpt": evidence[:2000] if evidence else None,
        "vivado_result": "no_timing_paths_found"
        if "No timing paths found" in through_text and not through_paths
        else ("paths_reported" if through_paths else "inconclusive"),
        "launch_style": "rsp_ready_reg_ff" if stim_ff else "comb_glue_rsp_ready",
        "label": "vivado_timed",
    }
    if endpoints_p.is_file():
        ep_paths = _parse_timing_path_blocks(endpoints_p.read_text(errors="replace"))
        out["endpoints_from_launch_best_slack_ns"] = (
            max((p.get("slack_ns", -1e9) for p in ep_paths), default=None)
            if ep_paths
            else None
        )
    return out


def parse_stall_rsp_ready_to_req_ready(path: Path) -> dict[str, Any]:
    """Parse report_timing rsp_ready -> req_ready (combinational backpressure) on u_unit."""
    if not path.is_file():
        return {"present": False}
    text = path.read_text(errors="replace")
    if "No timing paths found" in text:
        return {
            "present": True,
            "path": "rsp_ready_to_req_ready_combinational",
            "report_file": path.name,
            "vivado_result": "no_timing_paths_found",
            "data_path_delay_ns_max": None,
            "slack_ns_best": None,
            "paths_reported": 0,
            "label": "vivado_timed",
        }
    delays: list[float] = []
    slacks: list[float] = []
    for m in re.finditer(r"Data Path Delay:\s*([\d.]+)\s*ns", text):
        delays.append(float(m.group(1)))
    for m in re.finditer(r"Slack \(MET\)\s*:\s*([\d.]+)\s*ns", text):
        slacks.append(float(m.group(1)))
    for m in re.finditer(r"Slack \(VIOLATED\)\s*:\s*(-?[\d.]+)\s*ns", text):
        slacks.append(float(m.group(1)))
    out: dict[str, Any] = {
        "present": True,
        "path": "rsp_ready_to_req_ready_combinational",
        "report_file": path.name,
        "data_path_delay_ns_max": max(delays) if delays else None,
        "slack_ns_best": max(slacks) if slacks else None,
        "paths_reported": len(delays) or None,
        "label": "vivado_timed",
    }
    return out


def primitive_counts_from_util(util: VivadoUtilization) -> dict[str, int]:
    out: dict[str, int] = {}
    if util.ramb36:
        out["RAMB36E1"] = util.ramb36
    if util.ramb18:
        out["RAMB18E1"] = util.ramb18
    if util.distributed_ram_cells:
        out["distributed_ram"] = util.distributed_ram_cells
    if util.lut_as_memory:
        out["lut_as_memory"] = util.lut_as_memory
    return out