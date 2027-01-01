#!/usr/bin/env python3
"""Summarize stall backpressure timing per storage family (dynamic_ready runs)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--receipt", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    doc = json.loads(args.receipt.read_text())
    by_family: dict[str, list[dict[str, Any]]] = {}
    for row in doc.get("cells") or []:
        fam = str(row.get("family"))
        v = row.get("vivado") or {}
        stall = v.get("stall_rsp_ready_to_req_ready") or v.get("stall_backpressure") or {}
        if not stall.get("present"):
            continue
        by_family.setdefault(fam, []).append(
            {
                "image": row.get("image"),
                "run_dir": v.get("run_dir"),
                "stall": stall,
            }
        )

    summary: dict[str, Any] = {
        "schema_version": "matched_v2_stall_backpressure_per_family_v1",
        "receipt": str(args.receipt.relative_to(ROOT)),
        "wp02_commit": doc.get("rtl_commit") or doc.get("wp02_generator_commit"),
        "release_label": doc.get("release_label"),
        "families": {},
    }
    for fam, rows in sorted(by_family.items()):
        best_slacks = []
        for r in rows:
            st = r["stall"]
            bp = st.get("best_through_path") or {}
            if bp.get("slack_ns") is not None:
                best_slacks.append(float(bp["slack_ns"]))
        summary["families"][fam] = {
            "cells": rows,
            "worst_through_slack_ns": min(best_slacks) if best_slacks else None,
            "best_through_slack_ns": max(best_slacks) if best_slacks else None,
            "launch_style": rows[0]["stall"].get("launch_style") if rows else None,
        }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "families": list(summary["families"])}, indent=2))


if __name__ == "__main__":
    main()