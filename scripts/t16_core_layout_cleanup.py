#!/usr/bin/env python3
"""Keep only canonical WP02-pinned p_storage receipts under core/.../T16/."""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

WP02 = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
ROOT = Path(__file__).resolve().parents[1]
CORE = ROOT / "results/matched_v2/core"

STYLE_BY_FAMILY_DIR = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}

CANONICAL_RE = re.compile(r"^p_storage_P(\d+)_(bram|dist|init_p|init_s|logic_inferred)_s(\d+)\.json$")


def expected_canonical(t16_dir: Path) -> str | None:
    parts = t16_dir.parts
    try:
        ix = parts.index("core")
        family = parts[ix + 1]
        p_part = parts[ix + 2]
        s_part = parts[ix + 3]
    except (ValueError, IndexError):
        return None
    if not p_part.startswith("P") or not s_part.startswith("s"):
        return None
    p = int(p_part[1:])
    seed = int(s_part[1:])
    style = STYLE_BY_FAMILY_DIR.get(family)
    if style is None:
        return None
    return f"p_storage_P{p}_{style}_s{seed}.json"


def is_canonical_wp02(path: Path, canonical_name: str) -> bool:
    if path.name != canonical_name:
        return False
    if not path.is_file():
        return False
    try:
        doc = json.loads(path.read_text())
    except json.JSONDecodeError:
        return False
    gh = (doc.get("inputs") or {}).get("git_head") or doc.get("git_sha")
    return gh == WP02


def main() -> int:
    moved = 0
    kept = 0
    for t16 in sorted(CORE.rglob("T16")):
        if not t16.is_dir():
            continue
        canon_name = expected_canonical(t16)
        shadow = t16 / "shadow_publish"
        for item in sorted(t16.iterdir()):
            if item.name == "shadow_publish":
                continue
            if item.is_dir():
                dest = shadow / item.name
                shadow.mkdir(parents=True, exist_ok=True)
                shutil.move(str(item), str(dest))
                moved += 1
                continue
            keep = (
                canon_name is not None
                and item.name == canon_name
                and is_canonical_wp02(item, canon_name)
            )
            if keep:
                kept += 1
                continue
            shadow.mkdir(parents=True, exist_ok=True)
            shutil.move(str(item), str(shadow / item.name))
            moved += 1
    print(json.dumps({"kept_canonical": kept, "moved_to_shadow_publish": moved}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())