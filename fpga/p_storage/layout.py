"""Canonical packed coefficient layouts and digests for S0 storage emitters."""

from __future__ import annotations

import hashlib
import math
from dataclasses import dataclass
from typing import Literal

Schedule = Literal["OP", "IP"]

PRIMARY_P_VALUES = (1, 2, 4, 8, 16, 32, 64, 128)
EXTENDED_P_VALUES = PRIMARY_P_VALUES + (256,)  # storage-only widths per S0 E01 extensions


def addr_width(depth_words: int) -> int:
    """S0 aw(x) = max(1, ceil(log2(x)))."""
    if depth_words <= 1:
        return 1
    return max(1, math.ceil(math.log2(depth_words)))


def pad_trits(trits: list[int], p: int) -> list[int]:
    n = len(trits)
    if n % p == 0:
        return list(trits)
    return list(trits) + [0] * (p - (n % p))


def word_depth(n_trits: int, p: int) -> int:
    return (n_trits + p - 1) // p


def pack_words(trits: list[int], p: int) -> list[int]:
    """Pack trits into 2P-bit little-endian lane order (lane k in bits 2k+1:2k)."""
    padded = pad_trits(trits, p)
    words: list[int] = []
    for base in range(0, len(padded), p):
        bits = 0
        for k in range(p):
            bits |= (int(padded[base + k]) & 3) << (2 * k)
        words.append(bits)
    return words


def coeff_stream_linear(trits: list[int]) -> list[int]:
    """Primary OP schedule: C[i] = trit i."""
    return list(trits)


def coeff_stream_ip(trits: list[int], i: int, j: int) -> list[int]:
    """Build IP packed stream for one I×J projection (S0 §4.2); trits row-major I×J."""
    if len(trits) != i * j:
        raise ValueError(f"expected {i * j} trits, got {len(trits)}")
    if i % 1:  # noqa: SIM102 — placeholder for future P|I checks
        pass
    p = None  # caller supplies P when packing
    raise NotImplementedError("IP layout builder needs projection shape; use pack_words on reordered stream")


def trit_at_word(coeffs: list[int], p: int, word: int, lane: int) -> int:
    """Trit at storage address ``word`` and parallel lane ``lane`` from a flat coefficient stream."""
    idx = word * p + lane
    if idx < 0 or idx >= len(coeffs):
        return 0
    c = int(coeffs[idx]) & 3
    if c > 2:
        raise ValueError(f"illegal code {c} at {idx}")
    return c


def trit_at_packed_word(words: list[int], p: int, addr: int, lane: int) -> int:
    """Trit at address ``addr`` lane ``lane`` from OP-style 2P-bit packed ``words`` (readmemh format)."""
    if addr < 0 or addr >= len(words):
        return 0
    c = (int(words[addr]) >> (2 * lane)) & 3
    if c > 2:
        raise ValueError(f"illegal code {c} at packed addr={addr} lane={lane}")
    return c


def coeffs_from_packed_words(words: list[int], p: int, n_trits: int) -> list[int]:
    """Expand packed OP words to the flat trit stream ``init_p_leaf_init`` expects."""
    trits: list[int] = []
    for w in words:
        for lane in range(p):
            trits.append((int(w) >> (2 * lane)) & 3)
    if len(trits) < n_trits:
        trits.extend([0] * (n_trits - len(trits)))
    return trits[:n_trits]


def digest_trits(trits: list[int]) -> str:
    payload = b"".join(f"{int(t) & 3:x}\n".encode() for t in trits)
    return hashlib.sha256(payload).hexdigest()


def digest_words(words: list[int], p: int) -> str:
    width = 2 * p
    hexw = (width + 3) // 4
    payload = b"".join(f"{w & ((1 << width) - 1):0{hexw}X}\n".encode() for w in words)
    return hashlib.sha256(payload).hexdigest()


@dataclass(frozen=True)
class BankLayout:
    schedule: Schedule
    p: int
    n_trits: int
    bank_id: str
    coeffs: tuple[int, ...]
    words: tuple[int, ...]
    logical_digest: str
    word_digest: str

    @property
    def depth_words(self) -> int:
        return len(self.words)

    @property
    def addr_w(self) -> int:
        return addr_width(self.depth_words)


def build_bank_layout(
    trits: list[int],
    p: int,
    *,
    schedule: Schedule = "OP",
    bank_id: str = "bank0",
) -> BankLayout:
    if schedule != "OP":
        raise NotImplementedError("only OP linear layout in W05")
    coeffs = coeff_stream_linear(trits)
    words = pack_words(coeffs, p)
    return BankLayout(
        schedule=schedule,
        p=p,
        n_trits=len(trits),
        bank_id=bank_id,
        coeffs=tuple(coeffs),
        words=tuple(words),
        logical_digest=digest_trits(coeffs),
        word_digest=digest_words(words, p),
    )