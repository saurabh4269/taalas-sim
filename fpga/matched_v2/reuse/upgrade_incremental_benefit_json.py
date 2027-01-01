#!/usr/bin/env python3
"""Upgrade incremental_benefit_measure v1 JSON → v2 (GiB, dual break-even)."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


def _gib(kib: int | None) -> float | None:
    if kib is None:
        return None
    return round(kib / 1048576.0, 3)


def _upgrade_be(be: dict) -> dict:
    if be.get("cold_template_charged"):
        return be
    template_s = float(be["template_total_wall_s"])
    full_mean = float(be["full_rebuild_mean_s"])
    inc_mean = float(be["incremental_total_mean_s"])
    delta = full_mean - inc_mean
    if delta <= 0:
        return {
            "label": "derived",
            "cold_template_charged": {"label": "derived", "break_even_updates": None},
            "existing_template": {"label": "derived", "break_even_updates": None},
        }
    cold_n = math.ceil(template_s / delta)
    return {
        "label": "derived",
        "cold_template_charged": {
            "label": "derived",
            "scenario": "cold_template_charged",
            "formula": "ceil(template_total_wall_s / (full_rebuild_mean_s - incremental_total_mean_s))",
            "template_total_wall_s": round(template_s, 3),
            "full_rebuild_mean_s": round(full_mean, 3),
            "incremental_total_mean_s": round(inc_mean, 3),
            "delta_s": round(delta, 3),
            "break_even_updates": cold_n,
            "cold_first_update_wall_s": round(template_s + inc_mean, 3),
            "cold_first_update_beats_single_rebuild": (template_s + inc_mean) < full_mean,
        },
        "existing_template": {
            "label": "derived",
            "scenario": "existing_template",
            "formula": "per-update savings = full_rebuild_mean_s - incremental_total_mean_s",
            "full_rebuild_mean_s": round(full_mean, 3),
            "incremental_total_mean_s": round(inc_mean, 3),
            "delta_s": round(delta, 3),
            "break_even_updates": 1,
        },
    }


def upgrade(path: Path) -> dict:
    doc = json.loads(path.read_text())
    doc["schema"] = "matched_v2_incremental_benefit_v2"
    doc.setdefault(
        "bitstream_production",
        {
            "label": "derived",
            "included": False,
            "note": "Both arms stop at routed.json + routed.fasm; bitstream excluded for both",
        },
    )
    for row in doc.get("rows", []):
        full = row.get("full_target_rebuild", {})
        if full.get("peak_rss"):
            pr = full["peak_rss"]
            pr["mean_peak_rss_gib"] = _gib(pr.get("mean_peak_rss_kib"))
            pr["max_peak_rss_gib"] = _gib(pr.get("max_peak_rss_kib"))
            pr["samples_gib"] = [_gib(x) for x in pr.get("samples_kib", [])]
        inc = row.get("incremental_update", {})
        if "peak_rss" not in inc:
            inc["peak_rss"] = {
                "label": "unverified",
                "n": 0,
                "note": "Re-measure with run_incremental_benefit_measure after packed trit scorer fix",
            }
        row["break_even"] = _upgrade_be(row.get("break_even", {}))
    return doc


def main() -> int:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        ROOT / "results/matched_v2/reuse/committed/incremental_benefit_measure.json"
    )
    out = upgrade(path)
    path.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n")
    print(f"upgraded {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())