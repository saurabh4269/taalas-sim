#!/usr/bin/env python3
"""Which storage families support INIT/content-only reuse without re-place/re-route."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Literal

ReuseClass = Literal["init_content", "unsupported_topology", "unknown"]


@dataclass(frozen=True)
class EligibilityVerdict:
    family: str
    reuse_class: ReuseClass
    patch_targets: tuple[str, ...]
    rationale: str

    def eligible_for_init_patch(self) -> bool:
        return self.reuse_class == "init_content"


_CONTENT_PARAMS_PREFIX = ("INIT", "INIT_")

_FAMILY_RULES: dict[str, EligibilityVerdict] = {
    "bram": EligibilityVerdict(
        "bram",
        "init_content",
        ("RAMB36E1", "RAMB18E1"),
        "Block RAM initialization (INIT_xx) is device configuration content; "
        "placement of the RAMB site can remain if logical connectivity is unchanged.",
    ),
    "lutram": EligibilityVerdict(
        "lutram",
        "init_content",
        ("RAMD64E", "RAMD32E", "RAMS64", "RAMS32", "RAM128X1D", "RAM64M", "RAM32M"),
        "Distributed RAM INIT fields hold coefficient bits; distributed RAM primitives "
        "are INIT-addressable when mapping is unchanged.",
    ),
    "init_p": EligibilityVerdict(
        "init_p",
        "init_content",
        ("LUT6_2",),
        "Explicit INIT-P uses LUT6_2 INIT parameters only.",
    ),
    "init_s": EligibilityVerdict(
        "init_s",
        "init_content",
        ("LUT6",),
        "INIT-S uses paired LUT6 planes; patch INIT on matched LUT6 cells.",
    ),
    "logic": EligibilityVerdict(
        "logic",
        "unsupported_topology",
        (),
        "Inferred LOGIC can change LUT topology when coefficients change; "
        "content-only patch is not sound without structural re-match.",
    ),
}


def eligibility_for_family(family: str) -> EligibilityVerdict:
    key = family.lower()
    if key in ("dist", "distributed"):
        key = "lutram"
    if key in ("init-p", "init_p", "lut"):
        key = "init_p"
    if key in ("init-s", "init_s"):
        key = "init_s"
    if key in ("logic_inferred",):
        key = "logic"
    return _FAMILY_RULES.get(
        key,
        EligibilityVerdict(key, "unknown", (), f"No EXT2 rule registered for family {family!r}."),
    )


def is_content_parameter(name: str) -> bool:
    """INIT, LUT INIT_*, and RAMB36 INIT_xx / INITP_xx coefficient fields."""
    n = name.upper()
    if n == "INIT":
        return True
    if n.startswith("INIT_") or n.startswith("INITP_"):
        return True
    # RAMB18/36 collapsed names (no underscore): INIT00 … INIT7F
    if len(n) == 6 and n.startswith("INIT") and n[4:].isalnum():
        return True
    return False


def eligibility_check_overhead_us(structural_compare_ns: float, patch_ns: float) -> dict[str, float]:
    """Derived micro-benchmark fields for the feasibility report."""
    return {
        "structural_compare_us": structural_compare_ns / 1000.0,
        "patch_apply_us": patch_ns / 1000.0,
        "total_eligibility_us": (structural_compare_ns + patch_ns) / 1000.0,
    }