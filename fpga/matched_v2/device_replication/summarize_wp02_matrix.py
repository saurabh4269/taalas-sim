#!/usr/bin/env python3
"""Summarize WP11 100T matrix and compare qualitative patterns to 200T historical."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
MATRIX = ROOT / "results/matched_v2/device_replication/runs/wp02_preaccept/matrix_summary.json"
HIST_DIR = ROOT / "results"
OUT_MD = ROOT / "results/matched_v2/device_replication/runs/wp02_preaccept/matrix_analysis.md"
OUT_JSON = ROOT / "results/matched_v2/device_replication/runs/wp02_preaccept/matrix_table.json"

FAMILY_TO_STYLE = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}


def load_receipt(path: Path) -> dict:
    return json.loads(path.read_text())


def hist_path(image: str, family: str, seed: int) -> Path | None:
    style = FAMILY_TO_STYLE[family]
    if image == "T16":
        p = HIST_DIR / f"p_storage_P8_{style}_s{seed}_t16_clean_v1.json"
        if p.is_file():
            return p
        p2 = HIST_DIR / f"p_storage_P8_{style}_s{seed}_pilot7_clean_v1.json"
        return p2 if p2.is_file() else None
    # PR16 historical clean_v1 P8 receipts not in repo snapshot
    return None


def row_from_receipt(rec: dict, *, device: str) -> dict:
    res = rec.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    yosys = res.get("yosys_synth_cells") or {}
    cbt = tuple(sorted((res.get("cells_by_type") or {}).items()))
    ybt = tuple(sorted((yosys.get("cells_by_type") or {}).items()))
    return {
        "device": device,
        "qualified": rec.get("exit_code") == 0 and rec.get("route_completed"),
        "lut_cells_yosys": res.get("lut_cells_yosys"),
        "slice_lutx_routed": bel.get("slice_lutx") or res.get("slice_lutx"),
        "slice_ffx_routed": bel.get("slice_ffx"),
        "ramb36_equiv": res.get("ramb36_equiv"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "timing_evidence": rec.get("timing_evidence"),
        "cells_by_type_key": cbt,
        "yosys_cells_key": ybt,
        "candidate": "pre-acceptance candidate",
    }


def main() -> int:
    rows = json.loads(MATRIX.read_text())
    table: list[dict] = []
    for ent in rows:
        rp = ent.get("receipt_path")
        if not rp:
            table.append({**ent, "error": "no receipt"})
            continue
        rec = load_receipt(Path(rp))
        r = row_from_receipt(rec, device="xc7a100t-csg324-1")
        r.update(
            {
                "image": ent["image"],
                "family": ent["family"],
                "seed": ent["seed"],
                "terminal_status": ent.get("terminal_status"),
                "receipt_path": rp,
            }
        )
        hist = hist_path(ent["image"], ent["family"], ent["seed"])
        if hist:
            hr = load_receipt(hist)
            h = row_from_receipt(hr, device="xc7a200t-sbg484-1")
            r["hist_200t_lut_yosys"] = h["lut_cells_yosys"]
            r["hist_200t_slice_lutx"] = h["slice_lutx_routed"]
            r["hist_200t_fmax"] = h["routed_fmax_mhz"]
        table.append(r)

    OUT_JSON.write_text(json.dumps(table, indent=2) + "\n")

    # Seed invariance on 100T: yosys packed inventory per (image, family)
    inv_notes: list[str] = []
    from itertools import groupby

    def key_img_fam(r: dict) -> tuple:
        return (r["image"], r["family"])

    sorted_t = sorted([r for r in table if "lut_cells_yosys" in r], key=key_img_fam)
    for (img, fam), grp in groupby(sorted_t, key=key_img_fam):
        g = list(grp)
        luts = {x["seed"]: x["lut_cells_yosys"] for x in g}
        ckeys = {x["seed"]: x["yosys_cells_key"] for x in g}
        fmax = {x["seed"]: x["routed_fmax_mhz"] for x in g}
        sites = {x["seed"]: x["slice_lutx_routed"] for x in g}
        inv_lut = len(set(luts.values())) == 1
        inv_pack = len(set(ckeys.values())) == 1
        inv_site = len(set(sites.values())) == 1
        inv_fmax = len(set(fmax.values())) == 1
        inv_notes.append(
            f"**{img} {fam}** (100T WP02): "
            f"Yosys LUT cells seed-invariant={inv_lut} ({luts}); "
            f"cells_by_type invariant={inv_pack}; "
            f"routed slice_lutx invariant={inv_site} ({sites}); "
            f"routed_fmax invariant={inv_fmax} ({fmax})"
        )

    # T16 vs PR16 topology (non-LOGIC): compare yosys inventory at same family+seed
    topo: list[str] = []
    for fam in ("bram", "lutram", "init_p", "init_s"):
        for seed in (7, 13, 29):
            t16 = next((r for r in table if r["image"] == "T16" and r["family"] == fam and r["seed"] == seed), None)
            pr = next((r for r in table if r["image"] == "PR16" and r["family"] == fam and r["seed"] == seed), None)
            if not t16 or not pr:
                continue
            same = t16["yosys_cells_key"] == pr["yosys_cells_key"] and t16["lut_cells_yosys"] == pr["lut_cells_yosys"]
            topo.append(
                f"{fam} s{seed}: T16 vs PR16 Yosys topology match={same} "
                f"(LUT {t16['lut_cells_yosys']} vs {pr['lut_cells_yosys']})"
            )

    lines = [
        "# WP11 device matrix — xc7a100tcsg324 (pre-acceptance candidate)",
        "",
        f"Source: `{MATRIX.relative_to(ROOT)}` ({len(rows)} cells).",
        "Labels: **measured_eda** (resources), **nextpnr_timed** (routed_fmax_mhz).",
        "",
        "## Per-cell table",
        "",
        "| image | family | seed | status | lut_yosys | slice_lutx | ramb36 | fmax MHz | 200T lut | 200T lutx | 200T fmax |",
        "|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for r in sorted(table, key=lambda x: (x.get("image", ""), x.get("family", ""), x.get("seed", 0))):
        if "error" in r:
            lines.append(f"| {r.get('image')} | {r.get('family')} | {r.get('seed')} | ERROR | | | | | | | |")
            continue
        lines.append(
            f"| {r['image']} | {r['family']} | {r['seed']} | {r.get('terminal_status')} | "
            f"{r.get('lut_cells_yosys')} | {r.get('slice_lutx_routed')} | {r.get('ramb36_equiv')} | "
            f"{r.get('routed_fmax_mhz')} | {r.get('hist_200t_lut_yosys', '—')} | "
            f"{r.get('hist_200t_slice_lutx', '—')} | {r.get('hist_200t_fmax', '—')} |"
        )
    lines.extend(["", "## 100T seed sensitivity (packed vs placed vs timed)", ""] + inv_notes)
    lines.extend(["", "## T16 vs PR16 synthesis topology (non-LOGIC)", ""] + topo)
    lines.extend(
        [
            "",
            "## Comparison to historical 200T narrative",
            "",
            "- Historical discovery (200T SBG484, *legacy* emitter): **packed LUT inventory** stable across "
            "placement seeds; **routed occupancy and nextpnr fmax** seed-variant; **T16 vs PR16** matched "
            "for non-LOGIC families on equal geometry.",
            "- This matrix uses **WP02 matched_v2 @ a270789** on **100T CSG324** — not bit-comparable to "
            "legacy 200T receipts; qualitative pattern check only.",
            "- Where `hist_200t_*` columns are populated (T16 clean_v1 seed 7 only in this checkout), "
            "absolute counts differ as expected across device and RTL generation.",
        ]
    )
    OUT_MD.write_text("\n".join(lines) + "\n")
    print(OUT_MD.read_text())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())