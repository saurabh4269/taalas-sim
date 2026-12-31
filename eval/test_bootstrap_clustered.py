#!/usr/bin/env python3
"""Clustered bootstrap sanity checks."""

from __future__ import annotations

from eval.bootstrap_track_c import bootstrap_mean_ci, bootstrap_mean_ci_clustered


def test_clustered_ci_differs_from_row_when_clusters_correlated() -> None:
    # Two clusters with very different means; row bootstrap treats 4 iid points.
    clusters = [[100.0, 100.0], [0.0, 0.0]]
    flat = [100.0, 100.0, 0.0, 0.0]
    c = bootstrap_mean_ci_clustered(clusters, reps=500, seed=1)
    r = bootstrap_mean_ci(flat, reps=500, seed=1)
    assert c["n_clusters"] == 2
    assert c["mean"] == 50.0
    assert c["ci95_low"] is not None and c["ci95_high"] is not None
    assert r["mean"] == 50.0
    # Clustered resampling should often hit only one cluster → wider CI.
    assert (c["ci95_high"] - c["ci95_low"]) >= (r["ci95_high"] - r["ci95_low"]) - 1e-6


if __name__ == "__main__":
    test_clustered_ci_differs_from_row_when_clusters_correlated()
    print("ok")