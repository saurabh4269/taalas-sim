"""Post-hoc fixed-template verify images (not in frozen prospective 50/50 protocol)."""

from __future__ import annotations

import hashlib

import numpy as np

from eval.matched_v2.prospective_v2.constants import I_EXTENT, J_EXTENT, N_TRITS
from eval.matched_v2.prospective_v2.images import HoldoutImageSpec

# Adversarial / coverage extension for Codex re-score 3 fix #3 (measured_eda decode cohort).
FIXED_TEMPLATE_VERIFY_IMAGE_SPECS: tuple[HoldoutImageSpec, ...] = (
    HoldoutImageSpec(
        image_id="MI2_DEG_P",
        projection="degenerate_all_pos",
        kind="degenerate_max",
        checkpoint_dir=None,
        layer=None,
        suffix=None,
        module_path=None,
        pattern_note="All +1 trits (CODE_POS everywhere); adversarial dense-positive probe.",
        falsification_boundary=True,
    ),
    HoldoutImageSpec(
        image_id="MI2_CHK_ALT",
        projection="checkerboard_pm1",
        kind="synthetic_checkerboard",
        checkpoint_dir=None,
        layer=None,
        suffix=None,
        module_path=None,
        pattern_note="128×128 checkerboard alternating +1/−1 (codes 1/2).",
    ),
    HoldoutImageSpec(
        image_id="MI2_RND_DEN",
        projection="random_dense_pm1",
        kind="synthetic_random_dense",
        checkpoint_dir=None,
        layer=None,
        suffix=None,
        module_path=None,
        pattern_note="Deterministic rng seed 0xFEED2027; each trit +1 or −1 (no zeros).",
    ),
)

_FIXED_TEMPLATE_IDS = {s.image_id for s in FIXED_TEMPLATE_VERIFY_IMAGE_SPECS}


def is_fixed_template_extension(image_id: str) -> bool:
    return image_id.upper() in _FIXED_TEMPLATE_IDS


def degenerate_pos_codes() -> list[int]:
    return [1] * N_TRITS


def checkerboard_alt_codes() -> list[int]:
    codes: list[int] = []
    for i in range(I_EXTENT):
        for j in range(J_EXTENT):
            codes.append(1 if (i + j) % 2 == 0 else 2)
    return codes


def random_dense_codes(*, seed: int = 0xFEED2027) -> list[int]:
    rng = np.random.default_rng(seed)
    return [int(rng.choice([1, 2])) for _ in range(N_TRITS)]


def resolve_extension_codes(spec: HoldoutImageSpec) -> list[int]:
    kind = spec.kind
    if kind == "degenerate_max":
        return degenerate_pos_codes()
    if kind == "synthetic_checkerboard":
        return checkerboard_alt_codes()
    if kind == "synthetic_random_dense":
        return random_dense_codes()
    raise ValueError(f"unsupported fixed-template extension kind {kind!r}")


def extension_digest(spec: HoldoutImageSpec) -> str:
    payload = bytes(int(c) & 3 for c in resolve_extension_codes(spec))
    return hashlib.sha256(payload).hexdigest()