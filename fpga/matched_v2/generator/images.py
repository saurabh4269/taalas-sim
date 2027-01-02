"""Checkpoint-backed study images (trit codes only; OP layout applied separately)."""

from __future__ import annotations

from pathlib import Path

from eval.matched_v2.oracle.codec import trit_to_code
from fpga.matched_v2.generator.op_layout import build_op_layout, coeff_stream_op_rowmajor
from fpga.matched_v2.generator.wp04_rearrange import rearrange_op_stream_histogram_preserving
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

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_CKPT = ROOT / "model" / "checkpoint"

B2Q_IMAGE_ID = "B2Q"
B2Q_LOGICAL_TRITS_SHA256 = (
    "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
)
REARRANGED_SYNTHETIC_IMAGE_ID = "REARRANGED_SYNTHETIC"

_IMAGES = {
    T16_IMAGE_ID: (t16_trits, T16_I, T16_J, T16_N),
    PR16_IMAGE_ID: (pr16_trits, PR16_I, PR16_J, PR16_N),
    B2Q_IMAGE_ID: (None, T16_I, T16_J, T16_N),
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


def load_scheduled_codes_file(path: Path) -> list[int]:
    """WP04 frozen OP-scheduled stream (one byte per coefficient, codes 0..2)."""
    return [int(b) & 3 for b in Path(path).read_bytes()]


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


def load_image_codes(
    image: str,
    *,
    p: int | None = None,
    codes_file: Path | None = None,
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
    if key in (REARRANGED_SYNTHETIC_IMAGE_ID, "T16_REARRANGED", "WP04_REARRANGED"):
        if p is None:
            raise SystemExit("REARRANGED_SYNTHETIC requires p= for OP-block rearrangement")
        _, base, i_ext, j_ext = load_image_codes(T16_IMAGE_ID, p=p)
        return REARRANGED_SYNTHETIC_IMAGE_ID, base, i_ext, j_ext
    if key not in _IMAGES:
        known = ", ".join(sorted(_IMAGES) + [B2Q_IMAGE_ID, REARRANGED_SYNTHETIC_IMAGE_ID])
        raise SystemExit(f"unknown image {image!r}; use {known}")
    loader, i_ext, j_ext, n = _IMAGES[key]
    if key == B2Q_IMAGE_ID:
        if codes_file is not None and codes_file.is_file():
            codes = load_scheduled_codes_file(codes_file)
            dig = digest_trits(codes)
            if dig != B2Q_LOGICAL_TRITS_SHA256:
                raise SystemExit(
                    f"b2_q codes digest {dig} != sealed holdout {B2Q_LOGICAL_TRITS_SHA256}"
                )
        else:
            codes = b2q_rowmajor_codes()
    else:
        assert loader is not None
        codes = loader()
    if len(codes) != n:
        raise SystemExit(f"{key} length {len(codes)} != {n}")
    return key, codes, i_ext, j_ext