"""Post-route physical BEL census from nextpnr-xilinx artifacts.

Yosys synthesis counts (`yosys_synth_cells`) are separate from placed/routed
BEL bindings (`routed_physical_bels`). Parses ``--write`` JSON (e.g.
``routed.json``), device utilisation tables in the nextpnr log, and the
critical-path timing report.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any, Iterator

from fpga.parse_xilinx_stat import LUT_CELLS, load_cells

BEL_ATTR_KEYS = ("NEXTPNR_BEL", "BEL", "bel")
SLICE_RE = re.compile(r"(SLICE_X\d+Y\d+)")
LUT_POS_RE = re.compile(r"(SLICE_X\d+Y\d+)/([A-D])[56]LUT")
FF_BEL_RE = re.compile(r"(SLICE_X\d+Y\d+)/[A-D]FF")
CARRY_BEL_RE = re.compile(r"(SLICE_X\d+Y\d+)/CARRY4")
MUXF7_BEL_RE = re.compile(r"/MUXF7\b|MUXF7$")
MUXF8_BEL_RE = re.compile(r"/MUXF8\b|MUXF8$")
RAMD_BEL_RE = re.compile(r"/RAMD\w+", re.IGNORECASE)
RAMB18_SITE_RE = re.compile(r"RAMB18_X\d+Y\d+", re.IGNORECASE)
RAMB36_SITE_RE = re.compile(r"RAMB36_X\d+Y\d+", re.IGNORECASE)
DSP_SITE_RE = re.compile(r"DSP48_X\d+Y\d+", re.IGNORECASE)

UTIL_LINE = re.compile(
    r"^\s*(SLICE_LUTX|SLICE_FFX|SLICE_MUXFX|CARRY4|RAMB18E1|RAMB36E1|DSP48E1|"
    r"RAMD64E|RAMD32E|RAMD16E)\s*:\s*(\d+)\s*/\s*(\d+)",
    re.IGNORECASE,
)

CP_SECTION = re.compile(
    r"Critical path report for (?:clock\s+'([^']+)'|cross-domain path\s+'([^']+)')",
    re.IGNORECASE,
)
CP_SUMMARY = re.compile(
    r"(\d+(?:\.\d+)?)\s*ns\s+logic,\s*(\d+(?:\.\d+)?)\s*ns\s+routing",
    re.IGNORECASE,
)
CP_LINE_TYPED = re.compile(
    r"^\s*(clk-to-q|logic|routing|setup|source)\s+"
    r"(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)\s+(Source|Sink|Setup|Net)\s+(.+)$",
    re.IGNORECASE,
)
CP_LINE_CURR = re.compile(
    r"^\s*(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)\s+(Source|Setup|Net)\s+(.+)$",
    re.IGNORECASE,
)


def _attr_bel(cell: dict) -> str | None:
    attrs = cell.get("attributes") or {}
    for key in BEL_ATTR_KEYS:
        raw = attrs.get(key)
        if raw is None:
            continue
        if isinstance(raw, str):
            return raw
        if isinstance(raw, dict) and "value" in raw:
            return str(raw["value"])
    return None


def _iter_routed_cells(design: dict) -> Iterator[tuple[str, dict]]:
    modules = design.get("modules") or {}
    if not isinstance(modules, dict):
        return
    for mod in modules.values():
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if isinstance(cells, dict):
            for name, cell in cells.items():
                if isinstance(cell, dict):
                    yield name, cell
        elif isinstance(cells, list):
            for cell in cells:
                if isinstance(cell, dict):
                    yield str(cell.get("name", "")), cell


def parse_device_utilisation(log_text: str) -> dict[str, Any]:
    """Last occurrence of each utilisation row wins (post-route table is final)."""
    rows: dict[str, dict[str, int]] = {}
    for line in log_text.splitlines():
        stripped = line.strip()
        if "Device utilisation" in stripped:
            continue
        m = UTIL_LINE.search(stripped.replace("Info:", "").strip())
        if not m:
            continue
        key = m.group(1).upper().replace("SLICE_MUXFX", "MUXF")
        rows[key] = {"used": int(m.group(2)), "avail": int(m.group(3))}
    if not rows:
        return {"label": "unverified", "by_type": {}}
    return {"label": "measured_eda", "by_type": rows}


def census_from_routed_json(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {"label": "unverified", "source": str(path), "note": "routed JSON missing"}
    try:
        design = json.loads(path.read_text(encoding="utf-8", errors="replace"))
    except (OSError, json.JSONDecodeError) as exc:
        return {"label": "unverified", "source": str(path), "note": f"routed JSON unreadable: {exc}"}

    lut_positions: set[str] = set()
    occupied_slices: set[str] = set()
    ff_bels = 0
    carry4 = 0
    muxf7 = 0
    muxf8 = 0
    ramd = 0
    ramb18_sites: set[str] = set()
    ramb36_sites: set[str] = set()
    dsp_sites: set[str] = set()
    bel_hits = 0
    cell_types: dict[str, int] = {}

    for _name, cell in _iter_routed_cells(design):
        ctype = str(cell.get("type", ""))
        if ctype:
            cell_types[ctype] = cell_types.get(ctype, 0) + 1
        bel = _attr_bel(cell)
        site_attr = (cell.get("attributes") or {}).get("SITE")
        if isinstance(site_attr, dict) and "value" in site_attr:
            site_attr = str(site_attr["value"])
        bel_s = bel or ""
        if bel:
            bel_hits += 1

        sm = SLICE_RE.search(bel_s) or (SLICE_RE.search(str(site_attr)) if site_attr else None)
        if sm:
            occupied_slices.add(sm.group(1))

        lm = LUT_POS_RE.search(bel_s)
        if lm:
            lut_positions.add(f"{lm.group(1)}/{lm.group(2)}")
        elif "LUT" in ctype.upper() and bel_s:
            half = bel_s.split("/")[-1]
            if re.search(r"[A-D][56]LUT", half):
                lut_positions.add(bel_s.rsplit("/", 1)[0] + "/" + half[0])

        if FF_BEL_RE.search(bel_s) or ctype.upper().startswith("FD"):
            if bel and FF_BEL_RE.search(bel_s):
                ff_bels += 1
            elif ctype.upper().startswith("FD") and bel:
                ff_bels += 1

        if CARRY_BEL_RE.search(bel_s) or ctype.upper() == "CARRY4":
            if bel or ctype.upper() == "CARRY4":
                carry4 += 1

        if MUXF7_BEL_RE.search(bel_s) or ctype.upper() == "MUXF7":
            muxf7 += 1
        if MUXF8_BEL_RE.search(bel_s) or ctype.upper() == "MUXF8":
            muxf8 += 1
        if RAMD_BEL_RE.search(bel_s) or ctype.upper().startswith("RAMD"):
            ramd += 1

        for m in RAMB18_SITE_RE.finditer(bel_s):
            ramb18_sites.add(m.group(0).upper())
        for m in RAMB36_SITE_RE.finditer(bel_s):
            ramb36_sites.add(m.group(0).upper())
        for m in DSP_SITE_RE.finditer(bel_s):
            dsp_sites.add(m.group(0).upper())
        if ctype.upper() == "RAMB18E1" and bel:
            ramb18_sites.add(bel_s.split("/")[0] if "/" in bel_s else bel_s)
        if ctype.upper() == "RAMB36E1" and bel:
            ramb36_sites.add(bel_s.split("/")[0] if "/" in bel_s else bel_s)
        if ctype.upper() == "DSP48E1" and bel:
            dsp_sites.add(bel_s.split("/")[0] if "/" in bel_s else bel_s)

    overutilized = design.get("overutilized")
    label = "measured_eda" if bel_hits else "unverified"
    return {
        "label": label,
        "source": str(path),
        "physical_stage": "routed",
        "cells_with_bel": bel_hits or None,
        "occupied_lut_positions": len(lut_positions) if lut_positions else (None if bel_hits == 0 else 0),
        "occupied_slices": len(occupied_slices) if occupied_slices else (None if bel_hits == 0 else 0),
        "slice_ffx_bel": ff_bels or None,
        "carry4_bel": carry4 or None,
        "muxf7_bel": muxf7 or None,
        "muxf8_bel": muxf8 or None,
        "ramd_bel": ramd or None,
        "ramb18e1_sites": len(ramb18_sites) if ramb18_sites else None,
        "ramb36e1_sites": len(ramb36_sites) if ramb36_sites else None,
        "dsp48e1_sites": len(dsp_sites) if dsp_sites else None,
        "overutilized": int(overutilized) if overutilized is not None else None,
        "routed_cell_types": cell_types or None,
        "note": (
            "BEL census from NEXTPNR_BEL on routed --write JSON. "
            "occupied_lut_positions counts distinct SLICE/A-D halves (A5/A6 share one half). "
            "SLICE_LUTX in the log counts packed logical cells and may exceed occupied_lut_positions."
        ),
    }


def _normalize_cp_line(raw: str) -> str:
    return raw.strip().removeprefix("Info:").strip()


def critical_path_owner(cp: dict[str, Any] | None) -> str:
    """Endpoint-aware binding class for OOC weight_unit_p receipts."""
    if not cp:
        return "unverified"
    if cp.get("label") not in ("measured_eda",):
        return "unverified"
    ep = (cp.get("endpoint") or "").lower()
    sp = (cp.get("startpoint") or "").lower()
    if "u_mac" in ep or "ternary_mac" in ep:
        return "compute"
    if any(x in ep for x in ("probe", "iopad")):
        return "wrapper"
    if any(x in sp for x in ("u_rom", "weight_init", "weight_logic", "weight_storage", "ramb", "ramd", "ram64")):
        return "storage"
    if any(x in ep for x in ("u_rom", "weight_init", "weight_logic", "weight_storage", "ramb", "ramd", "ram64")):
        return "storage"
    routing_share = cp.get("routing_share_pct")
    if routing_share is not None and float(routing_share) > 55.0:
        return "routing-heavy"
    if "u_unit" in sp or "u_unit" in ep:
        return "compute"
    return "mixed"


def parse_critical_path_breakdown(
    log_text: str,
    *,
    preferred_clock: str | None = None,
) -> dict[str, Any]:
    """Parse the worst clock-domain critical path report from a nextpnr log."""
    sections: list[tuple[str, list[str], bool]] = []
    current_clock: str | None = None
    current_lines: list[str] = []
    is_cross = False

    for line in log_text.splitlines():
        norm = _normalize_cp_line(line)
        sec = CP_SECTION.search(norm)
        if sec:
            if current_clock is not None and current_lines:
                sections.append((current_clock, current_lines, is_cross))
            current_clock = sec.group(1) or sec.group(2) or ""
            is_cross = sec.group(2) is not None or "<async>" in current_clock
            current_lines = []
            continue
        if current_clock is not None:
            if norm.startswith("Max frequency") or norm.startswith("ERROR:"):
                sections.append((current_clock, current_lines, is_cross))
                current_clock = None
                current_lines = []
                continue
            current_lines.append(norm)

    if current_clock is not None and current_lines:
        sections.append((current_clock, current_lines, is_cross))

    candidates = [s for s in sections if not s[2]]
    if preferred_clock:
        pref = [s for s in candidates if s[0] == preferred_clock]
        if pref:
            candidates = pref
    if not candidates:
        return {"label": "unverified", "note": "no clock-domain critical path report in log"}

    clock_id, lines, _ = candidates[-1]
    logic_ns = routing_ns = None
    startpoint = endpoint = None
    hops = 0

    for ln in lines:
        sm = CP_SUMMARY.search(ln)
        if sm:
            logic_ns = float(sm.group(1))
            routing_ns = float(sm.group(2))
            continue
        tm = CP_LINE_TYPED.match(ln)
        if tm:
            kind = tm.group(1).lower()
            name = tm.group(5).strip()
            if kind in ("clk-to-q", "logic", "source") and startpoint is None:
                startpoint = name
            if kind == "routing":
                hops += 1
            if kind == "setup":
                endpoint = name
            continue
        cm = CP_LINE_CURR.match(ln)
        if cm:
            kind = cm.group(3).lower()
            name = cm.group(4).strip()
            if kind == "source" and startpoint is None:
                startpoint = name
            if kind == "net":
                hops += 1
            if kind == "setup":
                endpoint = name

    total_ns = None
    if logic_ns is not None and routing_ns is not None:
        total_ns = logic_ns + routing_ns
    routing_share_pct = None
    if total_ns and total_ns > 0 and routing_ns is not None:
        routing_share_pct = round(100.0 * routing_ns / total_ns, 2)

    if logic_ns is None and routing_ns is None:
        return {
            "label": "unverified",
            "clock_id": clock_id,
            "note": "critical path section present but summary line missing",
        }

    out = {
        "label": "measured_eda",
        "clock_id": clock_id,
        "logic_delay_ns": logic_ns,
        "routing_delay_ns": routing_ns,
        "total_delay_ns": total_ns,
        "routing_share_pct": routing_share_pct,
        "hop_count": hops,
        "startpoint": startpoint,
        "endpoint": endpoint,
        "note": "Parsed from nextpnr critical path report; BEL names appear when nextpnr prints them.",
    }
    out["cp_owner"] = critical_path_owner(out)
    return out


def merge_util_and_bel(
    util: dict[str, Any],
    bel: dict[str, Any],
    *,
    wire_overuse: int | None = None,
) -> dict[str, Any]:
    """Unified routed_physical_bels object for receipts."""
    by = util.get("by_type") or {}
    label = "measured_eda" if util.get("label") == "measured_eda" or bel.get("label") == "measured_eda" else "unverified"

    def _used(key: str) -> int | None:
        row = by.get(key)
        return int(row["used"]) if row else None

    out: dict[str, Any] = {
        "label": label,
        "physical_stage": "routed",
        "slice_lutx": _used("SLICE_LUTX"),
        "slice_lutx_label": util.get("label", "unverified"),
        "slice_ffx": _used("SLICE_FFX"),
        "slice_ffx_label": util.get("label", "unverified"),
        "carry4": _used("CARRY4") if _used("CARRY4") is not None else bel.get("carry4_bel"),
        "muxf7": _used("MUXF") if "MUXF" in by else bel.get("muxf7_bel"),
        "muxf8": bel.get("muxf8_bel"),
        "ramb18e1": _used("RAMB18E1") if _used("RAMB18E1") is not None else bel.get("ramb18e1_sites"),
        "ramb36e1": _used("RAMB36E1") if _used("RAMB36E1") is not None else bel.get("ramb36e1_sites"),
        "dsp48e1": _used("DSP48E1") if _used("DSP48E1") is not None else bel.get("dsp48e1_sites"),
        "ramd": _used("RAMD64E") or bel.get("ramd_bel"),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "occupied_slices": bel.get("occupied_slices"),
        "cells_with_bel": bel.get("cells_with_bel"),
        "wire_overuse": wire_overuse if wire_overuse is not None else bel.get("overutilized"),
        "wire_overuse_label": "measured_eda" if wire_overuse is not None else "unverified",
        "utilisation_log": by or None,
        "bel_census": bel if bel.get("label") == "measured_eda" else None,
        "note": bel.get("note"),
    }
    return out


def yosys_synth_cells_from_dir(out_dir: Path, synth_completed: bool) -> dict[str, Any]:
    cells, parse_how = load_cells(out_dir)
    lut_cells = sum(cells.get(c, 0) for c in LUT_CELLS)
    ff = sum(v for k, v in cells.items() if k.startswith("FD"))
    label = "measured_eda" if synth_completed and cells else "unverified"
    return {
        "cells_by_type": cells,
        "cells_by_type_label": label,
        "cells_parse": parse_how,
        "lut_cells": lut_cells or None,
        "ff": ff or None,
        "ramb36e1": cells.get("RAMB36E1") or None,
        "ramb18e1": cells.get("RAMB18E1") or None,
        "dsp48e1": cells.get("DSP48E1") or None,
        "carry4": cells.get("CARRY4") or None,
        "muxf7": cells.get("MUXF7") or None,
        "muxf8": cells.get("MUXF8") or None,
        "note": "Pre-route Yosys synthesis cell inventory; not a placed BEL census.",
    }


def analyze_run_artifacts(
    out_dir: Path,
    *,
    synth_completed: bool,
    route_completed: bool,
    wire_overuse: int | None = None,
    preferred_clock: str | None = "clk",
) -> dict[str, Any]:
    """Build yosys_synth_cells, routed_physical_bels, and critical_path_breakdown."""
    out_dir = Path(out_dir)
    yosys = yosys_synth_cells_from_dir(out_dir, synth_completed)

    log_path = out_dir / "nextpnr.log"
    log_text = log_path.read_text(errors="replace") if log_path.is_file() else ""

    routed_json = out_dir / "routed.json"
    if not routed_json.is_file():
        alt = out_dir / "chip_routed.json"
        if alt.is_file():
            routed_json = alt

    bel = census_from_routed_json(routed_json) if route_completed else {"label": "not_applicable"}
    util = parse_device_utilisation(log_text) if log_text else {"label": "unverified", "by_type": {}}

    if route_completed:
        physical = merge_util_and_bel(util, bel, wire_overuse=wire_overuse)
        cp = (
            parse_critical_path_breakdown(log_text, preferred_clock=preferred_clock)
            if log_text
            else {"label": "unverified", "note": "nextpnr.log missing for critical path"}
        )
    else:
        physical = {
            "label": "not_applicable",
            "note": "No completed route; routed_physical_bels is synthesis-only elsewhere.",
        }
        cp = {"label": "not_applicable"}

    return {
        "yosys_synth_cells": yosys,
        "routed_physical_bels": physical,
        "critical_path_breakdown": cp,
    }