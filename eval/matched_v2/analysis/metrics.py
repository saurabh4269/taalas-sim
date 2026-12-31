"""Metric layers for Δ_C (coefficient change) and Δ_S (seed change) — WP12 §Required analysis."""

from __future__ import annotations

import math
from typing import Any, Mapping, Sequence

from eval.track_c.geometry_invariance import ROUTED_COORDS, _coord_bundle, _coords_match

# Analysis layers (every number must carry an evidence_label downstream).
METRIC_LAYERS: tuple[str, ...] = (
    "yosys_primitives",  # derived from yosys_synth_cells when present
    "packed_lutx",
    "packed_ffx",
    "bram18",
    "bram36",
    "occupied_lut_positions",
    "lut_pairing",  # placeholder when pairing evidence absent
    "routed_fmax_mhz",
    "routing_share_pct",
)

LAYER_EVIDENCE_LABEL: dict[str, str] = {
    "yosys_primitives": "measured_eda yosys_synth_cells",
    "packed_lutx": "measured_eda routed_physical_bels",
    "packed_ffx": "measured_eda routed_physical_bels",
    "bram18": "measured_eda routed_physical_bels",
    "bram36": "measured_eda routed_physical_bels",
    "occupied_lut_positions": "measured_eda post-place physical_census",
    "lut_pairing": "measured_eda unverified",
    "routed_fmax_mhz": "nextpnr-timed measured_eda",
    "routing_share_pct": "measured_eda critical_path_breakdown",
}


def metric_vector(receipt: dict[str, Any]) -> dict[str, Any]:
    coords = _coord_bundle(receipt)
    res = receipt.get("resources") or {}
    yosys = (res.get("yosys_synth_cells") or {}).get("cells_by_type") or res.get("cells_by_type") or {}
    return {
        "packed_lutx": float(coords["slice_lutx"]),
        "packed_ffx": float(coords["slice_ffx"]),
        "bram18": float(coords["ramb18e1"]),
        "bram36": float(coords["ramb36e1"]),
        "occupied_lut_positions": coords.get("occupied_lut_positions"),
        "lut_pairing": None,
        "routed_fmax_mhz": float(coords["routed_fmax_mhz"]),
        "routing_share_pct": coords.get("routing_share_pct"),
        "yosys_primitives": dict(yosys) if yosys else None,
        "coordinates_bundle": coords,
    }


def delta_coefficient_change(
    receipt_a: dict[str, Any],
    receipt_b: dict[str, Any],
    *,
    layer: str,
) -> dict[str, Any]:
    """Δ_C = m(B) - m(A) for matched (P, family, seed)."""
    va = metric_vector(receipt_a)
    vb = metric_vector(receipt_b)
    return _delta_layers(va, vb, contrast="delta_C", layer=layer)


def delta_seed_change(
    receipt_anchor: dict[str, Any],
    receipt_alt: dict[str, Any],
    *,
    layer: str,
) -> dict[str, Any]:
    """Δ_S = m(s') - m(s) for fixed image."""
    va = metric_vector(receipt_anchor)
    vb = metric_vector(receipt_alt)
    return _delta_layers(va, vb, contrast="delta_S", layer=layer)


def coordinates_match_exact(
    receipt_a: dict[str, Any],
    receipt_b: dict[str, Any],
) -> tuple[bool, dict[str, bool]]:
    ca = _coord_bundle(receipt_a)
    cb = _coord_bundle(receipt_b)
    return _coords_match(ca, cb)


def _delta_layers(
    va: Mapping[str, Any],
    vb: Mapping[str, Any],
    *,
    contrast: str,
    layer: str,
) -> dict[str, Any]:
    a, b = va.get(layer), vb.get(layer)
    out: dict[str, Any] = {
        "contrast": contrast,
        "layer": layer,
        "evidence_label": LAYER_EVIDENCE_LABEL.get(layer, "measured_eda"),
        "value_a": a,
        "value_b": b,
        "delta": None,
        "abs_delta": None,
        "equal": None,
    }
    if layer == "yosys_primitives":
        out["equal"] = a == b if a is not None and b is not None else None
        return out
    if a is None and b is None:
        out["equal"] = True
        return out
    if a is None or b is None:
        out["equal"] = False
        return out
    if isinstance(a, float) and isinstance(b, float):
        d = b - a
        out["delta"] = round(d, 6)
        out["abs_delta"] = round(abs(d), 6)
        out["equal"] = abs(d) < 0.5 if layer != "routed_fmax_mhz" else abs(d) <= 1e-6
        return out
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        d = float(b) - float(a)
        out["delta"] = d
        out["abs_delta"] = abs(d)
        out["equal"] = int(a) == int(b)
        return out
    out["equal"] = a == b
    return out


def summarize_abs_deltas(
    rows: Sequence[dict[str, Any]],
    *,
    layer: str = "routed_fmax_mhz",
) -> dict[str, Any]:
    vals = [
        r["abs_delta"]
        for r in rows
        if r.get("layer") == layer and r.get("abs_delta") is not None
    ]
    if not vals:
        return {"n": 0, "mean_abs": None, "max_abs": None}
    return {
        "n": len(vals),
        "mean_abs": round(sum(vals) / len(vals), 4),
        "max_abs": round(max(vals), 4),
        "layer": layer,
        "evidence_label": LAYER_EVIDENCE_LABEL.get(layer, "measured_eda"),
    }