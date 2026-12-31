#!/usr/bin/env python3
"""Scrub maintainer strings from fit-anchor snapshot Python only (not receipt JSON)."""

from __future__ import annotations

import argparse
import importlib.util
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_ROOT = _HERE.parent
if str(_ROOT) not in sys.path:
    sys.path.insert(0, str(_ROOT))

_spec = importlib.util.spec_from_file_location(
    "scrub_anon_content", _HERE / "scrub_anon_content.py"
)
assert _spec and _spec.loader
_scrub = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_scrub)


def scrub_tree(snapshot_root: Path) -> int:
    n = 0
    allowed_suffixes = {".py", ".sh", ".json", ".md", ".tex"}
    for path in snapshot_root.rglob("*"):
        if not path.is_file():
            continue
        rel = path.relative_to(snapshot_root)
        if "results" in rel.parts or "sealed" in rel.parts:
            continue
        if path.suffix.lower() not in allowed_suffixes:
            continue
        data = path.read_bytes()
        out = _scrub.scrub_file_bytes(data)
        if out != data:
            path.write_bytes(out)
            n += 1
    return n


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("snapshot_root", type=Path)
    args = parser.parse_args(argv)
    if not args.snapshot_root.is_dir():
        print(f"not a directory: {args.snapshot_root}", file=sys.stderr)
        return 2
    changed = scrub_tree(args.snapshot_root.resolve())
    print(f"snapshot python scrub ok: {changed} file(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())