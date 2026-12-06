#!/usr/bin/env python3
"""Merge pack-study logs into one labelled JSON. Does not rerun Yosys."""

from __future__ import annotations

import hashlib
import json
import re
import socket
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from fpga.parse_xilinx_stat import parse_pack_log, summarize  # noqa: E402

ARCHIVED = {
    "source": "results/fpga_full_pnr_synth.json, results/fpga_full_shrunk_synth.json, results/fpga_full_pack.json, results/fpga_full_pack_seqdiv.json",
    "yosys": "0.62",
    "combo_literal_lut_sites": 130044,
    "combo_literal_slice_lutx": 281221,
    "combo_literal_lut6_2_split": 20480,
    "combo_literal_carry_luts_duplicated": 16895,
    "seq_vcc_lut_sites": 68235,
    "seq_vcc_slice_lutx": 100787,
    "seq_vcc_lut6_2_split": 20480,
    "seq_vcc_carry_luts_duplicated": 9,
    "note": (
        "Those pack files are the two archived nextpnr runs. "
        "Both report 20480 split LUT6_2 cells. The 2x2 below is a new run "
        "and does not replace these numbers."
    ),
}


def _rss(path: Path):
    if not path.is_file():
        return None, None
    text = path.read_text(errors="replace")
    wall = None
    rss = None
    mw = re.search(r"Elapsed \(wall clock\) time \(.*\):\s+(\S+)", text)
    mr = re.search(r"Maximum resident set size \(kbytes\):\s*(\d+)", text)
    if mw:
        wall = mw.group(1)
    if mr:
        rss = int(mr.group(1))
    return wall, rss


def _factors(name: str) -> dict:
    if name.startswith("rom4_"):
        return {"scope": "four LUT6_2 cells", "divider": None, "i5": name.split("_", 1)[1]}
    if name.startswith("rom_full_"):
        return {"scope": "320-macro LUT ROM only", "divider": None, "i5": name.split("_")[-1]}
    if name == "mem_dist":
        return {"scope": "full weight image", "divider": None, "i5": None, "memory": "distributed"}
    if name == "mem_bram":
        return {"scope": "full weight image", "divider": None, "i5": None, "memory": "block"}
    if name.startswith("chip_"):
        parts = name.split("_")
        return {"scope": "chip_top_fpga_io", "divider": parts[1], "i5": parts[2]}
    return {"scope": name}


def _corner(directory: Path) -> dict:
    row = {
        "directory": str(directory),
        "label": "measured",
        **_factors(directory.name),
    }
    if (directory / "yosys.log").is_file():
        dest = directory / "synth.json"
        top = None
        ys = directory / "synth.ys"
        if ys.is_file():
            found = re.search(r"-top (\S+)", ys.read_text())
            if found:
                top = found.group(1)
        pad = "iopad" if top == "chip_top_fpga_io" else "noiopad"
        try:
            summary = summarize(directory, dest, top, pad)
            row["yosys"] = summary.get("yosys")
            row["top"] = summary.get("top")
            row["lut_sites"] = summary["lut_sites"]
            row["lut6_2"] = summary["lut6_2"]
            row["lut1"] = summary["cells"].get("LUT1", 0)
            row["carry4"] = summary["carry4"]
            row["bram36"] = summary["bram36"]
            row["bram18"] = summary["bram18"]
            row["cells_total"] = summary["cells_total"]
            row["yosys_wall"] = summary["yosys_wall"]
            row["yosys_peak_rss_kb"] = summary["yosys_peak_rss_kb"]
        except SystemExit as exc:
            row["synth_error"] = str(exc)
    wall, rss = _rss(directory / "pack.time")
    row["pack_wall"] = wall
    row["pack_peak_rss_kb"] = rss
    log = directory / "nextpnr.log"
    if log.is_file() and "SLICE_LUTX" in log.read_text(errors="replace"):
        dest = directory / "pack.json"
        parse_pack_log(log, dest)
        pack = json.loads(dest.read_text())
        row["slice_lutx_used"] = pack["slice_lutx_used"]
        row["slice_lutx_avail"] = pack["slice_lutx_avail"]
        row["lut6_2_split"] = pack["lut6_2_split"]
        row["carry_luts_duplicated"] = pack["carry_luts_duplicated"]
    elif log.is_file():
        row["pack_error"] = "no SLICE_LUTX line"
    return row


def main() -> None:
    out = Path(sys.argv[1])
    dest = Path(sys.argv[2])
    chipdb = Path(sys.argv[3])
    combo = sys.argv[4]
    yosys = subprocess.check_output(["yosys", "-V"], text=True).strip()
    np = subprocess.check_output(["nextpnr-xilinx", "--version"], text=True, stderr=subprocess.STDOUT).strip()
    digest = hashlib.sha256(chipdb.read_bytes()).hexdigest()
    corners = {}
    if out.is_dir():
        for child in sorted(out.iterdir()):
            if child.is_dir() and ((child / "yosys.log").is_file() or (child / "nextpnr.log").is_file()):
                corners[child.name] = _corner(child)
    doc = {
        "label": "measured",
        "host": socket.gethostname(),
        "yosys": yosys,
        "nextpnr": np.splitlines()[0] if np else None,
        "chipdb": str(chipdb),
        "chipdb_sha256": digest,
        "combo_rtl": combo,
        "combo_rtl_note": "fpga/rtl/chip_core.sv and q16_sqrt.sv at this commit, which is the parent of the sequential-divider change",
        "does_not_touch": "runs/fpga/full",
        "archived_yosys_0_62": ARCHIVED,
        "same_tool_as_archived_130044": yosys.startswith("Yosys 0.62"),
        "corners": corners,
    }
    if not doc["same_tool_as_archived_130044"]:
        doc["archived_gap"] = (
            f"This run used {yosys}. The 130044 and 281221 figures are from "
            "Yosys 0.62. A difference here does not rewrite those figures."
        )
    dest.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"corners: {', '.join(corners) or '(none)'}")


if __name__ == "__main__":
    main()
