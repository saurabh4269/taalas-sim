#!/usr/bin/env python3
"""Write results/nexys_fullchip_cloudvm_seed{N}.json from a cloud full-chip run directory."""

from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.box_queue.route_log import analyze_nextpnr_log  # noqa: E402


OPENXC7_REV = "68a64b2137d6229599ae149f43c8dfa43235cd26"
CORE_CONSTRAINT_MHZ = 25.0


def _read_time(path: Path) -> dict:
    if not path.is_file():
        return {}
    t = path.read_text()
    wall = None
    m = re.search(r"Elapsed \(wall clock\) time.*: ([0-9:]+)", t)
    if m:
        wall = m.group(1)
    rss = re.search(r"Maximum resident set size \(kbytes\): (\d+)", t)
    peak_kib = int(rss.group(1)) if rss else None
    return {"wall": wall, "peak_rss_kib": peak_kib}


def _tool_line(cmd: list[str]) -> str:
    try:
        out = subprocess.check_output(cmd, stderr=subprocess.STDOUT, text=True)
        return out.strip().splitlines()[0] if out.strip() else "unverified"
    except Exception:
        return "unverified"


def _parse_fmax_from_log(log: Path) -> dict | None:
    if not log.is_file():
        return None
    text = log.read_text()
    for m in re.finditer(
        r"Max frequency for clock '([^']+)':\s*([\d.]+)\s*MHz\s*\((PASS|FAIL)\s+at\s+([\d.inf]+)\s*MHz\)",
        text,
        re.I,
    ):
        clk, fmax, verdict, constraint = m.group(1), float(m.group(2)), m.group(3), m.group(4)
        if clk == "core_clk":
            return {
                "clock": clk,
                "nextpnr_timed_mhz": fmax,
                "constraint_mhz": float(constraint) if constraint.replace(".", "").isdigit() else constraint,
                "timing_met": verdict.upper() == "PASS",
            }
    return None


def _vm_spec() -> dict:
    spec: dict = {}
    try:
        spec["cpu_model"] = subprocess.check_output(
            ["bash", "-lc", "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2"],
            text=True,
        ).strip()
    except Exception:
        spec["cpu_model"] = "unverified"
    try:
        spec["nproc"] = int(subprocess.check_output(["nproc"], text=True).strip())
    except Exception:
        spec["nproc"] = None
    try:
        mem = subprocess.check_output(["free", "-b"], text=True).splitlines()[1].split()
        spec["mem_total_bytes"] = int(mem[1])
        spec["swap_total_bytes"] = int(
            subprocess.check_output(["free", "-b"], text=True).splitlines()[2].split()[1]
        )
    except Exception:
        spec["mem_total_bytes"] = spec["swap_total_bytes"] = None
    return spec


def write_receipt(
    *,
    out_dir: Path,
    seed: int,
    status_override: str | None = None,
    failure_note: str | None = None,
) -> Path:
    receipt_path = ROOT / "results" / f"nexys_fullchip_cloudvm_seed{seed}.json"
    place_log = out_dir / "nextpnr-place.log"
    route_log = out_dir / "nextpnr-route.log"
    routed_json = out_dir / "chip_routed.json"
    placed_json = out_dir / "chip_placed.json"
    bit_path = out_dir / "chip.bit"

    route_info = analyze_nextpnr_log(
        route_log.read_text() if route_log.is_file() else "",
        target_mhz=CORE_CONSTRAINT_MHZ,
        routed_json_path=routed_json,
    )
    place_fmax = _parse_fmax_from_log(place_log)
    route_fmax = _parse_fmax_from_log(route_log) if route_info.get("route_completed") else None

    if status_override:
        status = status_override
    elif route_info.get("route_completed") and route_info.get("route_legal"):
        status = "routed"
    elif route_info.get("failure_class") == "route_interrupted" or (
        route_log.is_file() and not route_info.get("route_completed")
    ):
        status = "route_incomplete"
    elif not (out_dir / "chip.json").is_file():
        status = "failed"
    else:
        status = "route_incomplete"

    bit_sha = None
    if bit_path.is_file():
        bit_sha = hashlib.sha256(bit_path.read_bytes()).hexdigest()

    last_iter = None
    if route_log.is_file():
        for m in re.finditer(
            r"iter=(\d+)\s+wires=\d+\s+overused=\d+\s+overuse=(\d+)",
            route_log.read_text(),
        ):
            last_iter = {"iteration": int(m.group(1)), "overuse": int(m.group(2))}

    receipt = {
        "schema": "taalas-nexys-fullchip-cloudvm-v1",
        "evidence_label": "measured_eda",
        "status": status,
        "implementation_seed": seed,
        "design": "chip_top_nexys_video",
        "board": "Digilent Nexys Video",
        "part": "xc7a200tsbg484-1",
        "commit": subprocess.check_output(
            ["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True
        ).strip(),
        "host": "cursor_cloud_vm",
        "vm_spec": _vm_spec(),
        "toolchain": {
            "openxc7_flake_rev": OPENXC7_REV,
            "yosys": _tool_line(["yosys", "-V"]),
            "nextpnr": _tool_line(["nextpnr-xilinx", "--version"]),
            "chipdb": "xc7a200tsbg484.bin",
        },
        "runtime": {
            "yosys": _read_time(out_dir / "yosys.time"),
            "nextpnr_place": _read_time(out_dir / "nextpnr-place.time"),
            "nextpnr_route": _read_time(out_dir / "nextpnr-route.time"),
            "router": (route_log.read_text().split("Running router")[-1][:8] if route_log.is_file() else None),
        },
        "router_state": {
            "last_iteration": last_iter,
            "wire_overuse": route_info.get("wire_overuse"),
            "route_completed": route_info.get("route_completed"),
            "route_legal": route_info.get("route_legal"),
        },
        "fmax_mhz": {
            "post_place_pre_route": (
                {
                    "label": "nextpnr-timed (post-place, pre-route estimate — not board-measured)",
                    **place_fmax,
                }
                if place_fmax
                else None
            ),
            "post_route": (
                {
                    "label": "nextpnr-timed (post-route — not board-measured)",
                    **route_fmax,
                }
                if route_fmax
                else None
            ),
        },
        "artifacts": {
            "dir": str(out_dir.relative_to(ROOT)),
            "chip_placed_json_sha256": (
                hashlib.sha256(placed_json.read_bytes()).hexdigest() if placed_json.is_file() else None
            ),
            "chip_routed_json": routed_json.is_file(),
            "chip_bit_sha256": bit_sha,
        },
        "comparison_prior_azure_seed_default": {
            "note": "Prior cloud run used default nextpnr seed (not seed 1); seed2 run is explicit replication",
            "route_incomplete_iter5_overuse": 22495,
            "post_place_pre_route_core_clk_mhz": 32.09,
        },
    }
    if failure_note:
        receipt["failure_note"] = failure_note

    receipt_path.parent.mkdir(parents=True, exist_ok=True)
    receipt_path.write_text(json.dumps(receipt, indent=2) + "\n")
    return receipt_path


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--out-dir", type=Path, required=True)
    ap.add_argument("--status", default=None)
    ap.add_argument("--note", default=None)
    args = ap.parse_args()
    path = write_receipt(
        out_dir=args.out_dir,
        seed=args.seed,
        status_override=args.status,
        failure_note=args.note,
    )
    print(path)


if __name__ == "__main__":
    main()