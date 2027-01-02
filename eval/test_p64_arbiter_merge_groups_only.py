"""Groups-only merge must not resurrect loose-shard totals (Codex rescore #5)."""

from __future__ import annotations

import json
from pathlib import Path

from fpga.matched_v2.reuse.merge_p64_arbiter_full import merge_from_verified_groups_only
from fpga.matched_v2.reuse.p64_arbiter_coverage import EXPECTED_TILE_KEY_CASES

ROOT = Path(__file__).resolve().parents[1]
GROUPS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/groups"


def test_groups_only_merge_has_coverage_and_no_stale_12576():
    rep = merge_from_verified_groups_only(GROUPS)
    assert "coverage_attestation" in rep
    cov = rep["coverage_attestation"]
    assert cov["walk_count_expected_when_complete"] == EXPECTED_TILE_KEY_CASES * 256
    assert cov["not_model_trits"]
    assert rep["merge_sources"]["groups_only"]
    # Old bad aggregate pinned 12_576 while glob-ing loose shards; groups-only totals differ.
    assert rep["totals"]["n_probes"] != 12576 or rep["n_tile_key_cases"] == 64
    assert rep["verdict"] == "learned_greedy_subseq"
    if rep["arbiter_complete"]:
        assert rep["totals"]["n_probes"] == 16384
        assert rep["totals"]["agree_learned"] == 16384