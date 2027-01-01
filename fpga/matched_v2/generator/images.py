"""Checkpoint-backed study images (trit codes only; OP layout applied separately)."""

from __future__ import annotations

from model.checkpoint_pin import assert_primary_checkpoint_model

from fpga.p_storage.memory import (  # extraction only — not OP packing
    B2Q_I,
    B2Q_IMAGE_ID,
    B2Q_J,
    B2Q_N,
    PR16_I,
    PR16_IMAGE_ID,
    PR16_J,
    PR16_N,
    T16_I,
    T16_IMAGE_ID,
    T16_J,
    T16_N,
    b2q_trits,
    pr16_trits,
    t16_trits,
)

_IMAGES = {
    T16_IMAGE_ID: (t16_trits, T16_I, T16_J, T16_N),
    PR16_IMAGE_ID: (pr16_trits, PR16_I, PR16_J, PR16_N),
    B2Q_IMAGE_ID: (b2q_trits, B2Q_I, B2Q_J, B2Q_N),
}


def load_image_codes(image: str) -> tuple[str, list[int], int, int]:
    assert_primary_checkpoint_model()
    key = image.upper()
    if key not in _IMAGES:
        raise SystemExit(f"unknown image {image!r}; use {', '.join(_IMAGES)}")
    loader, i_ext, j_ext, n = _IMAGES[key]
    codes = loader()
    if len(codes) != n:
        raise SystemExit(f"{key} length {len(codes)} != {n}")
    return key, codes, i_ext, j_ext