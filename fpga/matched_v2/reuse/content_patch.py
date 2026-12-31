#!/usr/bin/env python3
"""Patch coefficient INIT/content fields in a placed/routed JSON from a donor netlist."""

from __future__ import annotations

import copy
import json
import time
from pathlib import Path
from typing import Any

from fpga.init_decode import assert_p_storage_netlist_matches_weights
from fpga.matched_v2.reuse.eligibility import eligibility_for_family, is_content_parameter
from fpga.matched_v2.reuse.structural import structural_fingerprint
from fpga.p_storage.emit import STYLE_INIT_P, STYLE_INIT_S, STYLE_LUT

ROOT = Path(__file__).resolve().parents[3]


def _iter_cells(doc: dict[str, Any]):
    for mod_name, mod in (doc.get("modules") or {}).items():
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if not isinstance(cells, dict):
            continue
        for cell_name, cell in cells.items():
            if isinstance(cell, dict):
                yield str(mod_name), str(cell_name), cell


def _content_map(doc: dict[str, Any]) -> dict[tuple[str, str], dict[str, Any]]:
    out: dict[tuple[str, str], dict[str, Any]] = {}
    for mod, cell, body in _iter_cells(doc):
        params = body.get("parameters") or body.get("attributes") or {}
        if not isinstance(params, dict):
            continue
        content = {k: copy.deepcopy(v) for k, v in params.items() if is_content_parameter(str(k))}
        if content:
            out[(mod, cell)] = content
    return out


def patch_routed_json(
    source_routed: dict[str, Any],
    donor_netlist: dict[str, Any],
    *,
    family: str,
) -> tuple[dict[str, Any], dict[str, Any]]:
    """Return (patched_doc, report)."""
    t0 = time.perf_counter_ns()
    elig = eligibility_for_family(family)
    if not elig.eligible_for_init_patch():
        raise ValueError(f"family {family!r} not eligible for INIT patch: {elig.rationale}")

    src_fp = structural_fingerprint(source_routed)
    don_fp = structural_fingerprint(donor_netlist)
    t_struct = time.perf_counter_ns()
    if src_fp != don_fp:
        raise ValueError(
            "structural fingerprint mismatch after excluding INIT; "
            "reuse would require re-place/re-route or SMatch-style matching"
        )

    donor_content = _content_map(donor_netlist)
    patched = copy.deepcopy(source_routed)
    patched_cells = 0
    patched_fields = 0
    missing: list[str] = []

    for mod, cell, body in _iter_cells(patched):
        key = (mod, cell)
        if key not in donor_content:
            continue
        params = body.setdefault("parameters", {})
        if not isinstance(params, dict):
            params = {}
            body["parameters"] = params
        for pname, pval in donor_content[key].items():
            if pname in params or True:
                params[pname] = copy.deepcopy(pval)
                patched_fields += 1
        patched_cells += 1

    for key in donor_content:
        if key not in {(m, c) for m, c, _ in _iter_cells(patched)}:
            missing.append(f"{key[0]}.{key[1]}")

    t1 = time.perf_counter_ns()
    report = {
        "family": family,
        "structural_fingerprint": src_fp,
        "patched_cells": patched_cells,
        "patched_init_fields": patched_fields,
        "donor_cells_with_init": len(donor_content),
        "missing_donor_cells_in_source": missing,
        "structural_compare_ns": t_struct - t0,
        "patch_ns": t1 - t_struct,
    }
    return patched, report


def _style_for_init_gate(family: str) -> str:
    f = family.lower()
    if f in ("init_p", "lut"):
        return STYLE_INIT_P
    if f == "init_s":
        return STYLE_INIT_S
    if f == "lutram":
        return STYLE_LUT
    return f


def verify_lut_family_against_hex(
    patched_netlist: Path,
    *,
    family: str,
    weights_hex: Path,
    p: int,
    n_trits: int,
) -> dict[str, Any]:
    style = _style_for_init_gate(family)
    if style not in (STYLE_INIT_P, STYLE_INIT_S, STYLE_LUT):
        return {"skipped": True, "reason": "not LUT-leaf family"}
    return assert_p_storage_netlist_matches_weights(
        netlist_json=patched_netlist,
        weights_hex=weights_hex,
        n_trits=n_trits,
        storage_style=style,
        read_parallelism_p=p,
        label="EXT2 patched INIT gate",
    )


def write_patched(path: Path, doc: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")


def patch_file(
    source_routed: Path,
    donor_netlist: Path,
    dest: Path,
    *,
    family: str,
) -> dict[str, Any]:
    src = json.loads(source_routed.read_text())
    don = json.loads(donor_netlist.read_text())
    patched, report = patch_routed_json(src, don, family=family)
    write_patched(dest, patched)
    report["source"] = str(source_routed)
    report["donor"] = str(donor_netlist)
    report["dest"] = str(dest)
    return report