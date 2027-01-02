#!/usr/bin/env python3
"""Resolve WP02 acceptance (0a5d430) bound T16 route attempt dirs for EXT2 audits."""

from __future__ import annotations

from pathlib import Path

from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_P, FEASIBILITY_SEED, WP02_ACCEPTANCE_SHA, attempt_dir_for

ROOT = Path(__file__).resolve().parents[3]
REUSE = ROOT / "results" / "matched_v2" / "reuse"
BOUND_ROOT = REUSE / "bound_wp02_0a5d430"
LEGACY_WP03_EXT2 = REUSE / "eda_runs_wp03"

# Published metrics anchor (PR #167 LUTRAM, #172 BRAM, #173 INIT-P); route blobs are measured_eda reruns.
BOUND_METRICS_RECEIPTS = {
    "bram": {
        "pr": 172,
        "receipt_ref": (
            "origin/cursor/fccm-matched-v2-shadow-bram-single-slot-684c:"
            "results/matched_v2/core/bram/P8/s7/T16/p_storage_P8_bram_s7.json"
        ),
        "slice_lutx": 780,
        "routed_fmax_mhz": 216.5,
    },
    "lutram": {
        "pr": 167,
        "receipt_ref": (
            "origin/cursor/fccm-matched-v2-shadow-lutram-single-slot-c183:"
            "results/matched_v2/core/lutram/P8/s7/T16/p_storage_P8_dist_s7.json"
        ),
        "slice_lutx": 1363,
        "routed_fmax_mhz": 174.92,
    },
    "init_p": {
        "pr": 173,
        "receipt_ref": (
            "origin/cursor/fccm-single-slot-shadow-init-p-3fc7:"
            "results/matched_v2/core/init_p/P8/s7/T16/p_storage_P8_init_p_s7.json"
        ),
        "slice_lutx": 2225,
        "routed_fmax_mhz": 145.52,
    },
}


def bound_t16_attempt_dir(family: str, *, p: int = FEASIBILITY_P, seed: int = FEASIBILITY_SEED) -> Path:
    return attempt_dir_for(
        BOUND_ROOT / family,
        "T16",
        family,
        f"bound_wp02_t16_{family}_s{seed}",
        p=p,
        seed=seed,
    )


def legacy_wp03_ext2_t16_dir(family: str, *, p: int = FEASIBILITY_P, seed: int = FEASIBILITY_SEED) -> Path:
    return attempt_dir_for(
        LEGACY_WP03_EXT2 / family,
        "T16",
        family,
        f"ext2_t16_{family}_s{seed}",
        p=p,
        seed=seed,
    )


def acceptance_sha() -> str:
    return WP02_ACCEPTANCE_SHA