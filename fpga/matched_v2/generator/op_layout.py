"""S0 §4.1 output-parallel coefficient stream and packed words (matched_v2)."""

from __future__ import annotations

import hashlib
import math
from dataclasses import dataclass
from typing import Sequence

CODE0, CODEP, CODEN = 0, 1, 2

TRIT_TO_CODE = {0: CODE0, 1: CODEP, -1: CODEN}


def addr_width(depth_words: int) -> int:
    if depth_words <= 1:
        return 1
    return max(1, math.ceil(math.log2(depth_words)))


def pack_words(coeff_stream: Sequence[int], p: int) -> list[int]:
    """Pack stream indices [w*P .. w*P+P-1] into little-endian lane order."""
    n = len(coeff_stream)
    if n % p != 0:
        raise ValueError(f"stream length {n} not divisible by P={p}")
    words: list[int] = []
    for base in range(0, n, p):
        bits = 0
        for k in range(p):
            bits |= (int(coeff_stream[base + k]) & 3) << (2 * k)
        words.append(bits)
    return words


def w_op_index(g: int, i: int, i_extent: int) -> int:
    """Packed word index w_OP(g,i) = g*I + i."""
    return g * i_extent + i


def coeff_stream_op_rowmajor(
    w_rowmajor: Sequence[int],
    *,
    i_extent: int,
    j_extent: int,
    p: int,
) -> list[int]:
    """
    Build C_OP with |C| = I*J trits.

    Row-major flat w_rowmajor[k] encodes W[i,j] at k = i*J + j.
    C_OP[P*(g*I+i)+k] = code(W[i, g*P+k]) for 0<=k<P.
    """
    if len(w_rowmajor) != i_extent * j_extent:
        raise ValueError("row-major length mismatch")
    if j_extent % p != 0:
        raise ValueError(f"J={j_extent} must divide P={p}")
    n = i_extent * j_extent
    stream = [0] * n
    groups = j_extent // p
    for g in range(groups):
        for i in range(i_extent):
            widx = w_op_index(g, i, i_extent)
            for k in range(p):
                j = g * p + k
                flat = i * j_extent + j
                stream[p * widx + k] = int(w_rowmajor[flat]) & 3
    return stream


def trit_at_op_word(stream: Sequence[int], p: int, word: int, lane: int) -> int:
    idx = word * p + lane
    if idx < 0 or idx >= len(stream):
        return 0
    c = int(stream[idx]) & 3
    if c > 2:
        raise ValueError(f"illegal code {c}")
    return c


def digest_trits_hex_lines(trits: Sequence[int]) -> str:
    payload = b"".join(f"{int(t) & 3:x}\n".encode() for t in trits)
    return hashlib.sha256(payload).hexdigest()


def digest_scheduled_op_stream_canonical(codes: Sequence[int]) -> str:
    """S0 canonical byte stream (matches WP01 scheduled_op_codes_sha256)."""
    return hashlib.sha256(bytes(int(c) & 3 for c in codes)).hexdigest()


def digest_words_canonical(words: Sequence[int], p: int) -> str:
    width = 2 * p
    hexw = (width + 3) // 4
    payload = b"".join(f"{w & ((1 << width) - 1):0{hexw}X}\n".encode() for w in words)
    return hashlib.sha256(payload).hexdigest()


@dataclass(frozen=True)
class OpLayout:
    image_id: str
    p: int
    i_extent: int
    j_extent: int
    rowmajor_codes: tuple[int, ...]
    op_stream: tuple[int, ...]
    words: tuple[int, ...]

    @property
    def n_trits(self) -> int:
        if self.rowmajor_codes:
            return len(self.rowmajor_codes)
        return len(self.op_stream)

    @property
    def depth_words(self) -> int:
        return len(self.words)

    @property
    def addr_w(self) -> int:
        return addr_width(self.depth_words)


def build_op_layout(
    image_id: str,
    rowmajor_codes: Sequence[int],
    *,
    i_extent: int,
    j_extent: int,
    p: int,
) -> OpLayout:
    stream = coeff_stream_op_rowmajor(rowmajor_codes, i_extent=i_extent, j_extent=j_extent, p=p)
    words = pack_words(stream, p)
    return OpLayout(
        image_id=image_id,
        p=p,
        i_extent=i_extent,
        j_extent=j_extent,
        rowmajor_codes=tuple(int(c) & 3 for c in rowmajor_codes),
        op_stream=tuple(stream),
        words=tuple(words),
    )


def build_op_layout_from_op_stream(
    image_id: str,
    op_stream: Sequence[int],
    *,
    i_extent: int,
    j_extent: int,
    p: int,
) -> OpLayout:
    """WP09 intervention: layout from a pre-scheduled OP stream file."""
    stream = [int(c) & 3 for c in op_stream]
    if len(stream) % p != 0:
        raise ValueError(f"scheduled stream length {len(stream)} not divisible by P={p}")
    words = pack_words(stream, p)
    return OpLayout(
        image_id=image_id,
        p=p,
        i_extent=i_extent,
        j_extent=j_extent,
        rowmajor_codes=(),
        op_stream=tuple(stream),
        words=tuple(words),
    )