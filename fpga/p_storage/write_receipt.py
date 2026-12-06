#!/usr/bin/env python3
"""Write results/p_storage_P{P}_{style}.json per docs/specs/p-sweep-storage.md."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from eval.receipts import SCHEMA_VERSION, validate_receipt  # noqa: E402
from fpga.box_queue.manifest import build as input_manifest  # noqa: E402
from fpga.parse_xilinx_stat import load_cells  # noqa: E402
from fpga.stage_receipt import tool_revisions  # noqa: E402

MACRO_TRITS = 2048
LUT_CELLS = ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2")
FF_CELLS = ("FDRE", "FDCE", "FDPE", "FDSE", "FDRECE", "FDE")


def _read_time_txt(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {}
    text = path.read_text(errors="replace")
    out: dict[str, Any] = {}
    m = re.search(r"Elapsed \(wall clock\) time.*?: ([0-9:]+)", text)
    if m:
        parts = [int(x) for x in m.group(1).split(":")]
        while len(parts) < 3:
            parts.insert(0, 0)
        h, mn, s = parts[-3], parts[-2], parts[-1]
        out["wall_s"] = h * 3600 + mn * 60 + s
    m = re.search(r"Maximum resident set size \(kbytes\): (\d+)", text)
    if m:
        out["peak_rss_kb"] = int(m.group(1))
    return out


def _pack_lutx(nextpnr_log: Path | None) -> tuple[int | None, str]:
    if nextpnr_log is None or not nextpnr_log.is_file():
        return None, "simulated"
    text = nextpnr_log.read_text(errors="replace")
    m = re.search(r"SLICE_LUTX:\s*(\d+)", text)
    if m:
        return int(m.group(1)), "measured"
    m = re.search(r"Slice LUTs\*?\s+(\d+)", text)
    if m:
        return int(m.group(1)), "measured"
    return None, "simulated"


_CLK_FMAX = re.compile(
    r"Max frequency for clock '[^']+':\s*([\d.]+)\s*MHz \((PASS|FAIL) at"
)
_BARE_FMAX = re.compile(r"Max frequency:\s*([\d.]+)\s*MHz")


def _clock_fmax_values(text: str) -> list[float]:
    vals = [float(m.group(1)) for m in _CLK_FMAX.finditer(text)]
    if not vals:
        vals = [float(m.group(1)) for m in _BARE_FMAX.finditer(text)]
    return vals


def _preroute_fmax(nextpnr_log: Path | None) -> tuple[float | None, str]:
    """Place-stage nextpnr estimate (not board-measured)."""
    if nextpnr_log is None or not nextpnr_log.is_file():
        return None, "estimated"
    text = nextpnr_log.read_text(errors="replace")
    # Prefer the first report (typically post-place, pre-route).
    vals = _clock_fmax_values(text)
    if vals:
        return vals[0], "estimated"
    return None, "estimated"


def _routed_fmax(nextpnr_log: Path | None) -> tuple[float | None, str]:
    """Last nextpnr clock fmax after route. Tool-timed, not board-measured."""
    if nextpnr_log is None or not nextpnr_log.is_file():
        return None, "unavailable"
    text = nextpnr_log.read_text(errors="replace")
    if "Program finished normally." not in text and "Routing complete" not in text:
        return None, "unavailable"
    vals = _clock_fmax_values(text)
    if vals:
        # Last report is after routing / legalisation.
        return vals[-1], "nextpnr_routed"
    return None, "unavailable"


def build_receipt(
    *,
    style: str,
    p: int,
    dest: Path,
    out_dir: Path,
    exit_code: int,
    routed: bool,
    wire_overuse: int | None = None,
    failure_class: str | None = None,
) -> dict[str, Any]:
    cells, _how = load_cells(out_dir)
    lut_cells = sum(cells.get(c, 0) for c in LUT_CELLS)
    ff = sum(cells.get(c, 0) for c in FF_CELLS)
    r36 = cells.get("RAMB36E1", 0)
    r18 = cells.get("RAMB18E1", 0)
    slice_lutx, lutx_label = _pack_lutx(out_dir / "nextpnr.log")
    fmax, fmax_label = _preroute_fmax(out_dir / "nextpnr.log")
    rfmax, rfmax_label = _routed_fmax(out_dir / "nextpnr.log")
    timing = _read_time_txt(out_dir / "yosys.time")
    timing.update(_read_time_txt(out_dir / "nextpnr.time"))
    if failure_class:
        # A tooling abort (memory cap, unconstrained IO, failed mapping) is
        # not a measured or simulated storage result.
        run_label = "tooling_failure"
    elif routed:
        run_label = "measured"
    elif exit_code == 0 and slice_lutx is not None:
        run_label = "measured"
    else:
        run_label = "simulated"
    rel_source = str(dest.relative_to(ROOT)) if dest.is_relative_to(ROOT) else str(dest)
    receipt: dict[str, Any] = {
        "schema_version": SCHEMA_VERSION,
        "experiment": "p_sweep_ooc",
        "device": "xc7a200t",
        "macro_trits": MACRO_TRITS,
        "read_parallelism_p": p,
        "storage_style": style,
        "label": run_label,
        "source": rel_source,
        "inputs": input_manifest(ROOT),
        "tools": tool_revisions(),
        "exit_code": exit_code,
        "timing": timing,
        "resources": {
            "slice_lutx": slice_lutx,
            "slice_lutx_label": lutx_label,
            "lut6_2": cells.get("LUT6_2"),
            "lut_cells_yosys": lut_cells,
            "lut_cells_yosys_label": "simulated",
            "ff": ff or None,
            "ff_label": "simulated",
            "ramb36_equiv": (r36 + 0.5 * r18) if (r36 or r18) else None,
            "ramb36_equiv_label": "simulated",
            "carry4": cells.get("CARRY4"),
            "preroute_fmax_mhz": fmax,
            "preroute_fmax_mhz_label": fmax_label,
            "routed_fmax_mhz": rfmax,
            "routed_fmax_mhz_label": rfmax_label,
            "wire_overuse": wire_overuse,
            "wire_overuse_label": "measured" if wire_overuse is not None else "simulated",
            "cells_by_type": cells,
            "cells_by_type_label": "simulated",
        },
        "notes": (
            "Yosys synth counts are pre-place (simulated). "
            "slice_lutx is measured only when nextpnr pack/placement ran."
        ),
    }
    if failure_class:
        cap = ""
        stamp = out_dir / "memory_cap"
        if stamp.is_file():
            cap = " " + stamp.read_text().strip()
        receipt["failure_class"] = failure_class
        receipt["notes"] = (
            f"TOOLING FAILURE ({failure_class}), not a storage result.{cap} "
            + str(receipt["notes"])
        )
        if not routed:
            receipt["resources"]["slice_lutx_label"] = "unavailable"
            receipt["resources"]["preroute_fmax_mhz_label"] = "unavailable"
    return validate_receipt(receipt, path=dest)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", type=Path, required=True)
    ap.add_argument("--dest", type=Path, required=True)
    ap.add_argument("--style", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--routed", choices=("true", "false"), default="false")
    ap.add_argument("--exit-code", type=int, default=0)
    ap.add_argument("--wire-overuse", type=int, default=None)
    ap.add_argument("--failure-class", default=None)
    args = ap.parse_args()
    doc = build_receipt(
        style=args.style,
        p=args.p,
        dest=args.dest,
        out_dir=args.out_dir,
        exit_code=args.exit_code,
        routed=args.routed == "true",
        wire_overuse=args.wire_overuse,
        failure_class=args.failure_class,
    )
    args.dest.parent.mkdir(parents=True, exist_ok=True)
    args.dest.write_text(json.dumps(doc, indent=2) + "\n")
    validate_receipt(json.loads(args.dest.read_text()), path=args.dest)


if __name__ == "__main__":
    main()