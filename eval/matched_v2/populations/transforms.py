"""Constructed coefficient populations (distinct from WP04 block-lane histogram sort)."""

from __future__ import annotations

import random

import numpy as np

from eval.s0_oracle import PROJECTION_META, ProjectionWeights, TRIT_FROM_CODE


def _projection_meta(suffix: str) -> tuple[int, int, int, int]:
    _, i_dim, j_dim, m_off, scale_idx = next(m for m in PROJECTION_META if m[0] == suffix)
    return i_dim, j_dim, m_off, scale_idx


def _from_matrix(
    name: str,
    layer: int,
    suffix: str,
    matrix: np.ndarray,
    scale: float,
) -> ProjectionWeights:
    i_dim, j_dim, m_off, scale_idx = _projection_meta(suffix)
    if matrix.shape != (i_dim, j_dim):
        raise ValueError(f"shape {matrix.shape} != {(i_dim, j_dim)}")
    return ProjectionWeights(
        name=name,
        layer=layer,
        suffix=suffix,
        i_dim=i_dim,
        j_dim=j_dim,
        macro_offset=m_off,
        scale_index=scale_idx,
        weights=np.ascontiguousarray(matrix, dtype=np.int8),
        scale=scale,
    )


def global_histogram_preserving_shuffle(pw: ProjectionWeights, *, seed: int) -> ProjectionWeights:
    """Permute row-major positions preserving multiset of trits (not WP04 block-lane sort)."""
    flat = pw.weights.reshape(-1).copy()
    idx = list(range(flat.size))
    random.Random(seed).shuffle(idx)
    shuffled = flat[idx].reshape(pw.weights.shape)
    return _from_matrix(f"{pw.name}_global_shuffle", pw.layer, pw.suffix, shuffled, pw.scale)


def stream_to_matrix(pw: ProjectionWeights, stream: list[int], p: int) -> np.ndarray:
    i_dim, j_dim = pw.weights.shape
    groups = j_dim // p
    if len(stream) != i_dim * j_dim:
        raise ValueError("stream length mismatch")
    matrix = np.zeros((i_dim, j_dim), dtype=np.int8)
    pos = 0
    for g in range(groups):
        for i in range(i_dim):
            for k in range(p):
                code = int(stream[pos]) & 3
                pos += 1
                matrix[i, g * p + k] = TRIT_FROM_CODE[code]
    return matrix


def op_block_word_repeat(pw: ProjectionWeights, *, motif_words: int = 4, segment_words: int = 16, p: int = 8) -> ProjectionWeights:
    """OP stream: within each segment, repeat a fixed 4-word motif (tests repetition / INIT collapse)."""
    from eval.matched_v2.populations.schedule import op_scheduled_coefficients

    stream = list(op_scheduled_coefficients(pw, p))
    motif_len = motif_words * p
    seg_len = segment_words * p
    if len(stream) % seg_len != 0:
        raise ValueError("OP stream not aligned to segment_words")
    motif = stream[:motif_len]
    out: list[int] = []
    for start in range(0, len(stream), seg_len):
        seg = stream[start : start + seg_len]
        filled: list[int] = []
        while len(filled) < len(seg):
            filled.extend(motif)
        out.extend(filled[: len(seg)])
    matrix = stream_to_matrix(pw, out, p)
    return _from_matrix(f"{pw.name}_block_repeat", pw.layer, pw.suffix, matrix, pw.scale)


def zero_dominant_resample(pw: ProjectionWeights, *, target_zero_fraction: float = 0.75, seed: int) -> ProjectionWeights:
    """Synthetic matrix with elevated zero fraction; +1/-1 balanced among nonzeros."""
    if not 0.0 < target_zero_fraction < 1.0:
        raise ValueError("target_zero_fraction")
    n = pw.weights.size
    n_zero = int(round(target_zero_fraction * n))
    n_rem = n - n_zero
    if n_rem % 2 != 0:
        n_zero += 1
        n_rem = n - n_zero
    half = n_rem // 2
    vals = [0] * n_zero + [1] * half + [-1] * half
    random.Random(seed).shuffle(vals)
    matrix = np.array(vals, dtype=np.int8).reshape(pw.weights.shape)
    return _from_matrix(f"{pw.name}_zero_dom", pw.layer, pw.suffix, matrix, pw.scale)