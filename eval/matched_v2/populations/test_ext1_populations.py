#!/usr/bin/env python3
"""Acceptance tests for Ext1 coefficient populations."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.populations.generate import (  # noqa: E402
    PREG,
    PRIMARY_CKPT,
    assert_prereg_frozen,
    build_specs,
    manifest_for,
)
from eval.matched_v2.populations.schedule import op_scheduled_coefficients  # noqa: E402
from eval.matched_v2.populations.transforms import global_histogram_preserving_shuffle  # noqa: E402
from eval.s0_oracle import CheckpointBundle  # noqa: E402


def test_prereg_lists_holdout_b2_q_reserved():
    doc = assert_prereg_frozen()
    reserved = {r["projection"] for r in doc["reserved_do_not_materialize"]}
    assert "b2_q" in reserved
    planned_ids = {r["image_id"] for r in doc["planned_images"]}
    assert not any("b2_q" in pid for pid in planned_ids)


def test_confirmatory_holdout_split():
    doc = assert_prereg_frozen()
    by_id = {r["image_id"]: r["role"] for r in doc["planned_images"]}
    assert by_id["train_b3_q"] == "confirmatory_holdout"
    assert by_id["indep_ckpt_seed_202_b0_q"] == "confirmatory_holdout"
    assert by_id["indep_ckpt_seed_101_b0_q"] == "exploration"
    hold = set(doc["confirmatory_holdout_selection"]["image_ids"])
    assert hold == {"train_b3_q", "indep_ckpt_seed_202_b0_q"}
    assert Path(ROOT / doc["supersedes"]).is_file()


def test_trained_projections_are_128x128():
    prereg = assert_prereg_frozen()
    specs = build_specs(prereg, train_indep=False)
    assert len(specs) >= 7
    for spec in specs:
        assert spec.pw.n_trits == 16384


def test_global_shuffle_preserves_histogram_not_wp04_lane_sort():
    bundle = CheckpointBundle.load(PRIMARY_CKPT)
    b0_q = next(p for p in bundle.projections if p.layer == 0 and p.suffix == "q")
    shuf = global_histogram_preserving_shuffle(b0_q, seed=811)
    p = 8
    orig = op_scheduled_coefficients(b0_q, p)
    new = op_scheduled_coefficients(shuf, p)
    assert sorted(orig) == sorted(new)
    assert orig != new


def test_manifests_have_wp01_digest_fields():
    prereg = assert_prereg_frozen()
    spec = build_specs(prereg, train_indep=False)[0]
    m = manifest_for(spec)
    for p in (8, 16, 32, 64):
        row = m["widths"][f"P{p}"]
        assert len(row["canonical_logical_trits_sha256"]) == 64
        assert len(row["scheduled_op_codes_sha256"]) == 64
        assert len(row["packed_words_op_payload_sha256"]) == 64
        assert "distinct_init_p_payloads" in row["init_payload_stats"]


def test_population_index_after_generate():
    idx = ROOT / "results" / "matched_v2" / "populations" / "population_index.json"
    if not idx.is_file():
        return
    doc = json.loads(idx.read_text())
    assert doc["preregistration_sha256"] == hashlib.sha256(PREG.read_bytes()).hexdigest()
    assert len(doc["images"]) >= 7


def main() -> None:
    test_prereg_lists_holdout_b2_q_reserved()
    test_confirmatory_holdout_split()
    test_trained_projections_are_128x128()
    test_global_shuffle_preserves_histogram_not_wp04_lane_sort()
    test_manifests_have_wp01_digest_fields()
    test_population_index_after_generate()
    print("ext1_populations: all tests passed")


if __name__ == "__main__":
    if not (PRIMARY_CKPT / "model.safetensors").is_file():
        raise SystemExit(f"missing checkpoint at {PRIMARY_CKPT}")
    main()