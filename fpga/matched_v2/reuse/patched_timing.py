#!/usr/bin/env python3
"""Re-time a patched design: netlist INIT patch + nextpnr re-route at fixed seed."""

from __future__ import annotations

import json
import os
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Any

from fpga.box_queue.route_log import analyze_nextpnr_log
from fpga.matched_v2.reuse.content_patch import patch_routed_json, write_patched


def _implementation_seed(parent_run: Path) -> int | None:
    summary = parent_run / "status_summary.json"
    if summary.is_file():
        doc = json.loads(summary.read_text())
        sci = doc.get("scientific_inputs") or {}
        return (
            doc.get("implementation_seed")
            or sci.get("implementation_seed")
            or (doc.get("recipe") or {}).get("implementation_seed")
        )
    return None


def retime_patched_netlist(
    *,
    parent_run: Path,
    donor_run: Path,
    family: str,
    out_dir: Path,
    chipdb: str | None = None,
    timeout_s: int = 3600,
) -> dict[str, Any]:
    """
    nextpnr cannot load an existing routed.json for report-only timing (crashes with
    std::out_of_range). Surrogate: patch synthesis netlist INIT from donor, re-run full
  place+route at the parent's implementation seed; compare fmax to parent route log.
    """
    netlist = parent_run / "netlist.json"
    xdc = parent_run / "ooc.xdc"
    if not netlist.is_file() or not xdc.is_file():
        return {"ok": False, "label": "unverified", "error": "missing netlist.json or ooc.xdc"}
    seed = _implementation_seed(parent_run)
    if seed is None:
        return {"ok": False, "label": "unverified", "error": "could not read implementation_seed"}

    src = json.loads(netlist.read_text())
    don = json.loads((donor_run / "netlist.json").read_text())
    patched_doc, patch_rep = patch_routed_json(src, don, family=family)
    out_dir.mkdir(parents=True, exist_ok=True)
    patched_netlist = out_dir / "patched_netlist.json"
    write_patched(patched_netlist, patched_doc)
    log_path = out_dir / "patched_nextpnr.log"
    routed_out = out_dir / "patched_routed.json"

    chipdb = chipdb or os.environ.get("CHIPDB", "")
    if not chipdb or not Path(chipdb).is_file():
        return {
            "ok": False,
            "label": "unverified",
            "error": "CHIPDB not set or missing",
            "patched_netlist": str(patched_netlist),
        }

    # Target MHz from parent log header or default 100.
    target_mhz = 100.0
    parent_log = parent_run / "nextpnr.log"
    if parent_log.is_file():
        import re

        m = re.search(r"--freq (\d+(?:\.\d+)?)", parent_log.read_text(errors="replace"))
        if m:
            target_mhz = float(m.group(1))

    cmd = [
        "nextpnr-xilinx",
        "--xdc",
        str(xdc),
        "--freq",
        str(target_mhz),
        "--timing-allow-fail",
        "--placer",
        "static",
        "--router",
        "router2",
        "--seed",
        str(seed),
        "--chipdb",
        chipdb,
        "--json",
        str(patched_netlist),
        "--write",
        str(routed_out),
        "--fasm",
        str(out_dir / "patched_routed.fasm"),
    ]
    t_route = time.perf_counter()
    try:
        proc = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=timeout_s,
            check=False,
        )
        log_path.write_text(proc.stdout + proc.stderr, errors="replace")
    except subprocess.TimeoutExpired:
        return {
            "ok": False,
            "label": "unverified",
            "error": f"nextpnr timed out after {timeout_s}s",
            "patched_netlist": str(patched_netlist),
        }

    analyzed = analyze_nextpnr_log(
        log_path.read_text(errors="replace"),
        target_mhz=target_mhz,
        routed_json_path=routed_out if routed_out.is_file() else None,
        exit_code=proc.returncode,
    )
    parent_fmax = None
    if parent_log.is_file():
        pan = analyze_nextpnr_log(
            parent_log.read_text(errors="replace"),
            target_mhz=target_mhz,
            routed_json_path=parent_run / "routed.json",
            exit_code=0,
        )
        parent_fmax = pan.get("routed_fmax_mhz")

    patched_fmax = analyzed.get("routed_fmax_mhz")
    delta = None
    if patched_fmax is not None and parent_fmax is not None:
        delta = round(float(patched_fmax) - float(parent_fmax), 3)
    reroute_wall_s = round(time.perf_counter() - t_route, 3)
    return {
        "ok": proc.returncode == 0 and patched_fmax is not None,
        "patched_netlist_reroute_wall_s": reroute_wall_s,
        "patched_netlist_reroute_fmax_mhz": patched_fmax,
        "parent_full_route_fmax_mhz": parent_fmax,
        "patched_minus_parent_mhz": delta,
        "implementation_seed": seed,
        "nextpnr_exit": proc.returncode,
        "note": (
            "nextpnr has no working report-only path on pre-routed JSON in openXC7 build; "
            "timing uses INIT-patched netlist.json full re-place+route at same seed."
        ),
        "routed_json_retime_attempted": False,
        "routed_json_retime_error": "nextpnr --json routed.json --no-place/--no-route raises std::out_of_range",
        "patch_report": patch_rep,
        "log": str(log_path),
        "patched_netlist": str(patched_netlist),
        "label": "nextpnr_timed",
    }


def try_routed_json_retime_once(parent_run: Path) -> dict[str, Any]:
    """Document single-shot failure of report-only on routed JSON (for audit trail)."""
    routed = parent_run / "routed.json"
    if not routed.is_file():
        return {"attempted": False, "reason": "no routed.json"}
    chipdb = os.environ.get("CHIPDB", "")
    xdc = parent_run / "ooc.xdc"
    if not chipdb or not xdc.is_file():
        return {"attempted": False, "reason": "missing CHIPDB or xdc"}
    with tempfile.TemporaryDirectory(prefix="ext2_retime_") as td:
        log = Path(td) / "retime.log"
        cmd = [
            "nextpnr-xilinx",
            "--xdc",
            str(xdc),
            "--freq",
            "100",
            "--timing-allow-fail",
            "--chipdb",
            chipdb,
            "--json",
            str(routed),
            "--no-route",
            "--report",
            str(Path(td) / "timing.json"),
        ]
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=120, check=False)
        log.write_text(proc.stdout + proc.stderr, errors="replace")
        crashed = "std::out_of_range" in log.read_text(errors="replace") or proc.returncode != 0
    return {
        "attempted": True,
        "exit_code": proc.returncode,
        "crashed": crashed,
        "label": "unverified",
    }