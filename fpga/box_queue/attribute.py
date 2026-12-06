"""Attribute LUT/FF/carry/site use to ROM, selector, divider, datapath, UART, KV-cache.

Reads Yosys ``write_json`` (pre-pack hierarchy) and optional nextpnr ``--write``
JSON (packed or placed BELs). Counts are labelled ``synth_cells`` vs ``placed_sites``
in the output. Missing placement attributes yield null site fields, not guesses.
"""

from __future__ import annotations

import json
import re
from collections import Counter, defaultdict
from pathlib import Path
from typing import Iterator

from hier_buckets import BUCKETS, LUT_TYPES

BEL_SLICE = re.compile(r"(SLICE_X\d+Y\d+)/([A-D])([56])LUT")
TOP_CANDIDATES = (
    "chip_top_fpga_io",
    "chip_top_fpga_board",
    "chip_top_fpga",
    "chip_top_nexys_video",
    "weight_rom",
    "rom4_vcc",
    "rom4_literal",
    "nexys_bringup_top",
)


def _cell_attr(cell: dict, *keys: str) -> str | None:
    attrs = cell.get("attributes") or {}
    for key in keys:
        raw = attrs.get(key)
        if raw is None:
            continue
        if isinstance(raw, str):
            return raw
        if isinstance(raw, dict) and "value" in raw:
            return str(raw["value"])
    return None


def slice_site_key(cell: dict) -> str | None:
    """One key per SLICE half-site used by a LUT (for unique site totals)."""
    bel = _cell_attr(cell, "NEXTPNR_BEL", "BEL", "bel")
    site = _cell_attr(cell, "SITE", "site")
    if site and bel:
        half = bel.split(".")[0] if "." in bel else bel
        return f"{site}/{half}"
    if bel:
        match = BEL_SLICE.search(bel)
        if match:
            return f"{match.group(1)}/{match.group(2)}"
    return None


def guess_top(modules: dict) -> str | None:
    for name in TOP_CANDIDATES:
        if name in modules:
            return name
    parents: set[str] = set()
    for mod in modules.values():
        if not isinstance(mod, dict):
            continue
        for cell in (mod.get("cells") or {}).values():
            ctype = cell.get("type", "")
            if ctype in modules:
                parents.add(ctype)
    roots = [
        n
        for n, mod in modules.items()
        if n not in parents and isinstance(mod, dict) and not n.startswith("$")
    ]
    if len(roots) == 1:
        return roots[0]
    if not roots:
        return None
    return max(roots, key=lambda n: len((modules[n].get("cells") or {})))


def classify(
    path: str,
    parent_module: str,
    cell_type: str,
) -> str:
    """Map one leaf cell to a study bucket from its instance path and parent module."""
    p = path.replace("\\", "/")
    pl = p.lower()
    mod = parent_module.lower()
    ct = cell_type.upper()

    if ct in ("IBUF", "OBUF", "IOBUF", "OBUFT", "BUFG", "BUFGCTRL"):
        return "io_pad"

    if "uart_axis" in pl or mod.startswith("uart_axis"):
        return "uart"

    if mod == "q16_div" or "/u_div" in pl or pl.endswith(".u_div"):
        return "divider"

    if mod.startswith("wmacro_"):
        return "rom"

    if mod.startswith("rom4_"):
        if ct in LUT_TYPES or ct in ("VCC", "GND"):
            return "rom"
        return "other"

    if mod == "weight_rom" or pl.endswith(".u_w") or "/u_w/" in pl:
        if ct.startswith("MUXF") or ct in LUT_TYPES:
            return "selector"
        if ct in ("VCC", "GND"):
            return "rom"
        return "selector"

    if ct.startswith("RAMB") and ("chip_core" in pl or mod == "chip_core"):
        return "kv_cache"

    if "chip_core" in pl or mod == "chip_core":
        return "datapath"

    if mod.startswith("q16_") and mod != "q16_div":
        return "datapath"

    if "chip_top" in mod or mod.startswith("chip_top"):
        return "other"

    return "other"


def _iter_leaves(
    modules: dict,
    module_name: str,
    prefix: str = "",
) -> Iterator[tuple[str, str, str, dict]]:
    mod = modules.get(module_name)
    if not isinstance(mod, dict):
        return
    cells = mod.get("cells") or {}
    if isinstance(cells, list):
        return
    for cname, cell in cells.items():
        if not isinstance(cell, dict):
            continue
        path = f"{prefix}/{cname}" if prefix else cname
        ctype = str(cell.get("type", ""))
        if ctype in modules:
            yield from _iter_leaves(modules, ctype, path)
        else:
            yield path, module_name, ctype, cell


