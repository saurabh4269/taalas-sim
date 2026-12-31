#!/usr/bin/env python3
"""Exact two-sided Wilcoxon signed-rank for small n (no scipy)."""

from __future__ import annotations

import math
from itertools import product
from typing import Any, Sequence


def wilcoxon_signed_rank_two_sided(
    diffs: Sequence[float],
    *,
    exact_max_n: int = 25,
) -> dict[str, Any]:
    """Signed-rank on nonzero diffs; exact enumeration when n_nonzero <= exact_max_n."""
    nonzero = [(i, d) for i, d in enumerate(diffs) if d != 0.0]
    nnz = len(nonzero)
    if nnz < 1:
        return {
            "n_nonzero": 0,
            "statistic_w_plus": 0.0,
            "p_value_two_sided": 1.0,
            "method": "wilcoxon_signed_rank_exact",
        }

    abs_vals = sorted({abs(d) for _, d in nonzero})
    tie_rank: dict[float, float] = {}
    r = 1.0
    i = 0
    while i < len(abs_vals):
        j = i
        while j < len(abs_vals) and abs_vals[j] == abs_vals[i]:
            j += 1
        avg = sum(range(int(r), int(r) + (j - i))) / (j - i)
        for k in range(i, j):
            tie_rank[abs_vals[k]] = avg
        r += j - i
        i = j

    w_pos = 0.0
    for _, d in nonzero:
        rank = tie_rank[abs(d)]
        if d > 0:
            w_pos += rank

    if nnz <= exact_max_n:
        counts: dict[float, float] = {}
        for signs in product((-1, 1), repeat=nnz):
            wp = 0.0
            for sign, (_, d) in zip(signs, nonzero, strict=True):
                rank = tie_rank[abs(d)]
                if d > 0 and sign > 0:
                    wp += rank
                elif d < 0 and sign < 0:
                    wp += rank
            counts[wp] = counts.get(wp, 0.0) + 1.0 / (2**nnz)
        tail = sum(p for wp, p in counts.items() if wp <= w_pos) / (sum(counts.values()) or 1.0)
        upper = sum(p for wp, p in counts.items() if wp >= w_pos) / (sum(counts.values()) or 1.0)
        p_two = min(1.0, 2.0 * min(tail, upper))
        return {
            "n_nonzero": nnz,
            "statistic_w_plus": round(w_pos, 4),
            "p_value_two_sided": round(p_two, 6),
            "method": "wilcoxon_signed_rank_exact",
        }

    mu = nnz * (nnz + 1) / 4.0
    sigma2 = nnz * (nnz + 1) * (2 * nnz + 1) / 24.0
    z = (w_pos - mu) / (math.sqrt(sigma2) if sigma2 > 0 else 1.0)
    p_two = 2.0 * (1.0 - 0.5 * (1.0 + math.erf(abs(z) / math.sqrt(2.0))))
    return {
        "n_nonzero": nnz,
        "statistic_w_plus": round(w_pos, 4),
        "p_value_two_sided": round(min(1.0, max(0.0, p_two)), 6),
        "method": "wilcoxon_signed_rank_normal_approx",
    }