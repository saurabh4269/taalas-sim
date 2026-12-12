#!/usr/bin/env python3
"""Software oracle: OP schedule matches checkpoint matmul for all 28 projections."""

from __future__ import annotations

import random
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.proj_op_reference import (
    all_projection_cases,
    checkpoint_weights,
    load_weight_mem,
    op_int32_accumulate,
)
from fpga.fixed import mvm, quant
from model.reference import TinyModel

BUNDLE = ROOT / "runs" / "tiny" / "bundle"


def _load_model() -> TinyModel:
    if not BUNDLE.is_dir():
        raise SystemExit("missing runs/tiny/bundle; run make compile")
    ckpt = ROOT / "model" / "checkpoint"
    if ckpt.is_dir():
        return TinyModel.from_checkpoint(ckpt)
    return TinyModel.from_checkpoint(ROOT / "runs" / "tiny")


def test_all_projections_random() -> None:
    model = _load_model()
    wmem = load_weight_mem(model)
    rng = random.Random(101)
    cases = all_projection_cases()
    assert len(cases) == 28
    for case in cases:
        W = checkpoint_weights(model, case["layer"], case["suffix"])
        for _ in range(32):
            x = [rng.randint(-127, 127) for _ in range(case["n_in"])]
            qv, _am = quant(x)
            expect = [int(v) for v in mvm(W, qv)]
            for p in (1, 8, 16, 32):
                got = op_int32_accumulate(
                    wmem,
                    case["mbase"],
                    case["gc8"],
                    case["n_in"],
                    case["n_out"],
                    qv,
                    p,
                )
                if got != expect:
                    raise AssertionError(
                        f"L{case['layer']} {case['suffix']} P={p} mismatch "
                        f"maxdiff={max(abs(a-b) for a,b in zip(got,expect))}"
                    )


def test_basis_vectors() -> None:
    model = _load_model()
    wmem = load_weight_mem(model)
    cases = all_projection_cases()
    for case in cases:
        W = checkpoint_weights(model, case["layer"], case["suffix"])
        for dim in range(case["n_in"]):
            qv = [0] * case["n_in"]
            qv[dim] = 127
            expect = [int(v) for v in mvm(W, qv)]
            got = op_int32_accumulate(
                wmem,
                case["mbase"],
                case["gc8"],
                case["n_in"],
                case["n_out"],
                qv,
                32,
            )
            if got != expect:
                raise AssertionError(f"basis L{case['layer']} {case['suffix']} dim={dim}")
        qv = [127] * case["n_in"]
        expect = [int(v) for v in mvm(W, qv)]
        got = op_int32_accumulate(
            wmem, case["mbase"], case["gc8"], case["n_in"], case["n_out"], qv, 8
        )
        if got != expect:
            raise AssertionError(f"max L{case['layer']} {case['suffix']}")


def main() -> None:
    test_all_projections_random()
    test_basis_vectors()
    print("test_proj_op ok (measured_software)")


if __name__ == "__main__":
    main()