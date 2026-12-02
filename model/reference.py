"""Integer reference for the mask-ROM grid, plus the off-fabric model around it.

Hardware contract (``rtl/grid/cirom_grid_ctrl.sv`` in Ankhdjet):

* Activations presented to the grid are unsigned ``ACT_W``-bit magnitudes.
* A discharged positive bitline adds that magnitude into a signed
  ``ACC_W``-bit accumulator. A discharged negative bitline subtracts it.
  A floating pair (weight 0) leaves the accumulator unchanged.
* With ``ACT_W=8`` and ``ACC_W=16`` the result of one pass is a signed
  16-bit integer, streamed low byte then high byte.

Signed int8 activations do not fit that port. They are split:

    q = q_pos - q_neg,   q_pos = max(q, 0),   q_neg = max(-q, 0)

and the grid is run twice. Both magnitudes are at most 127, so a column
of fan-in F accumulates at most ``F * 127``. That fits in int16 for
``F <= 258``. This model's widest projection has fan-in 256.

Norms, rotary embeddings, causal attention, and the squared-ReLU MLP
activation stay in floating point. That is the same split Ankhdjet's
``tools/twin/run_twin.py`` uses: only the ternary matmul is on the fabric.
The tied embedding table is the lm_head and is not mask-programmed.
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from model.arch import (
    ACT_MAX,
    D_MODEL,
    FANIN_LIMIT,
    HEAD_DIM,
    INTERMEDIATE,
    N_HEADS,
    N_LAYERS,
    PROJECTIONS,
    RMS_EPS,
    ROPE_THETA,
    hf_weight_key,
    ir_name,
)

_CHAR = {1: 1, -1: -1, 0: 0}


def unsigned_mvm(weights: np.ndarray, activation: np.ndarray) -> np.ndarray:
    """One grid pass. ``weights`` is (fan_in, fan_out) ternary, ``activation``
    is a 1-D unsigned vector. Returns int64 of shape (fan_out,)."""
    w = np.asarray(weights, dtype=np.int64)
    a = np.asarray(activation, dtype=np.int64)
    if w.ndim != 2 or a.ndim != 1 or w.shape[0] != a.shape[0]:
        raise ValueError(f"unsigned mvm shape {w.shape} x {a.shape}")
    if np.any(a < 0) or np.any(a > 255):
        raise ValueError("unsigned activation out of range")
    return a @ w


def signed_mvm(weights: np.ndarray, activation: np.ndarray, *, check_int16: bool = True) -> np.ndarray:
    """Signed matmul as two unsigned grid passes.

    Returns int64 (fan_out,). When ``check_int16`` is set, each pass and the
    difference must fit in signed 16-bit, which is the accumulator result
    the RTL streams.
    """
    w = np.asarray(weights)
    q = np.asarray(activation, dtype=np.int64)
    if q.ndim != 1 or w.shape[0] != q.shape[0]:
        raise ValueError(f"signed mvm shape {w.shape} x {q.shape}")
    if w.shape[0] > FANIN_LIMIT:
        raise ValueError(
            f"fan-in {w.shape[0]} exceeds {FANIN_LIMIT}; "
            f"two unsigned int8 passes overflow a 16-bit accumulator"
        )
    if np.any(q < -ACT_MAX) or np.any(q > ACT_MAX):
        raise ValueError(f"signed activation outside [{-ACT_MAX}, {ACT_MAX}]")
    pos = unsigned_mvm(w, np.clip(q, 0, None))
    neg = unsigned_mvm(w, np.clip(-q, 0, None))
    acc = pos - neg
    direct = q @ w.astype(np.int64)
    if not np.array_equal(acc, direct):
        raise AssertionError("two-pass split disagrees with the integer product")
    if check_int16:
        for name, vec in (("pos", pos), ("neg", neg), ("acc", acc)):
            if np.any(vec > 32767) or np.any(vec < -32768):
                raise AssertionError(f"{name} pass does not fit int16")
    return acc


def act_quant(x: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Per-token symmetric int8, clamped to [-127, 127].

    Scale is ``127 / absmax``. The clamp drops the single code -128 so the
    negative pass stays inside the int16 accumulator bound.
    """
    x = np.asarray(x, dtype=np.float64)
    amax = np.max(np.abs(x), axis=-1, keepdims=True)
    amax = np.maximum(amax, 1e-5)
    scale = ACT_MAX / amax
    q = np.clip(np.rint(x * scale), -ACT_MAX, ACT_MAX).astype(np.int32)
    return q, scale


