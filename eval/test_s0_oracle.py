#!/usr/bin/env python3
"""Unit tests for the independent S0 oracle (Brief C2)."""

from __future__ import annotations

import random
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.s0_oracle import (  # noqa: E402
    E04_A_WIDTHS,
    E04_P_WIDTHS,
    PRIMARY_ANCHORS,
    VERIFY_SEEDS,
    CheckpointBundle,
    build_ip_stream,
    build_op_stream,
    compute_projection_ip,
    compute_projection_op,
    projection_accumulators_op,
    corpus_char_ids,
    golden_workload_corpus,
    iter_ip_transactions,
    iter_op_transactions,
    logical_index,
    macro_index,
    pack_trit_word,
    trits_from_word,
    verify_encoding_example,
)
from model.arch import PROJECTIONS, ir_name  # noqa: E402


def test_encoding_contract() -> None:
    verify_encoding_example()
    assert pack_trit_word([0, 1, 2, 0]) == 0x24
    assert trits_from_word(0x24, 4) == [0, 1, -1, 0]


def test_primary_checkpoint_anchors() -> None:
    ckpt = Path("model/checkpoint")
    if not ckpt.is_dir():
        raise SystemExit("skip test_s0_oracle: no model/checkpoint")
    bundle = CheckpointBundle.load(ckpt)
    assert bundle.model_sha256 == PRIMARY_ANCHORS["model_sha256"]
    assert bundle.vocab_sha256 == PRIMARY_ANCHORS["vocab_sha256"]
    assert bundle.logical_trits_sha256 == PRIMARY_ANCHORS["logical_trits_sha256"]
    assert bundle.weights_hex_sha256 == PRIMARY_ANCHORS["weights_hex_sha256"]
    assert len(bundle.projections) == 28


def test_layout_indices_independent() -> None:
    # Layer 2, gate projection corner
    li = logical_index(2, "gate", 10, 200)
    mi = macro_index(2, "gate", 10, 200)
    assert li != mi
    assert 0 <= li < 655_360
    assert 0 <= mi < 655_360


def test_op_ip_streams_all_projections() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    for pw in ckpt.projections:
        for p in (1, 8, 32, 128):
            if pw.j_dim % p == 0:
                op = build_op_stream(pw, p)
                assert len(op) == (pw.j_dim // p) * pw.i_dim
            if pw.i_dim % p == 0:
                ip = build_ip_stream(pw, p)
                assert len(ip) == pw.j_dim * (pw.i_dim // p)


def test_projection_shapes() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    seen = {pw.suffix for pw in ckpt.projections}
    assert seen == {s for s, _, _, _ in PROJECTIONS}
    for layer in range(4):
        for suffix, _, n_in, n_out in PROJECTIONS:
            pw = next(p for p in ckpt.projections if p.name == ir_name(layer, suffix))
            assert pw.weights.shape == (n_in, n_out)


def test_projection_numerics_basis() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = ckpt.projections[0]
    nz_row = next(i for i in range(pw.i_dim) if np.any(pw.weights[i, :] != 0))
    vec = [0] * pw.i_dim
    vec[nz_row] = 127
    _q, acc, _amax = projection_accumulators_op(pw, vec, p=1, act_bits=8)
    assert any(v != 0 for v in acc)
    out = compute_projection_op(pw, vec, p=1, act_bits=8)
    assert len(out) == pw.j_dim


def test_golden_corpus() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    corpus = golden_workload_corpus(ckpt.vocab_itos)
    assert len(corpus) == 8 * 4
    counts = {length: 0 for length in (1, 4, 17, 32, 64, 128, 159, 160)}
    for length, repeat, ids in corpus:
        counts[length] += 1
        assert len(ids) == length
        corpus_char_ids(ckpt.vocab_itos, length, repeat)
    assert all(v == 4 for v in counts.values())


def test_board_corpus_fixed_model() -> None:
    """Simulated Q16 logits for primary board corpus (not measured board)."""
    from fpga.fixed import FixedModel

    ckpt = CheckpointBundle.load("model/checkpoint")
    try:
        fx = FixedModel.from_checkpoint(str(ckpt.path))
    except ModuleNotFoundError:
        print("skip board corpus (ankhdjet not installed)")
        return
    corpus = golden_workload_corpus(ckpt.vocab_itos)
    for length, _repeat, ids in corpus[:4]:
        cache = [{"k": [], "v": []} for _ in range(4)]
        for i, tok in enumerate(ids):
            fx.step_logits(tok, i, cache)


def test_fixed_py_dequant_alignment_sample() -> None:
    from eval.s0_oracle import compare_fixed_py_discrepancy

    try:
        import fpga.fixed  # noqa: F401
    except ModuleNotFoundError:
        print("skip fixed.py compare (ankhdjet not installed)")
        return

    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = ckpt.projections[0]
    row = [0] * pw.i_dim
    row[0] = 64
    acc = sum(int(pw.weights[0, j]) * 64 for j in range(pw.j_dim))
    sample = compare_fixed_py_discrepancy(acc, pw.scale, 64)
    assert sample["rtl_limited"] == sample["fixed_py"]


def test_randomized_op_transactions() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "q" and p.layer == 0)
    p = 8
    txs = list(iter_op_transactions(pw, p))
    for seed in VERIFY_SEEDS:
        rng = random.Random(seed)
        for _ in range(200):
            tx = txs[rng.randrange(len(txs))]
            trits = trits_from_word(tx.trit_word, p)
            a = rng.randint(-127, 127)
            partial = sum(t * a for t in trits)
            expect = sum(
                int(pw.weights[tx.input_index, tx.output_index + k]) * a for k in range(p)
            )
            assert partial == expect


def test_e04_width_grid_smoke() -> None:
    ckpt = CheckpointBundle.load("model/checkpoint")
    pw = next(p for p in ckpt.projections if p.suffix == "down")
    for p in E04_P_WIDTHS:
        if pw.i_dim % p == 0 and pw.j_dim % p == 0:
            activations = [((i % 5) - 2) * 40 for i in range(pw.i_dim)]
            op = compute_projection_op(pw, activations, p=p, act_bits=8)
            ip = compute_projection_ip(pw, activations, p=p, act_bits=8)
            assert len(op) == pw.j_dim and len(ip) == pw.j_dim
    for ab in E04_A_WIDTHS:
        lo = -(1 << (ab - 1))
        hi = (1 << (ab - 1)) - 1
        activations = [hi if i % 2 == 0 else lo for i in range(pw.i_dim)]
        compute_projection_op(pw, activations, p=8, act_bits=ab)


def main() -> None:
    test_encoding_contract()
    test_primary_checkpoint_anchors()
    test_layout_indices_independent()
    test_op_ip_streams_all_projections()
    test_projection_shapes()
    test_projection_numerics_basis()
    test_golden_corpus()
    test_board_corpus_fixed_model()
    test_fixed_py_dequant_alignment_sample()
    test_randomized_op_transactions()
    test_e04_width_grid_smoke()
    print("test_s0_oracle ok")


if __name__ == "__main__":
    main()