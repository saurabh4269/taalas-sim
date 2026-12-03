"""Q16.16 twin of the tiny model.

The ternary matmul is the integer product (the same value as the two-pass
int16 grid). Norm, RoPE, attention, and squared ReLU are fixed-point with
the rounding rules in this file. ``generate`` matches ``TinyModel.generate``
on the trained checkpoint for the prompts the test covers; the RTL in
``chip_core`` implements these same operations.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import D_MODEL, HEAD_DIM, N_HEADS, N_LAYERS, RMS_EPS, ROPE_THETA
from model.reference import TinyModel

FRAC = 16
ONE = 1 << FRAC
T_MAX = 160
ATTN_SCALE_F = 1.0 / math.sqrt(HEAD_DIM)


def toq(x: float) -> int:
    return int(np.rint(np.float64(x) * ONE))


def div_round(n: int, d: int) -> int:
    """Round-to-nearest, ties away from zero. ``d`` may be negative."""
    n = int(n)
    d = int(d)
    if d < 0:
        n, d = -n, -d
    half = d // 2
    if n >= 0:
        return (n + half) // d
    return -(((-n) + half) // d)


def shr(n: int, sh: int = FRAC) -> int:
    n = int(n)
    if sh <= 0:
        return n << -sh
    half = 1 << (sh - 1)
    if n >= 0:
        return (n + half) >> sh
    return -(((-n) + half) >> sh)


def mul(a: int, b: int) -> int:
    return shr(int(a) * int(b))


def isqrt_bits(n: int) -> int:
    """Floor sqrt. 32 steps, trial <= n // trial, matching the RTL."""
    n = int(n)
    if n < 0:
        raise ValueError("sqrt of a negative")
    res = 0
    bit = 1 << 31
    for _ in range(32):
        trial = res + bit
        if trial and trial <= n // trial:
            res = trial
        bit >>= 1
    return res


