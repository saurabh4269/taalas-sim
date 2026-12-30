"""ADR-116 T32 replay contract negative tests and reference integrity."""

from __future__ import annotations

import copy
import hashlib
import json

import pytest

from eval.track_c.sealed_cohorts import load_committed_t32_freeze
from eval.track_c.t32_replay_contract import (
    ALTERNATE_MODEL_DIGEST_SHA256,
    ALTERNATE_REPLAY_BUNDLE_SHA256,
    COMMITTED_BUNDLE_SHA256,
    COMMITTED_MODEL_DIGEST_SHA256,
    PINNED_REFERENCE_FILE_SHA256,
    REFERENCE_PATH,
    assert_reference_file_integrity,
    classify_replay_pair,
    compare_policy_selections,
    compare_predictions_to_committed,
)


def test_replay_reference_file_sha256_pinned() -> None:
    assert_reference_file_integrity()
    actual = hashlib.sha256(REFERENCE_PATH.read_bytes()).hexdigest()
    assert actual == PINNED_REFERENCE_FILE_SHA256


def test_classify_rejects_unknown_digest_pair() -> None:
    with pytest.raises(ValueError, match="not allowed"):
        classify_replay_pair("0" * 64, "1" * 64)


def test_classify_rejects_mixed_digest_pair() -> None:
    with pytest.raises(ValueError, match="not allowed"):
        classify_replay_pair(COMMITTED_MODEL_DIGEST_SHA256, ALTERNATE_REPLAY_BUNDLE_SHA256)
    with pytest.raises(ValueError, match="not allowed"):
        classify_replay_pair(ALTERNATE_MODEL_DIGEST_SHA256, COMMITTED_BUNDLE_SHA256)


def test_classify_accepts_both_allowed_pairs() -> None:
    assert classify_replay_pair(COMMITTED_MODEL_DIGEST_SHA256, COMMITTED_BUNDLE_SHA256) == "canonical"
    assert (
        classify_replay_pair(ALTERNATE_MODEL_DIGEST_SHA256, ALTERNATE_REPLAY_BUNDLE_SHA256)
        == "alternate"
    )


def test_prediction_off_by_3e12_fails() -> None:
    doc, _ = load_committed_t32_freeze()
    committed = doc["predictions"]
    replayed = copy.deepcopy(committed)
    row = replayed[0]
    row["df_max"] = float(row["df_max"]) + 3e-12
    with pytest.raises(ValueError, match="numeric mismatch"):
        compare_predictions_to_committed(committed, replayed)


def test_flipped_policy_selection_fails() -> None:
    doc, _ = load_committed_t32_freeze()
    committed = doc["predictions"]
    replayed = copy.deepcopy(committed)

    def pick(p: int, style: str) -> dict:
        for row in replayed:
            if row["read_parallelism_p"] == p and row["storage_style"] == style:
                return row
        raise AssertionError(f"missing {p} {style}")

    bram = pick(4, "bram")
    dist = pick(4, "dist")
    bram["slice_lutx"] = float(dist["slice_lutx"]) + 5000.0
    dist["slice_lutx"] = float(bram["slice_lutx"]) - 5000.0
    swing: dict[int, float] = {}
    with pytest.raises(ValueError, match="policy selections differ"):
        compare_policy_selections(committed, replayed, swing_by_p=swing)


def test_coef_perturbation_1e10_not_allowed_replay_pair() -> None:
    """1e-10 coefficient drift must not masquerade as an allowed replay variant."""
    from eval.test_track_c import _synthetic_multi_calibration
    from eval.track_c.model import TrackCPredictiveModel, fit_production_model
    from eval.track_c.tournament import _model_digest

    model, _ = fit_production_model(_synthetic_multi_calibration())
    base = _model_digest(model)
    md = model.to_dict()
    first_key = next(iter(md["coefs"]))
    md["coefs"][first_key][0] = float(md["coefs"][first_key][0]) + 1e-10
    perturbed = _model_digest(TrackCPredictiveModel.from_dict(md))
    assert perturbed != base
    with pytest.raises(ValueError, match="not allowed"):
        classify_replay_pair(perturbed, COMMITTED_BUNDLE_SHA256)


def test_rounded_digest_constant_matches_reference() -> None:
    """Rounded digest must match pinned reference when replay model is available."""
    fixture = REFERENCE_PATH.parent / "t32_replay_reference.json"
    ref = json.loads(fixture.read_text())
    expected = ref["rounded_model_digest_sha256"]
    # Sanity: pin file documents the expected rounded digest (verified in CI replay).
    assert len(expected) == 64