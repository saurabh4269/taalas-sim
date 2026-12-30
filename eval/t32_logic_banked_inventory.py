#!/usr/bin/env python3
"""Summarize post-hoc t32_logic_banked_v1 receipts under results/."""

from __future__ import annotations

import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ATTEMPT = "t32_logic_banked_v1"


def inventory(results_dir: Path | None = None) -> dict:
    results_dir = results_dir or (ROOT / "results")
    paths = sorted(results_dir.glob(f"p_storage_P*_logic_inferred_*_{ATTEMPT}.json"))
    rows: list[dict] = []
    for path in paths:
        doc = json.loads(path.read_text())
        rows.append(doc)
    by_seed: dict[int, int] = defaultdict(int)
    logic_status = Counter()
    ramb36_yosys = Counter()
    routed = 0
    for rec in rows:
        seed = int((rec.get("seed") or {}).get("implementation") or 0)
        by_seed[seed] += 1
        style = str(rec.get("storage_style") or "").lower()
        if style == "logic_inferred":
            logic_status[str(rec.get("datapath_gate_status") or rec.get("outcome") or "unknown")] += 1
            inv = rec.get("yosys_ram_inventory") or {}
            ramb36_yosys[int(inv.get("RAMB36E1") or inv.get("ramb36e1") or 0)] += 1
        if rec.get("route_completed"):
            routed += 1
    return {
        "implementation_attempt": ATTEMPT,
        "receipt_paths": [str(p.relative_to(ROOT)) for p in paths],
        "receipt_count": len(rows),
        "target_corners": 15,
        "by_seed": dict(sorted(by_seed.items())),
        "routed_count": routed,
        "logic_inferred_datapath_status": dict(logic_status),
        "logic_ramb36_yosys_histogram": dict(sorted(ramb36_yosys.items())),
        "note": (
            "Post-hoc cohort only — not sealed t32_clean_v1 and not T32 freeze tournament scoring."
        ),
    }


def main() -> None:
    out = inventory()
    path = ROOT / "results" / "t32_logic_banked_v1_inventory.json"
    path.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n")
    print(path)
    if out["receipt_count"] < out["target_corners"]:
        print(
            f"warning: {out['receipt_count']}/{out['target_corners']} receipts",
            file=sys.stderr,
        )


if __name__ == "__main__":
    main()