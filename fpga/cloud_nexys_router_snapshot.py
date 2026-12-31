#!/usr/bin/env python3
"""Extract router2 progress from a live nextpnr log for checkpoint commits."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROUTER2 = re.compile(
    r"iter=(\d+)\s+wires=(\d+)\s+overused=(\d+)\s+overuse=(\d+)\s+archfail=(\d+)",
    re.IGNORECASE,
)


def main() -> None:
    log_path = Path(sys.argv[1])
    out_path = Path(sys.argv[2])
    text = log_path.read_text(encoding="utf-8", errors="replace") if log_path.is_file() else ""
    iters = []
    for m in ROUTER2.finditer(text):
        iters.append(
            {
                "iteration": int(m.group(1)),
                "wires": int(m.group(2)),
                "overused": int(m.group(3)),
                "overuse": int(m.group(4)),
                "archfail": int(m.group(5)),
            }
        )
    doc = {
        "log": str(log_path),
        "router2_iterations": iters,
        "last": iters[-1] if iters else None,
        "log_bytes": log_path.stat().st_size if log_path.is_file() else 0,
    }
    out_path.write_text(json.dumps(doc, indent=2) + "\n")
    print(json.dumps(doc.get("last"), indent=2))


if __name__ == "__main__":
    main()