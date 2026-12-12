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

from fpga.fixed import ONE, FixedModel
from model.arch import ternary_weight_count
from model.checkpoint_hash import checkpoint_manifest
from model.dataset_tinystories import load_official_validation_corpus, load_tinystories, sample_windows
from model.export_infer import load_ternary_lm_exported
from model.reference import TinyModel
from model.train import TernaryLM, set_seed
from model.val_windows import load_manifest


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


def eval_ce_fixed_tokens(model: torch.nn.Module, token_ids: list[int]) -> float:
    if len(token_ids) < 2:
        raise ValueError("need at least two tokens")
    model.eval()
    with torch.no_grad():
        x = torch.tensor([token_ids], dtype=torch.long)
        logits = model(x[:, :-1])
        loss = F.cross_entropy(
            logits.reshape(-1, logits.shape[-1]),
            x[:, 1:].reshape(-1),
        )
    return float(loss.item())


def eval_ce_integer(ref: TinyModel, token_ids: list[int]) -> float:
    logits = ref.forward_parallel(token_ids)
    targets = np.asarray(token_ids[1:], dtype=np.int64)
    rows = logits[:-1].astype(np.float64)
    rows = rows - np.max(rows, axis=-1, keepdims=True)
    prob = np.exp(rows)
    prob /= np.sum(prob, axis=-1, keepdims=True)
    nll = -np.log(prob[np.arange(len(targets)), targets] + 1e-30)
    return float(np.mean(nll))


def eval_ce_q16(fixed: FixedModel, text: str) -> float:
    _, logits_q = fixed.run(text, 0)
    ids = fixed.model.encode(text)
    targets = ids[1:]
    losses: list[float] = []
    for t, row_q in zip(targets, logits_q[:-1]):
        row = np.asarray(row_q, dtype=np.float64) / ONE
        row = row - np.max(row)
        prob = np.exp(row)
        prob /= prob.sum()
        losses.append(-math.log(prob[t] + 1e-30))
    return float(np.mean(losses))


@torch.no_grad()
def teacher_forced_prefix(model: torch.nn.Module, ids: list[int]) -> np.ndarray:
    model.eval()
    return model(torch.tensor([ids], dtype=torch.long))[0].numpy()


def logit_agreement(
    float_logits: np.ndarray,
    int_logits: np.ndarray,
    fixed_logits_real: np.ndarray,
) -> dict:
    fi = float_logits.astype(np.float64)
    ii = int_logits.astype(np.float64)
    fx = fixed_logits_real.astype(np.float64)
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
    ter: torch.nn.Module,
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
    fixed_logits_q = np.stack(
        [np.asarray(row, dtype=np.float64) for row in fixed.run(text, 0)[1]],
        axis=0,
    )
    fixed_logits_real = fixed_logits_q / ONE
    return logit_agreement(float_logits, int_logits, fixed_logits_real)


def paired_window_metrics(ckpt_dir: Path) -> dict:
    manifest = load_manifest()
    ref = TinyModel.from_checkpoint(ckpt_dir)
    fixed = FixedModel(ref)
    exported = load_ternary_lm_exported(ckpt_dir)
    from model.train import load_ternary_lm_latent

    latent = load_ternary_lm_latent(ckpt_dir)
    rows: list[dict] = []
    for win in manifest["windows"]:
        ids = win["token_ids"]
        text = ref.decode(ids)
        int_argmax = np.argmax(ref.forward_parallel(ids), -1)[:-1]
        row = {
            "name": win["name"],
            "length": len(ids),
            "qat_bpc": ce_to_bpc(eval_ce_fixed_tokens(latent, ids)),
            "exported_torch_bpc": ce_to_bpc(eval_ce_fixed_tokens(exported, ids)),
            "integer_bpc": ce_to_bpc(eval_ce_integer(ref, ids)),
            "q16_bpc": ce_to_bpc(eval_ce_q16(fixed, text)),
            "qat_vs_integer_top1": float(
                np.mean(np.argmax(teacher_forced_prefix(latent, ids), -1)[:-1] == int_argmax)
            ),
            "exported_vs_integer_top1": float(
                np.mean(np.argmax(teacher_forced_prefix(exported, ids), -1)[:-1] == int_argmax)
            ),
            "q16_vs_integer_top1": float(
                np.mean(
                    np.argmax(np.asarray(fixed.run(text, 0)[1], dtype=np.float64) / ONE, -1)[:-1]
                    == int_argmax
                )
            ),
        }
        rows.append(row)
    summary = {
        "windows": len(rows),
        "held_out_bpc_min_integer": min(r["integer_bpc"] for r in rows),
        "held_out_bpc_max_integer": max(r["integer_bpc"] for r in rows),
        "exported_vs_integer_top1_min": min(r["exported_vs_integer_top1"] for r in rows),
        "qat_vs_integer_top1_min": min(r["qat_vs_integer_top1"] for r in rows),
        "max_bpc_spread_exported_minus_integer": max(
            abs(r["exported_torch_bpc"] - r["integer_bpc"]) for r in rows
        ),
    }
    man_sha = manifest.get("manifest_sha256")
    if not man_sha:
        man_sha = (
            __import__("hashlib")
            .sha256(json.dumps(manifest, sort_keys=True).encode())
            .hexdigest()
        )
    return {
        "manifest_sha256": man_sha,
        "split_mode": manifest.get("split_mode", "unknown"),
        "held_out_claim_valid": manifest.get("held_out_claim_valid", False),
        "dataset_revision": manifest.get("dataset_revision"),
        "checkpoint": checkpoint_manifest(ckpt_dir),
        "summary": summary,
        "windows": rows,
    }


