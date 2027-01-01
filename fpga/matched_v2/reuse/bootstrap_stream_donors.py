#!/usr/bin/env python3
"""One-off: canonical full-route donors for cross-stream opaque eval (seed 7, P8)."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_SEED, run_wp03_single

RESULTS = ROOT / "results/matched_v2/reuse/eda_stream_targets"
P = 8
SEED = FEASIBILITY_SEED
JOBS = [
    ("REARRANGED_SYNTHETIC", "lutram"),
    ("REARRANGED_SYNTHETIC", "bram"),
]


def main() -> int:
    for image, family in JOBS:
        attempt = "ext2_target_rearranged_synthetic_s7"
        rep = run_wp03_single(
            image_id=image,
            family=family,
            out_root=RESULTS / family,
            attempt_id=attempt,
            candidate_label=f"EXT2 stream reuse target {image} ({family})",
            p=P,
            seed=SEED,
            source_sha=None,
        )
        print(family, image, rep.get("terminal_status"), rep.get("attempt_dir"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())