"""Train the tiny ternary character model and export an Ankhdjet checkpoint.

Weights are stored as float32 values exactly in ``{-s, 0, +s}`` under the
llama module names Ankhdjet's frontend loads. The lm_head is tied to the
embedding table and is not written: the compile path skips it, and the
reference model uses the embedding for logits.

The training forward is the BitNet b1.58 straight-through estimator
(absmean weight quant, per-token absmax activation quant, squared ReLU).
Inference numbers come from ``model.reference``, which uses the integer
grid arithmetic on the exported signs.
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

from model.quant import act_quant_ste
from model.arch import (
    D_MODEL,
    HEAD_DIM,
    INTERMEDIATE,
    N_HEADS,
    N_LAYERS,
    PROJECTIONS,
    RMS_EPS,
    ROPE_THETA,
    hf_weight_key,
    ir_name,
    ternary_weight_count,
)

from model.checkpoint_pin import DEFAULT_TRAIN_EXPORT_DIR, resolve_training_out_dir

CORPUS_PATH = Path(__file__).resolve().parent / "corpus.txt"
DEFAULT_OUT = DEFAULT_TRAIN_EXPORT_DIR


def set_seed(seed: int) -> None:
    np.random.seed(seed)
    torch.manual_seed(seed)


class BitLinear(nn.Module):
    def __init__(self, n_in: int, n_out: int):
        super().__init__()
        self.weight = nn.Parameter(torch.empty(n_out, n_in))
        nn.init.normal_(self.weight, std=0.02)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        weight = self.weight
        scale = weight.abs().mean().clamp(min=1e-8)
        q = torch.round(weight / scale).clamp(-1, 1) * scale
        weight_ste = weight + (q - weight).detach()
        return F.linear(act_quant_ste(x), weight_ste)

    @torch.no_grad()
    def export_weight(self) -> torch.Tensor:
        weight = self.weight.detach()
        scale = weight.abs().mean().clamp(min=1e-8)
        q = torch.round(weight / scale).clamp(-1, 1)
        return (q * scale).to(torch.float32)


class RMSNorm(nn.Module):
    def __init__(self, size: int, eps: float = RMS_EPS):
        super().__init__()
        self.weight = nn.Parameter(torch.ones(size))
        self.eps = eps

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        ms = x.float().pow(2).mean(dim=-1, keepdim=True)
        return x.float() * torch.rsqrt(ms + self.eps) * self.weight


def _rotate_half(x: torch.Tensor) -> torch.Tensor:
    half = x.shape[-1] // 2
    return torch.cat((-x[..., half:], x[..., :half]), dim=-1)


def apply_rope(x: torch.Tensor, theta: float) -> torch.Tensor:
    """``x`` is (B, T, H, D)."""
    b, t, _h, d = x.shape
    pos = torch.arange(t, device=x.device, dtype=torch.float32)
    inv = 1.0 / (theta ** (torch.arange(0, d, 2, device=x.device, dtype=torch.float32) / d))
    ang = pos[:, None] * inv[None, :]
    cos = torch.cat([ang.cos(), ang.cos()], dim=-1)[None, :, None, :]
    sin = torch.cat([ang.sin(), ang.sin()], dim=-1)[None, :, None, :]
    return x * cos + _rotate_half(x) * sin


class Block(nn.Module):
    def __init__(self):
        super().__init__()
        self.input_norm = RMSNorm(D_MODEL)
        self.q = BitLinear(D_MODEL, D_MODEL)
        self.k = BitLinear(D_MODEL, D_MODEL)
        self.v = BitLinear(D_MODEL, D_MODEL)
        self.attn_sub = RMSNorm(D_MODEL)
        self.o = BitLinear(D_MODEL, D_MODEL)
        self.post_norm = RMSNorm(D_MODEL)
        self.gate = BitLinear(D_MODEL, INTERMEDIATE)
        self.up = BitLinear(D_MODEL, INTERMEDIATE)
        self.ffn_sub = RMSNorm(INTERMEDIATE)
        self.down = BitLinear(INTERMEDIATE, D_MODEL)
        self.proj = {
            "q": self.q,
            "k": self.k,
            "v": self.v,
            "o": self.o,
            "gate": self.gate,
            "up": self.up,
            "down": self.down,
        }

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        b, t, _d = x.shape
        h = self.input_norm(x)
        q = self.q(h).view(b, t, N_HEADS, HEAD_DIM)
        k = self.k(h).view(b, t, N_HEADS, HEAD_DIM)
        v = self.v(h).view(b, t, N_HEADS, HEAD_DIM)
        q = apply_rope(q, ROPE_THETA)
        k = apply_rope(k, ROPE_THETA)
        scale = 1.0 / math.sqrt(HEAD_DIM)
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


class TernaryLM(nn.Module):
    def __init__(self, vocab: int):
        super().__init__()
        self.embed = nn.Embedding(vocab, D_MODEL)
        self.blocks = nn.ModuleList(Block() for _ in range(N_LAYERS))
        self.final_norm = RMSNorm(D_MODEL)
        nn.init.normal_(self.embed.weight, std=0.02)

    def forward(self, tokens: torch.Tensor) -> torch.Tensor:
        x = self.embed(tokens)
        for block in self.blocks:
            x = block(x)
        x = self.final_norm(x)
        return F.linear(x, self.embed.weight)

    @torch.no_grad()
    def sample(self, ids: list[int], n_new: int, itos: str) -> str:
        self.eval()
        cur = list(ids)
        for _ in range(n_new):
            window = cur[-96:]
            logits = self.forward(torch.tensor([window], dtype=torch.long))[0, -1]
            cur.append(int(torch.argmax(logits).item()))
        return "".join(itos[i] for i in cur)


def load_corpus() -> str:
    text = CORPUS_PATH.read_text()
    if not text.endswith("\n"):
        text += "\n"
    return text


def export_checkpoint(model: TernaryLM, itos: str, out: Path, meta: dict) -> None:
    from safetensors.torch import save_file

    tensors = {
        "model.embed_tokens.weight": model.embed.weight.detach().float().contiguous(),
        "model.norm.weight": model.final_norm.weight.detach().float().contiguous(),
    }
    nonzero = 0
    total = 0
    for block_index, block in enumerate(model.blocks):
        tensors[f"model.layers.{block_index}.input_layernorm.weight"] = (
            block.input_norm.weight.detach().float().contiguous()
        )
        tensors[f"model.layers.{block_index}.self_attn.attn_sub_norm.weight"] = (
            block.attn_sub.weight.detach().float().contiguous()
        )
        tensors[f"model.layers.{block_index}.post_attention_layernorm.weight"] = (
            block.post_norm.weight.detach().float().contiguous()
        )
        tensors[f"model.layers.{block_index}.mlp.ffn_sub_norm.weight"] = (
            block.ffn_sub.weight.detach().float().contiguous()
        )
        for suffix, module_path, _n_in, _n_out in PROJECTIONS:
            stored = block.proj[suffix].export_weight().contiguous()
            values = torch.unique(stored)
            if values.numel() > 3:
                raise RuntimeError(f"{ir_name(block_index, suffix)} exported {values.numel()} levels")
            tensors[hf_weight_key(block_index, module_path)] = stored
            signs = torch.sign(stored)
            nonzero += int(torch.count_nonzero(signs).item())
            total += signs.numel()
    out.mkdir(parents=True, exist_ok=True)
    save_file(tensors, str(out / "model.safetensors"))
    config = {
        "model_type": "llama",
        "architectures": ["LlamaForCausalLM"],
        "hidden_size": D_MODEL,
        "num_hidden_layers": N_LAYERS,
        "num_attention_heads": N_HEADS,
        "num_key_value_heads": N_HEADS,
        "head_dim": HEAD_DIM,
        "intermediate_size": INTERMEDIATE,
        "vocab_size": len(itos),
        "max_position_embeddings": 128,
        "rms_norm_eps": RMS_EPS,
        "rope_theta": ROPE_THETA,
        "tie_word_embeddings": True,
        "hidden_act": "relu2",
        "torch_dtype": "float32",
    }
    (out / "config.json").write_text(json.dumps(config, indent=2) + "\n")
    (out / "vocab.json").write_text(json.dumps({"itos": itos}) + "\n")
    meta = dict(meta)
    meta["ternary_weights"] = total
    meta["ternary_nonzero"] = nonzero
    meta["expected_ternary_weights"] = ternary_weight_count()
    if total != ternary_weight_count():
        raise RuntimeError(f"exported {total} ternary weights, expected {ternary_weight_count()}")
    meta = dict(meta)
    if "export_parity" not in meta:
        meta["export_parity"] = {"note": "run export_parity() after write"}
    (out / "train_meta.json").write_text(json.dumps(meta, indent=2) + "\n")


def export_parity(model: TernaryLM, ckpt_dir: Path, ids: list[int]) -> dict:
    """Compare live QAT and export-frozen forwards to the integer reference."""
    from model.export_infer import load_ternary_lm_exported
    from model.reference import TinyModel

    ref = TinyModel.from_checkpoint(ckpt_dir)
    model.eval()
    with torch.no_grad():
        qat = model(torch.tensor([ids], dtype=torch.long))[0].numpy()
        exported = load_ternary_lm_exported(ckpt_dir)(torch.tensor([ids], dtype=torch.long))[0].numpy()
    il = ref.forward(ids)
    return {
        "tokens": len(ids),
        "live_qat_max_abs_logit": float(np.max(np.abs(qat - il))),
        "live_qat_argmax_agree": float(np.mean(np.argmax(qat, axis=-1) == np.argmax(il, axis=-1))),
        "exported_torch_max_abs_logit": float(np.max(np.abs(exported - il))),
        "exported_torch_argmax_agree": float(
            np.mean(np.argmax(exported, axis=-1) == np.argmax(il, axis=-1))
        ),
        "max_abs_logit": float(np.max(np.abs(qat - il))),
        "argmax_agree": float(np.mean(np.argmax(qat, axis=-1) == np.argmax(il, axis=-1))),
    }


def load_ternary_lm_from_checkpoint(path: str | Path):
    """Export-frozen weights (no reload re-quantization). See ``load_ternary_lm_latent``."""
    from model.export_infer import load_ternary_lm_exported

    return load_ternary_lm_exported(path)


def load_ternary_lm_latent(path: str | Path) -> TernaryLM:
    from model.export_infer import load_ternary_lm_latent as _load

    return _load(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--steps", type=int, default=800)
    parser.add_argument("--batch", type=int, default=4)
    parser.add_argument("--seq", type=int, default=0,
                        help="window length; 0 trains the whole corpus from position 0")
    parser.add_argument("--lr", type=float, default=3e-3)
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--until-loss", type=float, default=0.005)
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
    args = parser.parse_args()
    args.out = resolve_training_out_dir(args.out, overwrite_pinned=args.overwrite_pinned)

    set_seed(args.seed)
    torch.set_num_threads(4)
    text = load_corpus()
    itos = "".join(sorted(set(text)))
    stoi = {c: i for i, c in enumerate(itos)}
    story = np.asarray([stoi[c] for c in text], dtype=np.int64)
    if args.seq and args.seq < len(story) - 1:
        story = story[: args.seq + 1]
    model = TernaryLM(len(itos))
    opt = torch.optim.AdamW(model.parameters(), lr=args.lr, weight_decay=0.0)
    losses = []
    t0 = time.time()
    step = 0
    model.train()
    window = torch.from_numpy(story.astype(np.int64)).unsqueeze(0).repeat(args.batch, 1)
    while step < args.steps:
        step += 1
        frac = step / args.steps
        lr = args.lr * 0.5 * (1.0 + math.cos(math.pi * frac))
        for group in opt.param_groups:
            group["lr"] = max(lr, args.lr * 0.05)
        logits = model(window[:, :-1])
        loss = F.cross_entropy(
            logits.reshape(-1, logits.shape[-1]),
            window[:, 1:].reshape(-1),
        )
        opt.zero_grad(set_to_none=True)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step()
        losses.append(float(loss.item()))
        if step == 1 or step % 25 == 0 or step == args.steps:
            dt = time.time() - t0
            print(f"step {step:4d}  loss {losses[-1]:.4f}  {dt:.1f}s", flush=True)
        if step >= 50 and step % 50 == 0 and losses[-1] <= args.until_loss:
            print(f"loss {losses[-1]:.4f} reached target {args.until_loss}", flush=True)
            break

    meta = {
        "steps": step,
        "final_loss": losses[-1],
        "best_loss": min(losses),
        "seconds": round(time.time() - t0, 2),
        "vocab_size": len(itos),
        "corpus_chars": len(text),
        "seed": args.seed,
        "seq": args.seq,
        "batch": args.batch,
        "lr": args.lr,
    }
    export_checkpoint(model, itos, args.out, meta)
    sample_ids = [stoi[c] for c in text[:96]]
    parity = export_parity(model, args.out, sample_ids)
    meta["export_parity"] = parity
    (args.out / "train_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    print(f"wrote {args.out}  loss {meta['final_loss']:.4f}  ternary {ternary_weight_count()}", flush=True)

    from model.reference import TinyModel

    ref = TinyModel.from_checkpoint(args.out)
    prompt = text[:48]
    n_new = min(len(text) - len(prompt), 240)
    generated = ref.generate(prompt, n_new)
    (args.out / "reference_sample.txt").write_text(generated)
    print("reference sample:", generated.replace("\n", " / "), flush=True)
    goal = text[: len(generated)]
    print("matches corpus prefix:", generated == goal, flush=True)

    model.eval()
    with torch.no_grad():
        ids = torch.tensor([ref.encode(text[:96])], dtype=torch.long)
        float_logits = model(ids)[0].numpy()
    ref_logits = ref.forward(ref.encode(text[:96]))
    delta = np.max(np.abs(float_logits - ref_logits))
    agree = float(np.mean(np.argmax(float_logits, axis=-1) == np.argmax(ref_logits, axis=-1)))
    print(f"float vs integer reference: max abs logit {delta:.4e}, argmax agree {agree:.3f}", flush=True)


if __name__ == "__main__":
    main()
