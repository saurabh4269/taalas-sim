"""Train the hardware-shaped model on TinyStories with validation metrics.

Runs BitNet b1.58 QAT (ternary) and a full-precision baseline of the same
shape. Exports the ternary checkpoint to ``model/checkpoint`` for compile.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

from model.arch import D_MODEL, N_LAYERS, ternary_weight_count
from model.dataset_tinystories import VOCAB_SIZE, load_tinystories, sample_windows
from model.checkpoint_pin import DEFAULT_TRAIN_EXPORT_DIR, resolve_training_out_dir
from model.train import (
    BitLinear,
    Block,
    RMSNorm,
    TernaryLM,
    export_checkpoint,
    set_seed,
)

DEFAULT_OUT = DEFAULT_TRAIN_EXPORT_DIR
CURVES_PATH = ROOT / "results" / "training_curves.json"
ACCURACY_PATH = ROOT / "results" / "model_accuracy.json"


class FPLinear(nn.Module):
    def __init__(self, n_in: int, n_out: int):
        super().__init__()
        self.weight = nn.Parameter(torch.empty(n_out, n_in))
        nn.init.normal_(self.weight, std=0.02)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return F.linear(x, self.weight)


class FPBlock(nn.Module):
    def __init__(self):
        super().__init__()
        from model.arch import INTERMEDIATE, N_HEADS

        self.input_norm = RMSNorm(D_MODEL)
        self.q = FPLinear(D_MODEL, D_MODEL)
        self.k = FPLinear(D_MODEL, D_MODEL)
        self.v = FPLinear(D_MODEL, D_MODEL)
        self.attn_sub = RMSNorm(D_MODEL)
        self.o = FPLinear(D_MODEL, D_MODEL)
        self.post_norm = RMSNorm(D_MODEL)
        self.gate = FPLinear(D_MODEL, INTERMEDIATE)
        self.up = FPLinear(D_MODEL, INTERMEDIATE)
        self.ffn_sub = RMSNorm(INTERMEDIATE)
        self.down = FPLinear(INTERMEDIATE, D_MODEL)
        self.n_heads = N_HEADS
        self.head_dim = D_MODEL // N_HEADS
        from model.arch import ROPE_THETA

        self._rope_theta = ROPE_THETA

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        from model.train import apply_rope

        import math as pymath

        b, t, _d = x.shape
        h = self.input_norm(x)
        q = self.q(h).view(b, t, self.n_heads, self.head_dim)
        k = self.k(h).view(b, t, self.n_heads, self.head_dim)
        v = self.v(h).view(b, t, self.n_heads, self.head_dim)
        q = apply_rope(q, self._rope_theta)
        k = apply_rope(k, self._rope_theta)
        scale = 1.0 / pymath.sqrt(self.head_dim)
        scores = torch.einsum("bthd,bshd->bhts", q, k) * scale
        causal = torch.triu(torch.full((t, t), float("-inf"), device=x.device), diagonal=1)
        scores = scores + causal[None, None, :, :]
        prob = torch.softmax(scores, dim=-1)
        attn = torch.einsum("bhts,bshd->bthd", prob, v).reshape(b, t, D_MODEL)
        attn = self.attn_sub(attn)
        x = x + self.o(attn)
        h = self.post_norm(x)
        gate = self.gate(h)
        up = self.up(h)
        act = torch.square(torch.clamp(gate, min=0.0)) * up
        act = self.ffn_sub(act)
        x = x + self.down(act)
        return x


class FPLM(nn.Module):
    def __init__(self, vocab: int):
        super().__init__()
        self.embed = nn.Embedding(vocab, D_MODEL)
        self.blocks = nn.ModuleList(FPBlock() for _ in range(N_LAYERS))
        self.final_norm = RMSNorm(D_MODEL)
        nn.init.normal_(self.embed.weight, std=0.02)

    def forward(self, tokens: torch.Tensor) -> torch.Tensor:
        x = self.embed(tokens)
        for block in self.blocks:
            x = block(x)
        x = self.final_norm(x)
        return F.linear(x, self.embed.weight)


def eval_split(model: nn.Module, ids: list[int], batch: int, seq_len: int, rng) -> tuple[float, float]:
    model.eval()
    losses: list[float] = []
    with torch.no_grad():
        for _ in range(max(1, 32 // batch)):
            window = sample_windows(ids, batch, seq_len, rng)
            logits = model(window[:, :-1])
            loss = F.cross_entropy(
                logits.reshape(-1, logits.shape[-1]),
                window[:, 1:].reshape(-1),
            )
            losses.append(float(loss.item()))
    mean_loss = float(np.mean(losses))
    ppl = math.exp(min(mean_loss, 20.0))
    return mean_loss, ppl


def train_loop(
    name: str,
    model: nn.Module,
    train_ids: list[int],
    val_ids: list[int],
    *,
    steps: int,
    batch: int,
    seq_len: int,
    lr: float,
    eval_every: int,
    seed: int,
    l1_penalty: float = 0.0,
) -> dict:
    rng = np.random.default_rng(seed)
    opt = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=0.01)
    train_losses: list[float] = []
    val_points: list[dict] = []
    t0 = time.time()
    model.train()
    for step in range(1, steps + 1):
        frac = step / steps
        cur_lr = lr * 0.5 * (1.0 + math.cos(math.pi * frac))
        for group in opt.param_groups:
            group["lr"] = max(cur_lr, lr * 0.05)
        window = sample_windows(train_ids, batch, seq_len, rng)
        logits = model(window[:, :-1])
        loss = F.cross_entropy(
            logits.reshape(-1, logits.shape[-1]),
            window[:, 1:].reshape(-1),
        )
        if l1_penalty > 0.0:
            l1 = sum(p.abs().sum() for p in model.parameters() if p.ndim >= 2)
            loss = loss + l1_penalty * l1
        opt.zero_grad(set_to_none=True)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step()
        train_losses.append(float(loss.item()))
        if step == 1 or step % eval_every == 0 or step == steps:
            vloss, ppl = eval_split(model, val_ids, batch, seq_len, rng)
            val_points.append({"step": step, "val_loss": vloss, "perplexity": ppl})
            dt = time.time() - t0
            print(
                f"{name} step {step:5d}  train {train_losses[-1]:.4f}  "
                f"val {vloss:.4f}  ppl {ppl:.1f}  {dt:.0f}s",
                flush=True,
            )
    vloss, ppl = eval_split(model, val_ids, batch, seq_len, rng)
    return {
        "name": name,
        "steps": step,
        "train_loss": train_losses,
        "val_points": val_points,
        "final_val_loss": vloss,
        "final_perplexity": ppl,
        "seconds": round(time.time() - t0, 2),
    }


@torch.no_grad()
def greedy_sample(model: TernaryLM, itos: str, prompt: str, n_new: int) -> str:
    stoi = {c: i for i, c in enumerate(itos)}
    ids = [stoi[c] for c in prompt if c in stoi]
    if not ids:
        ids = [0]
    model.eval()
    for _ in range(n_new):
        window = ids[-127:]
        logits = model(torch.tensor([window], dtype=torch.long))[:, -1]
        ids.append(int(torch.argmax(logits).item()))
    return "".join(itos[i] for i in ids)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--steps", type=int, default=2500)
    parser.add_argument("--batch", type=int, default=32)
    parser.add_argument("--seq", type=int, default=127)
    parser.add_argument("--lr", type=float, default=3e-3)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--eval-every", type=int, default=100)
    parser.add_argument(
        "--out",
        type=Path,
        default=DEFAULT_OUT,
        help=f"checkpoint export directory (default: {DEFAULT_OUT})",
    )
    parser.add_argument(
        "--overwrite-pinned",
        action="store_true",
        help="allow exporting into model/checkpoint (mutates pinned weights)",
    )
    parser.add_argument("--train-chars", type=int, default=6_000_000)
    parser.add_argument("--val-chars", type=int, default=300_000)
    parser.add_argument("--sparse-steps", type=int, default=0, help="also train sparse ckpt (0=skip)")
    parser.add_argument("--sparse-l1", type=float, default=2e-4)
    parser.add_argument("--sparse-out", type=Path, default=ROOT / "model" / "checkpoint_sparse")
    parser.add_argument(
        "--sparse-only",
        action="store_true",
        help="only train/export checkpoint_sparse (primary must already exist)",
    )
    args = parser.parse_args()
    args.out = resolve_training_out_dir(args.out, overwrite_pinned=args.overwrite_pinned)

    set_seed(args.seed)
    torch.set_num_threads(8)
    corpus = load_tinystories(
        train_char_budget=args.train_chars,
        val_char_budget=args.val_chars,
        seed=args.seed,
        split_mode="official",
    )
    if len(corpus.itos) != VOCAB_SIZE:
        raise SystemExit(f"vocab {len(corpus.itos)} != hardware limit {VOCAB_SIZE}")
    print(f"vocab ({len(corpus.itos)}): {corpus.itos!r}", flush=True)
    print(
        f"train {corpus.train_chars:,} chars  val {corpus.val_chars:,} chars",
        flush=True,
    )

    if args.sparse_only:
        if args.sparse_steps <= 0:
            args.sparse_steps = args.steps
        sparse_model = TernaryLM(len(corpus.itos))
        sparse_stats = train_loop(
            "ternary_sparse",
            sparse_model,
            corpus.train_ids,
            corpus.val_ids,
            steps=args.sparse_steps,
            batch=args.batch,
            seq_len=args.seq,
            lr=args.lr,
            eval_every=args.eval_every,
            seed=args.seed + 10,
            l1_penalty=args.sparse_l1,
        )
        sparse_meta = {
            "steps": args.sparse_steps,
            "final_loss": sparse_stats["final_val_loss"],
            "sparse_l1": args.sparse_l1,
            "role": "alternate weight sparsity for mapping sensitivity",
            "dataset": "TinyStories",
            "seed": args.seed,
        }
        export_checkpoint(sparse_model, corpus.itos, args.sparse_out, sparse_meta)
        from model.metrics import build_accuracy_report

        ACCURACY_PATH.write_text(json.dumps(build_accuracy_report(seed=args.seed), indent=2) + "\n")
        print(f"sparse-only wrote {args.sparse_out}", flush=True)
        return

    fp_model = FPLM(len(corpus.itos))
    fp_stats = train_loop(
        "fp",
        fp_model,
        corpus.train_ids,
        corpus.val_ids,
        steps=args.steps,
        batch=args.batch,
        seq_len=args.seq,
        lr=args.lr,
        eval_every=args.eval_every,
        seed=args.seed + 1,
    )

    ter_model = TernaryLM(len(corpus.itos))
    ter_stats = train_loop(
        "ternary",
        ter_model,
        corpus.train_ids,
        corpus.val_ids,
        steps=args.steps,
        batch=args.batch,
        seq_len=args.seq,
        lr=args.lr,
        eval_every=args.eval_every,
        seed=args.seed + 2,
    )

    CURVES_PATH.parent.mkdir(parents=True, exist_ok=True)
    curves = {
        "seed": args.seed,
        "steps": args.steps,
        "batch": args.batch,
        "seq_len": args.seq,
        "lr": args.lr,
        "vocab": corpus.itos,
        "train_chars": corpus.train_chars,
        "val_chars": corpus.val_chars,
        "fp": fp_stats,
        "ternary": ter_stats,
    }
    CURVES_PATH.write_text(json.dumps(curves, indent=2) + "\n")

    gap = ter_stats["final_val_loss"] - fp_stats["final_val_loss"]
    samples = [
        "once upon a time",
        "the little girl",
        "he said to his friend",
    ]
    generations = []
    for prompt in samples:
        folded = "".join(c if c in corpus.itos else " " for c in prompt.lower())
        generations.append(
            {
                "prompt": folded,
                "ternary": greedy_sample(ter_model, corpus.itos, folded, 120),
            }
        )

    export_meta = {
        "steps": args.steps,
        "final_loss": ter_stats["final_val_loss"],
        "best_loss": min(p["val_loss"] for p in ter_stats["val_points"]),
        "seconds": ter_stats["seconds"],
        "vocab_size": len(corpus.itos),
        "corpus_chars": corpus.train_chars,
        "val_chars": corpus.val_chars,
        "seed": args.seed,
        "seq": args.seq,
        "batch": args.batch,
        "lr": args.lr,
        "dataset": "TinyStories",
    }
    export_checkpoint(ter_model, corpus.itos, args.out, export_meta)
    from model.train import export_parity

    sample = corpus.val_ids[: min(96, len(corpus.val_ids) - 1)]
    parity = export_parity(ter_model, args.out, sample)
    export_meta["export_parity"] = parity
    (args.out / "train_meta.json").write_text(json.dumps(export_meta, indent=2) + "\n")

    if args.sparse_steps > 0:
        sparse_model = TernaryLM(len(corpus.itos))
        sparse_stats = train_loop(
            "ternary_sparse",
            sparse_model,
            corpus.train_ids,
            corpus.val_ids,
            steps=args.sparse_steps,
            batch=args.batch,
            seq_len=args.seq,
            lr=args.lr,
            eval_every=args.eval_every,
            seed=args.seed + 10,
            l1_penalty=args.sparse_l1,
        )
        sparse_meta = dict(export_meta)
        sparse_meta.update(
            {
                "final_loss": sparse_stats["final_val_loss"],
                "sparse_l1": args.sparse_l1,
                "role": "alternate weight sparsity for mapping sensitivity",
            }
        )
        export_checkpoint(sparse_model, corpus.itos, args.sparse_out, sparse_meta)
        print(f"wrote sparse {args.sparse_out}  val {sparse_stats['final_val_loss']:.4f}", flush=True)

    from model.metrics import build_accuracy_report

    report = build_accuracy_report(seed=args.seed)
    report["generations"] = generations
    report["training"] = {
        "steps": args.steps,
        "ternary_val_perplexity": ter_stats["final_perplexity"],
        "fp_val_perplexity": fp_stats["final_perplexity"],
        "ternary_minus_fp_val_loss": gap,
    }
    ACCURACY_PATH.write_text(json.dumps(report, indent=2) + "\n")

    for prompt in samples:
        text = greedy_sample(ter_model, corpus.itos, prompt, 80)
        print("sample:", text.replace("\n", " / "), flush=True)
    print(f"wrote {args.out}  ternary val ppl {ter_stats['final_perplexity']:.2f}", flush=True)


if __name__ == "__main__":
    main()