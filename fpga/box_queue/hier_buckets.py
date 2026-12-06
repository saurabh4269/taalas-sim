"""Hierarchy bucket names for BEL / cell attribution (pack-factorial study)."""

from __future__ import annotations

BUCKETS = (
    "rom",
    "selector",
    "divider",
    "datapath",
    "uart",
    "kv_cache",
    "io_pad",
    "other",
)

LUT_TYPES = frozenset(
    {"LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2"}
)