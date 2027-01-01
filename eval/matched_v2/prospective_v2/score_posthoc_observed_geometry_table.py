#!/usr/bin/env python3
"""POST-HOC table of observed LUT/FF/RAMB36 by image × style × P (not primary score)."""

from __future__ import annotations

import argparse
import json
from collections import defaultdict
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.receipt_io import observation_stage, packed_bram_equiv

OUT_DEFAULT = (
    ROOT
    / "results/matched_v2/prospective_v2/score/"
    "prospective_multi_image_v2_posthoc_observed_geometry.json"
)
IMAGES = ("MI2_B0K", "MI2_B3Q", "MI2_DEG_Z", "MI2_SPQ", "MI2_SYN_BLK")
STYLES = ("bram", "dist", "init_p", "init_s", "logic_inferred")
WIDTHS = (8, 64)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--primary-score", type=Path, required=True)
    ap.add_argument("--out", type=Path, default=OUT_DEFAULT)
    args = ap.parse_args()
    primary = json.loads(args.primary_score.read_text())
    cells: list[dict[str, Any]] = []
    by_style_p: dict[str, dict[int, list[dict[str, Any]]]] = defaultdict(
        lambda: defaultdict(list)
    )
    for row in primary.get("rows") or []:
        key = str(row.get("key", ""))
        parts = key.split("|")
        if len(parts) != 4:
            continue
        image_id, p_s, style, _seed_s = parts
        p = int(p_s[1:])
        rel = row.get("receipt_path")
        stage = "primary_observed_only"
        ramb_detail: dict[str, Any] = {}
        if rel:
            rp = ROOT / str(rel)
            if rp.is_file():
                doc = json.loads(rp.read_text())
                stage = observation_stage(doc)
                rb = (doc.get("resources") or {}).get("routed_physical_bels") or {}
                ramb_detail = {
                    "ramb36e1": rb.get("ramb36e1"),
                    "ramb18e1": rb.get("ramb18e1"),
                    "resources.ramb36_equiv": (doc.get("resources") or {}).get(
                        "ramb36_equiv"
                    ),
                    "packed_bram_equiv_post_hoc": packed_bram_equiv(doc),
                }
        obs = row.get("observed") or {}
        frozen_bram = obs.get("ramb36_equiv")
        cell = {
            "key": key,
            "image_id": image_id,
            "p": p,
            "storage_style": style,
            "observation_stage": stage,
            "slice_lutx": obs.get("slice_lutx"),
            "slice_ffx": obs.get("slice_ffx"),
            "ramb36_equiv_frozen_primary_packed_triplet": frozen_bram,
            "ramb36_equiv_post_hoc": packed_bram_equiv(
                json.loads((ROOT / str(rel)).read_text())
            )
            if rel and (ROOT / str(rel)).is_file()
            else None,
            "ramb_bel_detail": ramb_detail,
            "receipt_path": rel,
        }
        cells.append(cell)
        by_style_p[style][p].append(cell)

    uniqueness: dict[str, Any] = {}
    for style in STYLES:
        for p in WIDTHS:
            subset = by_style_p[style][p]
            if not subset:
                continue
            lut_set = {c["slice_lutx"] for c in subset}
            ff_set = {c["slice_ffx"] for c in subset}
            bram_set = {c["ramb36_equiv_post_hoc"] for c in subset}
            uniqueness[f"{style}|P{p}"] = {
                "distinct_lutx": len(lut_set),
                "distinct_ffx": len(ff_set),
                "distinct_ramb36_equiv_post_hoc": len(bram_set),
                "lutx_values": sorted(lut_set),
                "ffx_values": sorted(ff_set),
                "ramb36_equiv_post_hoc_values": sorted(bram_set),
            }

    doc: dict[str, Any] = {
        "schema": "prospective-multi-image-v2-posthoc-observed-geometry-v1",
        "label": "POST-HOC secondary — not part of frozen H1/H2 primary analysis",
        "measurement_labels": {
            "measured_eda_nextpnr_routed": "nextpnr utilisation / routed_physical_bels",
            "synth_only_yosys_boundary": (
                "Yosys-only boundary receipt (MI2_DEG_Z bram); nextpnr skipped"
            ),
        },
        "frozen_primary_score_sha256_note": (
            "Row observed.* copied from frozen primary at 6f9d3650; "
            "ramb36_equiv_post_hoc uses packed_bram_equiv for disclosure."
        ),
        "cells": cells,
        "uniqueness_summary": uniqueness,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"wrote {args.out} cells={len(cells)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())