def official_validation_mass_eval(
    ckpt_dir: Path,
    val_ids: list[int],
    *,
    seq_len: int = 127,
    min_predictions: int = 100_000,
    batch: int = 32,
    seed: int = 42,
) -> dict:
    """Measured software metrics on random windows from the official validation stream."""
    ref = TinyModel.from_checkpoint(ckpt_dir)
    exported = load_ternary_lm_exported(ckpt_dir)
    from model.train import load_ternary_lm_latent

    latent = load_ternary_lm_latent(ckpt_dir)
    rng = np.random.default_rng(seed)

    n_pred = 0
    int_losses: list[float] = []
    exp_losses: list[float] = []
    qat_losses: list[float] = []
    exp_top1: list[float] = []

    int_batches = 0
    torch_batches = max(1, (min_predictions + batch * seq_len - 1) // (batch * seq_len))
    # Integer reference is CPU-heavy; run it on the same windows but for the full 100k target.
    max_int_batches = torch_batches
    while n_pred < min_predictions:
        window = sample_windows(val_ids, batch, seq_len, rng)
        with torch.no_grad():
            exp_logits = exported(window[:, :-1])
            qat_logits = latent(window[:, :-1])
            targets = window[:, 1:].reshape(-1)
            exp_losses.append(
                float(
                    F.cross_entropy(
                        exp_logits.reshape(-1, exp_logits.shape[-1]),
                        targets,
                    ).item()
                )
            )
            qat_losses.append(
                float(
                    F.cross_entropy(
                        qat_logits.reshape(-1, qat_logits.shape[-1]),
                        targets,
                    ).item()
                )
            )
            exp_argmax = torch.argmax(exp_logits, dim=-1).cpu().numpy()

        if int_batches < max_int_batches:
            for row_idx in range(batch):
                ids = window[row_idx].tolist()
                int_losses.append(eval_ce_integer(ref, ids))
                int_logits = ref.forward_parallel(ids)[:-1]
                int_argmax = np.argmax(int_logits, -1)
                exp_top1.append(float(np.mean(exp_argmax[row_idx] == int_argmax)))
            int_batches += 1
        n_pred += batch * seq_len

    def _mean(xs: list[float]) -> float:
        return float(np.mean(xs)) if xs else float("nan")

    return {
        "evidence": "measured_software",
        "sampling": f"uniform_random_windows batch={batch} seed={seed}",
        "seq_len": seq_len,
        "min_predictions_target": min_predictions,
        "next_character_predictions": n_pred,
        "next_character_predictions_integer": int_batches * batch * seq_len,
        "batch_iterations": len(exp_losses),
        "integer_batch_iterations": int_batches,
        "integer_bpc": ce_to_bpc(_mean(int_losses)),
        "exported_torch_bpc": ce_to_bpc(_mean(exp_losses)),
        "qat_bpc": ce_to_bpc(_mean(qat_losses)),
        "exported_vs_integer_top1_mean": _mean(exp_top1),
        "q16_note": (
            "Q16.16 BPC and top-1 on identical fixed tokens are in paired_validation_windows "
            "(measured_software)."
        ),
        "per_window_integer_bpc_std": float(np.std([ce_to_bpc(x) for x in int_losses]))
        if int_losses
        else float("nan"),
    }


def legacy_overlap_note() -> dict:
    """Document why the committed training-run val CE is not a held-out claim."""
    return {
        "split_mode": "legacy_train_stream_tail",
        "held_out_claim_valid": False,
        "note": (
            "Primary checkpoint train_meta records corpus_chars=6_000_000 from the HF train "
            "stream only. Validation CE in training_curves.json used a tail of that same "
            "stream (val_fraction=0.02), not the official HF validation split."
        ),
        "paired_windows_legacy_manifest": "model/val_windows_manifest_legacy.json",
        "overlap_risk": (
            "Legacy paired windows were drawn from ~500k train-stream chars; their offsets "
            "lie inside the historical 6M training prefix (Astra P0-8)."
        ),
        "evidence": "documented_reconstruction",
    }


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
    out.update(checkpoint_manifest(ckpt_dir))
    return out


def _checkpoint_vocab(primary: Path) -> str | None:
    vpath = primary / "vocab.json"
    if vpath.is_file():
        return json.loads(vpath.read_text())["itos"]
    return None


def build_accuracy_report(*, seed: int = 42, run_mass_eval: bool = True) -> dict:
    primary = ROOT / "model" / "checkpoint"
    vocab = _checkpoint_vocab(primary)
    if vocab is None:
        raise RuntimeError("primary checkpoint vocab required for official validation eval")
    val_ids, val_prov = load_official_validation_corpus(
        val_char_budget=400_000,
        vocab_itos=vocab,
    )
    curves_path = ROOT / "results" / "training_curves.json"

    ter = load_ternary_lm_exported(primary)
    if curves_path.is_file():
        curves = json.loads(curves_path.read_text())
        ce_val_legacy = curves["ternary"]["final_val_loss"]
        ce_train = curves["ternary"]["train_loss"][-1]
        ce_fp_val = curves["fp"]["final_val_loss"]
    else:
        rng = np.random.default_rng(seed)
        ce_val_legacy = eval_ce(ter, val_ids, batch=16, seq_len=127, rng=rng)
        ce_train = eval_ce(ter, val_ids[: min(len(val_ids), 500_000)], batch=16, seq_len=127, rng=rng)
        ce_fp_val = None

    paired = paired_window_metrics(primary)
    if run_mass_eval:
        mass = official_validation_mass_eval(
            primary,
            val_ids,
            seq_len=127,
            min_predictions=100_000,
        )
    else:
        existing = ROOT / "results" / "model_accuracy.json"
        if existing.is_file():
            mass = json.loads(existing.read_text())["primary"]["official_validation_mass_eval"]
        else:
            mass = {"evidence": "unverified", "next_character_predictions": 0}

    diagnostic_path = ROOT / "results" / "export_diagnostic.json"
    diagnostic = {}
    if diagnostic_path.is_file():
        diagnostic = json.loads(diagnostic_path.read_text())

    report: dict = {
        "dataset": "TinyStories character, vocab 32",
        "dataset_revision": val_prov.get("dataset_revision"),
        "seed": seed,
        "ternary_weights": ternary_weight_count(),
        "data_provenance": {
            "official_validation": val_prov,
            "training_run_validation": legacy_overlap_note(),
        },
        "primary": {
            "checkpoint": "model/checkpoint",
            "train_cross_entropy": ce_train,
            "train_bits_per_char": ce_to_bpc(ce_train),
            "training_run_val_cross_entropy": ce_val_legacy,
            "training_run_val_bits_per_char": ce_to_bpc(ce_val_legacy),
            "training_run_val_label": "measured_software_legacy_split_not_held_out",
            "official_validation_mass_eval": mass,
            "paired_validation_windows": paired,
            "fidelity_note": (
                "paired_validation_windows uses model/val_windows_manifest.json on the "
                "official HF validation split. training_run_val_* is from the historical "
                "train-stream tail used during training (not held-out)."
            ),
        },
        "fp_baseline": {
            "val_cross_entropy": ce_fp_val,
            "val_bits_per_char": ce_to_bpc(ce_fp_val) if ce_fp_val is not None else None,
        },
        "checkpoints": [],
    }
    if diagnostic:
        report["export_diagnostic_summary"] = {
            "live_qat_vs_integer_argmax": diagnostic.get("live_qat_vs_integer", {}).get(
                "argmax_agree"
            ),
            "exported_torch_vs_integer_argmax": diagnostic.get("exported_torch_vs_integer", {}).get(
                "argmax_agree"
            ),
            "first_divergent_stage": diagnostic.get("last_token_stage_divergence_qat_vs_ref"),
        }
    if curves_path.is_file():
        curves = json.loads(curves_path.read_text())
        report["ternary_minus_fp_val_loss"] = (
            curves["ternary"]["final_val_loss"] - curves["fp"]["final_val_loss"]
        )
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
    from model.export_diagnostic import build_export_diagnostic
    from model.block0_stripe import run_stripe_check

    ROOT.joinpath("results").mkdir(exist_ok=True)
    (ROOT / "results" / "block0_stripe_check.json").write_text(
        json.dumps(run_stripe_check(), indent=2) + "\n"
    )
    (ROOT / "results" / "export_diagnostic.json").write_text(
        json.dumps(build_export_diagnostic(), indent=2) + "\n"
    )
    out_path = ROOT / "results" / "model_accuracy.json"
    report = build_accuracy_report(run_mass_eval=True)
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    print(f"wrote {out_path}")
    p = report["primary"]
    mass = p["official_validation_mass_eval"]
    rv = p["training_run_val_bits_per_char"]
    print(
        f"official mass integer bpc {mass['integer_bpc']:.3f}  "
        f"({mass['next_character_predictions']} preds)  "
        f"legacy training-run val bpc {rv:.3f}"
    )


if __name__ == "__main__":
    main()