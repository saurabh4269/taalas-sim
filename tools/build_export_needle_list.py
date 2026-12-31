#!/usr/bin/env python3
"""Build a needle list for external tarball scans (maintainer repo only)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = ROOT / "tools" / "anon_identity_private.json"


def load_needles(source: Path) -> list[str]:
    doc = json.loads(source.read_text())
    needles = doc.get("needles") or []
    out: list[str] = []
    seen: set[str] = set()
    for raw in needles:
        s = str(raw).strip()
        if not s or s in seen:
            continue
        seen.add(s)
        out.append(s)
    return out


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--source",
        type=Path,
        default=DEFAULT_SOURCE,
        help="Private JSON with a needles array (never shipped in export)",
    )
    parser.add_argument(
        "--out",
        type=Path,
        help="Write one needle per line; default prints to stdout",
    )
    args = parser.parse_args(argv)
    needles = load_needles(args.source.resolve())
    if not needles:
        raise SystemExit(f"no needles in {args.source}")
    body = "\n".join(needles) + "\n"
    if args.out:
        args.out.write_text(body)
    else:
        print(body, end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())