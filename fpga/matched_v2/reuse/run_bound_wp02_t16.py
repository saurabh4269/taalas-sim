#!/usr/bin/env python3
"""Route canonical T16 cells at WP02 acceptance SHA (no opaque profile)."""

from __future__ import annotations

import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import BOUND_ROOT, bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    FEASIBILITY_P,
    FEASIBILITY_SEED,
    WP02_ACCEPTANCE_SHA,
    run_wp03_single,
)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="init_p,lutram,bram")
    ap.add_argument("--p", type=int, default=FEASIBILITY_P)
    ap.add_argument("--seed", type=int, default=FEASIBILITY_SEED)
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    os.environ.pop("MATCHED_SYNTH_PROFILE", None)
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    rows: dict[str, object] = {}
    for family in families:
        adir = bound_t16_attempt_dir(family, p=args.p, seed=args.seed)
        if not args.force and (adir / "routed.json").is_file():
            rows[family] = {"status": "skipped_existing", "attempt_dir": str(adir)}
            continue
        rep = run_wp03_single(
            image_id="T16",
            family=family,
            out_root=BOUND_ROOT / family,
            attempt_id=f"bound_wp02_t16_{family}_s{args.seed}",
            candidate_label=f"WP02 bound T16 audit @ {WP02_ACCEPTANCE_SHA[:12]}",
            p=args.p,
            seed=args.seed,
            source_sha=WP02_ACCEPTANCE_SHA,
        )
        rows[family] = rep
    out = BOUND_ROOT / f"bound_wp02_t16_P{args.p}_s{args.seed}_summary.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    doc = {
        "acceptance_sha": WP02_ACCEPTANCE_SHA,
        "label": "measured_eda",
        "synth_profile": "canonical",
        "families": rows,
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(out), "families": rows}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())