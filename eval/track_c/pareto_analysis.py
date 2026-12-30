#!/usr/bin/env python3
"""Per-image, per-P resource vs timing Pareto points (measured_eda receipts)."""

from __future__ import annotations

import json
from collections import defaultdict
from pathlib import Path
from typing import Any, Iterable, Sequence

from eval.track_c.model import FAMILY_ORDER
from eval.track_c.tournament import measured_row

ROOT = Path(__file__).resolve().parents[2]


def _pareto_mask(xs: Sequence[float], ys: Sequence[float], *, minimize_x: bool, maximize_y: bool) -> list[bool]:
    """Non-dominated mask: xs are LUT/df; ys are fmax."""
    n = len(xs)
    on_front = [True] * n
    for i in range(n):
        if not on_front[i]:
            continue
        for j in range(n):
            if i == j or not on_front[j]:
                continue
            better_x = xs[j] < xs[i] if minimize_x else xs[j] > xs[i]
            equal_x = xs[j] == xs[i]
            better_y = ys[j] > ys[i] if maximize_y else ys[j] < ys[i]
            if (better_x or equal_x) and better_y and (better_x or better_y):
                on_front[i] = False
                break
    return on_front


def pareto_points_at_p(
    receipts: Sequence[dict[str, Any]],
    *,
    image_id: str,
    read_parallelism_p: int,
    seed: int | None = 7,
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for rec in receipts:
        if str(rec.get("image_id") or "") != image_id:
            continue
        if int(rec.get("read_parallelism_p") or 0) != read_parallelism_p:
            continue
        style = str(rec.get("storage_style") or "").lower()
        if style == "free" or style not in FAMILY_ORDER:
            continue
        if seed is not None and (rec.get("seed") or {}).get("implementation") != seed:
            continue
        m = measured_row(rec)
        rows.append(
            {
                "image_id": image_id,
                "read_parallelism_p": read_parallelism_p,
                "seed": (rec.get("seed") or {}).get("implementation"),
                "storage_style": style,
                "slice_lutx": m["slice_lutx"],
                "ramb36_equiv": m["ramb36_equiv"],
                "routed_fmax_mhz": m["routed_fmax_mhz"],
                "df_max": m["df_max"],
                "label": m["label"],
            }
        )
    if not rows:
        return rows
    lutxs = [r["slice_lutx"] for r in rows]
    fmaxs = [r["routed_fmax_mhz"] for r in rows]
    lut_front = _pareto_mask(lutxs, fmaxs, minimize_x=True, maximize_y=True)
    dfs = [r["df_max"] for r in rows]
    df_front = _pareto_mask(dfs, fmaxs, minimize_x=True, maximize_y=True)
    for r, lf, df in zip(rows, lut_front, df_front):
        r["on_pareto_lut_fmax"] = lf
        r["on_pareto_df_fmax"] = df
    return rows


def pareto_bundle(
    receipts: Iterable[dict[str, Any]],
    *,
    images: Sequence[str] = ("T2", "T16"),
    widths: Sequence[int] = (4, 8, 16, 32, 64),
    seed: int = 7,
) -> dict[str, Any]:
    pool = list(receipts)
    by_slice: dict[str, list[dict[str, Any]]] = {}
    for image in images:
        for p in widths:
            key = f"{image}|P{p}"
            pts = pareto_points_at_p(pool, image_id=image, read_parallelism_p=p, seed=seed)
            if pts:
                by_slice[key] = pts
    return {
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "reference_seed": seed,
        "slices": by_slice,
    }


def write_pareto_bundle(
    receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path,
    cohort: str = "clean_v1",
) -> dict[str, Path]:
    doc = pareto_bundle(receipts)
    out_dir.mkdir(parents=True, exist_ok=True)
    path = out_dir / f"pareto_resource_timing_{cohort}.json"
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return {"pareto_json": path}