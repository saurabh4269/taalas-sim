"""Checkpoint-backed study images (trit codes only; OP layout applied separately)."""

from __future__ import annotations

from pathlib import Path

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
    digest_trits,
    pr16_trits,
    t16_trits,
)

B2Q_IMAGE_ID = "B2Q"
# geometry_reuse_v1 holdout: same 128×128 shape as T16; coefficients from private .codes only.
B2Q_LOGICAL_TRITS_SHA256 = (
    "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
)

_IMAGES = {
    T16_IMAGE_ID: (t16_trits, T16_I, T16_J, T16_N),
    PR16_IMAGE_ID: (pr16_trits, PR16_I, PR16_J, PR16_N),
    B2Q_IMAGE_ID: (None, T16_I, T16_J, T16_N),
}


def load_scheduled_codes_file(path: Path) -> list[int]:
    """WP04 frozen OP-scheduled stream (one byte per coefficient, codes 0..2)."""
    return [int(b) & 3 for b in Path(path).read_bytes()]


def load_image_codes(
    image: str, *, codes_file: Path | None = None
) -> tuple[str, list[int], int, int]:
    key = image.upper().replace("-", "_")
    if key == "B2_Q":
        key = B2Q_IMAGE_ID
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
    if key == B2Q_IMAGE_ID:
        if codes_file is None or not codes_file.is_file():
            raise SystemExit(
                "image b2_q requires --image-codes-file (private per-attempt .codes; no checkpoint fallback)"
            )
        codes = load_scheduled_codes_file(codes_file)
        dig = digest_trits(codes)
        if dig != B2Q_LOGICAL_TRITS_SHA256:
            raise SystemExit(
                f"b2_q codes digest {dig} != sealed holdout {B2Q_LOGICAL_TRITS_SHA256}"
            )
    else:
        assert loader is not None
        codes = loader()
    if len(codes) != n:
        raise SystemExit(f"{key} length {len(codes)} != {n}")
    return key, codes, i_ext, j_ext