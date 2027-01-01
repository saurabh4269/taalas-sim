"""Packed-word layouts: production-linear vs S0 §4.1 output-parallel."""

from __future__ import annotations

from eval.matched_v2.oracle.checkpoint import ProjectionMatrix, linear_code_stream
from eval.matched_v2.oracle.codec import pack_lanes, trit_to_code

WIDTHS_PRIMARY = (8, 16, 32, 64)


def pack_linear_words(codes: list[int], p: int) -> list[int]:
    """Contiguous coefficient stream packed little-endian by lane (production layout)."""
    if len(codes) % p != 0:
        raise ValueError(f"length {len(codes)} not divisible by P={p}")
    words: list[int] = []
    for base in range(0, len(codes), p):
        words.append(pack_lanes(codes[base : base + p]))
    return words


def pack_op_words(pw: ProjectionMatrix, p: int) -> list[int]:
    """S0 §4.1: word index w = g*I + i, lane k = code(W[i, g*P+k])."""
    i_dim, j_dim = pw.weights.shape
    if j_dim % p != 0:
        raise ValueError("J must divide P")
    groups = j_dim // p
    words: list[int] = []
    for g in range(groups):
        for i in range(i_dim):
            lanes = [trit_to_code(int(pw.weights[i, g * p + k])) for k in range(p)]
            words.append(pack_lanes(lanes))
    return words


def op_scheduled_code_stream(pw: ProjectionMatrix, p: int) -> list[int]:
    """Codes in OP issue order (word-major, lane k ascending within each word)."""
    out: list[int] = []
    i_dim, j_dim = pw.weights.shape
    for g in range(j_dim // p):
        for i in range(i_dim):
            for k in range(p):
                out.append(trit_to_code(int(pw.weights[i, g * p + k])))
    return out


def compare_layouts(pw: ProjectionMatrix, p: int) -> dict:
    linear = pack_linear_words(linear_code_stream(pw), p)
    op = pack_op_words(pw, p)
    if len(linear) != len(op):
        raise ValueError("linear and OP word depths differ")
    differing_count = sum(1 for a, b in zip(linear, op) if a != b)
    return {
        "p": p,
        "n_words": len(linear),
        "differing_count": differing_count,
        "matching_count": len(linear) - differing_count,
    }