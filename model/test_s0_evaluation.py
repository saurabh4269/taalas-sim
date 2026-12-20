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


def test_q16_integer_bpc_paired_not_unpooled() -> None:
    from model.s0_evaluation import paired_bpc_difference

    rows = [{"integer_bpc": 1.487235, "q16_bpc": 1.486806} for _ in range(32)]
    rows.extend({"integer_bpc": 1.57312, "q16_bpc": None} for _ in range(768))
    paired = paired_bpc_difference(rows, sample_key="q16_bpc")
    q16_vals = [r["q16_bpc"] for r in rows if r.get("q16_bpc") is not None]
    wrong_unpaired = float(np.mean(q16_vals)) - float(np.mean([r["integer_bpc"] for r in rows]))
    assert paired["windows"] == 32
    assert abs(paired["paired_mean_difference"] - (-0.000429)) < 1e-5
    assert abs(paired["paired_mean_difference"] - wrong_unpaired) > 0.05
    assert abs(paired["reference_bpc_mean"] - 1.487235) < 1e-5


def test_s0_bootstrap_defaults() -> None:
    from model.s0_evaluation import S0_BOOTSTRAP_DRAWS, S0_BOOTSTRAP_SEED, story_grouped_bootstrap

    boot = story_grouped_bootstrap(
        [{"row_index": 1, "integer_bpc": 1.5}, {"row_index": 2, "integer_bpc": 1.6}]
    )
    assert boot["bootstrap_draws"] == S0_BOOTSTRAP_DRAWS
    assert boot["bootstrap_seed"] == S0_BOOTSTRAP_SEED
    assert S0_BOOTSTRAP_SEED == 9001
    assert S0_BOOTSTRAP_DRAWS == 10_000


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
    test_q16_integer_bpc_paired_not_unpooled()
    test_s0_bootstrap_defaults()
    test_e24_hooks_are_projected()
    print("s0_evaluation tests passed")


if __name__ == "__main__":
    main()