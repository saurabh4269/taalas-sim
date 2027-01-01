#!/usr/bin/env python3
"""Deltas for single-slot candidate vs a270789 and vs 1266d14 fix receipts."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]


def _index(doc: dict[str, Any]) -> dict[tuple[str, str], dict[str, Any]]:
    out: dict[tuple[str, str], dict[str, Any]] = {}
    for row in doc.get("cells") or []:
        key = (str(row.get("image")), str(row.get("family")))
        out[key] = row
    return out


def _delta_rows(
    keys: list[tuple[str, str]],
    base: dict[tuple[str, str], dict[str, Any]],
    cand: dict[tuple[str, str], dict[str, Any]],
    baseline_name: str,
) -> list[dict[str, Any]]:
    rows = []
    for key in keys:
        b = base.get(key, {})
        c = cand.get(key, {})
        bv = b.get("vivado") or {}
        cv = c.get("vivado") or {}
        row: dict[str, Any] = {
            "image": key[0],
            "family": key[1],
            "baseline": baseline_name,
            "baseline_wp02": b.get("source_commit"),
            "candidate_wp02": c.get("source_commit"),
            "candidate_vivado": cv,
            "baseline_vivado": bv,
        }
        if bv and cv:
            row["delta"] = {
                "slice_lutx": cv.get("slice_lutx", 0) - bv.get("slice_lutx", 0),
                "ff": cv.get("ff", 0) - bv.get("ff", 0),
                "ramb36": cv.get("ramb36", 0) - bv.get("ramb36", 0),
                "fmax_mhz": None
                if cv.get("fmax_mhz") is None or bv.get("fmax_mhz") is None
                else round(float(cv["fmax_mhz"]) - float(bv["fmax_mhz"]), 2),
            }
        else:
            row["delta"] = None
        rows.append(row)
    return rows


def _stall_table(dyn_doc: dict[str, Any]) -> list[dict[str, Any]]:
    out = []
    for row in dyn_doc.get("cells") or []:
        v = row.get("vivado") or {}
        stall = v.get("stall_rsp_ready_to_req_ready") or {}
        if not stall.get("present"):
            continue
        out.append(
            {
                "image": row.get("image"),
                "family": row.get("family"),
                "data_path_delay_ns_max": stall.get("data_path_delay_ns_max"),
                "slack_ns_best": stall.get("slack_ns_best"),
                "paths_reported": stall.get("paths_reported"),
            }
        )
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--a270789", type=Path, required=True)
    ap.add_argument("--fix-1266-tied", type=Path, required=True)
    ap.add_argument("--fix-1266-dynamic", type=Path, required=True)
    ap.add_argument("--candidate-tied", type=Path, required=True)
    ap.add_argument("--candidate-dynamic", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()

    a27 = json.loads(args.a270789.read_text())
    f_t = json.loads(args.fix_1266_tied.read_text())
    f_d = json.loads(args.fix_1266_dynamic.read_text())
    s_t = json.loads(args.candidate_tied.read_text())
    s_d = json.loads(args.candidate_dynamic.read_text())

    keys = sorted(
        set(_index(a27)) | set(_index(f_t)) | set(_index(s_t)) | set(_index(s_d))
    )

    doc = {
        "schema_version": "matched_v2_single_slot_delta_p8_v1",
        "candidate_label": s_t.get("release_label"),
        "candidate_wp02": s_t.get("wp02_generator_commit"),
        "tag_width_provenance": {
            "a270789_vivado_pre_acceptance_baseline": {
                "tag_w_bits": 16,
                "rtl": "matched_weight_unit_p TAG_W=16; fpga/matched_v2/generator/emit_ooc.py req_tag[15:0]",
                "not_used": "Legacy fpga/gen/p_storage top_*_P8.sv (8-bit req_tag) — openXC7 historical p_storage receipts only",
            }
        },
        "vs_a270789_tied_high": _delta_rows(keys, _index(a27), _index(s_t), "a270789_pre_acceptance"),
        "vs_a270789_dynamic_ready": _delta_rows(keys, _index(a27), _index(s_d), "a270789_pre_acceptance"),
        "vs_1266d14_tied_high": _delta_rows(keys, _index(f_t), _index(s_t), "1266d14_fix_candidate_tied"),
        "vs_1266d14_dynamic_ready": _delta_rows(keys, _index(f_d), _index(s_d), "1266d14_fix_candidate_dynamic"),
        "dynamic_ready_stall_timing_rsp_ready_to_req_ready": _stall_table(s_d),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "stall_rows": len(doc["dynamic_ready_stall_timing_rsp_ready_to_req_ready"])}, indent=2))


if __name__ == "__main__":
    main()