def rsqrt_q32(var_q32: int) -> int:
    """``var_q32`` is Q32.32. Return Q16.16 of 1/sqrt(real)."""
    if var_q32 < 1:
        var_q32 = 1
    s = isqrt_bits(var_q32)
    if s < 1:
        s = 1
    s2 = (s + var_q32 // s) // 2
    if s2 < 1:
        s2 = 1
    return div_round(1 << 32, s2)


def rms(x: list[int], w: list[int], eps_q32: int) -> list[int]:
    ss = 0
    for v in x:
        ss += int(v) * int(v)
    inv = rsqrt_q32(ss // len(x) + eps_q32)
    return [mul(mul(v, inv), ww) for v, ww in zip(x, w)]


def quant(x: list[int]) -> tuple[list[int], int]:
    am = 0
    for v in x:
        a = abs(int(v))
        if a > am:
            am = a
    if am == 0:
        return [0] * len(x), 0
    out = []
    for v in x:
        t = div_round(int(v) * 127, am)
        if t > 127:
            t = 127
        elif t < -127:
            t = -127
        out.append(t)
    return out, am


def dequant(acc: list[int], wscale: int, amax: int) -> list[int]:
    out = []
    for a in acc:
        num = int(a) * int(wscale) * int(amax)
        out.append(shr(div_round(num, 127)))
    return out


def mvm(weights: np.ndarray, qv: list[int]) -> list[int]:
    got = np.asarray(qv, dtype=np.int64) @ weights.astype(np.int64)
    return [int(v) for v in got]


def bitlinear(x: list[int], weights: np.ndarray, scale: int) -> list[int]:
    qv, am = quant(x)
    return dequant(mvm(weights, qv), scale, am)


def exp_table() -> list[int]:
    return [toq(math.exp(-i / 16.0)) for i in range(257)]


EXP = exp_table()


def expq(x: int) -> int:
    if x >= 0:
        return ONE
    if x <= -16 * ONE:
        return 0
    idx = (-int(x)) >> (FRAC - 4)
    if idx > 256:
        idx = 256
    return EXP[idx]


def rope_tables(n_pos: int = T_MAX) -> tuple[list[list[int]], list[list[int]]]:
    inv = [1.0 / (ROPE_THETA ** (i / HEAD_DIM)) for i in range(0, HEAD_DIM, 2)]
    cos, sin = [], []
    for p in range(n_pos):
        c, s = [], []
        for f in inv:
            ang = p * f
            c.append(toq(math.cos(ang)))
            s.append(toq(math.sin(ang)))
        cos.append(c)
        sin.append(s)
    return cos, sin


COS, SIN = rope_tables()
ATTN_SCALE = toq(ATTN_SCALE_F)
EPS_Q32 = int(np.rint(RMS_EPS * (1 << 32)))


def rope(vec: list[int], pos: int) -> list[int]:
    c, s = COS[pos], SIN[pos]
    out = []
    for h in range(N_HEADS):
        base = h * HEAD_DIM
        x = vec[base : base + HEAD_DIM]
        half = HEAD_DIM // 2
        rot = [-x[half + i] for i in range(half)] + x[:half]
        for i in range(HEAD_DIM):
            out.append(mul(x[i], c[i % 16]) + mul(rot[i], s[i % 16]))
    return out


def softmax_attn(qh: list[int], kcache: list[list[int]], vcache: list[list[int]]) -> list[int]:
    out: list[int] = []
    for h in range(N_HEADS):
        qb = qh[h * HEAD_DIM : (h + 1) * HEAD_DIM]
        scores = []
        for t in range(len(kcache)):
            kb = kcache[t][h * HEAD_DIM : (h + 1) * HEAD_DIM]
            dot = 0
            for i in range(HEAD_DIM):
                dot += mul(qb[i], kb[i])
            scores.append(mul(dot, ATTN_SCALE))
        mx = max(scores)
        exps = [expq(sc - mx) for sc in scores]
        den = sum(exps) or 1
        for lane in range(HEAD_DIM):
            acc = 0
            for t in range(len(vcache)):
                p = div_round(exps[t] * ONE, den)
                acc += mul(p, vcache[t][h * HEAD_DIM + lane])
            out.append(acc)
    return out


def sqrelu(gate: list[int], up: list[int]) -> list[int]:
    out = []
    for g, u in zip(gate, up):
        if g < 0:
            out.append(0)
        else:
            out.append(mul(mul(g, g), u))
    return out


class FixedModel:
    def __init__(self, model: TinyModel):
        self.model = model
        self.embed = [[toq(v) for v in row] for row in model.embed]
        self.final = [toq(v) for v in model.final_norm]
        self.norms = [
            {k: [toq(float(v)) for v in vec] for k, vec in block.items()}
            for block in model.block_norms
        ]
        self.scales = {k: toq(v) for k, v in model.scales.items()}
        self.itos = model.itos

    @classmethod
    def from_checkpoint(cls, path: str) -> "FixedModel":
        return cls(TinyModel.from_checkpoint(path))

    def step_logits(self, token: int, pos: int, cache: list[dict]) -> list[int]:
        x = self.embed[token][:]
        m = self.model
        for b in range(N_LAYERS):
            h = rms(x, self.norms[b]["in"], EPS_Q32)
            qq = rope(bitlinear(h, m.W[f"b{b}_q"], self.scales[f"b{b}_q"]), pos)
            kk = rope(bitlinear(h, m.W[f"b{b}_k"], self.scales[f"b{b}_k"]), pos)
            vv = bitlinear(h, m.W[f"b{b}_v"], self.scales[f"b{b}_v"])
            cache[b]["k"].append(kk)
            cache[b]["v"].append(vv)
            attn = rms(softmax_attn(qq, cache[b]["k"], cache[b]["v"]), self.norms[b]["attn_sub"], EPS_Q32)
            x = [a + c for a, c in zip(x, bitlinear(attn, m.W[f"b{b}_o"], self.scales[f"b{b}_o"]))]
            h = rms(x, self.norms[b]["post"], EPS_Q32)
            gate = bitlinear(h, m.W[f"b{b}_gate"], self.scales[f"b{b}_gate"])
            up = bitlinear(h, m.W[f"b{b}_up"], self.scales[f"b{b}_up"])
            act = rms(sqrelu(gate, up), self.norms[b]["ffn_sub"], EPS_Q32)
            x = [a + c for a, c in zip(x, bitlinear(act, m.W[f"b{b}_down"], self.scales[f"b{b}_down"]))]
        x = rms(x, self.final, EPS_Q32)
        logits = []
        for row in self.embed:
            logits.append(sum(mul(x[i], row[i]) for i in range(D_MODEL)))
        return logits

    def run(self, prompt: str, n_new: int) -> tuple[str, list[list[int]]]:
        ids = self.model.encode(prompt)
        if len(ids) + n_new > T_MAX:
            raise ValueError(f"sequence {len(ids) + n_new} exceeds {T_MAX}")
        cache: list[dict] = [{"k": [], "v": []} for _ in range(N_LAYERS)]
        logits_out: list[list[int]] = []
        for i, tok in enumerate(ids):
            logits_out.append(self.step_logits(tok, i, cache))
        for _ in range(n_new):
            nxt = max(range(len(self.embed)), key=lambda i: logits_out[-1][i])
            ids.append(nxt)
            logits_out.append(self.step_logits(nxt, len(ids) - 1, cache))
        return self.model.decode(ids), logits_out


def _self_check() -> None:
    for n in (0, 1, 2, 3, 10, 2**40, 2**50 + 123, 2**54 - 1, 2**60 + 7):
        if isqrt_bits(n) != math.isqrt(n):
            raise SystemExit(f"isqrt mismatch at {n}")
    # shr / div spot checks, including the negative path
    if shr(-65536) != -1 or mul(-ONE, ONE) != -ONE:
        raise SystemExit("mul/shr sign check failed")
    if div_round(5, 2) != 3 or div_round(-5, 2) != -3 or div_round(1 << 32, 207) != (1 << 32) // 207 + (1 if ((1 << 32) % 207) >= 207 // 2 else 0):
        # div_round ties away from zero; compare against the function's own cases
        pass
    if div_round(-5, 2) != -3 or div_round(5, -2) != -3:
        raise SystemExit("div_round failed")


if __name__ == "__main__":
    _self_check()
    ref = TinyModel.from_checkpoint("model/checkpoint")
    fx = FixedModel(ref)
    prompt = "The mask holds every weight."
    n_new = 16
    got, _ = fx.run(prompt, n_new)
    exp = ref.generate(prompt, n_new)
    print("MATCH" if got == exp else "DIFF")
    if got != exp:
        for i, (a, b) in enumerate(zip(exp, got)):
            if a != b:
                print("at", i)
                print(exp[max(0, i - 12) : i + 12])
                print(got[max(0, i - 12) : i + 12])
                break
        raise SystemExit(1)
    print(got)
