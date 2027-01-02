#!/usr/bin/env python3
"""Point synthesis manifest RTL at worktree for matched_weight_unit only."""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path


def main() -> int:
    manifest = Path(sys.argv[1])
    wt = Path(os.environ["WORKTREE_ROOT"]).resolve()
    man = json.loads(manifest.read_text())
    out_rtl: list[str] = []
    for p in man.get("rtl") or []:
        name = Path(p).name
        if name == "matched_weight_unit.sv":
            unit = wt / "fpga/matched_v2/rtl" / name
            out_rtl.append(str(unit if unit.is_file() else Path(p)))
        else:
            out_rtl.append(p)
    man["rtl"] = out_rtl
    manifest.write_text(json.dumps(man, indent=2) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())