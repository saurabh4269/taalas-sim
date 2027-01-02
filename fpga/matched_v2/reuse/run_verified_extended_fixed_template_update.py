#!/usr/bin/env python3
"""Fixed-template verified updates for extended MI2 + adversarial images (fix #3 extension)."""

from __future__ import annotations

import argparse
import json
import sys
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    _normalize_family,
    _normalize_image,
    run_case,
)
from fpga.matched_v2.reuse.run_verified_multi_image_update import (  # noqa: E402
    DEFAULT_FAMILIES,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
# Four new populations beyond the original SPQ/SYN_BLK/B3Q cohort:
# trained MI2_B0K + adversarial MI2_DEG_Z / MI2_DEG_P / MI2_CHK_ALT / MI2_RND_DEN.
DEFAULT_EXTENDED_IMAGES = (
    "MI2_B0K",
    "MI2_DEG_Z",
    "MI2_DEG_P",
    "MI2_CHK_ALT",
    "MI2_RND_DEN",
)


def _run_one(task: dict[str, Any]) -> dict[str, Any]:
    try:
        return run_case(
            family=task["family"],
            p=task["p"],
            seed=task["seed"],
            bootstrap_parent=task["bootstrap_parent"],
            run_rebuild_timing=False,
            work=task["work"],
            target_image=task["image"],
        )
    except Exception as exc:
        return {
            "target_image": task["image"],
            "family": task["family"],
            "p": task["p"],
            "seed": task["seed"],
            "overall_pass": False,
            "label": "measured_eda",
            "failure_class": "runner_exception",
            "root_cause": f"{type(exc).__name__}: {exc}",
        }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--images",
        default=",".join(DEFAULT_EXTENDED_IMAGES),
        help="comma-separated image ids",
    )
    ap.add_argument("--families", default=",".join(DEFAULT_FAMILIES))
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--jobs", type=int, default=4, help="parallel case workers")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "verified_extended_fixed_template_update.json",
    )
    args = ap.parse_args()

    images = [_normalize_image(x) for x in args.images.split(",") if x.strip()]
    family_labels = [x.strip().lower() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]

    tasks: list[dict[str, Any]] = []
    work_root = ROOT / "results/matched_v2/reuse/verified_update_work"
    for image in images:
        for p in ps:
            for family in family_labels:
                work = work_root / image / f"P{p}_s{args.seed}" / family
                tasks.append(
                    {
                        "image": image,
                        "family": family,
                        "p": p,
                        "seed": args.seed,
                        "bootstrap_parent": args.bootstrap_parent,
                        "work": work,
                    }
                )

    rows: list[dict[str, Any]] = []
    if args.jobs <= 1:
        for task in tasks:
            rows.append(_run_one(task))
    else:
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            futures = {pool.submit(_run_one, t): t for t in tasks}
            for fut in as_completed(futures):
                rows.append(fut.result())

    rows.sort(key=lambda r: (r.get("target_image", ""), r.get("p", 0), r.get("family", "")))

    doc = {
        "schema": "matched_v2_verified_extended_fixed_template_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "label": "measured_eda",
        "claim": (
            "Independent logical oracle + encode/patch/decode on unchanged T16 seed-7 "
            "WP02 bound template routes/maps (no reroute); extended holdout/adversarial images."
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
            "negative_control_not_applicable": sum(
                1
                for r in rows
                if r.get("steps", {})
                .get("negative_control_swapped_site", {})
                .get("not_applicable")
            ),
        },
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "summary": doc["summary"]}, indent=2))
    return 0 if doc["summary"]["fail"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())