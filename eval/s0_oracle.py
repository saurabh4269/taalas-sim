"""Independent S0 correctness oracle (Brief C2 / W04+W15).

Decodes checkpoint coefficients, builds logical/macro/OP/IP streams, width-limited
Q16.16 reference arithmetic, expected transactions, and board golden corpus inputs
without importing FPGA emitters or DUT storage builders.

Numerical results here are measured_software (checkpoint decode) or simulated
(reference arithmetic), never board or EDA measured.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Iterator, Literal, Sequence

import numpy as np

from model.arch import D_MODEL, INTERMEDIATE, N_LAYERS, PROJECTIONS, ir_name

# --- Trit encoding (S0 §2.4) -------------------------------------------------

CODE_ZERO = 0
CODE_POS = 1
CODE_NEG = 2
CODE_ILLEGAL = 3

TRIT_FROM_CODE = {CODE_ZERO: 0, CODE_POS: 1, CODE_NEG: -1}


def trit_to_code(t: int) -> int:
    if t == 0:
        return CODE_ZERO
    if t == 1:
        return CODE_POS
    if t == -1:
        return CODE_NEG
    raise ValueError(f"not a trit: {t}")


def decode_trit_pair(word: int, lane: int, *, p: int) -> int:
    """Lowest lane is least significant 2-bit pair."""
    shift = 2 * lane
    code = (int(word) >> shift) & 3
    if code == CODE_ILLEGAL:
        raise IllegalCoefficientError(f"illegal code 11 at lane {lane}")
    return TRIT_FROM_CODE[code]


def pack_trit_word(codes: Sequence[int]) -> int:
    w = 0
    for k, c in enumerate(codes):
        if c not in (0, 1, 2):
            raise ValueError(f"illegal coefficient code {c}")
        w |= (c & 3) << (2 * k)
    return w


def verify_encoding_example() -> None:
    """S0 §2.4: [0,+1,-1,0] → 8'h24."""
    assert pack_trit_word([0, 1, 2, 0]) == 0x24


class IllegalCoefficientError(ValueError):
    """Fatal stored-data fault (S0 §2.4)."""


class RecoverableRequestError(ValueError):
    """Malformed request before narrowing (S0 §3.7)."""


# --- Checkpoint decode (independent of gen_model / emit) -----------------------

PROJECTION_META: tuple[tuple[str, int, int, int, int], ...] = (
    # suffix, I, J, macro_offset m_p, scale_index
    ("q", 128, 128, 0, 0),
    ("k", 128, 128, 8, 1),
    ("v", 128, 128, 16, 2),
    ("o", 128, 128, 24, 3),
    ("gate", 128, 256, 32, 4),
    ("up", 128, 256, 48, 5),
    ("down", 256, 128, 64, 6),
)


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _decode_ternary_tensor(stored: np.ndarray) -> tuple[np.ndarray, float]:
    """Independent ternarity check; shape [J, I] on disk → logical [I, J] int8."""
    x = np.asarray(stored, dtype=np.float64).ravel()
    if not np.all(np.isfinite(x)):
        raise ValueError("nonfinite projection values")
    u = float(np.max(np.abs(x)))
    if u <= 0:
        raise ValueError("projection scale must be positive")
    uniq = set(float(v) for v in np.unique(x))
    allowed = {0.0, u, -u}
    if not uniq.issubset(allowed):
        raise ValueError(f"not ternary: {sorted(uniq)[:8]}")
    j, i = stored.shape
    codes = np.zeros((i, j), dtype=np.int8)
    for row in range(i):
        for col in range(j):
            v = float(stored[col, row])
            if v == 0.0:
                codes[row, col] = 0
            elif v == u:
                codes[row, col] = 1
            elif v == -u:
                codes[row, col] = -1
            else:
                raise ValueError("ternary decode mismatch")
    return np.ascontiguousarray(codes, dtype=np.int8), u


@dataclass(frozen=True)
class ProjectionWeights:
    name: str
    layer: int
    suffix: str
    i_dim: int
    j_dim: int
    macro_offset: int
    scale_index: int
    weights: np.ndarray  # shape (I, J) int8 trits
    scale: float

    @property
    def n_trits(self) -> int:
        return int(self.weights.shape[0] * self.weights.shape[1])


