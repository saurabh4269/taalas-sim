#!/usr/bin/env python3
"""Remove mislabeled L-224 probe trees under p64_arbiter_full/ (never active work/)."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.p64_arbiter_work_guard import safe_remove_probe_tree, work_dir_is_active

WORK_ROOT = ROOT / "results/matched_v2/reuse/p64_arbiter_full"
TOP_PROBE = re.compile(r"^(?:g\d{2}_)?BRAM_R_X51Y\d+_(?:INITP?_[0-9A-F]{2})$")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("paths", nargs="*", help="Explicit trees; default=scan p64_arbiter_full top level")
    args = ap.parse_args()
    if work_dir_is_active(WORK_ROOT / "work"):
        print("refuse: work/ tree has active locks", file=sys.stderr)
        return 2
    targets: list[Path] = []
    if args.paths:
        targets = [Path(p) for p in args.paths]
    else:
        for p in WORK_ROOT.iterdir():
            if p.is_dir() and TOP_PROBE.match(p.name):
                targets.append(p)
    removed = 0
    for p in targets:
        if p.is_relative_to(WORK_ROOT / "work"):
            print(f"skip work path {p}")
            continue
        if work_dir_is_active(p):
            print(f"skip active {p}")
            continue
        if args.dry_run:
            print(f"would remove {p}")
            continue
        if safe_remove_probe_tree(p):
            print(f"removed {p}")
            removed += 1
    print(f"done removed={removed}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())