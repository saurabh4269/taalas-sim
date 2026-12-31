"""S0 §4.1 output-parallel OP coefficient streams."""

from __future__ import annotations

from eval.s0_oracle import ProjectionWeights, trit_to_code
from fpga.p_storage.layout import pack_words


def row_major_codes(pw: ProjectionWeights) -> list[int]:
    i_dim, j_dim = pw.weights.shape
    out: list[int] = []
    for i in range(i_dim):
        for j in range(j_dim):
            out.append(trit_to_code(int(pw.weights[i, j])))
    return out


def op_scheduled_coefficients(pw: ProjectionWeights, p: int) -> list[int]:
    """Flat code stream: groups g, rows i, lanes k → W[i, g*P+k]."""
    if p <= 0 or pw.j_dim % p != 0:
        raise ValueError(f"illegal P={p} for {pw.name}")
    i_dim, j_dim = pw.weights.shape
    groups = j_dim // p
    coeffs: list[int] = []
    for g in range(groups):
        for i in range(i_dim):
            for k in range(p):
                coeffs.append(trit_to_code(int(pw.weights[i, g * p + k])))
    if len(coeffs) != i_dim * j_dim:
        raise ValueError("coefficient count mismatch")
    return coeffs


def op_packed_words(pw: ProjectionWeights, p: int) -> list[int]:
    return pack_words(op_scheduled_coefficients(pw, p), p)