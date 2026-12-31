#!/usr/bin/env python3
"""Factorial matrix generation and ownership partitions for parallel dispatch."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Iterator

from fpga.matched_v2.runner.cell import (
    MATRIX_IMAGES,
    MATRIX_SEEDS,
    MATRIX_WIDTHS,
    PLACEMENT_SEEDS_WP08,
    STORAGE_FAMILIES,
    CellSpec,
)
from fpga.matched_v2.runner.estimate import estimate_wall_time


def parse_seed_list(text: str) -> tuple[int, ...]:
    parts = [p.strip() for p in text.replace(" ", ",").split(",") if p.strip()]
    return tuple(sorted({int(p) for p in parts}))


def build_matrix(
    *,
    images: tuple[str, ...] = MATRIX_IMAGES,
    widths: tuple[int, ...] = MATRIX_WIDTHS,
    families: tuple[str, ...] = STORAGE_FAMILIES,
    seeds: tuple[int, ...] = MATRIX_SEEDS,
) -> list[CellSpec]:
    out: list[CellSpec] = []
    for image in images:
        for p in widths:
            for family in families:
                for seed in seeds:
                    out.append(
                        CellSpec(
                            image_id=image,
                            family=family,
                            p=p,
                            implementation_seed=seed,
                        )
                    )
    return out


def build_core_matrix() -> list[CellSpec]:
    """90-cell primary factorial: 2 images × 3 widths × 5 families × 3 seeds."""
    return build_matrix()


def build_matrix_manifest(
    *,
    cells: list[CellSpec] | None = None,
    seconds_per_cell: float | None = None,
    vm_counts: tuple[int, ...] = (1, 5, 10, 15),
) -> dict[str, Any]:
    cells = cells if cells is not None else build_core_matrix()
    rows = [c.to_dict() for c in cells]
    payload = json.dumps(rows, sort_keys=True, separators=(",", ":"))
    doc: dict[str, Any] = {
        "schema_version": "matched-v2-dispatch-manifest-v1",
        "campaign": "matched_v2_core",
        "cell_count": len(rows),
        "manifest_sha256": hashlib.sha256(payload.encode()).hexdigest(),
        "cells": rows,
    }
    if seconds_per_cell is not None:
        doc["runtime_estimates"] = {
            str(n): estimate_wall_time(cells, seconds_per_cell=seconds_per_cell, vm_count=n)
            for n in vm_counts
        }
    return doc


def partition_by_family_width(cells: Iterable[CellSpec]) -> dict[str, list[dict[str, Any]]]:
    """WP07-style blocks: one worker owns all image×seed cells for (family, P)."""
    blocks: dict[str, list[dict[str, Any]]] = {}
    for cell in cells:
        key = f"{cell.family}_P{cell.p}"
        blocks.setdefault(key, []).append(cell.to_dict())
    for key in blocks:
        blocks[key].sort(key=lambda r: (r["image_id"], r["implementation_seed"]))
    return blocks


def partition_round_robin(cells: list[CellSpec], n_workers: int) -> list[list[dict[str, Any]]]:
    buckets: list[list[dict[str, Any]]] = [[] for _ in range(max(1, n_workers))]
    for i, cell in enumerate(cells):
        buckets[i % len(buckets)].append(cell.to_dict())
    return buckets


def write_dispatch_manifest(
    path: Path,
    *,
    cells: list[CellSpec] | None = None,
    seconds_per_cell: float | None = 43.0,
    vm_counts: tuple[int, ...] = (1, 5, 10, 15),
) -> dict[str, Any]:
    cells = cells if cells is not None else build_core_matrix()
    doc = build_matrix_manifest(
        cells=cells,
        seconds_per_cell=seconds_per_cell,
        vm_counts=vm_counts,
    )
    doc["partitions"] = {
        "by_family_width": partition_by_family_width(cells),
        "worker_count_15": partition_round_robin(cells, 15),
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return doc