def rms_norm(x: np.ndarray, weight: np.ndarray, eps: float) -> np.ndarray:
    x = np.asarray(x, dtype=np.float64)
    ms = np.mean(np.square(x), axis=-1, keepdims=True)
    y = x * np.reciprocal(np.sqrt(ms + eps))
    return y * np.asarray(weight, dtype=np.float64)


def _rotate_half(x: np.ndarray) -> np.ndarray:
    half = x.shape[-1] // 2
    return np.concatenate([-x[..., half:], x[..., :half]], axis=-1)


def apply_rope(q: np.ndarray, k: np.ndarray, pos: np.ndarray, theta: float) -> tuple[np.ndarray, np.ndarray]:
    """Llama/HF rotate-half rotary embedding. ``q`` and ``k`` are (T, H, D)."""
    head_dim = q.shape[-1]
    inv = 1.0 / (theta ** (np.arange(0, head_dim, 2, dtype=np.float64) / head_dim))
    ang = np.asarray(pos, dtype=np.float64)[:, None] * inv[None, :]
    cos = np.concatenate([np.cos(ang), np.cos(ang)], axis=-1)[:, None, :]
    sin = np.concatenate([np.sin(ang), np.sin(ang)], axis=-1)[:, None, :]
    qe = q * cos + _rotate_half(q) * sin
    ke = k * cos + _rotate_half(k) * sin
    return qe, ke


def causal_attention(q: np.ndarray, k: np.ndarray, v: np.ndarray) -> np.ndarray:
    """``q,k,v`` are (T, H, D). Returns (T, H, D)."""
    scale = 1.0 / np.sqrt(q.shape[-1])
    scores = np.einsum("thd,shd->hts", q, k) * scale
    t = q.shape[0]
    scores = scores + np.triu(np.full((t, t), -np.inf), k=1)[None, :, :]
    scores = scores - np.max(scores, axis=-1, keepdims=True)
    prob = np.exp(scores)
    prob /= np.sum(prob, axis=-1, keepdims=True)
    return np.einsum("hts,shd->thd", prob, v)


def _decode_ternary_matrix(raw: np.ndarray) -> tuple[np.ndarray, float]:
    """Match Ankhdjet's float ternary rule: values exactly in {-s, 0, +s}."""
    from ankhdjet.frontend.hf import decode_ternary

    decoded = decode_ternary(np.asarray(raw))
    if decoded is None:
        raise ValueError("stored projection is not exactly ternary")
    matrix, scale = decoded
    return np.ascontiguousarray(matrix, dtype=np.int8), float(scale)


