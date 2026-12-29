#!/usr/bin/env python3
"""Simulated checks for seed replication corner selection and report schema."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))


def test_default_corners_include_p8_bram():
    from eval.track_c.near_crossover import default_seed10_corners

    keys = [c.key() for c in default_seed10_corners()]
    assert "pilot7_clean_v1:P8:bram" in keys
    assert len(keys) == 5


def test_near_crossover_identifies_bram_p8():
    from eval.track_c.near_crossover import near_crossover_corners

    rows = near_crossover_corners(max_corners=10)
    bram_p8 = [r for r in rows if r["read_parallelism_p"] == 8 and r["storage_style"] == "bram"]
    assert bram_p8
    assert bram_p8[0]["family_seed_swing_mhz"] > bram_p8[0]["cross_family_gap_mhz"]


def test_seed_replication_report_on_existing_seeds():
    from eval.track_c.near_crossover import Corner
    from eval.track_c.seed_replication_report import build_report

    report = build_report(
        [Corner("PILOT7", "pilot7_clean_v1", 8, "bram")],
        seeds=(7, 13, 29),
    )
    row = report["per_corner"][0]
    assert row["n"] == 3
    assert row["fmax_mhz_max"] >= row["fmax_mhz_min"]
    assert report["label"] == "measured_eda"
    assert report["fmax_label"] == "nextpnr_timed"


def test_existing_bram_swing_about_55mhz():
    path = ROOT / "results" / "p_storage_P8_bram_s7_pilot7_clean_v1.json"
    if not path.is_file():
        return
    vals = []
    for s in (7, 13, 29):
        p = ROOT / f"results/p_storage_P8_bram_s{s}_pilot7_clean_v1.json"
        doc = json.loads(p.read_text())
        vals.append(doc["resources"]["routed_fmax_mhz"])
    assert max(vals) - min(vals) >= 50.0


def main() -> None:
    test_default_corners_include_p8_bram()
    test_near_crossover_identifies_bram_p8()
    test_seed_replication_report_on_existing_seeds()
    test_existing_bram_swing_about_55mhz()
    print("seed_replication tests passed (4 cases)")


if __name__ == "__main__":
    main()