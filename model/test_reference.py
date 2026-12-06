"""Integer-contract tests. No checkpoint and no simulator required."""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from ankhdjet.reference.mac import ternary_matmul

from model.arch import FANIN_LIMIT, PROJECTIONS, ternary_weight_count
from model.reference import TinyModel, act_quant, random_model, signed_mvm, unsigned_mvm


def test_weight_count() -> None:
    assert ternary_weight_count() == 655_360


def test_two_pass_matches_product_and_ankhdjet() -> None:
    rng = np.random.default_rng(1)
    for _suffix, _path, n_in, n_out in PROJECTIONS:
        weights = rng.choice(np.array([-1, 0, 1], dtype=np.int8), size=(n_in, n_out))
        signed = rng.integers(-127, 128, size=n_in)
        got = signed_mvm(weights, signed)
        direct = signed.astype(np.int64) @ weights.astype(np.int64)
        assert np.array_equal(got, direct)
        unsigned = rng.integers(0, 128, size=n_in)
        ours = unsigned_mvm(weights, unsigned)
        theirs = ternary_matmul(weights, unsigned, k_bits=8)
        assert np.array_equal(ours, theirs)


def test_int16_bound() -> None:
    assert FANIN_LIMIT * 127 <= 32767
    assert (FANIN_LIMIT + 1) * 127 > 32767
    weights = np.ones((256, 1), dtype=np.int8)
    activation = np.full(256, 127, dtype=np.int64)
    acc = signed_mvm(weights, activation)
    assert acc[0] == 256 * 127
    try:
        signed_mvm(np.ones((259, 1), dtype=np.int8), np.full(259, 127))
    except ValueError:
        pass
    else:
        raise AssertionError("fan-in 259 should be refused")


def test_act_quant_range() -> None:
    x = np.array([[3.0, -3.0, 0.0], [0.0, 0.0, 0.0]])
    q, scale = act_quant(x)
    assert q.dtype == np.int32
    assert np.all(q >= -127) and np.all(q <= 127)
    assert q[0, 0] == 127 and q[0, 1] == -127 and q[0, 2] == 0
    assert q[1, 0] == 0
    assert scale.shape == (2, 1)


def test_cached_matches_parallel() -> None:
    model = random_model(seed=2)
    ids = [0, 1, 2, 3, 1, 4, 0, 2]
    parallel = model.forward_parallel(ids)
    cached = model.forward(ids)
    if not np.allclose(parallel, cached, rtol=1e-5, atol=1e-4):
        raise AssertionError(
            f"cached decode drifted, max abs {(parallel - cached).max()}"
        )
    assert np.array_equal(np.argmax(parallel, axis=-1), np.argmax(cached, axis=-1))


def test_checkpoint_roundtrip() -> None:
    ckpt = ROOT / "model" / "checkpoint" / "model.safetensors"
    if not ckpt.exists():
        print("skip checkpoint roundtrip (not trained yet)")
        return
    model = TinyModel.from_checkpoint(ckpt.parent)
    assert sum(w.size for w in model.W.values()) == 655_360
    import json

    acc = ROOT / "results" / "model_accuracy.json"
    if acc.is_file():
        data = json.loads(acc.read_text())
        gens = data.get("generations") or []
        prompt = gens[0]["prompt"] if gens else "once upon a time"
    else:
        prompt = "once upon a time"
    out = model.generate(prompt, 8)
    assert out.startswith(prompt)
    print("checkpoint generate:", out.replace("\n", " / "))


def main() -> None:
    test_weight_count()
    test_two_pass_matches_product_and_ankhdjet()
    test_int16_bound()
    test_act_quant_range()
    test_cached_matches_parallel()
    test_checkpoint_roundtrip()
    print("reference tests passed")


if __name__ == "__main__":
    main()
