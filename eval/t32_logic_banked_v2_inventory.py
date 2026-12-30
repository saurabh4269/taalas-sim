#!/usr/bin/env python3
"""Inventory post-hoc t32_logic_banked_v2 (high-P LOGIC retry)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ATTEMPT = "t32_logic_banked_v2"
TARGET = 9


def main() -> None:
    import re

    pat = re.compile(r"^p_storage_P(\d+)_logic_inferred_s\d+_" + re.escape(ATTEMPT) + r"\.json$")
    paths = sorted(
        p
        for p in (ROOT / "results").glob(f"p_storage_P*_logic_inferred_*_{ATTEMPT}.json")
        if pat.match(p.name) and int(pat.match(p.name).group(1)) in (16, 32, 64)
    )
    rows = [json.loads(p.read_text()) for p in paths]
    routed = sum(1 for r in rows if r.get("route_completed"))
    timing = sum(1 for r in rows if r.get("timing_met") is True)
    pruned = sum(1 for r in rows if r.get("failure_class") == "datapath_pruned")
    out = {
        "implementation_attempt": ATTEMPT,
        "receipt_count": len(rows),
        "target_corners": TARGET,
        "routed_count": routed,
        "timing_met_count": timing,
        "datapath_pruned_count": pruned,
        "receipt_paths": [str(p.relative_to(ROOT)) for p in paths],
    }
    path = ROOT / "results" / "t32_logic_banked_v2_inventory.json"
    path.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n")
    print(path)
    if len(rows) < TARGET:
        print(f"warning: {len(rows)}/{TARGET}", file=sys.stderr)


if __name__ == "__main__":
    main()