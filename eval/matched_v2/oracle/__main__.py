#!/usr/bin/env python3
"""Regenerate oracle manifest and fixtures."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.manifest import write_fixtures  # noqa: E402


def main() -> None:
    ap = argparse.ArgumentParser(description="WP01 oracle manifest generator")
    ap.add_argument(
        "--checkpoint",
        type=Path,
        default=ROOT / "model" / "checkpoint",
        help="model checkpoint directory",
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=ROOT / "results" / "matched_v2" / "oracle",
        help="output directory for manifest and fixtures",
    )
    args = ap.parse_args()
    path = write_fixtures(args.checkpoint, args.out)
    print(path)


if __name__ == "__main__":
    main()