def _count_cell(bucket: str, ctype: str, site_key: str | None, agg: dict) -> None:
    cells = agg["cells_by_bucket"][bucket]
    sites = agg["slice_half_sites_by_bucket"][bucket]
    if ctype.upper() in LUT_TYPES or "LUT" in ctype.upper():
        cells["lut"] += 1
        if site_key:
            sites.add(site_key)
    elif ctype.upper().startswith("FD"):
        cells["ff"] += 1
    elif ctype.upper() == "CARRY4":
        cells["carry4"] += 1
    elif ctype.upper().startswith("MUXF"):
        cells["muxf"] += 1
    elif ctype.upper().startswith("RAMB"):
        cells["bram"] += 1
    elif ctype.upper().startswith("DSP"):
        cells["dsp"] += 1
    else:
        cells["other"] += 1


def attribute_design(
    design: dict,
    *,
    top: str | None = None,
    source: str | None = None,
) -> dict:
    modules = design.get("modules") or {}
    if not isinstance(modules, dict):
        raise ValueError("JSON has no modules dict")
    top_mod = top or guess_top(modules)
    if not top_mod or top_mod not in modules:
        raise ValueError("could not determine top module")

    agg: dict = {
        "top": top_mod,
        "source": source,
        "cells_by_bucket": {b: Counter() for b in BUCKETS},
        "slice_half_sites_by_bucket": {b: set() for b in BUCKETS},
        "cell_types": Counter(),
        "unclassified_paths": [],
    }

    for path, parent_mod, ctype, cell in _iter_leaves(modules, top_mod):
        bucket = classify(path, parent_mod, ctype)
        agg["cell_types"][ctype] += 1
        site_key = slice_site_key(cell)
        _count_cell(bucket, ctype, site_key, agg)
        if bucket == "other" and ctype not in ("GND", "VCC", "LUT1"):
            agg["unclassified_paths"].append({"path": path, "type": ctype, "parent": parent_mod})

    total_lut = sum(agg["cells_by_bucket"][b]["lut"] for b in BUCKETS)
    total_ff = sum(agg["cells_by_bucket"][b]["ff"] for b in BUCKETS)
    unique_sites = {
        b: len(agg["slice_half_sites_by_bucket"][b]) for b in BUCKETS
    }
    has_bel = any(unique_sites.values())

    out = {
        "evidence": "measured" if has_bel else "synth_json_only",
        "top": top_mod,
        "source": source,
        "note": (
            "lut counts are leaf LUT* cells in the JSON (a packed LUT6_2 may appear "
            "as LUT5+LUT6). slice_half_sites counts distinct SLICE/ABCD placements "
            "when NEXTPNR_BEL or SITE+BEL are present."
        ),
        "totals": {
            "lut_cells": total_lut,
            "ff_cells": total_ff,
            "carry4_cells": sum(agg["cells_by_bucket"][b]["carry4"] for b in BUCKETS),
            "unique_slice_half_sites": sum(unique_sites.values()) if has_bel else None,
        },
        "by_bucket": {},
    }
    for b in BUCKETS:
        cells = dict(agg["cells_by_bucket"][b])
        out["by_bucket"][b] = {
            "lut_cells": cells.get("lut", 0),
            "ff_cells": cells.get("ff", 0),
            "carry4_cells": cells.get("carry4", 0),
            "muxf_cells": cells.get("muxf", 0),
            "bram_cells": cells.get("bram", 0),
            "dsp_cells": cells.get("dsp", 0),
            "other_cells": cells.get("other", 0),
            "unique_slice_half_sites": unique_sites[b] if has_bel else None,
        }
    if len(agg["unclassified_paths"]) > 50:
        out["unclassified_sample"] = agg["unclassified_paths"][:50]
        out["unclassified_truncated"] = len(agg["unclassified_paths"])
    elif agg["unclassified_paths"]:
        out["unclassified_sample"] = agg["unclassified_paths"]
    return out


def attribute_file(path: Path, *, top: str | None = None) -> dict:
    design = json.loads(path.read_text())
    return attribute_design(design, top=top, source=str(path))


def merge_synth_and_packed(synth: dict, packed: dict | None) -> dict:
    """Synth hierarchy buckets plus packed-site overlay (sites from packed file)."""
    base = dict(synth)
    if packed is None:
        base["placement_overlay"] = None
        return base
    base["placement_overlay"] = {
        "source": packed.get("source"),
        "totals": packed.get("totals"),
        "by_bucket": packed.get("by_bucket"),
    }
    return base


def main() -> None:
    import argparse
    import sys

    parser = argparse.ArgumentParser(description="Attribute cells/sites to study buckets.")
    parser.add_argument("json", type=Path, help="Yosys or nextpnr JSON")
    parser.add_argument("-o", "--out", type=Path, default=None)
    parser.add_argument("--top", default=None)
    parser.add_argument("--packed", type=Path, default=None, help="optional packed/placed JSON for BELs")
    args = parser.parse_args()
    syn = attribute_file(args.json, top=args.top)
    if args.packed and args.packed.is_file():
        pack = attribute_file(args.packed, top=args.top)
        syn = merge_synth_and_packed(syn, pack)
    text = json.dumps(syn, indent=2) + "\n"
    if args.out:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(text)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()