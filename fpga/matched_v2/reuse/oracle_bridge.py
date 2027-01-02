#!/usr/bin/env python3
"""Bridge to WP01 oracle (cursor/fccm-matched-v2-wp01) when present; else historical digests."""

from __future__ import annotations

import importlib.util
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]


def _historical_linear_digest(image: str) -> str:
    from fpga.p_storage.memory import image_n_trits, t16_digest, pr16_digest  # noqa: WPS433

    image = image.upper()
    if image == "T16":
        return t16_digest()
    if image == "PR16":
        return pr16_digest()
    raise ValueError(f"unsupported image {image!r}")


def wp01_available() -> bool:
    try:
        return importlib.util.find_spec("eval.matched_v2.oracle.digests") is not None
    except ModuleNotFoundError:
        return False


def expected_logical_trits_sha256(image: str, *, layout: str = "historical_linear") -> dict[str, Any]:
    """Return digest metadata for coefficient oracle comparison."""
    image = image.upper()
    if layout != "historical_linear":
        return {"label": "derived", "error": f"layout {layout!r} not wired in EXT2 bridge yet"}
    if wp01_available():
        from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q  # noqa: WPS433
        from eval.matched_v2.oracle.digests import historical_logical_trits_hextext_sha256  # noqa: WPS433
        from eval.matched_v2.oracle.streams import linear_code_stream  # noqa: WPS433

        ckpt = ROOT / "model" / "checkpoint"
        if image == "T16":
            codes = linear_code_stream(load_t16_b0_q(ckpt))
        else:
            codes = linear_code_stream(load_pr16_b1_q(ckpt))
        dig = historical_logical_trits_hextext_sha256(codes)
        return {
            "label": "derived",
            "source": "eval.matched_v2.oracle",
            "layout": layout,
            "logical_trits_sha256": dig,
        }
    dig = _historical_linear_digest(image)
    return {
        "label": "derived",
        "source": "fpga.p_storage.memory",
        "layout": layout,
        "logical_trits_sha256": dig,
    }


def weights_hex_path(image: str) -> Path:
    key = image.lower()
    if key == "t16":
        return ROOT / "fpga" / "gen" / "p_storage" / "t16_trits.hex"
    if key == "pr16":
        return ROOT / "fpga" / "gen" / "p_storage" / "pr16_trits.hex"
    raise ValueError(f"unknown image {image}")


def emit_image_arg(image: str) -> str:
    return image.lower()