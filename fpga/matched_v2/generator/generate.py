#!/usr/bin/env python3
"""CLI: emit one matched_v2 storage cell (OP layout, aligned word index)."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.generator.families import ALL_FAMILIES  # noqa: E402


def _git_head() -> str:
    try:
        out = subprocess.check_output(
            ["git", "-C", str(ROOT), "rev-parse", "HEAD"],
            text=True,
        ).strip()
        return out
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unverified"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="matched_v2 cell generator (WP02)")
    ap.add_argument("--image", default="t16", help="t16, pr16, or b2_q (requires --image-codes-file)")
    ap.add_argument("--p", type=int, required=True, choices=[8, 16, 32, 64])
    ap.add_argument("--family", required=True, choices=list(ALL_FAMILIES))
    ap.add_argument(
        "--out-dir",
        type=Path,
        required=True,
        help="private output directory for this configuration",
    )
    ap.add_argument("--source-commit", default=None, help="scientific source SHA (default: HEAD)")
    ap.add_argument(
        "--scheduled-codes-file",
        type=Path,
        default=None,
        help="WP09 frozen OP-scheduled coefficient stream (.codes)",
    )
    ap.add_argument(
        "--intervention-variant",
        default=None,
        help="WP09 intervention label (e.g. rearranged_synthetic)",
    )
    ap.add_argument(
        "--image-codes-file",
        type=Path,
        default=None,
        help="Private coefficient stream for holdout image b2_q (.codes bytes 0..2)",
    )
    args = ap.parse_args(argv)

    meta = emit_one_cell(
        image=args.image,
        p=args.p,
        family=args.family,
        out_dir=args.out_dir,
        source_commit=args.source_commit or _git_head(),
        scheduled_codes_file=args.scheduled_codes_file,
        intervention_variant=args.intervention_variant,
        image_codes_file=args.image_codes_file,
    )
    print(json.dumps(meta, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())