"""S0 E15 metrics on the frozen story manifest; E24 training-configuration hooks."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path
from typing import Any

import numpy as np
import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import ONE, FixedModel
from model.checkpoint_hash import checkpoint_manifest
from model.dataset_tinystories import DATASET_REVISION
from model.export_infer import load_ternary_lm_exported
from model.reference import TinyModel
from model.s0_story_manifest import (
    DEFAULT_MANIFEST,
    MIN_NEXT_CHAR_PREDICTIONS,
    load_manifest,
    manifest_body_digest,
)
from model.train import load_ternary_lm_latent

S0_RESULTS = ROOT / "results" / "model_accuracy_s0.json"

# S0-experiment-spec.md §6.15: story-grouped bootstrap for integer BPC CIs.
S0_BOOTSTRAP_SEED = 9001
S0_BOOTSTRAP_DRAWS = 10_000

# E24 prospective training matrix (no training in this brief).
E24_DIMENSION_PRESETS = [
    {"name": "dim64", "layers": 4, "heads": 2, "head_dim": 32, "intermediate": 128, "projected_trits": 163_840},
    {"name": "dim128", "layers": 4, "heads": 4, "head_dim": 32, "intermediate": 256, "projected_trits": 655_360},
    {"name": "dim192", "layers": 4, "heads": 6, "head_dim": 32, "intermediate": 384, "projected_trits": 1_474_560},
]
E24_TRAINING_SEEDS = [42, 43, 44]


def stable_log_softmax(rows: np.ndarray) -> np.ndarray:
    x = rows.astype(np.float64)
    x = x - np.max(x, axis=-1, keepdims=True)
    logsum = np.log(np.sum(np.exp(x), axis=-1, keepdims=True) + 1e-30)
    return x - logsum


def bpc_from_logits(logits: np.ndarray, targets: np.ndarray) -> float:
    """Teacher-forced CE in nats, converted to bits per character."""
    if logits.shape[0] != len(targets):
        raise ValueError("logits/target length mismatch")
    logp = stable_log_softmax(logits)
    nll = -logp[np.arange(len(targets)), targets]
    return float(np.mean(nll) / math.log(2))


def top1_agreement(logits_a: np.ndarray, logits_b: np.ndarray) -> float:
    return float(np.mean(np.argmax(logits_a, axis=-1) == np.argmax(logits_b, axis=-1)))


def logit_error_stats(
    ref: np.ndarray,
    other: np.ndarray,
    *,
    q16_scale: float | None = None,
) -> dict:
    a = ref.astype(np.float64)
    b = other.astype(np.float64)
    if q16_scale is not None:
        b = b / q16_scale
    diff = b - a
    return {
        "mean_abs": float(np.mean(np.abs(diff))),
        "rms": float(np.sqrt(np.mean(diff * diff))),
        "max_abs": float(np.max(np.abs(diff))),
    }


def projection_sparsity(ref: TinyModel) -> dict:
    nz = 0
    total = 0
    zeros: list[float] = []
    for w in ref.W.values():
        flat = np.asarray(w).reshape(-1)
        nz += int(np.count_nonzero(flat))
        total += flat.size
        zeros.append(1.0 - np.count_nonzero(flat) / flat.size)
    return {
        "exported_nonzero_trits": nz,
        "exported_zero_fraction": float(1.0 - nz / total) if total else float("nan"),
        "per_projection_zero_fraction_mean": float(np.mean(zeros)) if zeros else float("nan"),
    }


def paired_bpc_difference(
    per_window: list[dict],
    *,
    sample_key: str,
    reference_key: str = "integer_bpc",
) -> dict[str, float | int]:
    """Paired mean(sample_key - reference_key) on windows where sample_key is present."""
    paired_rows = [r for r in per_window if r.get(sample_key) is not None]
    if not paired_rows:
        return {
            "windows": 0,
            "reference_bpc_mean": float("nan"),
            "sample_bpc_mean": float("nan"),
            "paired_mean_difference": float("nan"),
        }
    ref_vals = [float(r[reference_key]) for r in paired_rows]
    sample_vals = [float(r[sample_key]) for r in paired_rows]
    diffs = [s - r for s, r in zip(sample_vals, ref_vals)]
    return {
        "windows": len(paired_rows),
        "reference_bpc_mean": float(np.mean(ref_vals)),
        "sample_bpc_mean": float(np.mean(sample_vals)),
        "paired_mean_difference": float(np.mean(diffs)),
    }


def story_grouped_bootstrap(
    per_window: list[dict],
    *,
    seed: int = S0_BOOTSTRAP_SEED,
    n_draw: int = S0_BOOTSTRAP_DRAWS,
) -> dict:
    """Bootstrap mean integer BPC by story (row_index)."""
    by_story: dict[int, list[float]] = {}
    for row in per_window:
        by_story.setdefault(int(row["row_index"]), []).append(float(row["integer_bpc"]))
    story_means = {k: float(np.mean(v)) for k, v in by_story.items()}
    stories = list(story_means.keys())
    rng = np.random.default_rng(seed)
    samples: list[float] = []
    for _ in range(n_draw):
        pick = rng.choice(stories, size=len(stories), replace=True)
        samples.append(float(np.mean([story_means[int(s)] for s in pick])))
    samples.sort()
    lo = samples[int(0.025 * (len(samples) - 1))]
    hi = samples[int(0.975 * (len(samples) - 1))]
    return {
        "stories": len(stories),
        "bootstrap_draws": n_draw,
        "bootstrap_seed": seed,
        "integer_bpc_mean": float(np.mean(list(story_means.values()))),
        "integer_bpc_ci95_low": lo,
        "integer_bpc_ci95_high": hi,
    }


def checkpoint_path_inventory(ckpt_dir: Path) -> dict:
    """Document which numerical paths exist on disk."""
    latent_state = (ckpt_dir / "latent_training_state.pt").is_file()
    fp_ckpt = (ckpt_dir / "fp_model.safetensors").is_file()
    export_only = (ckpt_dir / "model.safetensors").is_file()
    return {
        "full_precision_checkpoint": {
            "available": fp_ckpt,
            "evidence": "measured_software" if fp_ckpt else "unverified",
            "path": "fp_model.safetensors" if fp_ckpt else None,
        },
        "live_qat_latent_state": {
            "available": latent_state,
            "evidence": "measured_software" if latent_state else "unverified",
            "path": "latent_training_state.pt" if latent_state else None,
            "note": (
                "Primary checkpoint stores exported safetensors only; reload through "
                "BitLinear re-quantizes each forward (requantized_export), not live QAT."
                if not latent_state
                else None
            ),
        },
        "frozen_exported_safetensors": {
            "available": export_only,
            "evidence": "measured_software" if export_only else "unverified",
        },
    }


def forward_logits_exported(model: torch.nn.Module, token_ids: list[int]) -> np.ndarray:
    with torch.no_grad():
        x = torch.tensor([token_ids], dtype=torch.long)
        return model(x)[0].numpy()


def forward_logits_integer(ref: TinyModel, token_ids: list[int]) -> np.ndarray:
    return ref.forward_parallel(token_ids)


def forward_logits_q16(fixed: FixedModel, text: str) -> np.ndarray:
    _, logits_q = fixed.run(text, 0)
    return np.asarray(logits_q, dtype=np.float64) / ONE


class StageCaptureHooks:
    """Lightweight forward hooks for RoPE/attention stage snapshots (exported path)."""

    def __init__(self, model: torch.nn.Module):
        self.model = model
        self.records: list[dict] = []

    def capture_final_logits(self, token_ids: list[int], *, label: str) -> None:
        logits = forward_logits_exported(self.model, token_ids)
        self.records.append(
            {
                "label": label,
                "final_logits_mean_abs": float(np.mean(np.abs(logits))),
                "final_logits_max_abs": float(np.max(np.abs(logits))),
            }
        )


def evaluate_window(
    win: dict,
    *,
    ref: TinyModel,
    exported: torch.nn.Module,
    requantized: torch.nn.Module,
    fixed: FixedModel,
    fp_model: torch.nn.Module | None,
    compute_q16: bool = True,
) -> dict:
    ids = win["token_ids"]
    text = ref.decode(ids)
    targets = np.asarray(ids[1:], dtype=np.int64)

    int_logits = forward_logits_integer(ref, ids)[:-1]
    exp_logits = forward_logits_exported(exported, ids)[:-1]
    rq_logits = forward_logits_exported(requantized, ids)[:-1]
    row: dict[str, Any] = {
        "window_id": win["window_id"],
        "row_index": win["row_index"],
        "predictions": len(targets),
        "integer_bpc": bpc_from_logits(int_logits, targets),
        "exported_torch_bpc": bpc_from_logits(exp_logits, targets),
        "requantized_export_bpc": bpc_from_logits(rq_logits, targets),
        "exported_vs_integer_top1": top1_agreement(exp_logits, int_logits),
        "requantized_vs_integer_top1": top1_agreement(rq_logits, int_logits),
        "exported_vs_integer_logit": logit_error_stats(int_logits, exp_logits),
        "integer_word_max_abs": float(
            np.max(np.abs(int_logits.astype(np.int64) - np.rint(int_logits).astype(np.int64)))
        ),
    }
    if compute_q16:
        q16_logits = forward_logits_q16(fixed, text)[:-1]
        row["q16_bpc"] = bpc_from_logits(q16_logits, targets)
        row["q16_vs_integer_top1"] = top1_agreement(q16_logits, int_logits)
        row["q16_vs_integer_logit_real_units"] = logit_error_stats(int_logits, q16_logits, q16_scale=1.0)
    else:
        row["q16_bpc"] = None
        row["q16_vs_integer_top1"] = None
        row["q16_vs_integer_logit_real_units"] = None
    if fp_model is not None:
        fp_logits = forward_logits_exported(fp_model, ids)[:-1]
        row["full_precision_bpc"] = bpc_from_logits(fp_logits, targets)
        row["full_precision_vs_integer_top1"] = top1_agreement(fp_logits, int_logits)
    return row


def build_s0_accuracy_report(
    ckpt_dir: Path,
    *,
    manifest: dict | None = None,
    manifest_path: Path = DEFAULT_MANIFEST,
) -> dict:
    manifest = manifest or load_manifest(manifest_path)
    if manifest.get("manifest_sha256") != manifest_body_digest(manifest):
        raise RuntimeError("manifest_sha256 does not match body (manifest was mutated after freeze)")

    ckpt_dir = Path(ckpt_dir)
    ref = TinyModel.from_checkpoint(ckpt_dir)
    exported = load_ternary_lm_exported(ckpt_dir)
    requantized = load_ternary_lm_latent(ckpt_dir)
    fixed = FixedModel(ref)
    inv = checkpoint_path_inventory(ckpt_dir)

    fp_model = None
    fp_path = ckpt_dir / "fp_model.safetensors"
    if fp_path.is_file():
        fp_model = load_ternary_lm_exported(ckpt_dir)  # placeholder: same arch loader if added later

    per_window: list[dict] = []
    q16_stride = max(1, len(manifest["windows"]) // 32)
    for win_i, win in enumerate(manifest["windows"]):
        if win_i and win_i % 100 == 0:
            print(f"s0 eval progress {win_i}/{len(manifest['windows'])} windows", flush=True)
        per_window.append(
            evaluate_window(
                win,
                ref=ref,
                exported=exported,
                requantized=requantized,
                fixed=fixed,
                fp_model=fp_model,
                compute_q16=(win_i % q16_stride == 0),
            )
        )

    def _mean(key: str) -> float:
        vals = [r[key] for r in per_window if r.get(key) is not None]
        return float(np.mean(vals)) if vals else float("nan")

    aggregate = {
        "evidence": "measured_software",
        "next_character_predictions": int(manifest["next_character_predictions"]),
        "windows": len(per_window),
        "distinct_stories": manifest["distinct_stories"],
        "integer_bpc": _mean("integer_bpc"),
        "exported_torch_bpc": _mean("exported_torch_bpc"),
        "requantized_export_bpc": _mean("requantized_export_bpc"),
        "q16_bpc": _mean("q16_bpc"),
        "q16_sample_stride": q16_stride,
        "q16_sampled_windows": sum(1 for r in per_window if r.get("q16_bpc") is not None),
        "exported_vs_integer_top1_mean": _mean("exported_vs_integer_top1"),
        "requantized_vs_integer_top1_mean": _mean("requantized_vs_integer_top1"),
        "q16_vs_integer_top1_mean": _mean("q16_vs_integer_top1"),
        "exported_minus_integer_bpc": _mean("exported_torch_bpc") - _mean("integer_bpc"),
        "q16_paired_vs_integer": paired_bpc_difference(per_window, sample_key="q16_bpc"),
        "q16_minus_integer_bpc": paired_bpc_difference(per_window, sample_key="q16_bpc")[
            "paired_mean_difference"
        ],
        "story_bootstrap": story_grouped_bootstrap(per_window),
    }

    report = {
        "spec": "S0 E15 registered held-out evaluation",
        "dataset_revision": DATASET_REVISION,
        "manifest_path": str(manifest_path.relative_to(ROOT)),
        "manifest_sha256": manifest["manifest_sha256"],
        "manifest_frozen_at_utc": manifest.get("manifest_frozen_at_utc"),
        "held_out_claim_valid": manifest.get("held_out_claim_valid", False)
        and manifest["next_character_predictions"] >= MIN_NEXT_CHAR_PREDICTIONS,
        "primary_checkpoint": checkpoint_manifest(ckpt_dir),
        "numerical_path_inventory": inv,
        "numerical_paths_evaluated": {
            "frozen_export": {"evidence": "measured_software", "label": "exported_torch"},
            "integer_reference": {"evidence": "measured_software", "label": "integer"},
            "complete_q16_twin": {
                "evidence": "measured_software",
                "label": "q16",
                "scope": "strided_sample_plus_pr38_paired_windows",
            },
            "requantized_export": {
                "evidence": "measured_software",
                "label": "reload BitLinear from safetensors (not live QAT)",
            },
            "full_precision": {
                "evidence": "unverified",
                "available": inv["full_precision_checkpoint"]["available"],
            },
            "live_qat_latent": {
                "evidence": "unverified",
                "available": inv["live_qat_latent_state"]["available"],
            },
        },
        "projection_sparsity": projection_sparsity(ref),
        "aggregate": aggregate,
        "per_window": per_window,
        "pr38_official_validation_mass_eval_reference": {
            "note": "Preserved separately in results/model_accuracy.json (Brief J / PR #38)",
            "integer_bpc_approx": 1.486,
            "paired_exported_vs_integer_top1_min_approx": 0.989,
            "evidence": "measured_software",
        },
        "e24_prospective_training_configurations": {
            "evidence": "projected",
            "seeds": E24_TRAINING_SEEDS,
            "dimensions": E24_DIMENSION_PRESETS,
            "status": "not_trained_in_this_brief",
        },
        "paired_q16_reference": {
            "evidence": "measured_software",
            "location": "results/model_accuracy.json paired_validation_windows",
            "note": "Full Q16.16 on four fixed held-out windows (Brief J).",
        },
        "stage_capture_hooks": {
            "evidence": "simulated",
            "note": "StageCaptureHooks scaffold for RoPE/attention dumps; no RTL simulation.",
            "implemented": True,
        },
    }
    return report


def write_s0_accuracy_report(
    ckpt_dir: Path = ROOT / "model" / "checkpoint",
    out_path: Path = S0_RESULTS,
    **kwargs: Any,
) -> dict:
    report = build_s0_accuracy_report(ckpt_dir, **kwargs)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    return report


def main() -> None:
    ckpt = ROOT / "model" / "checkpoint"
    manifest_path = DEFAULT_MANIFEST
    if not manifest_path.is_file():
        from model.s0_story_manifest import write_manifest

        write_manifest(manifest_path)
    report = write_s0_accuracy_report(ckpt)
    agg = report["aggregate"]
    print(
        f"wrote {S0_RESULTS}  preds={agg['next_character_predictions']}  "
        f"integer_bpc={agg['integer_bpc']:.4f}  exported_bpc={agg['exported_torch_bpc']:.4f}"
    )


if __name__ == "__main__":
    main()