@dataclass(frozen=True)
class CheckpointBundle:
    path: Path
    vocab_itos: str
    projections: tuple[ProjectionWeights, ...]
    logical_codes: bytes
    macro_codes: bytes
    logical_trits_sha256: str
    weights_hex_sha256: str
    model_sha256: str
    vocab_sha256: str

    @classmethod
    def load(cls, ckpt_dir: str | Path) -> "CheckpointBundle":
        from safetensors import safe_open

        root = Path(ckpt_dir)
        saf = root / "model.safetensors"
        if not saf.is_file():
            raise FileNotFoundError(saf)
        model_sha256 = _sha256_bytes(saf.read_bytes())
        vocab_path = root / "vocab.json"
        vocab_sha256 = _sha256_bytes(vocab_path.read_bytes())
        vocab = json.loads(vocab_path.read_text())
        itos: str = vocab["itos"]

        logical: list[int] = []
        macro: list[int] = []
        projections: list[ProjectionWeights] = []

        with safe_open(saf, framework="np") as handle:
            for layer in range(N_LAYERS):
                for suffix, module_path, n_in, n_out in PROJECTIONS:
                    key = f"model.layers.{layer}.{module_path}.weight"
                    stored = np.asarray(handle.get_tensor(key))
                    matrix, scale = _decode_ternary_tensor(stored)
                    if matrix.shape != (n_in, n_out):
                        raise ValueError(f"{key}: shape {matrix.shape}")
                    meta = next(m for m in PROJECTION_META if m[0] == suffix)
                    _, i_dim, j_dim, m_off, scale_idx = meta
                    name = ir_name(layer, suffix)
                    pw = ProjectionWeights(
                        name=name,
                        layer=layer,
                        suffix=suffix,
                        i_dim=i_dim,
                        j_dim=j_dim,
                        macro_offset=m_off,
                        scale_index=scale_idx,
                        weights=matrix,
                        scale=scale,
                    )
                    projections.append(pw)
                    i_dim, j_dim = matrix.shape
                    row_codes = [
                        [trit_to_code(int(matrix[i, j])) for j in range(j_dim)]
                        for i in range(i_dim)
                    ]
                    for i in range(i_dim):
                        for j in range(j_dim):
                            logical.append(row_codes[i][j])
                    for r in range(0, i_dim, 64):
                        for k in range(0, j_dim, 32):
                            for i in range(r, r + 64):
                                macro.extend(row_codes[i][k : k + 32])

        logical_codes = bytes(logical)
        macro_codes = bytes(macro)
        if len(logical_codes) != len(macro_codes) != 655_360:
            raise ValueError(f"coefficient count {len(logical_codes)}")
        macro_hex = b"".join(bytes((48 + v, 10)) for v in macro_codes)
        return cls(
            path=root,
            vocab_itos=itos,
            projections=tuple(projections),
            logical_codes=logical_codes,
            macro_codes=macro_codes,
            logical_trits_sha256=_sha256_bytes(logical_codes),
            weights_hex_sha256=_sha256_bytes(macro_hex),
            model_sha256=model_sha256,
            vocab_sha256=vocab_sha256,
        )


def logical_index(layer: int, suffix: str, i: int, j: int) -> int:
    """S0 §2.2 o_logical = 163840ℓ + 2048 m_p + iJ + j."""
    m_p = next(m[3] for m in PROJECTION_META if m[0] == suffix)
    j_dim = next(m[2] for m in PROJECTION_META if m[0] == suffix)
    return 163_840 * layer + 2_048 * m_p + i * j_dim + j


def macro_index(layer: int, suffix: str, i: int, j: int) -> int:
    """S0 §2.3 o_macro = 2048 m + a_m."""
    pw_meta = next(m for m in PROJECTION_META if m[0] == suffix)
    _, i_dim, j_dim, m_p, _ = pw_meta
    gc = j_dim // 32
    ir = i // 64
    cm = j // 32
    m = 80 * layer + m_p + ir * gc + cm
    am = 32 * (i % 64) + (j % 32)
    return 2048 * m + am


