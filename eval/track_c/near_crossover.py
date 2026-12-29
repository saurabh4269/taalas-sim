#!/usr/bin/env python3
"""Find (P, family) corners where cross-family fmax gap < per-family seed swing."""

from __future__ import annotations

import json
import statistics
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.matrix import TRACK_C_STORAGE_ARMS

ROOT = Path(__file__).resolve().parents[2]
REPLICATION_PS = (8, 16, 32)
BASELINE_SEEDS = (7, 13, 29)
STYLE_TO_LABEL = {style: label for label, style in TRACK_C_STORAGE_ARMS}


@dataclass(frozen=True)
class Corner:
    image_id: str
    attempt: str
    read_parallelism_p: int
    storage_style: str

    @property
    def storage_label(self) -> str:
        return STYLE_TO_LABEL.get(self.storage_style, self.storage_style)

    def key(self) -> str:
        return f"{self.attempt}:P{self.read_parallelism_p}:{self.storage_style}"


def _load_fmax(path: Path) -> float | None:
    if not path.is_file():
        return None
    doc = json.loads(path.read_text())
    val = (doc.get("resources") or {}).get("routed_fmax_mhz")
    return float(val) if val is not None else None


def _receipt_path(attempt: str, p: int, style: str, seed: int) -> Path:
    return ROOT / "results" / f"p_storage_P{p}_{style}_s{seed}_{attempt}.json"


def per_family_seed_swing(attempt: str, p: int, seeds: Sequence[int] = BASELINE_SEEDS) -> dict[str, float]:
    out: dict[str, float] = {}
    for _label, style in TRACK_C_STORAGE_ARMS:
        vals: list[float] = []
        for s in seeds:
            f = _load_fmax(_receipt_path(attempt, p, style, s))
            if f is not None:
                vals.append(f)
        if len(vals) >= 2:
            out[style] = max(vals) - min(vals)
    return out


def cross_family_gap_at_seed(attempt: str, p: int, seed: int) -> float | None:
    means: list[float] = []
    for _label, style in TRACK_C_STORAGE_ARMS:
        f = _load_fmax(_receipt_path(attempt, p, style, seed))
        if f is not None:
            means.append(f)
    if len(means) < 2:
        return None
    return max(means) - min(means)


def near_crossover_corners(
    attempts: Sequence[tuple[str, str]] = (
        ("PILOT7", "pilot7_clean_v1"),
        ("T2", "t2_clean_v1"),
    ),
    *,
    pilot7_seeds: Sequence[int] = BASELINE_SEEDS,
    t2_reference_attempt: str = "pilot7_clean_v1",
    max_corners: int = 5,
    always_include: Sequence[Corner] = (),
) -> list[dict[str, Any]]:
    """Rank corners where family-mean gap at the replication width is below seed swing."""
    always_keys = {c.key() for c in always_include}
    ranked: list[tuple[float, dict[str, Any]]] = []

    for image_id, attempt in attempts:
        for p in REPLICATION_PS:
            if image_id == "T2":
                gap = cross_family_gap_at_seed(attempt, p, seed=7)
                if gap is None:
                    continue
                ref_swing = max(per_family_seed_swing(t2_reference_attempt, p, pilot7_seeds).values() or [0.0])
            else:
                swings = per_family_seed_swing(attempt, p, pilot7_seeds)
                family_means: dict[str, float] = {}
                for _label, style in TRACK_C_STORAGE_ARMS:
                    vals: list[float] = []
                    for s in pilot7_seeds:
                        f = _load_fmax(_receipt_path(attempt, p, style, s))
                        if f is not None:
                            vals.append(f)
                    if vals:
                        family_means[style] = statistics.fmean(vals)
                if len(family_means) < 2:
                    continue
                gap = max(family_means.values()) - min(family_means.values())
                ref_swing = max(swings.values()) if swings else 0.0

            if image_id == "T2":
                styles_iter = [style for _lbl, style in TRACK_C_STORAGE_ARMS]
                swing_by_style = dict.fromkeys(styles_iter, ref_swing)
            else:
                swing_by_style = per_family_seed_swing(attempt, p, pilot7_seeds)

            for style, swing in swing_by_style.items():
                if gap >= swing:
                    continue
                corner = Corner(image_id=image_id, attempt=attempt, read_parallelism_p=p, storage_style=style)
                score = swing - gap
                ranked.append(
                    (
                        score,
                        {
                            "image_id": image_id,
                            "attempt": attempt,
                            "read_parallelism_p": p,
                            "storage_style": style,
                            "storage_label": corner.storage_label,
                            "cross_family_gap_mhz": round(gap, 2),
                            "family_seed_swing_mhz": round(swing, 2),
                            "margin_mhz": round(score, 2),
                            "forced": corner.key() in always_keys,
                        },
                    )
                )

    ranked.sort(key=lambda t: (-t[0], t[1]["read_parallelism_p"], t[1]["storage_style"]))
    seen: set[str] = set()
    selected: list[dict[str, Any]] = []
    for corner in always_include:
        row = next((r for _, r in ranked if r["attempt"] == corner.attempt and r["read_parallelism_p"] == corner.read_parallelism_p and r["storage_style"] == corner.storage_style), None)
        if row is None:
            row = {
                "image_id": corner.image_id,
                "attempt": corner.attempt,
                "read_parallelism_p": corner.read_parallelism_p,
                "storage_style": corner.storage_style,
                "storage_label": corner.storage_label,
                "forced": True,
            }
        else:
            row = {**row, "forced": True}
        k = corner.key()
        if k not in seen:
            seen.add(k)
            selected.append(row)

    for _score, row in ranked:
        k = f"{row['attempt']}:P{row['read_parallelism_p']}:{row['storage_style']}"
        if k in seen:
            continue
        seen.add(k)
        selected.append(row)
        if len(selected) >= max_corners:
            break

    return selected[:max_corners]


def default_seed10_corners() -> list[Corner]:
    """Paper replication set: P8 BRAM plus top near-crossover margins from pilot7/t2."""
    mandatory = Corner("PILOT7", "pilot7_clean_v1", 8, "bram")
    ranked = near_crossover_corners(always_include=(mandatory,), max_corners=20)
    # One corner per (attempt, P) after mandatory list — avoids five T2 P16 duplicates.
    selected: list[Corner] = [mandatory]
    seen_p: set[tuple[str, int]] = {(mandatory.attempt, mandatory.read_parallelism_p)}
    for row in ranked:
        if row.get("forced"):
            continue
        key = (str(row["attempt"]), int(row["read_parallelism_p"]))
        if key in seen_p:
            continue
        seen_p.add(key)
        selected.append(
            Corner(
                str(row["image_id"]),
                str(row["attempt"]),
                int(row["read_parallelism_p"]),
                str(row["storage_style"]),
            )
        )
        if len(selected) >= 5:
            break
    return selected