"""Regression: size descriptor sensitivity uses training normalization (Codex #9)."""

from __future__ import annotations

from eval.track_c.analysis import load_multi_image_calibration_pool
from eval.track_c.evaluation_membership import load_membership_docs
from eval.track_c.size_descriptor_sensitivity import _mae_on_rows


def test_size_descriptor_raw_vs_log2_differ_on_t32() -> None:
    cal = load_multi_image_calibration_pool()
    t32 = load_membership_docs("t32_holdout")
    prod_log2 = _mae_on_rows(cal, t32, size_feature="log2_n_trits")
    raw = _mae_on_rows(cal, t32, size_feature="n_trits")
    assert raw["slice_lutx_mae"] != prod_log2["slice_lutx_mae"]
    assert raw["routed_fmax_mhz_mae"] != prod_log2["routed_fmax_mhz_mae"]