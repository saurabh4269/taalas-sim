#!/usr/bin/env python3
"""Main-effects and interaction table from pack_factorial JSON receipts."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any

FULL_CHIP = ("seq_vcc", "seq_literal", "combo_vcc", "combo_literal")

METRICS = (
    ("pack_util.slice_lutx_used", "slice_lutx_used"),
    ("pack_util.lut6_2_split", "lut6_2_split"),
    ("pack_util.carry_luts_duplicated", "carry_luts_duplicated"),
    ("bel_lut6_2.unique_slice_sites", "lut6_2_unique_slice_sites"),
    ("attribution.totals.lut_cells", "attrib_lut_cells"),
    ("attribution.by_bucket.rom.lut_cells", "attrib_rom_lut"),
    ("attribution.by_bucket.selector.lut_cells", "attrib_selector_lut"),
    ("attribution.by_bucket.divider.lut_cells", "attrib_divider_lut"),
    ("attribution.by_bucket.datapath.lut_cells", "attrib_datapath_lut"),
)


def _get(doc: dict, dotted: str) -> Any:
    cur: Any = doc
    for part in dotted.split("."):
        if not isinstance(cur, dict):
            return None
        cur = cur.get(part)
    return cur


def _mean(vals: list[float]) -> float | None:
    if not vals:
        return None
    return sum(vals) / len(vals)


def load_receipts(results_dir: Path) -> dict[str, dict]:
    out = {}
    for path in sorted(results_dir.glob("pack_matrix_*.json")):
        corner = path.stem.replace("pack_matrix_", "")
        out[corner] = json.loads(path.read_text())
    for path in sorted(results_dir.glob("pack_factorial_*.json")):
        corner = path.stem.replace("pack_factorial_", "")
        out[corner] = json.loads(path.read_text())
    return out


def two_by_two(receipts: dict[str, dict], metric_key: str, label: str) -> dict:
    cells = {}
    for corner in FULL_CHIP:
        val = _get(receipts.get(corner, {}), metric_key)
        if val is not None:
            cells[corner] = float(val)

    def cell(div: str, i5: str) -> float | None:
        key = f"{div}_{i5}"
        return cells.get(key)

    seq_v, combo_v = cell("seq", "vcc"), cell("combo", "vcc")
    seq_l, combo_l = cell("seq", "literal"), cell("combo", "literal")

    divider_main = None
    if seq_v is not None and combo_v is not None:
        divider_main = (seq_v + (seq_l or seq_v)) / (2 if seq_l is not None else 1) - (
            combo_v + (combo_l or combo_v)
        ) / (2 if combo_l is not None else 1)

    i5_main = None
    if seq_v is not None and seq_l is not None:
        i5_main = seq_v - seq_l

    interaction = None
    if all(x is not None for x in (seq_v, seq_l, combo_v, combo_l)):
        interaction = (seq_v - seq_l) - (combo_v - combo_l)

    rom_v = _get(receipts.get("rom_vcc", {}), metric_key)
    rom_l = _get(receipts.get("rom_literal", {}), metric_key)
    wl_seq = _get(receipts.get("weightless_seq", {}), metric_key)

    return {
        "metric": label,
        "metric_path": metric_key,
        "cells": cells,
        "divider_main_effect_seq_minus_combo": divider_main,
        "i5_main_effect_vcc_minus_literal": i5_main,
        "interaction_vcc_minus_literal_of_seq_minus_combo": interaction,
        "control_rom_vcc": rom_v,
        "control_rom_literal": rom_l,
        "control_weightless_seq": wl_seq,
        "label_divider_main": "seq minus combo (positive: sequential divider uses more)",
        "label_i5_main": "vcc minus literal I5 tie (positive: kept VCC uses more)",
        "label_interaction": "(seq_vcc-seq_literal)-(combo_vcc-combo_literal)",
    }


def analyze(receipts: dict[str, dict]) -> dict:
    missing = [c for c in FULL_CHIP if c not in receipts]
    rows = [two_by_two(receipts, path, label) for path, label in METRICS]
    return {
        "experiment": "pack_factorial",
        "evidence": "measured" if not missing else "partial",
        "full_chip_corners_present": [c for c in FULL_CHIP if c in receipts],
        "full_chip_corners_missing": missing,
        "note": (
            "Main effects are simple differences on the 2x2 divider×I5 grid. "
            "Controls are rom_* (ROM-only) and weightless_seq (zero trit). "
            "Null cells mean that receipt or metric was absent."
        ),
        "effects": rows,
    }


def main() -> None:
    root = Path(__file__).resolve().parents[2]
    results = root / "results"
    if len(sys.argv) > 1:
        results = Path(sys.argv[1])
    dest = results / "pack_factorial_analysis.json"
    receipts = load_receipts(results)
    doc = analyze(receipts)
    dest.write_text(json.dumps(doc, indent=2) + "\n")
    print(dest)
    if doc["full_chip_corners_missing"]:
        print("missing corners:", ", ".join(doc["full_chip_corners_missing"]), file=sys.stderr)


if __name__ == "__main__":
    main()