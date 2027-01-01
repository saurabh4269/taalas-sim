"""Checkpoint-backed study images (trit codes only; OP layout applied separately)."""

from __future__ import annotations

from pathlib import Path

from eval.matched_v2.oracle.codec import trit_to_code
from fpga.matched_v2.generator.op_layout import build_op_layout, coeff_stream_op_rowmajor
from fpga.matched_v2.generator.wp04_rearrange import rearrange_op_stream_histogram_preserving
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

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_CKPT = ROOT / "model" / "checkpoint"

B2Q_IMAGE_ID = "B2Q"
REARRANGED_SYNTHETIC_IMAGE_ID = "REARRANGED_SYNTHETIC"

_IMAGES = {
    T16_IMAGE_ID: (t16_trits, T16_I, T16_J, T16_N),
    PR16_IMAGE_ID: (pr16_trits, PR16_I, PR16_J, PR16_N),
}


def _projection_rowmajor_codes(*, layer: int, suffix: str, module_path: str, n_in: int, n_out: int) -> list[int]:
    from eval.matched_v2.oracle.checkpoint import load_projection  # noqa: WPS433

    pw = load_projection(
        DEFAULT_CKPT,
        layer=layer,
        suffix=suffix,
        module_path=module_path,
        n_in=n_in,
        n_out=n_out,
    )
    i_dim, j_dim = pw.weights.shape
    return [trit_to_code(int(pw.weights[i, j])) for i in range(i_dim) for j in range(j_dim)]


def b2q_rowmajor_codes() -> list[int]:
    return _projection_rowmajor_codes(
        layer=2, suffix="q", module_path="self_attn.q_proj", n_in=128, n_out=128
    )


def build_rearranged_op_layout(p: int):
    _, base, i_ext, j_ext = load_image_codes("t16", p=p)
    stream = coeff_stream_op_rowmajor(base, i_extent=i_ext, j_extent=j_ext, p=p)
    rear = rearrange_op_stream_histogram_preserving(stream, p=p, block_words=64)
    from fpga.matched_v2.generator.op_layout import OpLayout, pack_words

    words = pack_words(rear, p)
    return OpLayout(
        image_id=REARRANGED_SYNTHETIC_IMAGE_ID,
        p=p,
        i_extent=i_ext,
        j_extent=j_ext,
        rowmajor_codes=tuple(int(c) & 3 for c in base),
        op_stream=tuple(rear),
        words=tuple(words),
    )


def load_image_codes(image: str, *, p: int | None = None) -> tuple[str, list[int], int, int]:
    key = image.upper().replace("-", "_")
    if key in (B2Q_IMAGE_ID, "B2_Q"):
        codes = b2q_rowmajor_codes()
        i_ext, j_ext, n = 128, 128, 128 * 128
        if len(codes) != n:
            raise SystemExit(f"{key} length {len(codes)} != {n}")
        return B2Q_IMAGE_ID, codes, i_ext, j_ext
    if key in (REARRANGED_SYNTHETIC_IMAGE_ID, "T16_REARRANGED", "WP04_REARRANGED"):
        if p is None:
            raise SystemExit("REARRANGED_SYNTHETIC requires p= for OP-block rearrangement")
        _, base, i_ext, j_ext = load_image_codes(T16_IMAGE_ID, p=p)
        return REARRANGED_SYNTHETIC_IMAGE_ID, base, i_ext, j_ext
    if key not in _IMAGES:
        known = ", ".join(sorted(_IMAGES) + [B2Q_IMAGE_ID, REARRANGED_SYNTHETIC_IMAGE_ID])
        raise SystemExit(f"unknown image {image!r}; use {known}")
    loader, i_ext, j_ext, n = _IMAGES[key]
    codes = loader()
    if len(codes) != n:
        raise SystemExit(f"{key} length {len(codes)} != {n}")
    return key, codes, i_ext, j_ext