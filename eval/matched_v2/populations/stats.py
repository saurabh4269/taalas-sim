"""Descriptive statistics for coefficient images."""

from __future__ import annotations

from collections import Counter

from fpga.p_storage.explicit_init import (
    expected_init_p_leaves,
    expected_init_s_leaves,
    init_p_leaf_init,
    init_s_plane_init,
    word_depth,
)


def trit_histogram_codes(codes: list[int]) -> dict[str, int]:
    ctr = Counter(int(c) & 3 for c in codes)
    return {str(k): ctr[k] for k in sorted(ctr)}


def distinct_init_payload_counts(coeffs: list[int], p: int, n_trits: int) -> dict[str, int]:
    depth = word_depth(n_trits, p)
    init_p: set[int] = set()
    for lane in range(p):
        groups = (depth + 31) // 32
        for group in range(groups):
            init_p.add(init_p_leaf_init(coeffs, p, n_trits, lane, group))
    init_s: set[int] = set()
    for lane in range(p):
        groups = (depth + 63) // 64
        for group in range(groups):
            for plane in (0, 1):
                init_s.add(init_s_plane_init(coeffs, p, n_trits, lane, group, plane))
    return {
        "distinct_init_p_payloads": len(init_p),
        "nominal_init_p_leaves": expected_init_p_leaves(p, depth),
        "distinct_init_s_payloads": len(init_s),
        "nominal_init_s_leaves": expected_init_s_leaves(p, depth),
    }