# --- Coefficient streams OP / IP ---------------------------------------------

Schedule = Literal["OP", "IP"]


def projection_codes(pw: ProjectionWeights) -> list[int]:
    i_dim, j_dim = pw.weights.shape
    out: list[int] = []
    for i in range(i_dim):
        for j in range(j_dim):
            out.append(trit_to_code(int(pw.weights[i, j])))
    return out


def build_op_stream(pw: ProjectionWeights, p: int) -> list[int]:
    """Packed 2-bit codes, word index w = g*I + i (S0 §4.1)."""
    if p <= 0 or pw.j_dim % p != 0:
        raise ValueError("illegal P for OP")
    i_dim, j_dim = pw.weights.shape
    words: list[int] = []
    groups = j_dim // p
    for g in range(groups):
        for i in range(i_dim):
            lanes = [trit_to_code(int(pw.weights[i, g * p + k])) for k in range(p)]
            words.append(pack_trit_word(lanes))
    return words


def build_ip_stream(pw: ProjectionWeights, p: int) -> list[int]:
    """Packed codes, w_IP(j,g) = j*(I/P) + g (S0 §4.2)."""
    if p <= 0 or pw.i_dim % p != 0:
        raise ValueError("illegal P for IP")
    i_dim, j_dim = pw.weights.shape
    words: list[int] = []
    i_groups = i_dim // p
    for j in range(j_dim):
        for g in range(i_groups):
            lanes = [trit_to_code(int(pw.weights[g * p + k, j])) for k in range(p)]
            words.append(pack_trit_word(lanes))
    return words


# --- Width-limited Q16 (S0 §4.5) -----------------------------------------------

FRAC = 16
ONE_Q16 = 1 << FRAC


def wrap(x: int, bits: int) -> int:
    return ((int(x) + (1 << (bits - 1))) % (1 << bits)) - (1 << (bits - 1))


def wrap64(x: int) -> int:
    return wrap(x, 64)


def wrap32(x: int) -> int:
    return wrap(x, 32)


def trunc_div(n: int, d: int) -> int:
    if d == 0:
        return 0
    q = abs(n) // abs(d)
    return -q if (n < 0) != (d < 0) else q


def div_r64(n: int, d: int) -> int:
    n, d = wrap64(n), wrap64(d)
    if d == 0:
        return 0
    if d < 0:
        n, d = wrap64(-n), wrap64(-d)
    half = d >> 1
    if n >= 0:
        return wrap64(trunc_div(wrap64(n + half), d))
    mag = wrap64(wrap64(-n) + half)
    return wrap64(-trunc_div(mag, d))


def shr16_rtl(n: int) -> int:
    n = wrap64(n)
    mag = (abs(n) + 32768) & ((1 << 64) - 1)
    q = wrap32(mag >> 16)
    return wrap32(-q if n < 0 else q)


def dequant_rtl(acc: int, scale_q16: int, amax_q16: int) -> int:
    p = wrap64(wrap32(acc) * wrap32(scale_q16))
    p = wrap64(p * wrap32(amax_q16))
    return shr16_rtl(div_r64(p, 127))


