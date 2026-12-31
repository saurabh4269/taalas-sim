#!/usr/bin/env python3
"""Receipt loaders: historical linear-layout series and matched_v2 manifest (immutable commit pins)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Callable

from eval.matched_v2.analysis.keys import CellKey
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL, MATCHED_V2_CORRECTED
from eval.receipts import load_receipt
from eval.track_c.geometry_invariance import load_pr16_receipt, load_t16_receipt
from eval.track_c.prospective_v1 import IMPLEMENTATION_SEEDS, WIDTHS_P

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_RESULTS = ROOT / "results"
DEFAULT_MATCHED_V2_RESULTS = ROOT / "results" / "matched_v2"

HISTORICAL_ATTEMPTS = {
    "PILOT7": "pilot7_clean_v1",
    "T2": "t2_clean_v1",
    "T16": "t16_clean_v1",
}

NON_LOGIC_FAMILIES = ("init_p", "init_s", "bram", "dist")
ALL_FAMILIES = NON_LOGIC_FAMILIES + ("logic_inferred",)


def load_manifest(manifest_path: Path) -> dict[str, Any]:
    """Load an immutable matched_v2 dispatch or analysis manifest (JSON)."""
    doc = json.loads(manifest_path.read_text(encoding="utf-8"))
    doc["_manifest_path"] = str(manifest_path)
    return doc


def load_from_manifest_cell(manifest: dict[str, Any], cell: dict[str, Any]) -> dict[str, Any] | None:
    """Resolve one manifest cell to a receipt on disk (matched_v2 results tree)."""
    rel = cell.get("receipt_path") or cell.get("path")
    if not rel:
        return None
    path = Path(rel)
    if not path.is_absolute():
        base = Path(manifest.get("results_root") or DEFAULT_MATCHED_V2_RESULTS)
        path = base / path
    if not path.is_file():
        return None
    doc = load_receipt(path)
    doc["_path"] = str(path)
    doc["_series"] = MATCHED_V2_CORRECTED
    return doc


LoaderFn = Callable[[int, str, int], dict[str, Any] | None]


def historical_pilot7_loader(results_dir: Path | None = None) -> LoaderFn:
    root = results_dir or DEFAULT_RESULTS
    tag = HISTORICAL_ATTEMPTS["PILOT7"]

    def load(p: int, style: str, seed: int) -> dict[str, Any] | None:
        path = root / f"p_storage_P{p}_{style}_s{seed}_{tag}.json"
        if not path.is_file():
            return None
        doc = load_receipt(path)
        doc["_path"] = str(path)
        doc["_series"] = LINEAR_LAYOUT_HISTORICAL
        doc["_image_id"] = "PILOT7"
        return doc

    return load


def historical_t2_loader(results_dir: Path | None = None) -> LoaderFn:
    root = results_dir or DEFAULT_RESULTS
    tag = HISTORICAL_ATTEMPTS["T2"]

    def load(p: int, style: str, seed: int) -> dict[str, Any] | None:
        path = root / f"p_storage_P{p}_{style}_s{seed}_{tag}.json"
        if not path.is_file():
            return None
        doc = load_receipt(path)
        doc["_path"] = str(path)
        doc["_series"] = LINEAR_LAYOUT_HISTORICAL
        doc["_image_id"] = "T2"
        return doc

    return load


def historical_t16_loader(results_dir: Path | None = None) -> LoaderFn:
    def load(p: int, style: str, seed: int) -> dict[str, Any] | None:
        doc = load_t16_receipt(p, style, seed)
        if doc:
            doc["_series"] = LINEAR_LAYOUT_HISTORICAL
            doc["_image_id"] = "T16"
        return doc

    return load


def historical_pr16_loader(results_dir: Path | None = None) -> LoaderFn:
    def load(p: int, style: str, seed: int) -> dict[str, Any] | None:
        doc = load_pr16_receipt(p, style, seed)
        if doc:
            doc["_series"] = LINEAR_LAYOUT_HISTORICAL
            doc["_image_id"] = "PR16"
        return doc

    return load


def enumerate_historical_cells(
    *,
    image_id: str,
    widths: tuple[int, ...] = WIDTHS_P,
    seeds: tuple[int, ...] = IMPLEMENTATION_SEEDS,
    families: tuple[str, ...] = ALL_FAMILIES,
) -> list[CellKey]:
    tag = HISTORICAL_ATTEMPTS.get(image_id)
    if image_id in ("T16", "PR16"):
        tag = "t16_clean_v1" if image_id == "T16" else "pr16_prospective_v1"
    out: list[CellKey] = []
    for seed in seeds:
        for p in widths:
            for fam in families:
                out.append(
                    CellKey(
                        image_id=image_id,
                        read_parallelism_p=p,
                        storage_style=fam,
                        implementation_seed=seed,
                        attempt_tag=tag,
                    )
                )
    return out