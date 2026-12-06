"""Paired LUT6_2 BELs and unique sites from a nextpnr write JSON.

nextpnr stores the placement as NEXTPNR_BEL, often SLICE_X0Y0/A6LUT or
SLICE_X0Y0/A5LUT. A pair is one cell, or two cells, whose 5LUT and 6LUT
share a site. If the JSON has no BEL attributes the counts are null.
"""

from __future__ import annotations

import re

BEL = re.compile(r"(SLICE_X\d+Y\d+)/([A-D])([56])LUT")


def _cells(design: dict):
    modules = design.get("modules") or {}
    for module in modules.values():
        cells = module.get("cells") or {}
        if isinstance(cells, dict):
            yield from cells.items()
        elif isinstance(cells, list):
            for cell in cells:
                yield cell.get("name", ""), cell


def _bel(cell: dict) -> str | None:
    attrs = cell.get("attributes") or {}
    for key in ("NEXTPNR_BEL", "BEL", "bel"):
        if key in attrs:
            value = attrs[key]
            if isinstance(value, str):
                return value
            if isinstance(value, dict) and "value" in value:
                return str(value["value"])
    return None


def counts(design: dict) -> dict:
    sites: dict[str, set[str]] = {}
    lut6_2 = 0
    bel_hits = 0
    for _name, cell in _cells(design):
        typ = str(cell.get("type", ""))
        if "LUT6_2" not in typ:
            continue
        lut6_2 += 1
        bel = _bel(cell)
        if not bel:
            continue
        match = BEL.search(bel)
        if not match:
            continue
        bel_hits += 1
        site = match.group(1) + "/" + match.group(2)
        half = match.group(3)
        sites.setdefault(site, set()).add(half)
    if lut6_2 and bel_hits == 0:
        return {
            "lut6_2_cells": lut6_2,
            "sites_with_both_5_and_6": None,
            "sites_with_one_half_recorded": None,
            "unique_slice_sites": None,
            "note": "JSON had LUT6_2 cells and no NEXTPNR_BEL. Counts are not inferred.",
        }
    both = sum(1 for halves in sites.values() if halves == {"5", "6"})
    one = sum(1 for halves in sites.values() if len(halves) == 1)
    slice_sites = {site.split("/")[0] for site in sites}
    return {
        "lut6_2_cells": lut6_2,
        "sites_with_both_5_and_6": both,
        "sites_with_one_half_recorded": one,
        "unique_slice_sites": len(slice_sites),
        "note": (
            "A packed LUT6_2 is often recorded as only the 6LUT BEL; "
            "sites_with_one_half_recorded is that case, not proof of a split. "
            "sites_with_both_5_and_6 means both halves were named. "
            "unique_slice_sites is distinct SLICE_XnYn values."
        ),
    }