class TinyModel:
    """The exported network. ``mvm`` is the fabric hook.

    The default multiplies in integer Python. A simulation backend replaces
    ``backend`` with a function ``(layer_name, q_int) -> acc_int`` that must
    return the same vector as ``signed_mvm``.
    """

    def __init__(
        self,
        embed: np.ndarray,
        final_norm: np.ndarray,
        block_norms: list[dict[str, np.ndarray]],
        weights: dict[str, np.ndarray],
        scales: dict[str, float],
        itos: str,
        eps: float = RMS_EPS,
        theta: float = ROPE_THETA,
    ):
        self.embed = np.asarray(embed, dtype=np.float64)
        self.final_norm = np.asarray(final_norm, dtype=np.float64)
        self.block_norms = block_norms
        self.W = weights
        self.scales = scales
        self.itos = itos
        self.stoi = {c: i for i, c in enumerate(itos)}
        self.eps = float(eps)
        self.theta = float(theta)
        self.n_layers = N_LAYERS
        self.heads = N_HEADS
        self.head_dim = HEAD_DIM
        self.d = D_MODEL
        self.backend = None
        self._cache: list[dict[str, np.ndarray]] = []
        for name, matrix in self.W.items():
            if matrix.shape[0] > FANIN_LIMIT:
                raise ValueError(f"{name} fan-in {matrix.shape[0]} exceeds {FANIN_LIMIT}")
            vals = set(np.unique(matrix).tolist())
            if not vals.issubset({-1, 0, 1}):
                raise ValueError(f"{name} is not ternary: {sorted(vals)}")

    @classmethod
    def from_checkpoint(cls, path: str | Path) -> "TinyModel":
        from safetensors import safe_open

        root = Path(path)
        cfg = json.loads((root / "config.json").read_text())
        vocab = json.loads((root / "vocab.json").read_text())
        itos = vocab["itos"]
        weights: dict[str, np.ndarray] = {}
        scales: dict[str, float] = {}
        block_norms: list[dict[str, np.ndarray]] = []
        with safe_open(root / "model.safetensors", framework="np") as handle:
            embed = np.asarray(handle.get_tensor("model.embed_tokens.weight"), dtype=np.float64)
            final_norm = np.asarray(handle.get_tensor("model.norm.weight"), dtype=np.float64)
            for block in range(N_LAYERS):
                norms = {
                    "in": handle.get_tensor(f"model.layers.{block}.input_layernorm.weight"),
                    "attn_sub": handle.get_tensor(
                        f"model.layers.{block}.self_attn.attn_sub_norm.weight"
                    ),
                    "post": handle.get_tensor(
                        f"model.layers.{block}.post_attention_layernorm.weight"
                    ),
                    "ffn_sub": handle.get_tensor(f"model.layers.{block}.mlp.ffn_sub_norm.weight"),
                }
                block_norms.append({k: np.asarray(v, dtype=np.float64) for k, v in norms.items()})
                for suffix, module_path, n_in, n_out in PROJECTIONS:
                    key = hf_weight_key(block, module_path)
                    stored = np.asarray(handle.get_tensor(key))
                    out_in, scale = _decode_ternary_matrix(stored)
                    matrix = np.ascontiguousarray(out_in.T, dtype=np.int8)
                    if matrix.shape != (n_in, n_out):
                        raise ValueError(f"{key} decoded {matrix.shape}, expected {(n_in, n_out)}")
                    name = ir_name(block, suffix)
                    weights[name] = matrix
                    scales[name] = scale
        if embed.shape != (len(itos), D_MODEL):
            raise ValueError(f"embed {embed.shape} does not match vocab {len(itos)} x {D_MODEL}")
        if cfg["hidden_size"] != D_MODEL or cfg["intermediate_size"] != INTERMEDIATE:
            raise ValueError("config.json shape does not match model.arch")
        return cls(
            embed=embed,
            final_norm=final_norm,
            block_norms=block_norms,
            weights=weights,
            scales=scales,
            itos=itos,
            eps=float(cfg.get("rms_norm_eps", RMS_EPS)),
            theta=float(cfg.get("rope_theta", ROPE_THETA)),
        )

    def encode(self, text: str) -> list[int]:
        try:
            return [self.stoi[c] for c in text]
        except KeyError as exc:
            raise ValueError(f"character {exc} is not in the vocab") from exc

    def decode(self, ids: list[int]) -> str:
        return "".join(self.itos[i] for i in ids)

    def mvm(self, name: str, activation: np.ndarray) -> np.ndarray:
        activation = np.asarray(activation, dtype=np.int64)
        if self.backend is None:
            return signed_mvm(self.W[name], activation)
        got = np.asarray(self.backend(name, activation), dtype=np.int64)
        expect = self.W[name].shape[1]
        if got.shape != (expect,):
            raise RuntimeError(f"{name}: backend returned {got.shape}, expected {(expect,)}")
        return got

    def bitlinear(self, x: np.ndarray, name: str) -> np.ndarray:
        """``x`` is (T, fan_in). Each row is one grid invocation."""
        q, scale = act_quant(x)
        acc = np.stack([self.mvm(name, q[t]) for t in range(q.shape[0])], axis=0)
        y = acc.astype(np.float64) * self.scales[name] / scale
        return y

    def reset_cache(self) -> None:
        self._cache = [
            {
                "k": np.zeros((0, self.heads, self.head_dim), dtype=np.float64),
                "v": np.zeros((0, self.heads, self.head_dim), dtype=np.float64),
            }
            for _ in range(self.n_layers)
        ]

    def _block_rows(self, block: int, x: np.ndarray, pos: np.ndarray) -> np.ndarray:
        """Parallel forward of a whole sequence. ``x`` is (T, D), ``pos`` is (T,)."""
        norms = self.block_norms[block]
        hidden = rms_norm(x, norms["in"], self.eps)
        t = x.shape[0]
        q = self.bitlinear(hidden, ir_name(block, "q")).reshape(t, self.heads, self.head_dim)
        k = self.bitlinear(hidden, ir_name(block, "k")).reshape(t, self.heads, self.head_dim)
        v = self.bitlinear(hidden, ir_name(block, "v")).reshape(t, self.heads, self.head_dim)
        q, k = apply_rope(q, k, pos, self.theta)
        attn = causal_attention(q, k, v).reshape(t, self.d)
        attn = rms_norm(attn, norms["attn_sub"], self.eps)
        x = x + self.bitlinear(attn, ir_name(block, "o"))
        hidden = rms_norm(x, norms["post"], self.eps)
        gate = self.bitlinear(hidden, ir_name(block, "gate"))
        up = self.bitlinear(hidden, ir_name(block, "up"))
        act = np.square(np.maximum(gate, 0.0)) * up
        act = rms_norm(act, norms["ffn_sub"], self.eps)
        x = x + self.bitlinear(act, ir_name(block, "down"))
        return x

    def forward_parallel(self, ids: list[int]) -> np.ndarray:
        x = self.embed[np.asarray(ids, dtype=np.int64)]
        pos = np.arange(len(ids))
        for block in range(self.n_layers):
            x = self._block_rows(block, x, pos)
        x = rms_norm(x, self.final_norm, self.eps)
        return x @ self.embed.T

    def step(self, token: int, pos: int) -> np.ndarray:
        """One cached decode step. Returns the logit vector for ``token``."""
        x = self.embed[token][None, :]
        for block in range(self.n_layers):
            x = self._block_step(block, x, pos)
        x = rms_norm(x, self.final_norm, self.eps)
        return (x @ self.embed.T)[0]

    def _block_step(self, block: int, x: np.ndarray, pos: int) -> np.ndarray:
        norms = self.block_norms[block]
        hidden = rms_norm(x, norms["in"], self.eps)
        q = self.bitlinear(hidden, ir_name(block, "q")).reshape(1, self.heads, self.head_dim)
        k = self.bitlinear(hidden, ir_name(block, "k")).reshape(1, self.heads, self.head_dim)
        v = self.bitlinear(hidden, ir_name(block, "v")).reshape(1, self.heads, self.head_dim)
        q, k = apply_rope(q, k, np.asarray([pos]), self.theta)
        cache = self._cache[block]
        cache["k"] = np.concatenate([cache["k"], k], axis=0)
        cache["v"] = np.concatenate([cache["v"], v], axis=0)
        scale = 1.0 / np.sqrt(self.head_dim)
        scores = np.einsum("thd,shd->hts", q, cache["k"]) * scale
        scores = scores - np.max(scores, axis=-1, keepdims=True)
        prob = np.exp(scores)
        prob /= np.sum(prob, axis=-1, keepdims=True)
        attn = np.einsum("hts,shd->thd", prob, cache["v"]).reshape(1, self.d)
        attn = rms_norm(attn, norms["attn_sub"], self.eps)
        x = x + self.bitlinear(attn, ir_name(block, "o"))
        hidden = rms_norm(x, norms["post"], self.eps)
        gate = self.bitlinear(hidden, ir_name(block, "gate"))
        up = self.bitlinear(hidden, ir_name(block, "up"))
        act = np.square(np.maximum(gate, 0.0)) * up
        act = rms_norm(act, norms["ffn_sub"], self.eps)
        x = x + self.bitlinear(act, ir_name(block, "down"))
        return x

    def forward(self, ids: list[int]) -> np.ndarray:
        self.reset_cache()
        rows = [self.step(int(tok), i) for i, tok in enumerate(ids)]
        return np.stack(rows, axis=0)

    def generate(self, prompt: str, n_new: int) -> str:
        ids = self.encode(prompt)
        if not ids:
            raise ValueError("empty prompt")
        self.reset_cache()
        for i, tok in enumerate(ids):
            logits = self.step(tok, i)
        for n in range(n_new):
            nxt = int(np.argmax(logits))
            ids.append(nxt)
            logits = self.step(nxt, len(ids) - 1)
        return self.decode(ids)


def random_model(seed: int = 0, vocab: str = "abcde ") -> TinyModel:
    """A deterministic ternary net for equivalence tests. Not a trained model."""
    rng = np.random.default_rng(seed)
    embed = rng.normal(size=(len(vocab), D_MODEL))
    final_norm = np.ones(D_MODEL)
    block_norms = []
    weights = {}
    scales = {}
    for block in range(N_LAYERS):
        block_norms.append(
            {
                "in": np.ones(D_MODEL),
                "attn_sub": np.ones(D_MODEL),
                "post": np.ones(D_MODEL),
                "ffn_sub": np.ones(INTERMEDIATE),
            }
        )
        for suffix, _, n_in, n_out in PROJECTIONS:
            name = ir_name(block, suffix)
            weights[name] = rng.choice(np.array([-1, 0, 1], dtype=np.int8), size=(n_in, n_out))
            scales[name] = float(rng.uniform(0.05, 0.2))
    return TinyModel(embed, final_norm, block_norms, weights, scales, vocab)
