"""Expected weight transactions for OP schedule (S0 §4.1)."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Iterator

from eval.matched_v2.oracle.checkpoint import ProjectionMatrix
from eval.matched_v2.oracle.streams import pack_op_words


@dataclass(frozen=True)
class WeightTransaction:
    projection: str
    p: int
    word_addr: int
    trit_word: int
    input_index: int
    group_index: int
    output_base: int
    first: bool
    last: bool
    tag: int


def iter_op_transactions(
    pw: ProjectionMatrix, p: int, *, tag_base: int = 0
) -> Iterator[WeightTransaction]:
    words = pack_op_words(pw, p)
    i_dim, j_dim = pw.weights.shape
    groups = j_dim // p
    tag = tag_base
    total = groups * i_dim
    n = 0
    for g in range(groups):
        for i in range(i_dim):
            waddr = g * i_dim + i
            n += 1
            yield WeightTransaction(
                projection=pw.name,
                p=p,
                word_addr=waddr,
                trit_word=words[waddr],
                input_index=i,
                group_index=g,
                output_base=g * p,
                first=(n == 1),
                last=(n == total),
                tag=tag,
            )
            tag += 1