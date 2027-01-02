#!/usr/bin/env python3
"""Markdown pass/fail table from verified_independent_update.json."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

STEP_ORDER = (
    "template_route",
    "template_mapping",
    "logical_oracle",
    "physical_patch",
    "independent_decode",
    "negative_control",
    "negative_control_swapped_site",
    "functional_sim",
    "incremental_update_timing",
    "full_rebuild_oracle_timing",
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    doc = json.loads(args.inp.read_text())
    lines = [
        "# Verified independent update",
        "",
        f"Target image **{doc.get('target_image')}**; template {doc.get('template_parent')}.",
        "",
        "| family | P | seed | " + " | ".join(STEP_ORDER) + " | overall |",
        "|---|---:|---:|" + "|".join(["---"] * len(STEP_ORDER)) + "|---|",
    ]
    for row in doc.get("rows", []):
        steps = row.get("steps", {})
        cells = []
        for s in STEP_ORDER:
            st = steps.get(s)
            if not st:
                cells.append("—")
            elif st.get("not_applicable"):
                cells.append("n/a")
            elif "pass" in st:
                cells.append("pass" if st["pass"] else "**fail**")
            else:
                cells.append("info")
        lines.append(
            f"| {row['family']} | {row['p']} | {row['seed']} | "
            + " | ".join(cells)
            + f" | {'pass' if row.get('overall_pass') else '**fail**'} |"
        )
    args.out.write_text("\n".join(lines) + "\n")
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())