#!/usr/bin/env python3
"""BEL/PIP Jaccard, FASM symdiff, optional baseline fmax deltas for a WP11 matrix."""

from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))

from fpga.matched_v2.device_replication.bel_placement_analysis import (  # noqa: E402
    bel_set_from_routed_json,
    jaccard,
    load_paths,
    non_init_fasm_symdiff_count,
    pip_set_from_fasm,
    routed_json_placement_fingerprint,
)


def load_receipt_metrics(rp: Path) -> dict:
    rec = json.loads(rp.read_text())
    res = rec.get("resources") or {}
    rj, rf = load_paths(rp)
    bels = bel_set_from_routed_json(rj) if rj.is_file() else set()
    pips = pip_set_from_fasm(rf) if rf.is_file() else set()
    return {
        "receipt": str(rp),
        "routed_json": str(rj),
        "routed_fasm": str(rf),
        "bel_count": len(bels),
        "pip_count": len(pips),
        "bel_fp": routed_json_placement_fingerprint(rj) if rj.is_file() else None,
        "bel_set": bels,
        "pip_set": pips,
        "lut_yosys": res.get("lut_cells_yosys"),
        "slice_lutx_count": res.get("slice_lutx"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "timing_evidence": rec.get("timing_evidence"),
    }


def index_matrix(summary_path: Path) -> dict[tuple[str, str, int], dict]:
    rows = json.loads(summary_path.read_text())
    out: dict[tuple[str, str, int], dict] = {}
    for ent in rows:
        rp = ent.get("receipt_path")
        if not rp:
            continue
        key = (ent["image"], ent["family"], ent["seed"])
        m = load_receipt_metrics(Path(rp))
        m.update(
            image=ent["image"],
            family=ent["family"],
            seed=ent["seed"],
            status=ent.get("terminal_status"),
            source_sha=ent.get("source_sha"),
        )
        out[key] = m
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--matrix", type=Path, required=True)
    ap.add_argument("--out-md", type=Path, required=True)
    ap.add_argument("--out-json", type=Path, required=True)
    ap.add_argument("--baseline-matrix", type=Path, default=None)
    ap.add_argument("--title", default="WP11 matrix placement analysis")
    ap.add_argument("--label-note", default="")
    args = ap.parse_args()

    cells = index_matrix(args.matrix)
    baseline = index_matrix(args.baseline_matrix) if args.baseline_matrix and args.baseline_matrix.is_file() else {}

    t16_pr16: list[str] = []
    for fam in ("bram", "lutram", "init_p", "init_s", "logic"):
        for seed in (7, 13, 29):
            t = cells.get(("T16", fam, seed))
            p = cells.get(("PR16", fam, seed))
            if not t or not p:
                continue
            rf_t, rf_p = Path(t["routed_fasm"]), Path(p["routed_fasm"])
            bel_j = jaccard(t["bel_set"], p["bel_set"])
            pip_j = jaccard(t["pip_set"], p["pip_set"])
            fasm_diff = non_init_fasm_symdiff_count(rf_t, rf_p) if rf_t.is_file() and rf_p.is_file() else None
            ft, fp_ = t["routed_fmax_mhz"], p["routed_fmax_mhz"]
            dfmax = (fp_ - ft) if ft is not None and fp_ is not None else None
            t16_pr16.append(
                f"{fam} s{seed}: BEL J={bel_j:.4f} PIP J={pip_j:.4f} "
                f"non-INIT FASM symdiff={fasm_diff} Δfmax(PR16−T16)={dfmax}"
            )

    baseline_lines: list[str] = []
    if baseline:
        for key, cur in sorted(cells.items()):
            base = baseline.get(key)
            if not base:
                baseline_lines.append(f"{key}: no baseline receipt")
                continue
            img, fam, seed = key
            bel_j = jaccard(cur["bel_set"], base["bel_set"])
            pip_j = jaccard(cur["pip_set"], base["pip_set"])
            rf_c, rf_b = Path(cur["routed_fasm"]), Path(base["routed_fasm"])
            fasm_diff = non_init_fasm_symdiff_count(rf_c, rf_b) if rf_c.is_file() and rf_b.is_file() else None
            fc, fb = cur["routed_fmax_mhz"], base["routed_fmax_mhz"]
            d_fmax = (fc - fb) if fc is not None and fb is not None else None
            baseline_lines.append(
                f"{img} {fam} s{seed}: vs a270789 BEL J={bel_j:.4f} PIP J={pip_j:.4f} "
                f"non-INIT FASM symdiff={fasm_diff} Δfmax(new−base)={d_fmax}"
            )

    serial = {
        k: {kk: vv for kk, vv in v.items() if kk not in ("bel_set", "pip_set")}
        for k, v in cells.items()
    }
    args.out_json.parent.mkdir(parents=True, exist_ok=True)
    args.out_json.write_text(json.dumps({"cells": {str(k): v for k, v in serial.items()}}, indent=2) + "\n")

    lines = [f"# {args.title}", ""]
    if args.label_note:
        lines.extend([args.label_note, ""])
    lines.extend(["## T16 vs PR16 (same seed): BEL / PIP / FASM / fmax", ""] + t16_pr16)
    if baseline_lines:
        lines.extend(["", "## Per-cell delta vs baseline matrix (a270789)", ""] + baseline_lines)
    rel_json = args.out_json
    try:
        rel_json = args.out_json.relative_to(ROOT)
    except ValueError:
        rel_json = args.out_json.resolve().relative_to(ROOT.resolve())
    lines.append(f"\nMachine-readable: `{rel_json}`.\n")
    args.out_md.write_text("\n".join(lines))
    print(args.out_md.read_text())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())