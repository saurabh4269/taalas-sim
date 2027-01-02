"""Coverage semantics for the P64 full routed-map arbiter (Codex rescore #5)."""

from __future__ import annotations

from typing import Any

PHYSICAL_TILES = ("BRAM_R_X51Y130", "BRAM_R_X51Y125")
Y_PER_CASE = 256
EXPECTED_TILE_KEY_CASES = 64


def coverage_attestation(*, n_walks: int, n_cases: int, sample_y_step: int = 1) -> dict[str, Any]:
    return {
        "schema": "p64_arbiter_coverage_attestation_v1",
        "physical_tiles": list(PHYSICAL_TILES),
        "representative_init_keys_per_tile": 32,
        "tile_key_cases_observed": n_cases,
        "tile_key_cases_expected": EXPECTED_TILE_KEY_CASES,
        "y_indices_per_case": Y_PER_CASE,
        "sample_y_step": sample_y_step,
        "walk_count": n_walks,
        "walk_count_expected_when_complete": EXPECTED_TILE_KEY_CASES * Y_PER_CASE,
        "semantics": (
            "Each walk is one measured_eda routed walking-one Y probe: a logical Y index "
            "on one INIT or INITP half-row at one BRAM_R tile site. The campaign observes "
            f"{Y_PER_CASE} bit-position mappings per (tile, key) pair across "
            f"{EXPECTED_TILE_KEY_CASES} representative pairs on two physical tiles."
        ),
        "not_model_trits": (
            "These walks do not enumerate 16,384 unique model trit coefficients. "
            "There is no one-to-one correspondence between walk index and trit index."
        ),
    }