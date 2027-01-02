#!/usr/bin/env python3
"""Compare bound vs provisional WP11 device matrix receipts."""

from __future__ import annotations

import argparse
import json
from pathlib import Path


def load_lutx_fmax(receipt: Path) -> tuple[int | None, float | None]:
    doc = json.loads(receipt.read_text())
    rb = (doc.get("resources") or {}).get("routed_physical_bels") or {}
    lutx = rb.get("slice_lutx")
    fmax = (doc.get("resources") or {}).get("routed_fmax_mhz")
    if lutx is None:
        lutx = rb.get("SLICE_LUTX")
    return lutx, fmax


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--provisional-root", type=Path, required=True)
    ap.add_argument("--bound-root", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    rows = []
    summary = json.loads((args.bound_root / "matrix_summary.json").read_text())
    for row in summary:
        key = f"{row['image']}_OP_{row['family']}_P8__seed{row['seed']}"
        attempt = row["attempt_id"]
        bound_r = Path(row["receipt_path"]) if row.get("receipt_path") else None
        attempt_dir = args.provisional_root / key / attempt
        prov_r = None
        pub = attempt_dir / "receipt_publish"
        if pub.is_dir():
            hits = sorted(pub.glob("p_storage_*.json"))
            if hits:
                prov_r = hits[0]
        if prov_r is None:
            prov_summary = attempt_dir / "status_summary.json"
            if prov_summary.is_file():
                ev = json.loads(prov_summary.read_text())
                if ev.get("receipt_path"):
                    cand = Path(ev["receipt_path"])
                    if cand.is_file():
                        prov_r = cand
        rec: dict = {
            "cell": f"{row['image']} {row['family']} s{row['seed']}",
            "bound_status": row.get("terminal_status"),
            "bound_receipt": str(bound_r) if bound_r else None,
        }
        if bound_r and bound_r.is_file():
            bl, bf = load_lutx_fmax(bound_r)
            rec["bound_lutx"] = bl
            rec["bound_fmax_mhz"] = bf
        if prov_r and prov_r.is_file():
            pl, pf = load_lutx_fmax(prov_r)
            rec["provisional_lutx"] = pl
            rec["provisional_fmax_mhz"] = pf
            if pl is not None and rec.get("bound_lutx") is not None:
                rec["delta_lutx"] = rec["bound_lutx"] - pl
            if pf is not None and rec.get("bound_fmax_mhz") is not None:
                rec["delta_fmax_mhz"] = round(rec["bound_fmax_mhz"] - pf, 4)
        rows.append(rec)
    qualified = sum(1 for r in summary if r.get("terminal_status") == "qualified")
    report = {
        "qualified": qualified,
        "total": len(summary),
        "cells": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"qualified": qualified, "total": len(summary)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())