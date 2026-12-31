#!/usr/bin/env python3
"""Write results/nexys_fullchip_cloudvm_seed1.json from a cloud full-chip run."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import time
from pathlib import Path

from fpga.box_queue.route_log import analyze_nextpnr_files


def read_time(path: Path) -> dict:
    if not path.is_file():
        return {}
    text = path.read_text(encoding="utf-8", errors="replace")
    wall = None
    m = re.search(r"Elapsed \(wall clock\) time \(h:mm:ss or m:ss\): (\d+):(\d{2}):(\d{2})", text)
    if m:
        wall = int(m.group(1)) * 3600 + int(m.group(2)) * 60 + int(m.group(3))
    else:
        m = re.search(r"Elapsed \(wall clock\) time \(h:mm:ss or m:ss\): (\d+):(\d{2})", text)
        if m:
            wall = int(m.group(1)) * 60 + int(m.group(2))
    rss = re.search(r"Maximum resident set size \(kbytes\): (\d+)", text)
    return {
        "wall_seconds": wall,
        "peak_rss_kib": int(rss.group(1)) if rss else None,
    }


def tool_line(cmd: str) -> str:
    try:
        out = subprocess.check_output(cmd, shell=True, text=True, stderr=subprocess.STDOUT)
        return out.strip().splitlines()[0] if out.strip() else "unverified"
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unverified"


def git_head(root: Path) -> str:
    try:
        return subprocess.check_output(
            ["git", "-C", str(root), "rev-parse", "HEAD"], text=True
        ).strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unverified"


def sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--run-dir", type=Path, required=True)
    ap.add_argument("--status", required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--threads", type=int, required=True)
    ap.add_argument("--openxc7-rev", required=True)
    ap.add_argument("--vm-spec", type=Path)
    ap.add_argument("--start-epoch", type=int, required=True)
    ap.add_argument("--flow-log", type=Path)
    args = ap.parse_args()

    root = Path(__file__).resolve().parents[1]
    out = args.run_dir
    place_log = out / "nextpnr-place.log"
    route_log = out / "nextpnr-route.log"
    routed_json = out / "chip_routed.json"

    place_analysis = None
    if place_log.is_file():
        place_analysis = analyze_nextpnr_files(
            place_log, target_mhz=25.0, routed_json=None, exit_code=0
        )

    route_rc = 0
    route_analysis: dict = {
        "route_completed": False,
        "route_legal": None,
        "wire_overuse": None,
        "router2_final": None,
        "note": "no nextpnr route log",
    }
    if route_log.is_file():
        if "Killed" in route_log.read_text(encoding="utf-8", errors="replace"):
            route_rc = 137
        route_analysis = analyze_nextpnr_files(
            route_log,
            target_mhz=25.0,
            routed_json=routed_json if routed_json.is_file() else None,
            exit_code=route_rc,
        )

    status = args.status
    if status == "routed" and not route_analysis.get("route_completed"):
        status = "route_incomplete"
    if status in ("failed_memcap", "failed"):
        if (out / "yosys.time").is_file() and not (out / "chip.json").is_file():
            status = "failed"
        elif status == "failed_memcap":
            status = "failed"

    fmax = None
    fmax_label = None
    if route_analysis.get("route_completed") and route_analysis.get("routed_fmax_mhz") is not None:
        fmax = route_analysis["routed_fmax_mhz"]
        fmax_label = "nextpnr-timed post-route"
    elif place_analysis and place_analysis.get("preroute_fmax_mhz") is not None:
        fmax = place_analysis["preroute_fmax_mhz"]
        fmax_label = "nextpnr-timed post-place pre-route estimate"
    elif place_analysis and place_analysis.get("clocks"):
        fmax = place_analysis["clocks"][0].get("reported_fmax_mhz")
        fmax_label = "nextpnr-timed post-place pre-route estimate"

    vm = json.loads(args.vm_spec.read_text()) if args.vm_spec and args.vm_spec.is_file() else None

    doc = {
        "schema": "nexys-fullchip-cloudvm-v1",
        "status": status,
        "design": "chip_top_nexys_video",
        "part": "xc7a200tsbg484-1",
        "board": "Digilent Nexys Video (XC7A200T-1SBG484C)",
        "implementation_seed": args.seed,
        "nextpnr_threads": args.threads,
        "core_clock_target_mhz": 25.0,
        "router2_final": route_analysis.get("router2_final"),
        "wire_overuse": route_analysis.get("wire_overuse"),
        "fmax_mhz": fmax,
        "fmax_label": fmax_label,
        "route_completed": route_analysis.get("route_completed"),
        "route_legal": route_analysis.get("route_legal"),
        "timing_met": route_analysis.get("timing_met"),
        "toolchain": {
            "openxc7_flake_rev": args.openxc7_rev,
            "yosys": tool_line("yosys -V"),
            "nextpnr": tool_line("nextpnr-xilinx --version"),
        },
        "vm_spec": vm,
        "git_commit": git_head(root),
        "wall_seconds_total": int(time.time()) - args.start_epoch,
        "runtime": {
            "yosys": read_time(out / "yosys.time"),
            "nextpnr_place": read_time(out / "nextpnr-place.time"),
            "nextpnr_route": read_time(out / "nextpnr-route.time"),
        },
        "artifacts": {
            "run_dir": str(out),
            "chip_bit_sha256": sha256_file(out / "chip.bit"),
            "flow_log": str(args.flow_log) if args.flow_log else None,
        },
        "note": "fmax is nextpnr-timed EDA only, never board-measured.",
        "route_analysis": route_analysis,
        "place_analysis": place_analysis,
    }
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"wrote {args.out}")


if __name__ == "__main__":
    main()