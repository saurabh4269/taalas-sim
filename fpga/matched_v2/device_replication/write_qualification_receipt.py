#!/usr/bin/env python3
"""Emit qualification.json after Step 1 routes (measured_eda / nextpnr_timed labels)."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from glob import glob
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


def fmax_from_log(text: str) -> float | None:
    for pat in (
        r"Max delay [\d.]+ ns, ([\d.]+) MHz",
        r"Max frequency for clock.*?: ([\d.]+) MHz",
        r"Fmax: ([\d.]+) MHz",
    ):
        m = re.search(pat, text)
        if m:
            return float(m.group(1))
    return None


def tool_versions() -> dict[str, str]:
    out: dict[str, str] = {}
    for cmd, key in (
        (["yosys", "-V"], "yosys"),
        (["nextpnr-xilinx", "--version"], "nextpnr_xilinx"),
    ):
        try:
            out[key] = subprocess.check_output(cmd, text=True, stderr=subprocess.STDOUT).splitlines()[0]
        except (OSError, subprocess.CalledProcessError):
            out[key] = "unverified"
    pins = ROOT / "toolchain" / "pins.json"
    if pins.is_file():
        out["openxc7_rev"] = json.loads(pins.read_text()).get("openxc7_toolchain_nix", {}).get(
            "rev", "unverified"
        )
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--part-stem", required=True)
    ap.add_argument("--chipdb", type=Path, required=True)
    ap.add_argument("--package-csv", type=Path, required=True)
    ap.add_argument("--trivial-log", type=Path, required=True)
    ap.add_argument("--historical-receipt-glob", required=True)
    args = ap.parse_args()

    hist = sorted(glob(args.historical_receipt_glob))
    hist_rec = json.loads(Path(hist[0]).read_text()) if hist else None
    tlog = args.trivial_log.read_text()
    body = {
        "package": "WP11_device_replication",
        "step": "qualification",
        "recorded_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "part_stem": args.part_stem,
        "qualified_device": "xc7a100t-csg324-1",
        "chipdb": str(args.chipdb),
        "package_pins_csv": str(args.package_csv),
        "tool_versions": tool_versions(),
        "trivial_route": {
            "label": "nextpnr_timed",
            "nextpnr_log": str(args.trivial_log),
            "fmax_mhz": fmax_from_log(tlog),
            "success": "ERROR:" not in tlog and "Max frequency" in tlog,
        },
        "historical_p8_bram": {
            "label": "measured_eda",
            "cohort": "T16 P8 BRAM (historical emitter, pre-WP02)",
            "receipt_path": hist[0] if hist else None,
            "receipt": hist_rec,
        },
        "preregistration": "fpga/matched_v2/device_replication/part_preregistration.md",
    }
    if hist_rec and hist_rec.get("nextpnr", {}).get("exit_code") not in (0, None):
        body["historical_p8_bram"]["qualification_failed"] = True
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(body, indent=2) + "\n")
    if not hist:
        print("missing historical receipt", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()