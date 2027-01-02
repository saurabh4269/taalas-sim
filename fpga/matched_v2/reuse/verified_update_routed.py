#!/usr/bin/env python3
"""Apply logical packed words directly to parent routed.json (no donor route)."""

from __future__ import annotations

import copy
from typing import Any

from fpga.init_decode import _parse_init_value
from fpga.matched_v2.reuse.bram_yosys_init import init_params_for_ramb_cells
from fpga.matched_v2.reuse.fasm_physical_decode import _init_param_from_int
from fpga.p_storage.explicit_init import init_p_leaf_init, init_s_plane_init
from fpga.p_storage.layout import coeffs_from_packed_words, word_depth

from fpga.matched_v2.reuse.verified_update_template import _INIT_P_CELL, _INIT_S_CELL


def apply_words_to_routed_doc(
    parent_doc: dict[str, Any],
    *,
    family: str,
    words: list[int],
    p: int,
    n_trits: int,
    template_entries: list[dict[str, Any]],
) -> tuple[dict[str, Any], int]:
    doc = copy.deepcopy(parent_doc)
    fam = family.lower()
    updated = 0
    if fam == "init_p":
        coeffs = coeffs_from_packed_words(words, p, n_trits)
        groups: dict[tuple[int, int], int] = {}
        for ent in template_entries:
            slot = ent["slot"]
            if slot.get("half") != "LUT6":
                continue
            lane, grp = int(slot["lane"]), int(slot["group"])
            groups[(lane, grp)] = init_p_leaf_init(coeffs, p, n_trits, lane, grp)
        for ent in template_entries:
            mod, cn = ent["mod"], ent["cell"]
            slot = ent["slot"]
            lane, grp = int(slot["lane"]), int(slot["group"])
            half = slot.get("half")
            merged = groups[(lane, grp)]
            if half == "LUT6":
                val = (merged >> 32) & ((1 << 32) - 1)
            elif half == "LUT5":
                val = merged & ((1 << 32) - 1)
            else:
                continue
            cell = doc["modules"][mod]["cells"][cn]
            cell.setdefault("parameters", {})["INIT"] = _init_param_from_int(val, width=64)
            updated += 1
        return doc, updated

    if fam == "init_s":
        coeffs = coeffs_from_packed_words(words, p, n_trits)
        dw = word_depth(n_trits, p)
        planes: dict[tuple[int, int, int], int] = {}
        for lane in range(p):
            for grp in range((dw + 63) // 64):
                for plane in (0, 1):
                    planes[(lane, grp, plane)] = init_s_plane_init(
                        coeffs, p, n_trits, lane, grp, plane
                    )
        for ent in template_entries:
            slot = ent["slot"]
            key = (int(slot["lane"]), int(slot["group"]), int(slot["plane"]))
            val = planes[key]
            mod, cn = ent["mod"], ent["cell"]
            doc["modules"][mod]["cells"][cn].setdefault("parameters", {})["INIT"] = _init_param_from_int(
                val, width=64
            )
            updated += 1
        return doc, updated

    if fam == "bram":
        cell_order = sorted({(ent["mod"], ent["cell"]) for ent in template_entries})
        params_per_cell = init_params_for_ramb_cells(words, p=p, n_cells=max(len(cell_order), 1))
        cell_params = {
            cell_order[i]: params_per_cell[min(i, len(params_per_cell) - 1)]
            for i in range(len(cell_order))
        }
        for ent in template_entries:
            key = (ent["mod"], ent["cell"])
            pname = str(ent["slot"]["init_param"])
            val = cell_params[key].get(pname)
            if val is None:
                continue
            doc["modules"][ent["mod"]]["cells"][ent["cell"]].setdefault("parameters", {})[pname] = val
            updated += 1
        return doc, updated

    raise ValueError(f"apply_words_to_routed_doc: unsupported family {family}")