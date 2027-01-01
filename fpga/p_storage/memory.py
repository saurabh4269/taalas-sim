"""Packed weight memory images and BRAM geometry for S0 aligned / unaligned arms."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

import numpy as np

from fpga.p_storage.layout import digest_trits

# Legal Xilinx 7-series block modes (payload-oriented); see S0 §5.6.
RAMB18_MODES: tuple[tuple[int, int], ...] = (
    (16384, 1),
    (8192, 2),
    (4096, 4),
    (2048, 9),
    (1024, 18),
    (512, 36),
)
RAMB36_MODES: tuple[tuple[int, int], ...] = (
    (32768, 1),
    (16384, 2),
    (8192, 4),
    (4096, 9),
    (2048, 18),
    (1024, 36),
    (512, 72),
)

PILOT7_N = 2048
PILOT7_P = 8
PILOT7_GENERATION_SEED = 7
PILOT7_ZERO_FRACTION = 0.33
# S0 E05 domain tags for SeedSequence (independent pattern).
PILOT7_DOMAIN_SIGN = 0x5349474E  # "SIGN"
PILOT7_DOMAIN_PERM = 0x5045524D  # "PERM"
PILOT7_PATTERN_INDEPENDENT = 0
PRIMARY_WIDTHS = (1, 2, 4, 8, 16, 32, 64, 128)
EXPANSION_WIDTHS = (8, 32, 64, 128)


def aw(x: int) -> int:
    return max(1, math.ceil(math.log2(x))) if x > 1 else 1


def pack_trits_to_words(trits: list[int], p: int) -> list[int]:
    if p < 1:
        raise ValueError("P must be positive")
    if len(trits) % p != 0:
        raise SystemExit(f"image length {len(trits)} is not divisible by P={p}")
    nwords = len(trits) // p
    width = 2 * p
    words: list[int] = []
    for i in range(nwords):
        bits = 0
        for k in range(p):
            code = int(trits[i * p + k]) & 3
            if code > 2:
                raise SystemExit(f"illegal trit code {code} at {i * p + k}")
            bits |= code << (2 * k)
        if bits.bit_length() > width:
            raise SystemExit(f"packed word exceeds {width} bits at word {i}")
        words.append(bits)
    return words


def words_to_even_odd_banks(words: list[int]) -> tuple[list[int], list[int]]:
    even: list[int] = []
    odd: list[int] = []
    for wi, w in enumerate(words):
        if wi % 2 == 0:
            even.append(w)
        else:
            odd.append(w)
    return even, odd


def hex_width(bits: int) -> int:
    return (bits + 3) // 4


def write_hex_words(words: Iterable[int], width_bits: int, path: Path) -> None:
    hw = hex_width(width_bits)
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [f"{int(w) & ((1 << width_bits) - 1):0{hw}X}" for w in words]
    path.write_text("\n".join(lines) + "\n")


def emit_aligned_word_hex(trits: list[int], p: int, path: Path) -> dict:
    """Exactly N/P words; no aligned padding word when N divisible by P (S0 §5.6)."""
    words = pack_trits_to_words(trits, p)
    width = 2 * p
    write_hex_words(words, width, path)
    even, odd = words_to_even_odd_banks(words)
    meta = {
        "p": p,
        "n_trits": len(trits),
        "n_words": len(words),
        "word_width_bits": width,
        "word_addr_width": aw(len(words)),
        "divisible_image": len(trits) % p == 0,
        "even_bank_words": len(even),
        "odd_bank_words": len(odd),
    }
    return meta


def emit_bank_hex(trits: list[int], p: int, even_path: Path, odd_path: Path) -> dict:
    words = pack_trits_to_words(trits, p)
    width = 2 * p
    even, odd = words_to_even_odd_banks(words)
    write_hex_words(even, width, even_path)
    write_hex_words(odd, width, odd_path)
    return {
        "p": p,
        "n_words": len(words),
        "word_width_bits": width,
        "even_bank_words": len(even),
        "odd_bank_words": len(odd),
    }


@dataclass(frozen=True)
class BramCandidate:
    primitive: str
    depth: int
    phys_width: int
    instances: int

    @property
    def payload_width(self) -> int:
        return self.phys_width


def enumerate_bram_cover(word_width: int, n_words: int) -> list[BramCandidate]:
    """Projected geometry choices covering n_words x word_width payload."""
    out: list[BramCandidate] = []
    for depth, pw in RAMB36_MODES:
        if pw < word_width:
            continue
        inst = math.ceil(n_words / depth)
        if inst * depth >= n_words:
            out.append(BramCandidate("RAMB36E1", depth, pw, inst))
    for depth, pw in RAMB18_MODES:
        if pw < word_width:
            continue
        inst = math.ceil(n_words / depth)
        if inst * depth >= n_words:
            out.append(BramCandidate("RAMB18E1", depth, pw, inst))
    out.sort(key=lambda c: (c.instances, -c.depth, c.phys_width))
    return out


def pilot7_plan() -> dict:
    """PILOT7: N=2048, P=8 → 256 words × 16-bit (projected planning)."""
    n_words = PILOT7_N // PILOT7_P
    word_w = 2 * PILOT7_P
    cands = enumerate_bram_cover(word_w, n_words)
    return {
        "pilot_id": "PILOT7",
        "n_trits": PILOT7_N,
        "p": PILOT7_P,
        "n_words": n_words,
        "word_width_bits": word_w,
        "generation_seed": PILOT7_GENERATION_SEED,
        "zero_fraction": PILOT7_ZERO_FRACTION,
        "sha256": pilot7_digest(),
        "evidence": "projected",
        "bram_candidates": [
            {
                "primitive": c.primitive,
                "depth": c.depth,
                "phys_width": c.phys_width,
                "instances": c.instances,
            }
            for c in cands[:6]
        ],
        "preflight_checks": [
            "one useful synchronous read after memory_dff",
            "no useful write port",
            "no third read port",
            "exact 256-word INIT image",
            "Lr=1 registered response",
        ],
        "expansion_sequence": list(EXPANSION_WIDTHS),
    }


def write_pilot7_manifest(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(pilot7_plan(), indent=2) + "\n")


def oracle_pack(trits: list[int], base: int, p: int) -> int:
    """Independent software oracle: P trits from arbitrary base (unaligned semantics)."""
    if base < 0 or base + p > len(trits):
        raise ValueError("illegal base")
    bits = 0
    for k in range(p):
        bits |= (int(trits[base + k]) & 3) << (2 * k)
    return bits


def oracle_shift_pack(trits: list[int], base: int, p: int) -> int:
    """Rotated word concat per S0 §3.3 (same as consecutive trit read for legal codes)."""
    return oracle_pack(trits, base, p)


def iter_legal_bases(n_trits: int, p: int) -> range:
    return range(0, n_trits - p + 1)


def generate_independent_trits(
    n: int,
    *,
    zero_fraction: float,
    generation_seed: int,
) -> list[int]:
    """S0 E05 independent pattern: uniform permutation, floor(N*z+0.5) zeros, shared sign field."""
    if n < 1:
        raise ValueError("n must be positive")
    n0 = int(math.floor(n * zero_fraction + 0.5))
    ss_sign = np.random.SeedSequence(
        [generation_seed, PILOT7_DOMAIN_SIGN, PILOT7_PATTERN_INDEPENDENT]
    )
    ss_perm = np.random.SeedSequence(
        [generation_seed, PILOT7_DOMAIN_PERM, PILOT7_PATTERN_INDEPENDENT]
    )
    rng_sign = np.random.Generator(np.random.PCG64(ss_sign))
    rng_perm = np.random.Generator(np.random.PCG64(ss_perm))
    perm = rng_perm.permutation(n)
    signs = rng_sign.integers(0, 2, size=n, dtype=np.int64)
    codes = [0] * n
    for rank, coord in enumerate(perm):
        if rank < n0:
            codes[int(coord)] = 0
        else:
            codes[int(coord)] = 1 if signs[int(coord)] == 0 else 2
    return codes


def pilot7_trits() -> list[int]:
    """Canonical PILOT7 development image (N=2048, 33%-zero, generation seed 7)."""
    trits = generate_independent_trits(
        PILOT7_N,
        zero_fraction=PILOT7_ZERO_FRACTION,
        generation_seed=PILOT7_GENERATION_SEED,
    )
    if len(trits) != PILOT7_N:
        raise SystemExit("PILOT7 length mismatch")
    return trits


def pilot7_digest() -> str:
    return digest_trits(pilot7_trits())


_TRIT_TO_CODE = {0: 0, 1: 1, -1: 2}

T2_IMAGE_ID = "T2"
T2_N = 2048
T2_I = 16
T2_J = 128
T2_LAYER = 0
T2_SUFFIX = "k"

T16_IMAGE_ID = "T16"
T16_N = 16_384
T16_I = 128
T16_J = 128
T16_LAYER = 0
T16_SUFFIX = "q"

PR16_IMAGE_ID = "PR16"
PR16_N = 16_384
PR16_I = 128
PR16_J = 128
PR16_LAYER = 1
PR16_SUFFIX = "q"
# Frozen at prospective_v1 phase-1 seal (paper/track_c/preregistered/prospective_v1/).
PR16_LOGICAL_TRITS_SHA256 = (
    "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
)

B2Q_IMAGE_ID = "B2Q"
B2Q_N = 16_384
B2Q_I = 128
B2Q_J = 128
B2Q_LAYER = 2
B2Q_SUFFIX = "q"
B2Q_LOGICAL_TRITS_SHA256 = (
    "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
)

T32_IMAGE_ID = "T32"
T32_N = 32_768
T32_I = 128
T32_J = 256
T32_LAYER = 1
T32_SUFFIX = "gate"
# Primary frozen controller ROM image (full-chip weights.hex), not the T32 logical slice.
PRIMARY_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)

_CHECKPOINT: Path | None = None


def _checkpoint_dir() -> Path:
    global _CHECKPOINT
    from model.checkpoint_pin import assert_primary_checkpoint_model

    root = Path(__file__).resolve().parents[2]
    ckpt = root / "model" / "checkpoint"
    if not ckpt.is_dir():
        raise SystemExit(f"missing checkpoint directory {ckpt}")
    if _CHECKPOINT is None:
        assert_primary_checkpoint_model(ckpt)
        _CHECKPOINT = ckpt
    return ckpt


def _projection_slice_codes(
    layer: int,
    suffix: str,
    *,
    i0: int,
    i1: int,
    j0: int,
    j1: int,
) -> list[int]:
    from model.reference import TinyModel

    model = TinyModel.from_checkpoint(_checkpoint_dir())
    name = f"b{layer}_{suffix}"
    if name not in model.W:
        raise SystemExit(f"checkpoint missing projection {name}")
    w = model.W[name]
    out: list[int] = []
    for i in range(i0, i1):
        for j in range(j0, j1):
            t = int(w[i, j])
            if t not in _TRIT_TO_CODE:
                raise SystemExit(f"non-ternary {t!r} at {name}[{i},{j}]")
            out.append(_TRIT_TO_CODE[t])
    return out


def t2_trits() -> list[int]:
    codes = _projection_slice_codes(T2_LAYER, T2_SUFFIX, i0=0, i1=T2_I, j0=0, j1=T2_J)
    if len(codes) != T2_N:
        raise SystemExit(f"T2 length {len(codes)} != {T2_N}")
    return codes


def t16_trits() -> list[int]:
    codes = _projection_slice_codes(T16_LAYER, T16_SUFFIX, i0=0, i1=T16_I, j0=0, j1=T16_J)
    if len(codes) != T16_N:
        raise SystemExit(f"T16 length {len(codes)} != {T16_N}")
    return codes


def pr16_trits() -> list[int]:
    codes = _projection_slice_codes(PR16_LAYER, PR16_SUFFIX, i0=0, i1=PR16_I, j0=0, j1=PR16_J)
    if len(codes) != PR16_N:
        raise SystemExit(f"PR16 length {len(codes)} != {PR16_N}")
    return codes


def b2q_trits() -> list[int]:
    codes = _projection_slice_codes(B2Q_LAYER, B2Q_SUFFIX, i0=0, i1=B2Q_I, j0=0, j1=B2Q_J)
    if len(codes) != B2Q_N:
        raise SystemExit(f"B2Q length {len(codes)} != {B2Q_N}")
    return codes


def t32_trits() -> list[int]:
    codes = _projection_slice_codes(T32_LAYER, T32_SUFFIX, i0=0, i1=T32_I, j0=0, j1=T32_J)
    if len(codes) != T32_N:
        raise SystemExit(f"T32 length {len(codes)} != {T32_N}")
    return codes


def t2_digest() -> str:
    return digest_trits(t2_trits())


def t16_digest() -> str:
    return digest_trits(t16_trits())


def pr16_digest() -> str:
    dig = digest_trits(pr16_trits())
    if dig != PR16_LOGICAL_TRITS_SHA256:
        raise SystemExit(
            f"PR16 logical_trits_sha256 mismatch: got {dig}, "
            f"expected {PR16_LOGICAL_TRITS_SHA256}"
        )
    return dig


def b2q_digest() -> str:
    dig = digest_trits(b2q_trits())
    if dig != B2Q_LOGICAL_TRITS_SHA256:
        raise SystemExit(
            f"B2Q logical_trits_sha256 mismatch: got {dig}, "
            f"expected {B2Q_LOGICAL_TRITS_SHA256}"
        )
    return dig


def t32_digest() -> str:
    return digest_trits(t32_trits())


def write_t2_hex(path: Path) -> dict:
    trits = t2_trits()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    n0 = trits.count(0)
    return {
        "image_id": T2_IMAGE_ID,
        "n_trits": len(trits),
        "projection": "b0_k",
        "inputs": T2_I,
        "outputs": T2_J,
        "zero_fraction": n0 / len(trits),
        "pattern": "trained_primary_checkpoint",
        "sha256": digest_trits(trits),
        "code_histogram": {0: n0, 1: trits.count(1), 2: trits.count(2)},
    }


def write_t16_hex(path: Path) -> dict:
    trits = t16_trits()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    n0 = trits.count(0)
    return {
        "image_id": T16_IMAGE_ID,
        "n_trits": len(trits),
        "projection": "b0_q",
        "inputs": T16_I,
        "outputs": T16_J,
        "zero_fraction": n0 / len(trits),
        "pattern": "trained_primary_checkpoint",
        "sha256": digest_trits(trits),
        "code_histogram": {0: n0, 1: trits.count(1), 2: trits.count(2)},
    }


def write_pr16_hex(path: Path) -> dict:
    trits = pr16_trits()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    n0 = trits.count(0)
    dig = pr16_digest()
    return {
        "image_id": PR16_IMAGE_ID,
        "n_trits": len(trits),
        "projection": "b1_q",
        "inputs": PR16_I,
        "outputs": PR16_J,
        "zero_fraction": n0 / len(trits),
        "pattern": "trained_primary_checkpoint",
        "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
        "sha256": dig,
        "logical_trits_sha256": dig,
        "code_histogram": {0: n0, 1: trits.count(1), 2: trits.count(2)},
    }


def write_b2q_hex(path: Path) -> dict:
    trits = b2q_trits()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    n0 = trits.count(0)
    dig = b2q_digest()
    return {
        "image_id": B2Q_IMAGE_ID,
        "n_trits": len(trits),
        "projection": "b2_q",
        "inputs": B2Q_I,
        "outputs": B2Q_J,
        "zero_fraction": n0 / len(trits),
        "pattern": "trained_primary_checkpoint",
        "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
        "sha256": dig,
        "logical_trits_sha256": dig,
        "code_histogram": {0: n0, 1: trits.count(1), 2: trits.count(2)},
    }


def write_t32_hex(path: Path) -> dict:
    trits = t32_trits()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    n0 = trits.count(0)
    return {
        "image_id": T32_IMAGE_ID,
        "n_trits": len(trits),
        "projection": "b1_gate",
        "inputs": T32_I,
        "outputs": T32_J,
        "zero_fraction": n0 / len(trits),
        "pattern": "trained_primary_checkpoint",
        "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
        "sha256": digest_trits(trits),
        "code_histogram": {0: n0, 1: trits.count(1), 2: trits.count(2)},
    }


def image_n_trits(image_id: str) -> int:
    iid = image_id.strip().upper()
    if iid == "PILOT7":
        return PILOT7_N
    if iid == T2_IMAGE_ID:
        return T2_N
    if iid == T16_IMAGE_ID:
        return T16_N
    if iid == PR16_IMAGE_ID:
        return PR16_N
    if iid == B2Q_IMAGE_ID:
        return B2Q_N
    if iid == T32_IMAGE_ID:
        return T32_N
    return PILOT7_N


def image_logical_digest(image_id: str) -> str | None:
    iid = image_id.strip().upper()
    if iid == "PILOT7":
        return pilot7_digest()
    if iid == T2_IMAGE_ID:
        return t2_digest()
    if iid == T16_IMAGE_ID:
        return t16_digest()
    if iid == PR16_IMAGE_ID:
        return pr16_digest()
    if iid == B2Q_IMAGE_ID:
        return b2q_digest()
    if iid == T32_IMAGE_ID:
        return t32_digest()
    return None


def write_pilot7_hex(path: Path) -> dict:
    """Write one-trit-per-line hex file and return metadata including sha256."""
    trits = pilot7_trits()
    dig = digest_trits(trits)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(f"{t & 3:x}" for t in trits) + "\n")
    hist = {0: trits.count(0), 1: trits.count(1), 2: trits.count(2)}
    return {
        "image_id": "PILOT7",
        "n_trits": len(trits),
        "generation_seed": PILOT7_GENERATION_SEED,
        "zero_fraction": PILOT7_ZERO_FRACTION,
        "pattern": "independent",
        "sha256": dig,
        "code_histogram": hist,
    }