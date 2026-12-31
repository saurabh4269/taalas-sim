#!/usr/bin/env python3
"""Frozen Track C sweep matrix (openXC7 OOC, SBG484, 100 MHz cohort)."""

from __future__ import annotations

from typing import Any

TRACK_C_TITLE = (
    "Where Should Immutable Ternary Weights Live? A Matched FPGA Storage Study"
)

# Legacy S0 nominal width grid (includes unexecuted P1/P128); do not use for paper figures.
TRACK_C_WIDTHS = (1, 8, 32, 64, 128)

# Executed calibration/holdout widths reported in the paper and population manifest.
TRACK_C_EXECUTED_WIDTHS = (4, 8, 16, 32, 64)
TRACK_C_STORAGE_ARMS = (
    ("INIT-P", "init_p"),
    ("INIT-S", "init_s"),
    ("LOGIC", "logic_inferred"),
    ("LUTRAM", "dist"),
    ("BRAM", "bram"),
)

TRACK_C_FREE_ARM = ("FREE", "free")

TRACK_C_CLOCK = {
    "cohort": "OOC_100MHz",
    "period_ns": 10.0,
    "target_mhz": 100.0,
}

TRACK_C_DEVICE = "xc7a200t-sbg484-1"
TRACK_C_SERIES_ID = "openxc7_sbg484_p_sweep"
TRACK_C_SCHEMA = "taalas-experiment-v2"


def frozen_matrix() -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for p in TRACK_C_WIDTHS:
        for label, style in TRACK_C_STORAGE_ARMS:
            rows.append(
                {
                    "track": "C",
                    "configuration_id": f"p_sweep_ooc_P{p}_{style}",
                    "storage_realization": label,
                    "storage_style": style,
                    "read_parallelism_p": p,
                    "device": TRACK_C_DEVICE,
                    "clock_cohort": TRACK_C_CLOCK["cohort"],
                    "series_id": TRACK_C_SERIES_ID,
                    "schema_version": TRACK_C_SCHEMA,
                }
            )
        free_label, free_style = TRACK_C_FREE_ARM
        rows.append(
            {
                "track": "C",
                "configuration_id": f"p_sweep_ooc_P{p}_{free_style}",
                "storage_realization": free_label,
                "storage_style": free_style,
                "read_parallelism_p": p,
                "device": TRACK_C_DEVICE,
                "clock_cohort": TRACK_C_CLOCK["cohort"],
                "series_id": TRACK_C_SERIES_ID,
                "schema_version": TRACK_C_SCHEMA,
                "diagnostic_only": True,
            }
        )
    return rows