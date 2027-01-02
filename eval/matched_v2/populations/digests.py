"""Digest helpers (WP01 naming for matched_v2 corrected series)."""

from __future__ import annotations

import hashlib


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def canonical_logical_trits_sha256(codes: list[int]) -> str:
    """Row-major W[i,j] codes as contiguous bytes 0,1,2 (S0 §2.5)."""
    return sha256_bytes(bytes(int(c) & 3 for c in codes))


def scheduled_op_codes_sha256(codes: list[int]) -> str:
    """OP issue-order coefficient stream, one byte per code."""
    return canonical_logical_trits_sha256(codes)


def packed_words_op_payload_sha256(words: list[int], p: int) -> str:
    width = 2 * p
    hexw = (width + 3) // 4
    payload = b"".join(
        f"{w & ((1 << width) - 1):0{hexw}X}\n".encode() for w in words
    )
    return sha256_bytes(payload)