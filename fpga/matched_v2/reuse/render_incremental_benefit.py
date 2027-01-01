#!/usr/bin/env python3
"""Markdown results table from incremental_benefit_measure.json."""

from __future__ import annotations

import argparse
import json
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    doc = json.loads(args.inp.read_text())
    lines = [
        "# Incremental update benefit (Task C)",
        "",
        f"Recorded **{doc.get('recorded_at_utc')}**; device `{doc.get('device')}`; "
        f"target **{doc.get('target_image')}**; template {doc.get('template_parent')}.",
        "",
        "| family | P | template (s) | incremental mean (s) | encode | patch | decode | verify | "
        "full rebuild mean (s) | peak RSS mean (KiB) | break-even updates | decode pass |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|",
    ]
    for row in doc.get("rows", []):
        tpl = row.get("template_creation", {})
        inc = row.get("incremental_update", {})
        full = row.get("full_target_rebuild", {})
        be = row.get("break_even", {})
        lines.append(
            f"| {row['family']} | {row['p']} | "
            f"{tpl.get('template_total_wall_s', '—')} | "
            f"{inc.get('total', {}).get('mean_s', '—')} | "
            f"{inc.get('encode', {}).get('mean_s', '—')} | "
            f"{inc.get('patch', {}).get('mean_s', '—')} | "
            f"{inc.get('decode', {}).get('mean_s', '—')} | "
            f"{inc.get('verify', {}).get('mean_s', '—')} | "
            f"{full.get('wall', {}).get('mean_s', '—')} | "
            f"{full.get('peak_rss', {}).get('mean_peak_rss_kib', '—')} | "
            f"{be.get('break_even_updates', '—')} | "
            f"{'yes' if inc.get('decode_pass_all_reps') else 'no'} |"
        )
    lines.append("")
    lines.append("All wall times labeled **measured_wall-clock** or **measured_eda** in the JSON receipt.")
    args.out.write_text("\n".join(lines) + "\n")
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())