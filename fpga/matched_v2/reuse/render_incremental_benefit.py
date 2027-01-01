#!/usr/bin/env python3
"""Markdown results table from incremental_benefit_measure.json."""

from __future__ import annotations

import argparse
import json
from pathlib import Path


def _gib(kib: int | float | None) -> str:
    if kib is None:
        return "—"
    return f"{float(kib) / 1048576.0:.3f}"


def _be_updates(be: dict, key: str) -> str:
    sub = be.get(key) or {}
    v = sub.get("break_even_updates")
    return "—" if v is None else str(v)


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
    ]
    bs = doc.get("bitstream_production") or {}
    if bs:
        lines.append(
            f"Bitstream production: **{'included' if bs.get('included') else 'excluded'}** "
            f"for both arms ({bs.get('label', 'derived')})."
        )
        lines.append("")
    lines.extend(
        [
            "| family | P | template (s) | incremental mean (s) | encode | patch | decode | verify | "
            "full rebuild mean (s) | peak RSS rebuild (GiB) | peak RSS incremental (GiB) | "
            "break-even cold | break-even existing | decode pass |",
            "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|",
        ]
    )
    for row in doc.get("rows", []):
        tpl = row.get("template_creation", {})
        inc = row.get("incremental_update", {})
        full = row.get("full_target_rebuild", {})
        be = row.get("break_even", {})
        full_rss = full.get("peak_rss", {})
        inc_rss = inc.get("peak_rss", {})
        lines.append(
            f"| {row['family']} | {row['p']} | "
            f"{tpl.get('template_total_wall_s', '—')} | "
            f"{inc.get('total', {}).get('mean_s', '—')} | "
            f"{inc.get('encode', {}).get('mean_s', '—')} | "
            f"{inc.get('patch', {}).get('mean_s', '—')} | "
            f"{inc.get('decode', {}).get('mean_s', '—')} | "
            f"{inc.get('verify', {}).get('mean_s', '—')} | "
            f"{full.get('wall', {}).get('mean_s', '—')} | "
            f"{full_rss.get('mean_peak_rss_gib') or _gib(full_rss.get('mean_peak_rss_kib'))} | "
            f"{inc_rss.get('mean_peak_rss_gib') or _gib(inc_rss.get('mean_peak_rss_kib'))} | "
            f"{_be_updates(be, 'cold_template_charged')} | "
            f"{_be_updates(be, 'existing_template')} | "
            f"{'yes' if inc.get('decode_pass_all_reps') else 'no'} |"
        )
    lines.append("")
    lines.append(
        "Peak RSS GiB = KiB / 1048576. Wall times labeled **measured_wall-clock** or "
        "**measured_eda** in the JSON receipt; break-even columns are **derived**."
    )
    args.out.write_text("\n".join(lines) + "\n")
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())