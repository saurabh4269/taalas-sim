"""Storage family identifiers for matched_v2 (distinct arms, no silent substitution)."""

from __future__ import annotations

STYLE_BRAM = "bram"
STYLE_LUTRAM = "lutram"
STYLE_INIT_P = "init_p"
STYLE_INIT_S = "init_s"
STYLE_LOGIC = "logic"

ALL_FAMILIES = (STYLE_BRAM, STYLE_LUTRAM, STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC)

STYLE_INDEX = {
    STYLE_LUTRAM: 0,
    STYLE_BRAM: 1,
    STYLE_INIT_P: 2,
    STYLE_INIT_S: 3,
    STYLE_LOGIC: 4,
}