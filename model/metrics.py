"""Held-out quality metrics for the paper and CI (BPC, logit agreement)."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
from model.arch import ternary_weight_count
from model.dataset_tinystories import load_tinystories, sample_windows
from model.reference import TinyModel
from model.train import TernaryLM, load_ternary_lm_from_checkpoint, set_seed


def ce_to_bpc(loss: float) -> float:
    return float(loss) / math.log(2)


def eval_ce(
    model: torch.nn.Module,
    ids: list[int],
    *,
    batch: int,
    seq_len: int,
    rng: np.random.Generator,
    windows: int = 48,
) -> float:
    model.eval()
    losses: list[float] = []
    with torch.no_grad():
        for _ in range(windows):
            window = sample_windows(ids, batch, seq_len, rng)
            logits = model(window[:, :-1])
            loss = F.cross_entropy(
                logits.reshape(-1, logits.shape[-1]),
                window[:, 1:].reshape(-1),
            )
            losses.append(float(loss.item()))
    return float(np.mean(losses))


@torch.no_grad()
def teacher_forced_prefix(model: TernaryLM, ids: list[int]) -> np.ndarray:
    model.eval()
    return model(torch.tensor([ids], dtype=torch.long))[0].numpy()


def logit_agreement(
    float_logits: np.ndarray,
    int_logits: np.ndarray,
    fixed_logits: np.ndarray,
) -> dict:
    fi = float_logits.astype(np.float64)
    ii = int_logits.astype(np.float64)
    fx = fixed_logits.astype(np.float64)
    return {
        "float_vs_int_max_abs": float(np.max(np.abs(fi - ii))),
        "float_vs_int_argmax_agree": float(
            np.mean(np.argmax(fi, axis=-1) == np.argmax(ii, axis=-1))
        ),
        "float_vs_fixed_max_abs": float(np.max(np.abs(fi - fx))),
        "float_vs_fixed_argmax_agree": float(
            np.mean(np.argmax(fi, axis=-1) == np.argmax(fx, axis=-1))
        ),
        "int_vs_fixed_argmax_agree": float(
            np.mean(np.argmax(ii, axis=-1) == np.argmax(fx, axis=-1))
        ),
        "tokens": int(fi.shape[0]),
    }


def held_out_logit_report(
    ter: TernaryLM,
    ckpt_dir: Path,
    val_ids: list[int],
    *,
    prefix_len: int = 64,
    seed: int = 0,
) -> dict:
    rng = np.random.default_rng(seed)
    start = int(rng.integers(0, max(1, len(val_ids) - prefix_len - 1)))
    prefix = val_ids[start : start + prefix_len]
    float_logits = teacher_forced_prefix(ter, prefix)
    ref = TinyModel.from_checkpoint(ckpt_dir)
    int_logits = ref.forward(prefix)
    fixed = FixedModel(ref)
    text = ref.decode(prefix)
    fixed_logits = np.stack(
        [np.asarray(row, dtype=np.float64) for row in fixed.run(text, 0)[1]],
        axis=0,
    )
    return logit_agreement(float_logits, int_logits, fixed_logits)


def checkpoint_summary(name: str, ckpt_dir: Path) -> dict:
    ref = TinyModel.from_checkpoint(ckpt_dir)
    meta = ckpt_dir / "train_meta.json"
    nz = sum(int(np.count_nonzero(w)) for w in ref.W.values())
    out: dict = {
        "name": name,
        "path": str(ckpt_dir.relative_to(ROOT)),
        "exported_nonzero_trits": nz,
        "exported_sparsity": 1.0 - nz / ternary_weight_count(),
    }
    if meta.is_file():
        out["train_meta"] = json.loads(meta.read_text())
    return out


def _checkpoint_vocab(primary: Path) -> str | None:
    vpath = primary / "vocab.json"
    if vpath.is_file():
        return json.loads(vpath.read_text())["itos"]
    return None


def build_accuracy_report(*, seed: int = 42) -> dict:
    primary = ROOT / "model" / "checkpoint"
    vocab = _checkpoint_vocab(primary)
    corpus = load_tinystories(
        train_char_budget=6_000_000,
        val_char_budget=300_000,
        seed=seed,
        vocab_itos=vocab,
    )
    rng = np.random.default_rng(seed)
    curves_path = ROOT / "results" / "training_curves.json"

    ter = load_ternary_lm_from_checkpoint(primary)
    if curves_path.is_file():
        curves = json.loads(curves_path.read_text())
        ce_val = curves["ternary"]["final_val_loss"]
        ce_train = curves["ternary"]["train_loss"][-1]
        ce_fp_val = curves["fp"]["final_val_loss"]
    else:
        ce_val = eval_ce(ter, corpus.val_ids, batch=16, seq_len=127, rng=rng)
        ce_train = eval_ce(ter, corpus.train_ids, batch=16, seq_len=127, rng=rng)
        ce_fp_val = None

    logit = held_out_logit_report(ter, primary, corpus.val_ids, seed=seed + 3)
    parity = {}
    tmeta = primary / "train_meta.json"
    if tmeta.is_file():
        parity = json.loads(tmeta.read_text()).get("export_parity", {})

    report: dict = {
        "dataset": "TinyStories character, vocab 32",
        "seed": seed,
        "ternary_weights": ternary_weight_count(),
        "primary": {
            "checkpoint": "model/checkpoint",
            "train_cross_entropy": ce_train,
            "train_bits_per_char": ce_to_bpc(ce_train),
            "val_cross_entropy": ce_val,
            "val_bits_per_char": ce_to_bpc(ce_val),
            "held_out_logit_agreement": logit,
            "export_parity_val_prefix": parity,
        },
        "fp_baseline": {
            "val_cross_entropy": ce_fp_val,
            "val_bits_per_char": ce_to_bpc(ce_fp_val) if ce_fp_val is not None else None,
        },
        "checkpoints": [],
    }
    if curves_path.is_file():
        curves = json.loads(curves_path.read_text())
        report["ternary_minus_fp_val_loss"] = (
            curves["ternary"]["final_val_loss"] - curves["fp"]["final_val_loss"]
        )
        if "generations" not in report:
            old = ROOT / "results" / "model_accuracy.json"
            if old.is_file():
                prev = json.loads(old.read_text())
                if "generations" in prev:
                    report["generations"] = prev["generations"]

    for name, sub in (
        ("primary", primary),
        ("regression", ROOT / "model" / "checkpoint_regression"),
        ("sparse", ROOT / "model" / "checkpoint_sparse"),
    ):
        if (sub / "model.safetensors").is_file():
            report["checkpoints"].append(checkpoint_summary(name, sub))

    reg = ROOT / "model" / "checkpoint_regression"
    if (reg / "model.safetensors").is_file():
        ref = TinyModel.from_checkpoint(reg)
        text = (ROOT / "model" / "corpus.txt").read_text()
        prompt = text.splitlines()[0] + "\n"
        gen = ref.generate(prompt, min(64, max(1, len(text) - len(prompt))))
        report["regression_corpus"] = {
            "purpose": "hardware regression only, not language-quality evidence",
            "matches_prefix": gen == text[: len(gen)],
        }

    if len(report["checkpoints"]) >= 2:
        by_name = {c["name"]: c for c in report["checkpoints"]}
        if "primary" in by_name and "sparse" in by_name:
            p = by_name["primary"]["exported_nonzero_trits"]
            s = by_name["sparse"]["exported_nonzero_trits"]
            report["sparse_vs_primary_nonzero_delta"] = s - p

    return report


def main() -> None:
    set_seed(42)
    out_path = ROOT / "results" / "model_accuracy.json"
    report = build_accuracy_report()
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    print(f"wrote {out_path}")
    p = report["primary"]
    la = p["held_out_logit_agreement"]
    print(
        f"val bpc {p['val_bits_per_char']:.3f}  "
        f"train bpc {p['train_bits_per_char']:.3f}  "
        f"float/int {la['float_vs_int_argmax_agree']:.3f}  "
        f"float/fixed {la['float_vs_fixed_argmax_agree']:.3f}"
    )


if __name__ == "__main__":
    main()