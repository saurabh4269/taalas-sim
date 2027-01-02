"""Holdout image catalog (16384 trits, 128×128 geometry)."""

from __future__ import annotations

import hashlib
from dataclasses import dataclass
from pathlib import Path
from typing import Literal

import numpy as np

from eval.matched_v2.oracle.checkpoint import ProjectionMatrix, load_projection
from eval.matched_v2.oracle.codec import trit_to_code
from eval.matched_v2.prospective_v2.constants import I_EXTENT, J_EXTENT, N_TRITS, ROOT

ImageKind = Literal[
    "trained_unused_projection",
    "sparse_checkpoint",
    "synthetic_structured",
    "degenerate",
    "degenerate_max",
    "synthetic_checkerboard",
    "synthetic_random_dense",
]


@dataclass(frozen=True)
class HoldoutImageSpec:
    image_id: str
    projection: str
    kind: ImageKind
    checkpoint_dir: Path | None
    layer: int | None
    suffix: str | None
    module_path: str | None
    pattern_note: str
    falsification_boundary: bool = False


def _digest_codes(codes: list[int]) -> str:
    payload = bytes(int(c) & 3 for c in codes)
    return hashlib.sha256(payload).hexdigest()


def _codes_from_pw(pw: ProjectionMatrix) -> list[int]:
    return [trit_to_code(int(pw.weights[i, j])) for i in range(pw.i_dim) for j in range(pw.j_dim)]


def _load_checkpoint_projection(
    ckpt: Path, *, layer: int, suffix: str, module_path: str
) -> list[int]:
    pw = load_projection(
        ckpt,
        layer=layer,
        suffix=suffix,
        module_path=module_path,
        n_in=I_EXTENT,
        n_out=J_EXTENT,
    )
    codes = _codes_from_pw(pw)
    if len(codes) != N_TRITS:
        raise ValueError(f"{pw.name}: {len(codes)} trits")
    return codes


def synthetic_block_codes(block: int = 8) -> list[int]:
    """Repeating 8×8 {-1,0,1} tile, row-major 128×128."""
    rng = np.random.default_rng(0xA11CE)
    tile = rng.integers(0, 3, size=(block, block), dtype=np.int64)
    codes: list[int] = []
    for i in range(I_EXTENT):
        for j in range(J_EXTENT):
            codes.append(int(tile[i % block, j % block]))
    return codes


def degenerate_zero_codes() -> list[int]:
    return [0] * N_TRITS


HOLDOUT_IMAGE_SPECS: tuple[HoldoutImageSpec, ...] = (
    HoldoutImageSpec(
        image_id="MI2_B0K",
        projection="b0_k",
        kind="trained_unused_projection",
        checkpoint_dir=ROOT / "model" / "checkpoint",
        layer=0,
        suffix="k",
        module_path="self_attn.k_proj",
        pattern_note="Primary checkpoint layer-0 K projection; not T16/PR16/B2Q q_proj holdouts.",
    ),
    HoldoutImageSpec(
        image_id="MI2_B3Q",
        projection="b3_q",
        kind="trained_unused_projection",
        checkpoint_dir=ROOT / "model" / "checkpoint",
        layer=3,
        suffix="q",
        module_path="self_attn.q_proj",
        pattern_note="Primary checkpoint layer-3 Q projection (unused in prior geometry-reuse holdouts).",
    ),
    HoldoutImageSpec(
        image_id="MI2_SPQ",
        projection="b0_q",
        kind="sparse_checkpoint",
        checkpoint_dir=ROOT / "model" / "checkpoint_sparse",
        layer=0,
        suffix="q",
        module_path="self_attn.q_proj",
        pattern_note="Pinned sparse checkpoint (`model/checkpoint_sparse`); substitutes absent second HF checkpoint.",
    ),
    HoldoutImageSpec(
        image_id="MI2_SYN_BLK",
        projection="synthetic_block8",
        kind="synthetic_structured",
        checkpoint_dir=None,
        layer=None,
        suffix=None,
        module_path=None,
        pattern_note="Deterministic 8×8 tile repeat at 128×128 (structured regularity probe).",
    ),
    HoldoutImageSpec(
        image_id="MI2_DEG_Z",
        projection="degenerate_zero",
        kind="degenerate",
        checkpoint_dir=None,
        layer=None,
        suffix=None,
        module_path=None,
        pattern_note="All-zero coefficients; preregistered constant-folding falsification boundary.",
        falsification_boundary=True,
    ),
)


def resolve_codes(spec: HoldoutImageSpec) -> list[int]:
    if spec.kind == "degenerate_max":
        from eval.matched_v2.prospective_v2.fixed_template_extension import degenerate_pos_codes

        return degenerate_pos_codes()
    if spec.kind == "synthetic_checkerboard":
        from eval.matched_v2.prospective_v2.fixed_template_extension import checkerboard_alt_codes

        return checkerboard_alt_codes()
    if spec.kind == "synthetic_random_dense":
        from eval.matched_v2.prospective_v2.fixed_template_extension import random_dense_codes

        return random_dense_codes()
    if spec.kind == "synthetic_structured":
        return synthetic_block_codes()
    if spec.kind == "degenerate":
        return degenerate_zero_codes()
    if spec.checkpoint_dir is None or spec.layer is None:
        raise ValueError(spec.image_id)
    return _load_checkpoint_projection(
        spec.checkpoint_dir,
        layer=spec.layer,
        suffix=str(spec.suffix),
        module_path=str(spec.module_path),
    )


def image_record(spec: HoldoutImageSpec) -> dict:
    codes = resolve_codes(spec)
    digest = _digest_codes(codes)
    zero_frac = codes.count(0) / len(codes)
    return {
        "image_id": spec.image_id,
        "projection": spec.projection,
        "kind": spec.kind,
        "n_trits": len(codes),
        "inputs": I_EXTENT,
        "outputs": J_EXTENT,
        "logical_trits_sha256": digest,
        "zero_fraction": round(zero_frac, 6),
        "pattern_note": spec.pattern_note,
        "falsification_boundary": spec.falsification_boundary,
        "checkpoint_dir": str(spec.checkpoint_dir.relative_to(ROOT)) if spec.checkpoint_dir else None,
    }


def all_image_records() -> list[dict]:
    return [image_record(s) for s in HOLDOUT_IMAGE_SPECS]


def spec_by_id(image_id: str) -> HoldoutImageSpec:
    from eval.matched_v2.prospective_v2.fixed_template_extension import (
        FIXED_TEMPLATE_VERIFY_IMAGE_SPECS,
    )

    key = image_id.upper()
    for s in HOLDOUT_IMAGE_SPECS + FIXED_TEMPLATE_VERIFY_IMAGE_SPECS:
        if s.image_id == key:
            return s
    raise KeyError(image_id)