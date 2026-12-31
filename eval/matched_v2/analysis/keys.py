"""Stable keys for implementation cells and pairwise comparisons."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True, slots=True)
class CellKey:
    image_id: str
    read_parallelism_p: int
    storage_style: str
    implementation_seed: int
    attempt_tag: str | None = None

    def as_dict(self) -> dict[str, Any]:
        return {
            "image_id": self.image_id,
            "read_parallelism_p": self.read_parallelism_p,
            "storage_style": self.storage_style,
            "implementation_seed": self.implementation_seed,
            "attempt_tag": self.attempt_tag,
        }

    @property
    def tuple_key(self) -> tuple[str, int, str, int]:
        return (
            self.image_id,
            self.read_parallelism_p,
            self.storage_style,
            self.implementation_seed,
        )


@dataclass(frozen=True, slots=True)
class CoefficientChangePair:
    """Equal geometry, different coefficient content (e.g. T16 vs PR16)."""

    image_a: str
    image_b: str
    read_parallelism_p: int
    storage_style: str
    implementation_seed: int

    def label(self) -> str:
        return f"{self.image_a}_vs_{self.image_b}"


@dataclass(frozen=True, slots=True)
class SeedChangePair:
    """Same image and coefficients; different implementation seed."""

    image_id: str
    read_parallelism_p: int
    storage_style: str
    seed_anchor: int
    seed_alt: int