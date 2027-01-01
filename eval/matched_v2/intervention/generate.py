#!/usr/bin/env python3
"""Emit frozen WP04 intervention definition artifacts (derived, no EDA)."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.intervention.histogram_regularity import (  # noqa: E402
    freeze_intervention_definition,
)


def main() -> int:
    ap = argparse.ArgumentParser(description="Freeze histogram-preserving intervention definition")
    ap.add_argument(
        "--checkpoint",
        type=Path,
        default=ROOT / "model/checkpoint",
        help="Checkpoint directory (model.safetensors)",
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=ROOT / "results/matched_v2/intervention_definition",
        help="Output directory for manifest and coefficient images",
    )
    ap.add_argument(
        "--git-base",
        default="e0d34505ea9853bd16bb12bd456c32ce278e00d8",
        help="Campaign base commit recorded in the manifest",
    )
    args = ap.parse_args()
    manifest, metrics = freeze_intervention_definition(
        repo_root=ROOT,
        checkpoint_dir=args.checkpoint,
        out_dir=args.out,
        git_base=args.git_base,
    )
    print(f"wrote {args.out / 'intervention_manifest.json'}")
    print(f"original_sha256={metrics.original_scheduled_sha256}")
    print(f"rearranged_sha256={metrics.rearranged_scheduled_sha256}")
    print(f"changed_positions={metrics.changed_positions}")
    print(
        f"distinct_init_p rear={metrics.init_payloads_rearranged['distinct_init_p_payloads']} "
        f"init_s rear={metrics.init_payloads_rearranged['distinct_init_s_payloads']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())