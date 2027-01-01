"""WP04 histogram-preserving OP-stream rearrangement (per-lane sort within 64-word blocks)."""

from __future__ import annotations

from collections.abc import Sequence


def rearrange_op_stream_histogram_preserving(
    op_stream: Sequence[int],
    *,
    p: int,
    block_words: int = 64,
) -> list[int]:
    """Within each consecutive ``block_words`` packed words, sort each lane's codes."""
    stream = [int(c) & 3 for c in op_stream]
    if len(stream) % p != 0:
        raise ValueError(f"stream length {len(stream)} not divisible by P={p}")
    n_words = len(stream) // p
    for block_start in range(0, n_words, block_words):
        block_end = min(block_start + block_words, n_words)
        for lane in range(p):
            idxs = [
                block_start * p + (w - block_start) * p + lane
                for w in range(block_start, block_end)
            ]
            vals = [stream[i] for i in idxs]
            vals.sort()
            for i, v in zip(idxs, vals):
                stream[i] = v
    return stream