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
    m = re.search(rf"\|\s*{re.escape(label)}\s*\|\s*(\d+)\s*\|", text, re.I)
    if m:
        return int(m.group(1))
    m = re.search(rf"{re.escape(label)}[:\s]+(\d+)", text, re.I)
    return int(m.group(1)) if m else None


def parse_utilization(path: Path) -> VivadoUtilization:
    text = path.read_text(errors="replace")
    slice_luts = _int_after("Slice LUTs", text) or _int_after("CLB LUTs", text) or 0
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