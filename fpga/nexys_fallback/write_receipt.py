#!/usr/bin/env python3
"""Receipt for Nexys fallback board implementation (measured_eda when route completes)."""

from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def parse_fmax(log_path: Path) -> dict:
    text = log_path.read_text(errors="replace") if log_path.is_file() else ""
    out: dict = {"nextpnr_timed_fmax_mhz": None, "timing_met": None}
    m = re.search(r"Max frequency for clock '([^']+)':\s*([\d.]+)\s*MHz", text)
    if m:
        out["clock"] = m.group(1)
        out["nextpnr_timed_fmax_mhz"] = float(m.group(2))
    if "Timing constraints were not met" in text:
        out["timing_met"] = False
    elif "All user timing constraints met" in text:
        out["timing_met"] = True
    return out


def parse_util(log_path: Path) -> dict:
    text = log_path.read_text(errors="replace") if log_path.is_file() else ""
    util: dict[str, str] = {}
    for line in text.splitlines():
        if "SLICE_LUTX" in line and "/" in line:
            util["SLICE_LUTX"] = line.strip()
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
    args = ap.parse_args()
    log = args.run_dir / "nextpnr-route.log"
    timing = parse_fmax(log)
    receipt = {
        "stage": "nexys_fallback_board",
        "evidence": "measured_eda",
        "board_measured": False,
        "device": "xc7a200t-sbg484-1",
        "board": "Digilent Nexys Video Rev. A",
        "image_id": args.image.upper(),
        "storage": args.storage,
        "p": args.p,
        "implementation_seed": args.seed,
        "period_ns": args.clk_ns,
        "target_mhz": 1000.0 / args.clk_ns,
        "bitstream_sha256": args.sha256,
        "bitstream_path": str(args.run_dir / f"{args.image}_p{args.p}_{args.storage}.bit"),
        "timing": timing,
        "resources": parse_util(log),
        "recorded_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "toolchain_pin": "openXC7/toolchain-nix@68a64b2137d6229599ae149f43c8dfa43235cd26",
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(receipt, indent=2) + "\n")
    print("wrote", args.out)


if __name__ == "__main__":
    main()