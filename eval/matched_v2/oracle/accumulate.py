"""Signed A8 OP projection reference (independent lane accumulation)."""

from __future__ import annotations

from typing import Sequence

from eval.matched_v2.oracle.checkpoint import ProjectionMatrix
from eval.matched_v2.oracle.codec import trits_from_word
from eval.matched_v2.oracle.streams import pack_op_words

SIGNED_A8_PROBE = (-128, -127, -1, 0, 1, 127)


def contribution_op(trits: Sequence[int], activation: int) -> int:
    a = int(activation)
    return sum(int(t) * a for t in trits)


def projection_op_int32(
    pw: ProjectionMatrix,
    activations: Sequence[int],
    p: int,
) -> list[int]:
    if len(activations) != pw.i_dim:
        raise ValueError("activation length")
    acc = [0] * pw.j_dim
    words = pack_op_words(pw, p)
    i_dim = pw.i_dim
    for g in range(pw.j_dim // p):
        for i in range(i_dim):
            waddr = g * i_dim + i
            trits = trits_from_word(words[waddr], p)
            act = int(activations[i])
            for k in range(p):
                acc[g * p + k] += trits[k] * act
    return acc


def projection_via_transactions(
    pw: ProjectionMatrix,
    activations: Sequence[int],
    p: int,
) -> list[int]:
    """Cross-check: accumulate only through unpacked transaction words."""
    acc = [0] * pw.j_dim
    from eval.matched_v2.oracle.transactions import iter_op_transactions

    for tx in iter_op_transactions(pw, p):
        trits = trits_from_word(tx.trit_word, p)
        act = int(activations[tx.input_index])
        for k in range(p):
            acc[tx.output_base + k] += trits[k] * act
    return acc