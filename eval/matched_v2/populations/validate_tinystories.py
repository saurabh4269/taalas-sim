#!/usr/bin/env python3
"""Derived quality report: TinyStories-matched independent checkpoints vs primary."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.populations.schedule import row_major_codes
from eval.matched_v2.populations.stats import trit_histogram_codes
from eval.s0_oracle import CheckpointBundle
from model.dataset_tinystories import load_official_validation_corpus
from model.export_infer import load_ternary_lm_exported
from model.metrics import ce_to_bpc, sample_windows

PRIMARY = ROOT / "model" / "checkpoint"
CKPT_ROOT = ROOT / "results" / "matched_v2" / "populations" / "checkpoints"
OUT = ROOT / "results/matched_v2/populations/validation/tinystories_training_validation.json"

# Match results/model_accuracy.json primary mass eval
HELD_OUT_SEED = 42
HELD_OUT_BATCH = 32
HELD_OUT_SEQ = 127
HELD_OUT_BATCH_ITERATIONS = 25
HELD_OUT_VAL_CHAR_BUDGET = 400_000


def training_run_val_bpc(train_meta: dict) -> float:
    return ce_to_bpc(float(train_meta.get("final_loss", float("nan"))))


def held_out_exported_bpc(ckpt_dir: Path, vocab_itos: str) -> dict:
    val_ids, prov = load_official_validation_corpus(
        val_char_budget=HELD_OUT_VAL_CHAR_BUDGET,
        vocab_itos=vocab_itos,
    )
    model = load_ternary_lm_exported(ckpt_dir)
    rng = np.random.default_rng(HELD_OUT_SEED)
    losses: list[float] = []
    n_pred = 0
    model.eval()
    with torch.no_grad():
        for _ in range(HELD_OUT_BATCH_ITERATIONS):
            window = sample_windows(val_ids, HELD_OUT_BATCH, HELD_OUT_SEQ, rng)
            logits = model(window[:, :-1])
            loss = F.cross_entropy(
                logits.reshape(-1, logits.shape[-1]),
                window[:, 1:].reshape(-1),
            )
            losses.append(float(loss.item()))
            n_pred += int(window[:, 1:].numel())
    ce = float(np.mean(losses))
    return {
        "cross_entropy_nats": ce,
        "bpc": ce_to_bpc(ce),
        "next_character_predictions": n_pred,
        "sampling": f"uniform_random_windows batch={HELD_OUT_BATCH} seed={HELD_OUT_SEED}",
        "batch_iterations": HELD_OUT_BATCH_ITERATIONS,
        "val_provenance": prov,
        "evidence_label": "derived",
        "comparable_to_primary": "results/model_accuracy.json primary.official_validation_mass_eval.exported_torch_bpc",
    }


def _b0_q_hist(ckpt: Path) -> dict[str, int]:
    pw = next(
        p
        for p in CheckpointBundle.load(ckpt).projections
        if p.layer == 0 and p.suffix == "q"
    )
    return trit_histogram_codes(row_major_codes(pw))


def build_report(seeds: tuple[int, ...] = (101, 202, 303)) -> dict:
    vocab = json.loads((PRIMARY / "vocab.json").read_text())["itos"]
    primary_meta = json.loads((PRIMARY / "train_meta.json").read_text())
    primary_held = held_out_exported_bpc(PRIMARY, vocab)
    report = {
        "schema": "taalas-matched-v2-ext1-tinystories-validation-v1",
        "evidence_label": "derived",
        "eval_sets": {
            "training_run_val_bpc": {
                "source": "train_meta.final_loss from train_real validation tail during training",
                "primary_reference_bpc": training_run_val_bpc(primary_meta),
                "note": "Matches ~1.51 BPC cited from primary train_meta (not HF official holdout).",
            },
            "official_validation_exported_bpc": {
                "description": "Random windows on HF official validation split, exported torch CE",
                "primary_bpc": primary_held["bpc"],
                "primary_cross_entropy_nats": primary_held["cross_entropy_nats"],
            },
        },
        "primary_checkpoint": {
            "path": str(PRIMARY.relative_to(ROOT)),
            "train_meta": primary_meta,
            "training_run_val_bpc": training_run_val_bpc(primary_meta),
            "official_validation_exported": primary_held,
            "b0_q_trit_histogram": _b0_q_hist(PRIMARY),
        },
        "tinystories_independent_checkpoints": [],
    }
    for seed in seeds:
        ckpt = CKPT_ROOT / f"tinystories_seed_{seed}"
        if not (ckpt / "model.safetensors").is_file():
            report["tinystories_independent_checkpoints"].append(
                {"seed": seed, "status": "missing", "path": str(ckpt.relative_to(ROOT))}
            )
            continue
        meta = json.loads((ckpt / "train_meta.json").read_text())
        v_itos = json.loads((ckpt / "vocab.json").read_text())["itos"]
        if v_itos != vocab:
            raise ValueError(f"seed {seed} vocab mismatch vs primary")
        held = held_out_exported_bpc(ckpt, vocab)
        report["tinystories_independent_checkpoints"].append(
            {
                "seed": seed,
                "path": str(ckpt.relative_to(ROOT)),
                "train_meta": meta,
                "training_run_val_bpc": training_run_val_bpc(meta),
                "official_validation_exported": held,
                "b0_q_trit_histogram": _b0_q_hist(ckpt),
            }
        )
    return report


def main() -> None:
    doc = build_report()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, indent=2) + "\n")
    print(OUT)


if __name__ == "__main__":
    main()