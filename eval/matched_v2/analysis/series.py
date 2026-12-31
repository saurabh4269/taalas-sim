"""Experimental series labels (historical linear packing vs corrected OP-scheduled matched_v2)."""

from __future__ import annotations

from typing import Any

# Historical Track C / PILOT7 receipts use row-major linear coefficient packing in the
# emitter (see Codex orchestrate §1); not the declared S0 output-parallel schedule.
LINEAR_LAYOUT_HISTORICAL = "linear_layout_historical"

# Corrected aligned implementations under fpga/matched_v2/ with OP packing (WP02+).
MATCHED_V2_CORRECTED = "matched_v2_corrected"


def series_metadata(series_id: str) -> dict[str, Any]:
    if series_id == LINEAR_LAYOUT_HISTORICAL:
        return {
            "series_id": series_id,
            "coefficient_layout": "linear_row_major_packer",
            "declared_s0_op_schedule": False,
            "evidence_role": "discovery_observations",
            "caveat": (
                "Historical implementations used linear packed coefficient order in "
                "fpga/p_storage/layout.py; functional equivalence and declared OP "
                "execution schedule remain under separate verification (Operation "
                "Geometry orchestration §1). Treat as linear-layout microbenchmark series."
            ),
            "functional_equivalence_status": "under_review",
        }
    if series_id == MATCHED_V2_CORRECTED:
        return {
            "series_id": series_id,
            "coefficient_layout": "s0_output_parallel",
            "declared_s0_op_schedule": True,
            "evidence_role": "primary_matched_experiment",
            "caveat": (
                "Corrected matched_v2 series only; do not pool with "
                f"{LINEAR_LAYOUT_HISTORICAL} receipts."
            ),
            "functional_equivalence_status": "wp05_qualification",
        }
    raise ValueError(f"unknown series_id: {series_id}")