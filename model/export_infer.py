"""Export-aware inference: frozen ``s * trit`` weights, no reload re-quantization."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import torch
import torch.nn as nn
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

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
)
from model.quant import act_quant_ste
from model.train import RMSNorm, apply_rope


class ExportedBitLinear(nn.Module):
    """Linear with exported weights; forward does not recompute abs-mean scale."""

    def __init__(self, weight: torch.Tensor):
        super().__init__()
        if weight.ndim != 2:
            raise ValueError("expected (out, in) weight")
        self.register_buffer("weight_frozen", weight.detach().float().contiguous())

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x_ste = act_quant_ste(x)
        return F.linear(x_ste, self.weight_frozen)


class ExportedTernaryLM(nn.Module):
    def __init__(self, vocab: int):
        super().__init__()
        self.embed = nn.Embedding(vocab, D_MODEL)
        self.input_norms = nn.ModuleList(RMSNorm(D_MODEL) for _ in range(N_LAYERS))
        self.attn_subs = nn.ModuleList(RMSNorm(D_MODEL) for _ in range(N_LAYERS))
        self.post_norms = nn.ModuleList(RMSNorm(D_MODEL) for _ in range(N_LAYERS))
        self.ffn_subs = nn.ModuleList(RMSNorm(INTERMEDIATE) for _ in range(N_LAYERS))
        z = lambda o, i: ExportedBitLinear(torch.zeros(o, i))
        self.q = nn.ModuleList(z(D_MODEL, D_MODEL) for _ in range(N_LAYERS))
        self.k = nn.ModuleList(z(D_MODEL, D_MODEL) for _ in range(N_LAYERS))
        self.v = nn.ModuleList(z(D_MODEL, D_MODEL) for _ in range(N_LAYERS))
        self.o = nn.ModuleList(z(D_MODEL, D_MODEL) for _ in range(N_LAYERS))
        self.gate = nn.ModuleList(z(INTERMEDIATE, D_MODEL) for _ in range(N_LAYERS))
        self.up = nn.ModuleList(z(INTERMEDIATE, D_MODEL) for _ in range(N_LAYERS))
        self.down = nn.ModuleList(z(D_MODEL, INTERMEDIATE) for _ in range(N_LAYERS))
        self.final_norm = RMSNorm(D_MODEL)

    def forward(self, tokens: torch.Tensor) -> torch.Tensor:
        x = self.embed(tokens)
        b, t, _d = x.shape
        for li in range(N_LAYERS):
            h = self.input_norms[li](x)
            q = self.q[li](h).view(b, t, N_HEADS, HEAD_DIM)
            k = self.k[li](h).view(b, t, N_HEADS, HEAD_DIM)
            v = self.v[li](h).view(b, t, N_HEADS, HEAD_DIM)
            q = apply_rope(q, ROPE_THETA)
            k = apply_rope(k, ROPE_THETA)
            scale = 1.0 / math.sqrt(HEAD_DIM)
            scores = torch.einsum("bthd,bshd->bhts", q, k) * scale
            causal = torch.triu(torch.full((t, t), float("-inf"), device=x.device), diagonal=1)
            scores = scores + causal[None, None, :, :]
            prob = torch.softmax(scores, dim=-1)
            attn = torch.einsum("bhts,bshd->bthd", prob, v).reshape(b, t, D_MODEL)
            attn = self.attn_subs[li](attn)
            x = x + self.o[li](attn)
            h = self.post_norms[li](x)
            gate = self.gate[li](h)
            up = self.up[li](h)
            act = torch.square(torch.clamp(gate, min=0.0)) * up
            act = self.ffn_subs[li](act)
            x = x + self.down[li](act)
        x = self.final_norm(x)
        return F.linear(x, self.embed.weight)


def load_ternary_lm_exported(path: str | Path) -> ExportedTernaryLM:
    from safetensors.torch import load_file

    root = Path(path)
    vocab = json.loads((root / "vocab.json").read_text())
    itos = vocab["itos"]
    model = ExportedTernaryLM(len(itos))
    tensors = load_file(str(root / "model.safetensors"))
    model.embed.weight.data = tensors["model.embed_tokens.weight"]
    model.final_norm.weight.data = tensors["model.norm.weight"]
    proj_map = {
        "q": model.q,
        "k": model.k,
        "v": model.v,
        "o": model.o,
        "gate": model.gate,
        "up": model.up,
        "down": model.down,
    }
    norm_keys = ("input_norms", "attn_subs", "post_norms", "ffn_subs")
    for block_index in range(N_LAYERS):
        getattr(model, norm_keys[0])[block_index].weight.data = tensors[
            f"model.layers.{block_index}.input_layernorm.weight"
        ]
        getattr(model, norm_keys[1])[block_index].weight.data = tensors[
            f"model.layers.{block_index}.self_attn.attn_sub_norm.weight"
        ]
        getattr(model, norm_keys[2])[block_index].weight.data = tensors[
            f"model.layers.{block_index}.post_attention_layernorm.weight"
        ]
        getattr(model, norm_keys[3])[block_index].weight.data = tensors[
            f"model.layers.{block_index}.mlp.ffn_sub_norm.weight"
        ]
        for suffix, module_path, _n_in, _n_out in PROJECTIONS:
            w = tensors[hf_weight_key(block_index, module_path)]
            proj_map[suffix][block_index].weight_frozen.copy_(w)
    return model


def load_ternary_lm_latent(path: str | Path):
    """Training continuation: latent weights in ``BitLinear`` (re-quantizes each forward)."""
    from model.train import TernaryLM
    from safetensors.torch import load_file

    root = Path(path)
    vocab = json.loads((root / "vocab.json").read_text())
    itos = vocab["itos"]
    model = TernaryLM(len(itos))
    tensors = load_file(str(root / "model.safetensors"))
    model.embed.weight.data = tensors["model.embed_tokens.weight"]
    model.final_norm.weight.data = tensors["model.norm.weight"]
    for block_index, block in enumerate(model.blocks):
        block.input_norm.weight.data = tensors[f"model.layers.{block_index}.input_layernorm.weight"]
        block.attn_sub.weight.data = tensors[
            f"model.layers.{block_index}.self_attn.attn_sub_norm.weight"
        ]
        block.post_norm.weight.data = tensors[
            f"model.layers.{block_index}.post_attention_layernorm.weight"
        ]
        block.ffn_sub.weight.data = tensors[f"model.layers.{block_index}.mlp.ffn_sub_norm.weight"]
        for suffix, module_path, _n_in, _n_out in PROJECTIONS:
            block.proj[suffix].weight.data = tensors[hf_weight_key(block_index, module_path)]
    return model