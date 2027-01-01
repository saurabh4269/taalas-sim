"""Logical and physical payload digests (historical vs S0 canonical)."""

from __future__ import annotations

import hashlib


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def historical_logical_trits_hextext_sha256(codes: list[int]) -> str:
    """Repository legacy: one lowercase hex digit per code with LF delimiters."""
    payload = b"".join(f"{int(c) & 3:x}\n".encode() for c in codes)
    return sha256_bytes(payload)


def canonical_logical_trits_sha256(codes: list[int]) -> str:
    """S0 §2.5: contiguous unsigned bytes 0, 1, 2 without separators."""
    return sha256_bytes(bytes(int(c) & 3 for c in codes))


def scheduled_op_code_stream_sha256(codes: list[int]) -> str:
    """OP issue order: flatten packed schedule to single-byte codes (pre-word)."""
    return canonical_logical_trits_sha256(codes)


def packed_words_payload_sha256(words: list[int], p: int) -> str:
    width = 2 * p
    hexw = (width + 3) // 4
    payload = b"".join(
        f"{w & ((1 << width) - 1):0{hexw}X}\n".encode() for w in words
    )
    return sha256_bytes(payload)