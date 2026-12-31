"""Tests for eval/track_c/verify_prospective_v1.py (ADR-116 numeric tolerance)."""

from __future__ import annotations

import copy

import pytest

from eval.track_c.verify_t32_freeze_replay import apply_deterministic_replay_env

apply_deterministic_replay_env()

from eval.track_c.verify_prospective_v1 import (
    PREDICTION_NUMERIC_ATOL,
    compare_production_predictions_to_replay,
)


def _load_production_predictions() -> tuple[list[dict], list[dict]]:
    import json
    from pathlib import Path

    from eval.track_c.analysis import load_multi_image_calibration_pool
    from eval.track_c.model import fit_production_model
    from eval.track_c.prospective_v1 import prospective_workloads
    from eval.track_c.tournament import freeze_mapper_predictions

    root = Path(__file__).resolve().parents[1]
    prod = json.loads(
        (
            root
            / "paper"
            / "track_c"
            / "preregistered"
            / "prospective_v1"
            / "predictions_production.json"
        ).read_text()
    )
    cal = load_multi_image_calibration_pool(root / "results")
    model, _ = fit_production_model(cal)
    replay_freeze, _ = freeze_mapper_predictions(
        model, prospective_workloads(), cohort="prospective_v1_replay_test"
    )
    return list(prod["predictions"]), list(replay_freeze["predictions"])


def test_compare_accepts_exact_replay() -> None:
    committed, replay = _load_production_predictions()
    compare_production_predictions_to_replay(committed, replay)


def test_prediction_off_above_atol_fails() -> None:
    committed, replay = _load_production_predictions()
    bad = copy.deepcopy(committed)
    row = bad[0]
    delta = PREDICTION_NUMERIC_ATOL * 1.5
    row["slice_lutx"] = float(row["slice_lutx"]) + delta
    assert delta > PREDICTION_NUMERIC_ATOL
    with pytest.raises(ValueError, match="numeric mismatch"):
        compare_production_predictions_to_replay(bad, replay)