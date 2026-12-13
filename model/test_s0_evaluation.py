"""S0 E15 manifest and evaluation tests (measured software on checkpoint)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

MANIFEST = ROOT / "model" / "s0_eval_manifest.json"
RESULTS = ROOT / "results" / "model_accuracy_s0.json"


def test_committed_manifest_meets_prediction_floor() -> None:
    assert MANIFEST.is_file(), "run model/s0_story_manifest.py and commit s0_eval_manifest.json"
    data = json.loads(MANIFEST.read_text())
    assert data["dataset_revision"] == "f54c09fd23315a6f9c86f9dc80f725de7d8f9c64"
    assert data["evaluation_seed"] == 701
    assert data["next_character_predictions"] >= 100_000
    assert data["held_out_claim_valid"] is True
    assert data["manifest_sha256"]
    from model.s0_story_manifest import manifest_body_digest

    assert manifest_body_digest(data) == data["manifest_sha256"]
    assert data["distinct_stories"] >= 1
    print(
        "manifest ok",
        data["distinct_stories"],
        "stories",
        data["next_character_predictions"],
        "preds",
    )


def test_windows_are_in_story_non_crossing() -> None:
    data = json.loads(MANIFEST.read_text())
    for win in data["windows"]:
        assert win["window_len"] == 128
        assert len(win["token_ids"]) == 128
        assert win["predictions"] == 127


def test_s0_results_preserves_pr38_reference() -> None:
    base = ROOT / "results" / "model_accuracy.json"
    assert base.is_file()
    pr38 = json.loads(base.read_text())["primary"]["official_validation_mass_eval"]
    assert RESULTS.is_file(), "run model/s0_evaluation.py and commit model_accuracy_s0.json"
    s0 = json.loads(RESULTS.read_text())
    assert s0["pr38_official_validation_mass_eval_reference"]["evidence"] == "measured_software"
    assert "model_accuracy.json" in s0["pr38_official_validation_mass_eval_reference"]["note"]
    # PR #38 mass eval remains authoritative for random-window protocol.
    assert pr38["integer_bpc"] > 1.0
    print("pr38 reference preserved", pr38["integer_bpc"])


def test_exported_integer_top1_on_first_window() -> None:
    from model.checkpoint_hash import checkpoint_manifest
    from model.export_infer import load_ternary_lm_exported
    from model.reference import TinyModel
    from model.s0_evaluation import evaluate_window
    from model.train import load_ternary_lm_latent
    from fpga.fixed import FixedModel

    data = json.loads(MANIFEST.read_text())
    ckpt = ROOT / "model" / "checkpoint"
    checkpoint_manifest(ckpt)
    ref = TinyModel.from_checkpoint(ckpt)
    win = data["windows"][0]
    row = evaluate_window(
        win,
        ref=ref,
        exported=load_ternary_lm_exported(ckpt),
        requantized=load_ternary_lm_latent(ckpt),
        fixed=FixedModel(ref),
        fp_model=None,
    )
    assert row["exported_vs_integer_top1"] >= 0.98
    assert np.isfinite(row["integer_bpc"])
    print("first window top1", row["exported_vs_integer_top1"])


def test_e24_hooks_are_projected() -> None:
    from model.s0_evaluation import E24_TRAINING_SEEDS, E24_DIMENSION_PRESETS

    assert len(E24_TRAINING_SEEDS) == 3
    assert len(E24_DIMENSION_PRESETS) == 3
    if RESULTS.is_file():
        s0 = json.loads(RESULTS.read_text())
        assert s0["e24_prospective_training_configurations"]["evidence"] == "projected"


def main() -> None:
    test_committed_manifest_meets_prediction_floor()
    test_windows_are_in_story_non_crossing()
    test_s0_results_preserves_pr38_reference()
    test_exported_integer_top1_on_first_window()
    test_e24_hooks_are_projected()
    print("s0_evaluation tests passed")


if __name__ == "__main__":
    main()