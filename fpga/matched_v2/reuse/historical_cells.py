#!/usr/bin/env python3
"""Historical linear-layout cells for EXT2 feasibility (pre-WP02 corrected RTL)."""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
MANIFEST = Path(__file__).resolve().parent / "historical_cells.json"

# Historical cohort labels (row-major / coeff_stream_linear), not S0 OP schedule.
HISTORICAL_ATTEMPTS: dict[str, str] = {
    "T16": "t16_clean_v1",
    "PR16": "pr16_prospective_v1",
}

INIT_CONTENT_FAMILIES = ("bram", "lutram", "init_p", "init_s")
FAMILY_TO_LEGACY_STYLE: dict[str, str] = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}

FEASIBILITY_P = 8
FEASIBILITY_SEED = 7
OPENXC7_PIN = "68a64b2137d6229599ae149f43c8dfa43235cd26"
DEVICE = "xc7a200t-sbg484-1"
CLK_NS = 10.0


@dataclass(frozen=True)
class HistoricalCell:
    image_id: str
    family: str
    p: int
    implementation_seed: int
    attempt: str
    layout: str = "historical_linear"
    series: str = "ext2_historical_linear"

    @property
    def legacy_style(self) -> str:
        return FAMILY_TO_LEGACY_STYLE[self.family]

    @property
    def cell_id(self) -> str:
        return f"{self.image_id}_linear_{self.family}_P{self.p}::seed{self.implementation_seed}"

    def to_dict(self) -> dict[str, Any]:
        return {
            "series": self.series,
            "cell_id": self.cell_id,
            "image_id": self.image_id,
            "storage_family": self.family,
            "read_parallelism_p": self.p,
            "implementation_seed": self.implementation_seed,
            "legacy_style": self.legacy_style,
            "implementation_attempt": self.attempt,
            "coefficient_layout": self.layout,
            "label_note": "historical linear layout (row-major stream); not corrected OP WP02",
        }


def default_feasibility_cells() -> list[HistoricalCell]:
    out: list[HistoricalCell] = []
    for image in ("T16", "PR16"):
        att = HISTORICAL_ATTEMPTS[image]
        for family in INIT_CONTENT_FAMILIES + ("logic",):
            out.append(
                HistoricalCell(
                    image_id=image,
                    family=family,
                    p=FEASIBILITY_P,
                    implementation_seed=FEASIBILITY_SEED,
                    attempt=att,
                )
            )
    return out


def coefficient_pair_for_family(family: str) -> tuple[HistoricalCell, HistoricalCell]:
    """Same family/seed/P: T16 routed parent, PR16 donor content."""
    return (
        HistoricalCell("T16", family, FEASIBILITY_P, FEASIBILITY_SEED, HISTORICAL_ATTEMPTS["T16"]),
        HistoricalCell("PR16", family, FEASIBILITY_P, FEASIBILITY_SEED, HISTORICAL_ATTEMPTS["PR16"]),
    )


def write_manifest(path: Path | None = None) -> Path:
    dest = path or MANIFEST
    payload = {
        "schema": "matched_v2_ext2_historical_cells_v1",
        "openxc7_rev": OPENXC7_PIN,
        "device": DEVICE,
        "clock_ns": CLK_NS,
        "cells": [c.to_dict() for c in default_feasibility_cells()],
        "coefficient_change_pairs": {
            fam: {
                "source_image": "T16",
                "donor_image": "PR16",
                "family": fam,
                "p": FEASIBILITY_P,
                "seed": FEASIBILITY_SEED,
            }
            for fam in INIT_CONTENT_FAMILIES + ("logic",)
        },
    }
    dest.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n")
    return dest


if __name__ == "__main__":
    p = write_manifest()
    print(f"wrote {p}")