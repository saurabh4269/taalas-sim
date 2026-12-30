"""Rounded ridge model digest (nanounit quantization) for cross-host T32 replay."""

from __future__ import annotations

import hashlib
import json
from decimal import ROUND_HALF_EVEN, Decimal
from typing import Any

from eval.track_c.model import TrackCPredictiveModel

NANOUNIT_SCALE = 1e9


def quantize_float_nanounit(value: float) -> int:
    scaled = Decimal(str(float(value))) * Decimal(str(NANOUNIT_SCALE))
    return int(scaled.quantize(Decimal("1"), rounding=ROUND_HALF_EVEN))


def quantize_float_list(values: list[float] | tuple[float, ...]) -> list[int]:
    return [quantize_float_nanounit(float(v)) for v in values]


def rounded_model_digest_dict(model_dict: dict[str, Any]) -> dict[str, Any]:
    out = dict(model_dict)
    for key in ("feature_mu", "feature_sigma", "target_mu", "target_sigma"):
        if key in out:
            out[key] = quantize_float_list(out[key])
    coefs_out: dict[str, list[int]] = {}
    for name, vec in (out.get("coefs") or {}).items():
        coefs_out[name] = quantize_float_list(vec)
    out["coefs"] = coefs_out
    return out


def rounded_model_digest_sha256(model: TrackCPredictiveModel) -> str:
    return rounded_model_digest_sha256_from_dict(model.to_dict())


def rounded_model_digest_sha256_from_dict(model_dict: dict[str, Any]) -> str:
    payload = rounded_model_digest_dict(model_dict)
    blob = json.dumps(payload, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(blob.encode("utf-8")).hexdigest()