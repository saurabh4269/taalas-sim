#!/usr/bin/env python3
"""Cell identity and family/style mapping for matched_v2 runs."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any

STORAGE_FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")
MATRIX_IMAGES = ("T16", "PR16")
MATRIX_WIDTHS = (8, 32, 64)
MATRIX_SEEDS = (7, 13, 29)
# WP08 paired-seed replication set (10 seeds).
PLACEMENT_SEEDS_WP08 = (1, 2, 3, 5, 7, 11, 13, 17, 23, 29)

CLOSURE_LEGACY = "legacy"
CLOSURE_MATCHED_V2 = "matched_v2"

# Production OOC sweep style names (fpga/p_storage).
FAMILY_TO_LEGACY_STYLE: dict[str, str] = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}

STYLE_TO_FAMILY: dict[str, str] = {v: k for k, v in FAMILY_TO_LEGACY_STYLE.items()}
STYLE_TO_FAMILY["dist"] = "lutram"
STYLE_TO_FAMILY["logic_inferred"] = "logic"

EMIT_IMAGE: dict[str, str] = {
    "T16": "t16",
    "T16_OP": "t16",
    "PR16": "pr16",
    "PR16_OP": "pr16",
    "B2Q": "b2_q",
    "PILOT7": "pilot7",
    "T2": "t2",
    "T32": "t32",
}

DEV_FIXTURE_IMAGE = "PILOT7"
DEV_FIXTURE_P = 8
DEV_FIXTURE_FAMILY = "bram"
DEV_FIXTURE_SEED = 7


@dataclass(frozen=True)
class CellSpec:
    """One factorial cell in the corrected primary matrix (WP07)."""

    image_id: str
    family: str
    p: int
    implementation_seed: int
    series: str = "matched_v2_core"
    attempt_label: str = "matched_v2_v1"
    closure: str = CLOSURE_MATCHED_V2
    candidate_label: str | None = None
    scheduled_codes_file: Path | None = None
    intervention_variant: str | None = None
    image_codes_file: Path | None = None

    @property
    def cell_id(self) -> str:
        base = f"{self.image_id}_OP_{self.family}_P{self.p}::seed{self.implementation_seed}"
        if self.intervention_variant:
            return f"{base}_{self.intervention_variant}"
        return base

    @property
    def legacy_style(self) -> str:
        return FAMILY_TO_LEGACY_STYLE[self.family]

    @property
    def emit_image(self) -> str:
        key = self.image_id.upper()
        if key.endswith("_OP"):
            key = key[: -len("_OP")]
        return EMIT_IMAGE[key]

    def to_dict(self) -> dict[str, Any]:
        return {
            "series": self.series,
            "cell_id": self.cell_id,
            "image_id": self.image_id,
            "storage_family": self.family,
            "read_parallelism_p": self.p,
            "implementation_seed": self.implementation_seed,
            "legacy_style": self.legacy_style,
            "attempt_label": self.attempt_label,
            "emit_image": self.emit_image,
            "closure": self.closure,
            "candidate_label": self.candidate_label,
        }

    @classmethod
    def from_dict(cls, row: dict[str, Any]) -> CellSpec:
        return cls(
            image_id=str(row["image_id"]).upper(),
            family=str(row.get("storage_family") or row["family"]).lower(),
            p=int(row["read_parallelism_p"] if "read_parallelism_p" in row else row["p"]),
            implementation_seed=int(
                row.get("implementation_seed") or row.get("seed") or row["implementation_seed"]
            ),
            series=str(row.get("series", "matched_v2_core")),
            attempt_label=str(row.get("attempt_label", "matched_v2_v1")),
            closure=str(row.get("closure", CLOSURE_MATCHED_V2)),
            candidate_label=row.get("candidate_label"),
        )

    @classmethod
    def dev_fixture(cls, *, closure: str = CLOSURE_LEGACY) -> CellSpec:
        return cls(
            image_id=DEV_FIXTURE_IMAGE,
            family=DEV_FIXTURE_FAMILY,
            p=DEV_FIXTURE_P,
            implementation_seed=DEV_FIXTURE_SEED,
            series="matched_v2_dev_fixture",
            attempt_label="dev_fixture",
            closure=closure,
        )