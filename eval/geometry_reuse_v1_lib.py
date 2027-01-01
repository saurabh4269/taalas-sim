#!/usr/bin/env python3
"""Shared constants and T16 reference resolution for geometry_reuse_v1."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]

COHORT = "geometry_reuse_v1"
HOLDOUT_IMAGE_ID = "B2Q"
REFERENCE_IMAGE_ID = "T16"
REFERENCE_ATTEMPT = "t16_clean_v1"
IMPLEMENTATION_ATTEMPT = "geometry_reuse_v1"

WIDTHS_P = (8, 32, 64)
IMPLEMENTATION_SEEDS = (7, 13, 29)
STORAGE_STYLES = ("bram", "dist", "init_p", "init_s", "logic_inferred")
NON_LOGIC_STYLES = ("bram", "dist", "init_p", "init_s")
LOGIC_STYLE = "logic_inferred"

OPENXC7_PIN = "openXC7/toolchain-nix@68a64b2137d6229599ae149f43c8dfa43235cd26"

B2Q_PROJECTION = "b2_q"
B2Q_N_TRITS = 16_384
B2Q_LOGICAL_TRITS_SHA256 = (
    "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
)
T16_LOGICAL_TRITS_SHA256 = (
    "858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8"
)
PRIMARY_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)


def t16_receipt_path(root: Path, *, p: int, style: str, seed: int) -> Path:
    return root / "results" / f"p_storage_P{p}_{style}_s{seed}_{REFERENCE_ATTEMPT}.json"


def holdout_receipt_path(root: Path, *, p: int, style: str, seed: int) -> Path:
    return root / "sealed" / COHORT / f"seed{seed}" / f"p_storage_P{p}_{style}_s{seed}_{IMPLEMENTATION_ATTEMPT}.json"


def load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def packed_triplet(doc: dict[str, Any]) -> tuple[int, int, float] | None:
    res = doc.get("resources") or {}
    rb = res.get("routed_physical_bels") or {}
    lutx = rb.get("slice_lutx", res.get("slice_lutx"))
    ffx = rb.get("slice_ffx")
    if ffx is None:
        ffx = res.get("ff")
    bram = rb.get("ramb36e1")
    if bram is None:
        bram = res.get("ramb36_equiv")
    if lutx is None or ffx is None or bram is None:
        return None
    return int(lutx), int(ffx), float(bram)


def resolve_t16_reference(
    root: Path, *, p: int, style: str, seed: int
) -> tuple[Path | None, dict[str, Any] | None, str]:
    """Return (path, receipt, resolution_tag)."""
    direct = t16_receipt_path(root, p=p, style=style, seed=seed)
    if direct.is_file():
        return direct, load_json(direct), "direct_receipt"
    if style in NON_LOGIC_STYLES:
        fallback = t16_receipt_path(root, p=p, style=style, seed=7)
        if fallback.is_file():
            return fallback, load_json(fallback), "seed7_packed_invariance_fallback"
    return None, None, "missing_reference"


def prediction_key(*, p: int, style: str, seed: int) -> str:
    return f"P{p}|{style}|s{seed}"


def build_predictions(root: Path) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for p in WIDTHS_P:
        for style in STORAGE_STYLES:
            for seed in IMPLEMENTATION_SEEDS:
                ref_path, ref_doc, resolution = resolve_t16_reference(
                    root, p=p, style=style, seed=seed
                )
                entry: dict[str, Any] = {
                    "key": prediction_key(p=p, style=style, seed=seed),
                    "p": p,
                    "storage_style": style,
                    "implementation_seed": seed,
                    "reference_resolution": resolution,
                    "reference_receipt": (
                        str(ref_path.relative_to(root)) if ref_path else None
                    ),
                }
                if ref_doc is not None:
                    trip = packed_triplet(ref_doc)
                    if trip is not None:
                        lutx, ffx, bram = trip
                        entry["predicted"] = {
                            "slice_lutx": lutx,
                            "slice_ffx": ffx,
                            "ramb36_equiv": bram,
                            "timing_label": "nextpnr_timed on T16 reference (not scored)",
                            "routed_fmax_mhz": (
                                (ref_doc.get("resources") or {}).get("routed_fmax_mhz")
                            ),
                        }
                    routed = (ref_doc.get("routing") or {}).get("status") == "completed" or (
                        ref_doc.get("resources") or {}
                    ).get("wire_overuse") == 0
                    entry["reference_route_completed"] = bool(
                        ref_doc.get("route_completed")
                        or (ref_doc.get("routing") or {}).get("completed")
                        or routed
                    )
                rows.append(entry)
    return {"prediction_rows": rows}