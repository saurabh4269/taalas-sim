"""Checkpoint-backed study images (trit codes only; OP layout applied separately)."""

from __future__ import annotations

from fpga.p_storage.memory import (  # extraction only — not OP packing
    PR16_I,
    PR16_IMAGE_ID,
    PR16_J,
    PR16_N,
    T16_I,
    T16_IMAGE_ID,
    T16_J,
    T16_N,
    pr16_trits,
    t16_trits,
)

_IMAGES = {
    T16_IMAGE_ID: (t16_trits, T16_I, T16_J, T16_N),
    PR16_IMAGE_ID: (pr16_trits, PR16_I, PR16_J, PR16_N),
}


def load_image_codes(image: str) -> tuple[str, list[int], int, int]:
    key = image.upper()
    if key.startswith("MI2_"):
        from eval.matched_v2.prospective_v2.constants import I_EXTENT, J_EXTENT, N_TRITS
        from eval.matched_v2.prospective_v2.images import resolve_codes, spec_by_id

        spec = spec_by_id(key)
        codes = resolve_codes(spec)
        if len(codes) != N_TRITS:
            raise SystemExit(f"{key} length {len(codes)} != {N_TRITS}")
        return key, codes, I_EXTENT, J_EXTENT
    if key not in _IMAGES:
        raise SystemExit(f"unknown image {image!r}; use {', '.join(_IMAGES)}")
    loader, i_ext, j_ext, n = _IMAGES[key]
    codes = loader()
    if len(codes) != n:
        raise SystemExit(f"{key} length {len(codes)} != {n}")
    return key, codes, i_ext, j_ext