#!/usr/bin/env python3
"""Summarize nextpnr chipdb/device proof fields from bound matrix receipts."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def nextpnr_device_from_log(path: Path) -> str | None:
    if not path.is_file():
        return None
    text = path.read_text(errors="replace")
    m = re.search(r"device '([^']+)'", text)
    return m.group(1) if m else None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--matrix-root", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    summary = json.loads((args.matrix_root / "matrix_summary.json").read_text())
    rows = []
    for row in summary:
        rp = row.get("receipt_path")
        rec = Path(rp) if rp else None
        if not rec or not rec.is_file():
            rows.append({"cell": row, "error": "missing receipt"})
            continue
        doc = json.loads(rec.read_text())
        attempt_dir = rec.parent.parent
        rs = doc.get("resolved_sources") or {}
        tools = rs.get("tools") or {}
        chip = tools.get("chipdb") or {}
        rb = (doc.get("resources") or {}).get("routed_physical_bels") or {}
        rows.append(
            {
                "image": row.get("image"),
                "family": row.get("family"),
                "seed": row.get("seed"),
                "receipt_device": doc.get("device"),
                "routing_target": doc.get("routing_target"),
                "nextpnr_device_log": rs.get("nextpnr_device_from_log")
                or nextpnr_device_from_log(attempt_dir / "nextpnr.log"),
                "chipdb_cli": rs.get("nextpnr_chipdb_cli") or chip.get("path"),
                "chipdb_sha256": chip.get("sha256"),
                "slice_lutx": rb.get("slice_lutx"),
                "routed_fmax_mhz": (doc.get("resources") or {}).get("routed_fmax_mhz"),
                "receipt_path": str(rec),
            }
        )
    args.out.write_text(json.dumps({"cells": rows}, indent=2) + "\n")
    print(json.dumps({"rows": len(rows)}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())