def div_round_math(n: int, d: int) -> int:
    """Widened mathematical div_round (fpga/fixed.py)."""
    n = int(n)
    d = int(d)
    if d < 0:
        n, d = -n, -d
    half = d // 2
    if n >= 0:
        return (n + half) // d
    return -(((-n) + half) // d)


def shr_math(n: int, sh: int = FRAC) -> int:
    n = int(n)
    if sh <= 0:
        return n << -sh
    half = 1 << (sh - 1)
    if n >= 0:
        return (n + half) >> sh
    return -(((-n) + half) >> sh)


def quantize_signed(activations: Sequence[int], *, act_bits: int) -> tuple[list[int], int]:
    """Symmetric quantization to [-127,127] with sign extension rules."""
    lo = -(1 << (act_bits - 1))
    hi = (1 << (act_bits - 1)) - 1
    amax = 0
    clipped: list[int] = []
    for a in activations:
        ai = int(a)
        if ai < lo or ai > hi:
            raise RecoverableRequestError(f"activation {ai} outside A={act_bits}")
        clipped.append(ai)
        amax = max(amax, abs(ai))
    if amax == 0:
        return [0] * len(clipped), 0
    q: list[int] = []
    for v in clipped:
        t = div_round_math(127 * v, amax)
        if t > 127:
            t = 127
        elif t < -127:
            t = -127
        q.append(t)
    return q, amax


def accumulate_op(
    trits: Sequence[int],
    activation: int,
    *,
    signed_trits: bool = True,
) -> int:
    acc = 0
    a = int(activation)
    for t in trits:
        w = int(t)
        if not signed_trits:
            w = TRIT_FROM_CODE[w & 3]
        acc += w * a
    return acc


def accumulate_ip(trits: Sequence[int], activations: Sequence[int]) -> int:
    if len(trits) != len(activations):
        raise ValueError("IP length mismatch")
    return sum(int(t) * int(a) for t, a in zip(trits, activations))


def dequant_math(acc: int, weight_scale: float, amax: int) -> int:
    num = int(acc) * weight_scale * amax
    return shr_math(div_round_math(int(num), 127))


def to_q16(x: float) -> int:
    return int(np.rint(np.float64(x) * ONE_Q16))


# --- Transactions --------------------------------------------------------------


@dataclass(frozen=True)
class WeightTransaction:
    projection: str
    schedule: Schedule
    p: int
    word_addr: int
    trit_word: int
    activation: tuple[int, ...]
    input_index: int
    group_index: int
    output_index: int
    first: bool
    last: bool
    tag: int


def iter_op_transactions(
    pw: ProjectionWeights,
    p: int,
    *,
    tag_base: int = 0,
) -> Iterator[WeightTransaction]:
    stream = build_op_stream(pw, p)
    i_dim, j_dim = pw.weights.shape
    groups = j_dim // p
    tag = tag_base
    total = groups * i_dim
    n = 0
    for g in range(groups):
        for i in range(i_dim):
            word = stream[g * i_dim + i]
            n += 1
            yield WeightTransaction(
                projection=pw.name,
                schedule="OP",
                p=p,
                word_addr=g * i_dim + i,
                trit_word=word,
                activation=(0,),  # filled by caller / scoreboard stimulus
                input_index=i,
                group_index=g,
                output_index=g * p,
                first=(n == 1),
                last=(n == total),
                tag=tag,
            )
            tag += 1


def iter_ip_transactions(
    pw: ProjectionWeights,
    p: int,
    *,
    tag_base: int = 0,
) -> Iterator[WeightTransaction]:
    stream = build_ip_stream(pw, p)
    i_dim, j_dim = pw.weights.shape
    i_groups = i_dim // p
    tag = tag_base
    total = j_dim * i_groups
    n = 0
    for j in range(j_dim):
        for g in range(i_groups):
            word = stream[j * i_groups + g]
            n += 1
            yield WeightTransaction(
                projection=pw.name,
                schedule="IP",
                p=p,
                word_addr=j * i_groups + g,
                trit_word=word,
                activation=tuple(0 for _ in range(p)),
                input_index=g * p,
                group_index=g,
                output_index=j,
                first=(n == 1),
                last=(n == total),
                tag=tag,
            )
            tag += 1


def trits_from_word(word: int, p: int) -> list[int]:
    return [decode_trit_pair(word, k, p=p) for k in range(p)]


def projection_accumulators_op(
    pw: ProjectionWeights,
    activations: Sequence[int],
    p: int,
    *,
    act_bits: int = 8,
) -> tuple[list[int], list[int], int]:
    """Return quantized activations, int32 accumulators, and amax."""
    i_dim, j_dim = pw.weights.shape
    if len(activations) != i_dim:
        raise ValueError("activation length")
    q, amax = quantize_signed(activations, act_bits=act_bits)
    acc = [0] * j_dim
    for g in range(j_dim // p):
        for i in range(i_dim):
            for k in range(p):
                acc[g * p + k] += int(pw.weights[i, g * p + k]) * q[i]
    return q, acc, amax


def compute_projection_op(
    pw: ProjectionWeights,
    activations: Sequence[int],
    p: int,
    *,
    act_bits: int = 8,
    width_limited: bool = False,
    weight_scale_q16: int | None = None,
) -> list[int]:
    """Full projection OP result (one output vector)."""
    _, acc, amax = projection_accumulators_op(pw, activations, p, act_bits=act_bits)
    j_dim = pw.j_dim
    scale_q = weight_scale_q16 if weight_scale_q16 is not None else to_q16(pw.scale)
    if width_limited:
        return [dequant_rtl(a, scale_q, amax) for a in acc]
    return [dequant_math(a, pw.scale, amax) for a in acc]


def compute_projection_ip(
    pw: ProjectionWeights,
    activations: Sequence[int],
    p: int,
    *,
    act_bits: int = 8,
    width_limited: bool = False,
    weight_scale_q16: int | None = None,
) -> list[int]:
    i_dim, j_dim = pw.weights.shape
    if len(activations) != i_dim:
        raise ValueError("activation length")
    q, amax = quantize_signed(activations, act_bits=act_bits)
    acc = [0] * j_dim
    for j in range(j_dim):
        for g in range(i_dim // p):
            partial = sum(
                int(pw.weights[g * p + k, j]) * q[g * p + k] for k in range(p)
            )
            acc[j] += partial
    scale_q = weight_scale_q16 if weight_scale_q16 is not None else to_q16(pw.scale)
    if width_limited:
        return [dequant_rtl(a, scale_q, amax) for a in acc]
    return [dequant_math(a, pw.scale, amax) for a in acc]


# --- Golden workload corpus (S0 §11.5) -----------------------------------------

CORPUS_LENGTHS = (1, 4, 17, 32, 64, 128, 159, 160)


def corpus_char_ids(itos: str, length: int, repeat: int) -> list[int]:
    stoi = {c: i for i, c in enumerate(itos)}
    if repeat == 0:
        base = "once upon a time "
        text = (base * ((length // len(base)) + 1))[:length]
    else:
        text = "".join(
            itos[(7 * repeat + 5 * t + 3 * t * t) % len(itos)] for t in range(length)
        )
    return [stoi[c] for c in text]


def golden_workload_corpus(itos: str) -> list[tuple[int, int, list[int]]]:
    """(length, repeat_index, token_ids)."""
    rows: list[tuple[int, int, list[int]]] = []
    for length in CORPUS_LENGTHS:
        for repeat in range(4):
            ids = corpus_char_ids(itos, length, repeat)
            if len(set(ids)) < min(len(ids), 1):
                raise ValueError("degenerate corpus id")
            rows.append((length, repeat, ids))
    return rows


# --- Evidence helper -----------------------------------------------------------

E04_P_WIDTHS = (1, 2, 4, 8, 16, 32, 64, 128)
E04_A_WIDTHS = (2, 4, 8)
VERIFY_SEEDS = (101, 103, 107)

PRIMARY_ANCHORS = {
    "model_sha256": "ead5edb40f4f704d510655f600e2a80d580ff67998b0cdf757a75bb3a911f900",
    "vocab_sha256": "880fd55c1f3fd5873fdd71ea2aa930f4f32236280cd99d8599b3a882630defb8",
    "logical_trits_sha256": "e8c58cbdd182134072e20468518c099a765675756b5879d1e4b3e801fb706a00",
    "weights_hex_sha256": "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b",
}


def compare_fixed_py_discrepancy(acc: int, scale: float, amax: int) -> dict[str, int]:
    """Report math vs RTL-limited dequant for one accumulator sample."""
    from fpga import fixed as fx

    scale_q = fx.toq(scale)
    return {
        "math": dequant_math(acc, scale, amax),
        "rtl_limited": dequant_rtl(acc, scale_q, amax),
        "fixed_py": fx.dequant([acc], scale_q, amax)[0],
    }