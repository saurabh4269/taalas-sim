#!/usr/bin/env python3
"""Build a JSON receipt for one pack-factorial corner from a run directory."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from attribute import attribute_file, merge_synth_and_packed  # noqa: E402
from bel import counts as bel_lut6_2_pairs  # noqa: E402
from manifest import attach  # noqa: E402

sys.path.insert(0, str(ROOT / "fpga"))
from parse_xilinx_stat import load_cells, parse_pack_log  # noqa: E402
from route_log import parse as parse_route_log  # noqa: E402


def _time_fields(path: Path) -> dict:
    if not path.is_file():
        return {"wall": None, "peak_rss_kb": None}
    text = path.read_text(errors="replace")
    wall = rss = None
    mw = re.search(r"Elapsed \(wall clock\) time \(.*\):\s+(\S+)", text)
    mr = re.search(r"Maximum resident set size \(kbytes\):\s*(\d+)", text)
    if mw:
        wall = mw.group(1)
    if mr:
        rss = int(mr.group(1))
    return {"wall": wall, "peak_rss_kb": rss}


CORNER_FACTORS = {
    "seq_vcc": {"divider": "seq", "i5": "vcc", "scope": "full_chip"},
    "seq_literal": {"divider": "seq", "i5": "literal", "scope": "full_chip"},
    "combo_vcc": {"divider": "combo", "i5": "vcc", "scope": "full_chip"},
    "combo_literal": {"divider": "combo", "i5": "literal", "scope": "full_chip"},
    "rom_vcc": {"divider": None, "i5": "vcc", "scope": "rom_only"},
    "rom_literal": {"divider": None, "i5": "literal", "scope": "rom_only"},
    "weightless_seq": {"divider": "seq", "i5": "zero", "scope": "constant_trit"},
    "weightless_combo": {"divider": "combo", "i5": "zero", "scope": "constant_trit"},
    "banklocal_seq_vcc": {"divider": "seq", "i5": "vcc", "scope": "bank_local_selector", "rom_style": "behavioral"},
    "banklocal_seq_literal": {"divider": "seq", "i5": "literal", "scope": "bank_local_selector", "rom_style": "behavioral"},
}


def build(out_dir: Path, corner: str, exit_code: int) -> dict:
    factors = CORNER_FACTORS.get(corner, {"corner": corner})
    chip = out_dir / "chip.json"
    packed = out_dir / "packed.json"
    placed = out_dir / "placed.json"
    pack_json = packed if packed.is_file() else placed

    attribution = None
    if chip.is_file() and chip.stat().st_size > 0:
        try:
            syn = attribute_file(chip)
            pack_attr = attribute_file(pack_json) if pack_json.is_file() else None
            attribution = merge_synth_and_packed(syn, pack_attr)
        except (json.JSONDecodeError, ValueError, OSError) as exc:
            attribution = {"error": str(exc)}

    cells = {}
    parse_how = None
    if (out_dir / "yosys.log").is_file():
        try:
            cells, parse_how = load_cells(out_dir)
        except SystemExit:
            cells = {}

    pack_util = {}
    util_tmp = out_dir / "_pack_util.json"
    if (out_dir / "nextpnr.log").is_file():
        try:
            parse_pack_log(out_dir / "nextpnr.log", util_tmp)
            pack_util = json.loads(util_tmp.read_text())
        except (OSError, json.JSONDecodeError):
            pack_util = {}
        finally:
            util_tmp.unlink(missing_ok=True)

    bel = None
    if pack_json.is_file() and pack_json.stat().st_size > 0:
        try:
            bel = bel_lut6_2_pairs(json.loads(pack_json.read_text()))
        except json.JSONDecodeError:
            bel = {"note": "packed json unreadable"}

    route = None
    if (out_dir / "nextpnr.log").is_file():
        route = parse_route_log((out_dir / "nextpnr.log").read_text(errors="replace"))

    yosys_exit = None
    if (out_dir / "yosys.exit").is_file():
        yosys_exit = int((out_dir / "yosys.exit").read_text().strip())

    pack_exit = None
    if (out_dir / "pack.exit").is_file():
        pack_exit = int((out_dir / "pack.exit").read_text().strip())

    doc = {
        "experiment": "pack_factorial",
        "corner": corner,
        "factors": factors,
        "run_dir": str(out_dir),
        "evidence": "measured" if int(exit_code) == 0 else "tool_exit_recorded",
        "exit_code": int(exit_code),
        "yosys_exit": yosys_exit,
        "pack_exit": pack_exit,
        "yosys": _time_fields(out_dir / "yosys.time"),
        "pack": _time_fields(out_dir / "pack.time"),
        "yosys_cells": cells,
        "yosys_parse": parse_how,
        "pack_util": pack_util or None,
        "bel_lut6_2": bel,
        "attribution": attribution,
        "router": route,
        "divider_cycles_from_rtl": (
            "q16_div: eight restoring cycles plus start. Not re-simulated in this receipt."
        ),
    }
    return attach(doc, exit_code=int(exit_code))


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit(f"usage: {sys.argv[0]} OUT.json RUN_DIR CORNER")
    dest, out_dir, corner = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    rc = 0
    if (out_dir / "pack.exit").is_file():
        rc = int((out_dir / "pack.exit").read_text().strip())
    elif (out_dir / "yosys.exit").is_file():
        rc = int((out_dir / "yosys.exit").read_text().strip())
    doc = build(out_dir, corner, rc)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(doc, indent=2) + "\n")
    print(dest)


if __name__ == "__main__":
    main()