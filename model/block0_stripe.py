"""2B4T block-0 down projection: int16 stripe vs int64 oracle (software only)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
RESULT = ROOT / "results" / "compile_bitnet_block0.json"
MACRO_ROWS = 64


def _hierarchical_int16(weights: np.ndarray, activation: np.ndarray) -> np.ndarray:
    """Accumulate in 64-row stripes (matches mask macro row height)."""
    w = np.asarray(weights, dtype=np.int8)
    a = np.asarray(activation, dtype=np.int64)
    fan_in, fan_out = w.shape
    acc = np.zeros(fan_out, dtype=np.int64)
    for r0 in range(0, fan_in, MACRO_ROWS):
        r1 = min(fan_in, r0 + MACRO_ROWS)
        stripe = (a[r0:r1, None] * w[r0:r1, :]).sum(axis=0)
        stripe16 = stripe.astype(np.int16)
        acc += stripe16.astype(np.int64)
    return acc


def _full_int16(weights: np.ndarray, activation: np.ndarray) -> np.ndarray:
    w = np.asarray(weights, dtype=np.int8)
    a = np.asarray(activation, dtype=np.int64)
    prod = a @ w.astype(np.int64)
    return prod.astype(np.int16).astype(np.int64)


def _int64_oracle(weights: np.ndarray, activation: np.ndarray) -> np.ndarray:
    return np.asarray(activation, dtype=np.int64) @ np.asarray(weights, dtype=np.int64)


def run_stripe_check() -> dict:
    meta = json.loads(RESULT.read_text())
    down = next(x for x in meta["int16_overflow_layers"] if x["layer"] == "b0_down")
    fan_in = int(down["fan_in"])
    worst_bound = int(down["max_column_magnitude"])
    assert fan_in * 127 >= worst_bound

    rng = np.random.default_rng(0)
    weights = rng.choice(np.array([-1, 0, 1], dtype=np.int8), size=(fan_in, 8))
    col_sums = np.abs(weights).sum(axis=0)
    j = int(np.argmax(col_sums))
    weights[:, j] = 1
    act = np.full(fan_in, 127, dtype=np.int64)

    oracle = _int64_oracle(weights, act)
    hi16 = _hierarchical_int16(weights, act)
    flat16 = _full_int16(weights, act)

    return {
        "source": str(RESULT.relative_to(ROOT)),
        "layer": "b0_down",
        "fan_in": fan_in,
        "worst_case_bound_all_plus_ones": fan_in * 127,
        "recorded_max_column_magnitude": worst_bound,
        "test_column_weight_sum": int(col_sums[j]),
        "oracle_int64_max_abs": int(np.max(np.abs(oracle))),
        "hierarchical_int16_matches_int64": bool(np.array_equal(hi16, oracle)),
        "flat_int16_wraps": bool(not np.array_equal(flat16, oracle)),
        "flat_int16_max_abs": int(np.max(np.abs(flat16))),
    }


def main() -> None:
    report = run_stripe_check()
    out = ROOT / "results" / "block0_stripe_check.json"
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(f"wrote {out}")
    assert report["hierarchical_int16_matches_int64"]
    assert report["flat_int16_wraps"]


if __name__ == "__main__":
    main()