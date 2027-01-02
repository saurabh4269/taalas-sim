#!/usr/bin/env python3
"""Move non-canonical p_storage JSON out of .../T16/ into .../shadow_publish/."""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

ACCEPT = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
ROOT = Path("/agent/repos/taalas-sim/results/matched_v2/core/init_p")
CANON = re.compile(r"^p_storage_P(\d+)_init_p_s(\d+)\.json$")


def canonical_name(p: int, seed: int) -> str:
    return f"p_storage_P{p}_init_p_s{seed}.json"


def is_accepted_canonical(path: Path) -> bool:
    m = CANON.match(path.name)
    if not m:
        return False
    doc = json.loads(path.read_text())
    gh = (doc.get("inputs") or {}).get("git_head") or doc.get("git_sha")
    return gh == ACCEPT


def main() -> None:
    moved: list[str] = []
    for t16 in sorted(ROOT.glob("P*/s*/T16")):
        if "shadow" in t16.parts:
            continue
        for src in sorted(t16.glob("p_storage*.json")):
            if is_accepted_canonical(src):
                continue
            dest_dir = t16 / "shadow_publish"
            dest_dir.mkdir(parents=True, exist_ok=True)
            dest = dest_dir / src.name
            if dest.exists():
                dest.unlink()
            shutil.move(str(src), str(dest))
            moved.append(f"{src.relative_to(ROOT)} -> {dest.relative_to(ROOT)}")
    print(json.dumps({"moved": moved, "count": len(moved)}, indent=2))


if __name__ == "__main__":
    main()