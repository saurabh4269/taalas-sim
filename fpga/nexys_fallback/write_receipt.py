#!/usr/bin/env python3
"""Receipt for Nexys fallback board implementation (measured_eda when route completes)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.box_queue.route_log import analyze_nextpnr_log  # noqa: E402


def parse_util(log_path: Path) -> dict:
    text = log_path.read_text(errors="replace") if log_path.is_file() else ""
    util: dict[str, str | int] = {}
    for line in text.splitlines():
        if "SLICE_LUTX" in line and "/" in line:
            util["SLICE_LUTX_line"] = line.strip()
            parts = line.split()
            for tok in parts:
                if "/" in tok and tok[0].isdigit():
                    used, total = tok.split("/", 1)
                    util["SLICE_LUTX_used"] = int(used.replace(",", ""))
                    util["SLICE_LUTX_total"] = int(total.replace(",", ""))
                    break
            break
        if "RAMB36E1" in line and "/" in line and "RAMB36E1_used" not in util:
            util["RAMB36E1_line"] = line.strip()
            for tok in line.split():
                if "/" in tok and tok[0].isdigit():
                    used, total = tok.split("/", 1)
                    util["RAMB36E1_used"] = int(used.replace(",", ""))
                    util["RAMB36E1_total"] = int(total.replace(",", ""))
                    break
    return util


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--run-dir", type=Path, required=True)
    ap.add_argument("--storage", required=True)
    ap.add_argument("--image", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--sha256", required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--clk-ns", type=float, default=40.0)
    ap.add_argument("--exit-code", type=int, default=0)
    args = ap.parse_args()
    log = args.run_dir / "nextpnr-route.log"
    routed = args.run_dir / "chip_routed.json"
    target_mhz = 1000.0 / args.clk_ns
    text = log.read_text(errors="replace") if log.is_file() else ""
    route = analyze_nextpnr_log(
        text,
        target_mhz=target_mhz,
        routed_json_path=routed,
        exit_code=args.exit_code,
    )
    clocks = route.get("clocks") or []
    core_fmax = None
    for row in clocks:
        if row.get("clock_id") in ("core_clk", "board_clk") or row.get("reported_fmax_mhz"):
            core_fmax = row.get("reported_fmax_mhz")
    if core_fmax is None and clocks:
        core_fmax = clocks[0].get("reported_fmax_mhz")
    receipt = {
        "stage": "nexys_fallback_checker",
        "scope": "T16 P=16 nexys_fallback_core golden checker + UART (full board top)",
        "evidence": route.get("timing_evidence", "measured_eda"),
        "board_measured": False,
        "route_completed": route.get("route_completed"),
        "route_legal": route.get("route_legal"),
        "wire_overuse": route.get("wire_overuse"),
        "arch_failures": route.get("arch_failures"),
        "timing_met": route.get("timing_met"),
        "device": "xc7a200t-sbg484-1",
        "board": "Digilent Nexys Video Rev. A",
        "image_id": args.image.upper(),
        "storage": args.storage,
        "p": args.p,
        "implementation_seed": args.seed,
        "period_ns": args.clk_ns,
        "target_mhz": target_mhz,
        "nextpnr_timed_fmax_mhz": core_fmax or route.get("routed_fmax_mhz"),
        "clocks": clocks,
        "bitstream_sha256": args.sha256 if args.sha256 != "unverified" else None,
        "bitstream_path": str(args.run_dir / f"{args.image}_p{args.p}_{args.storage}.bit"),
        "resources": parse_util(log),
        "recorded_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "toolchain_pin": "openXC7/toolchain-nix@68a64b2137d6229599ae149f43c8dfa43235cd26",
    }
    if not receipt["route_legal"]:
        receipt["evidence"] = "measured_eda"
        receipt["route_failure"] = route.get("failure_class")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(receipt, indent=2) + "\n")
    print("wrote", args.out)


if __name__ == "__main__":
    main()