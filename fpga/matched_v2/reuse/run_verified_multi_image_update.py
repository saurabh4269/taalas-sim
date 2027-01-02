#!/usr/bin/env python3
"""Fixed-template verified updates for prospective MI2 holdouts (T16 parent @ 0a5d430)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    DEFAULT_TARGET_IMAGE,
    UPDATE_FAMILIES,
    _normalize_family,
    _normalize_image,
    run_case,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
DEFAULT_IMAGES = ("MI2_SPQ", "MI2_SYN_BLK", "MI2_B3Q")
# dist uses the lutram template parent (synth style dist); listed separately for receipts.
DEFAULT_FAMILIES = ("dist", "lutram", "init_s", "init_p", "bram")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--images",
        default=",".join(DEFAULT_IMAGES),
        help="comma-separated holdout image ids",
    )
    ap.add_argument("--families", default=",".join(DEFAULT_FAMILIES))
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "verified_multi_image_fixed_template_update.json",
    )
    args = ap.parse_args()

    images = [_normalize_image(x) for x in args.images.split(",") if x.strip()]
    family_labels = [x.strip().lower() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]

    rows: list[dict[str, Any]] = []
    work_root = ROOT / "results/matched_v2/reuse/verified_update_work"
    for image in images:
        for p in ps:
            for family in family_labels:
                work = work_root / image / f"P{p}_s{args.seed}" / family
                rows.append(
                    run_case(
                        family=family,
                        p=p,
                        seed=args.seed,
                        bootstrap_parent=args.bootstrap_parent,
                        run_rebuild_timing=False,
                        work=work,
                        target_image=image,
                    )
                )

    doc = {
        "schema": "matched_v2_verified_multi_image_fixed_template_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "label": "measured_eda",
        "claim": (
            "Independent logical oracle + encode/patch/decode on unchanged T16 seed-7 "
            "WP02 bound template routes/maps (no reroute)."
        ),
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "target_images": images,
        "families": family_labels,
        "ps": ps,
        "seed": args.seed,
        "rows": rows,
        "summary": {
            "cases": len(rows),
            "pass": sum(1 for r in rows if r.get("overall_pass")),
            "fail": sum(1 for r in rows if not r.get("overall_pass")),
        },
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "summary": doc["summary"]}, indent=2))
    return 0 if doc["summary"]["fail"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())