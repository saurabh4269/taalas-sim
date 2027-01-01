#!/usr/bin/env python3
"""Compare matched_v2 P8 Vivado receipts: baseline vs fix candidate (+ optional dynamic rsp)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any


def _index(doc: dict[str, Any]) -> dict[tuple[str, str], dict[str, Any]]:
    out: dict[tuple[str, str], dict[str, Any]] = {}
    for row in doc.get("cells") or []:
        key = (str(row.get("image")), str(row.get("family")))
        out[key] = row
    return out


def _delta_row(
    key: tuple[str, str],
    base: dict[str, Any] | None,
    cand: dict[str, Any] | None,
) -> dict[str, Any]:
    bv = (base or {}).get("vivado") or {}
    cv = (cand or {}).get("vivado") or {}
    out: dict[str, Any] = {
        "image": key[0],
        "family": key[1],
        "baseline_wp02": (base or {}).get("source_commit"),
        "candidate_wp02": (cand or {}).get("source_commit"),
        "baseline_vivado": bv,
        "candidate_vivado": cv,
    }
    if bv and cv:
        out["delta"] = {
            "slice_lutx": cv.get("slice_lutx", 0) - bv.get("slice_lutx", 0),
            "ff": cv.get("ff", 0) - bv.get("ff", 0),
            "ramb36": cv.get("ramb36", 0) - bv.get("ramb36", 0),
            "ramb18": cv.get("ramb18", 0) - bv.get("ramb18", 0),
            "fmax_mhz": None
            if cv.get("fmax_mhz") is None or bv.get("fmax_mhz") is None
            else round(float(cv["fmax_mhz"]) - float(bv["fmax_mhz"]), 2),
        }
    else:
        out["delta"] = None
    return out


def _geometry_pairs(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    by_fam: dict[str, list[dict[str, Any]]] = {}
    for r in rows:
        if r.get("delta") is None:
            continue
        by_fam.setdefault(str(r["family"]), []).append(r)
    pairs = []
    for fam, lst in sorted(by_fam.items()):
        t16 = next((x for x in lst if x["image"] == "T16"), None)
        pr16 = next((x for x in lst if x["image"] == "PR16"), None)
        if not t16 or not pr16:
            continue
        ct = t16["candidate_vivado"]
        cp = pr16["candidate_vivado"]
        identical = (
            ct.get("slice_lutx") == cp.get("slice_lutx")
            and ct.get("ff") == cp.get("ff")
            and ct.get("ramb36") == cp.get("ramb36")
            and ct.get("ramb18") == cp.get("ramb18")
        )
        pairs.append(
            {
                "family": fam,
                "t16_pr16_candidate_identical_resources": identical,
                "t16_lut": ct.get("slice_lutx"),
                "pr16_lut": cp.get("slice_lutx"),
                "t16_fmax_mhz": ct.get("fmax_mhz"),
                "pr16_fmax_mhz": cp.get("fmax_mhz"),
            }
        )
    return pairs


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--baseline", type=Path, required=True)
    ap.add_argument("--candidate-tied", type=Path, required=True)
    ap.add_argument("--candidate-dynamic", type=Path, default=None)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()

    base_doc = json.loads(args.baseline.read_text())
    tied_doc = json.loads(args.candidate_tied.read_text())
    dyn_doc = (
        json.loads(args.candidate_dynamic.read_text()) if args.candidate_dynamic and args.candidate_dynamic.is_file() else None
    )

    bi = _index(base_doc)
    ti = _index(tied_doc)
    di = _index(dyn_doc) if dyn_doc else {}

    keys = sorted(set(bi) | set(ti) | set(di))
    tied_rows = [_delta_row(k, bi.get(k), ti.get(k)) for k in keys]
    dyn_rows = [_delta_row(k, bi.get(k), di.get(k)) for k in keys] if di else []

    doc = {
        "schema_version": "matched_v2_vivado_delta_p8_v1",
        "baseline_label": base_doc.get("release_label"),
        "baseline_wp02": base_doc.get("wp02_generator_commit"),
        "candidate_label": tied_doc.get("release_label"),
        "candidate_wp02": tied_doc.get("wp02_generator_commit"),
        "vs_baseline_tied_high": tied_rows,
        "geometry_t16_pr16_tied": _geometry_pairs(tied_rows),
    }
    if dyn_rows:
        doc["vs_baseline_dynamic_ready"] = dyn_rows
        doc["geometry_t16_pr16_dynamic"] = _geometry_pairs(dyn_rows)
        doc["dynamic_vs_tied_ff_delta"] = []
        for k in keys:
            t = ti.get(k, {}).get("vivado") or {}
            d = di.get(k, {}).get("vivado") or {}
            if t and d:
                doc["dynamic_vs_tied_ff_delta"].append(
                    {
                        "image": k[0],
                        "family": k[1],
                        "ff_delta": d.get("ff", 0) - t.get("ff", 0),
                        "lut_delta": d.get("slice_lutx", 0) - t.get("slice_lutx", 0),
                    }
                )

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "rows": len(tied_rows)}, indent=2))


if __name__ == "__main__":
    main()