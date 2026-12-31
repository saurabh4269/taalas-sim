#!/usr/bin/env python3
"""Bootstrap helpers for Track C holdout scoring (row vs workload-clustered)."""

from __future__ import annotations

import random
import statistics
from typing import Any, Callable, Sequence

BOOTSTRAP_REPS = 10_000


def bootstrap_mean_ci(
    values: Sequence[float],
    *,
    reps: int = BOOTSTRAP_REPS,
    alpha: float = 0.05,
    seed: int = 0,
    method: str = "bootstrap_percentile_mean_row",
) -> dict[str, Any]:
    vals = [float(v) for v in values]
    n = len(vals)
    if n == 0:
        return {
            "n": 0,
            "mean": None,
            "ci95_low": None,
            "ci95_high": None,
            "bootstrap_reps": reps,
            "method": method,
        }
    if n == 1:
        return {
            "n": 1,
            "mean": vals[0],
            "ci95_low": vals[0],
            "ci95_high": vals[0],
            "bootstrap_reps": reps,
            "method": method,
        }
    rng = random.Random(seed)
    samples: list[float] = []
    for _ in range(reps):
        draw = [vals[rng.randrange(n)] for _ in range(n)]
        samples.append(statistics.fmean(draw))
    samples.sort()
    lo = samples[int((alpha / 2) * reps)]
    hi = samples[int((1 - alpha / 2) * reps) - 1]
    return {
        "n": n,
        "mean": float(statistics.fmean(vals)),
        "ci95_low": float(lo),
        "ci95_high": float(hi),
        "bootstrap_reps": reps,
        "method": method,
    }


def bootstrap_mean_ci_clustered(
    clusters: Sequence[Sequence[float]],
    *,
    reps: int = BOOTSTRAP_REPS,
    alpha: float = 0.05,
    seed: int = 0,
    method: str = "bootstrap_percentile_mean_clustered",
) -> dict[str, Any]:
    """Resample clusters with replacement; each draw includes all points in selected clusters."""
    nonempty = [list(c) for c in clusters if c]
    if not nonempty:
        return bootstrap_mean_ci([], reps=reps, alpha=alpha, seed=seed, method=method)
    flat = [v for c in nonempty for v in c]
    if len(nonempty) == 1 and len(flat) == 1:
        return bootstrap_mean_ci(flat, reps=reps, alpha=alpha, seed=seed, method=method)
    rng = random.Random(seed)
    k = len(nonempty)
    samples: list[float] = []
    for _ in range(reps):
        pooled: list[float] = []
        for _ in range(k):
            pooled.extend(nonempty[rng.randrange(k)])
        samples.append(statistics.fmean(pooled))
    samples.sort()
    lo = samples[int((alpha / 2) * reps)]
    hi = samples[int((1 - alpha / 2) * reps) - 1]
    return {
        "n": len(flat),
        "n_clusters": k,
        "mean": float(statistics.fmean(flat)),
        "ci95_low": float(lo),
        "ci95_high": float(hi),
        "bootstrap_reps": reps,
        "method": method,
    }


def workload_clusters_from_scored(
    scored: Sequence[dict[str, Any]],
    value_fn: Callable[[dict[str, Any]], float],
) -> list[list[float]]:
    from collections import defaultdict

    buckets: dict[tuple[int, int], list[float]] = defaultdict(list)
    for row in scored:
        p = int(row.get("read_parallelism_p") or 0)
        seed = int(row.get("implementation_seed") or 0)
        buckets[(p, seed)].append(value_fn(row))
    return [buckets[k] for k in sorted(buckets)]


def width_clusters_from_scored(
    scored: Sequence[dict[str, Any]],
    value_fn: Callable[[dict[str, Any]], float],
) -> list[list[float]]:
    """Cluster by read_parallelism_p (all seeds/families at a width move together)."""
    from collections import defaultdict

    buckets: dict[int, list[float]] = defaultdict(list)
    for row in scored:
        p = int(row.get("read_parallelism_p") or 0)
        buckets[p].append(value_fn(row))
    return [buckets[k] for k in sorted(buckets)]


def dual_bootstrap_mae_with_width_cluster(
    scored: Sequence[dict[str, Any]],
    *,
    seed: int = 0,
) -> dict[str, Any]:
    """Workload-cluster primary CIs plus width-cluster sensitivity (PR16 post-hoc)."""
    dual = dual_bootstrap_mae(scored, seed=seed)
    lut_w = width_clusters_from_scored(
        scored, lambda r: float(r["abs_error"]["slice_lutx"])
    )
    fmax_w = width_clusters_from_scored(
        scored, lambda r: float(r["abs_error"]["routed_fmax_mhz"])
    )
    dual["slice_lutx_mae"]["width_cluster_sensitivity"] = bootstrap_mean_ci_clustered(
        lut_w,
        seed=seed + 10,
        method="bootstrap_percentile_mean_clustered_width",
    )
    dual["routed_fmax_mhz_mae"]["width_cluster_sensitivity"] = bootstrap_mean_ci_clustered(
        fmax_w,
        seed=seed + 11,
        method="bootstrap_percentile_mean_clustered_width",
    )
    dual["estimand"] = {
        "workload_cluster": (
            "Resample (read_parallelism_p, implementation_seed) clusters with replacement; "
            "each draw keeps all families at the selected workloads."
        ),
        "width_cluster_sensitivity": (
            "Resample read_parallelism_p clusters with replacement; all seeds and families "
            "at a selected width move together."
        ),
        "row_bootstrap": "IID resample of scored rows (secondary; ignores correlation).",
    }
    return dual


def dual_bootstrap_mae(
    scored: Sequence[dict[str, Any]],
    *,
    seed: int = 0,
) -> dict[str, Any]:
    lut_vals = [float(r["abs_error"]["slice_lutx"]) for r in scored]
    fmax_vals = [float(r["abs_error"]["routed_fmax_mhz"]) for r in scored]
    lut_clusters = workload_clusters_from_scored(
        scored, lambda r: float(r["abs_error"]["slice_lutx"])
    )
    fmax_clusters = workload_clusters_from_scored(
        scored, lambda r: float(r["abs_error"]["routed_fmax_mhz"])
    )
    return {
        "slice_lutx_mae": {
            "primary": bootstrap_mean_ci_clustered(
                lut_clusters, seed=seed, method="bootstrap_percentile_mean_clustered_workload"
            ),
            "secondary_row_bootstrap": bootstrap_mean_ci(
                lut_vals, seed=seed + 1, method="bootstrap_percentile_mean_row"
            ),
        },
        "routed_fmax_mhz_mae": {
            "primary": bootstrap_mean_ci_clustered(
                fmax_clusters, seed=seed + 2, method="bootstrap_percentile_mean_clustered_workload"
            ),
            "secondary_row_bootstrap": bootstrap_mean_ci(
                fmax_vals, seed=seed + 3, method="bootstrap_percentile_mean_row"
            ),
        },
    }