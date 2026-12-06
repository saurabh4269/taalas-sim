#!/usr/bin/env python3
"""Summarize BEL / LUT site usage from a nextpnr-xilinx JSON (pack or place)."""

from __future__ import annotations

import json
import sys
from collections import Counter
from pathlib import Path


def summarize(path: Path) -> dict:
    doc = json.loads(path.read_text())
    lut_types = Counter()
    sites: set[tuple[str, str]] = set()
    paired = 0
    for mod in doc.get("modules", {}).values():
        for cell in mod.get("cells", {}).values():
            ctype = cell.get("type", "")
            if "LUT" in ctype:
                lut_types[ctype] += 1
            attrs = cell.get("attributes", {}) or {}
            bel = attrs.get("BEL")
            if bel:
                paired += 1
            site = attrs.get("SITE")
            if site and bel:
                sites.add((site, bel.split(".")[0]))
    return {
        "file": str(path),
        "lut_cells": sum(lut_types.values()),
        "lut_types": dict(lut_types),
        "cells_with_bel": paired,
        "unique_slice_sites": len(sites),
    }


def main() -> None:
    if len(sys.argv) != 3:
        print(f"usage: {sys.argv[0]} IN.json OUT.json", file=sys.stderr)
        raise SystemExit(2)
    src, dest = Path(sys.argv[1]), Path(sys.argv[2])
    if not src.is_file():
        raise SystemExit(f"missing {src}")
    report = summarize(src)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()