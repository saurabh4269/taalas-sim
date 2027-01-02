"""Deterministic 50-cell sharding for prospective_multi_image_v2 routing."""

from __future__ import annotations

from eval.matched_v2.prospective_v2.constants import STYLE_TO_FAMILY, WIDTHS_P
from eval.matched_v2.prospective_v2.hash_ledger import cell_key
from eval.matched_v2.prospective_v2.images import HOLDOUT_IMAGE_SPECS

FAMILY_TO_STYLE = {v: k for k, v in STYLE_TO_FAMILY.items()}


def all_routing_rows() -> list[tuple[str, str, int, int]]:
    """(image_id, family, p, seed) sorted by canonical cell_key."""
    rows: list[tuple[str, str, int, int]] = []
    for spec in HOLDOUT_IMAGE_SPECS:
        for p in WIDTHS_P:
            for style in ("bram", "dist", "init_p", "init_s", "logic_inferred"):
                fam = STYLE_TO_FAMILY[style]
                rows.append((spec.image_id, fam, p, 7))
    rows.sort(
        key=lambda r: cell_key(
            image_id=r[0],
            p=r[2],
            seed=r[3],
            style=FAMILY_TO_STYLE[r[1]],
        )
    )
    return rows


def shard_rows(
    rows: list[tuple[str, str, int, int]], *, shard: int, shard_total: int
) -> list[tuple[str, str, int, int]]:
    if shard < 1 or shard > shard_total:
        raise ValueError(f"shard {shard} must be in 1..{shard_total}")
    n = len(rows)
    per = (n + shard_total - 1) // shard_total
    start = (shard - 1) * per
    end = min(shard * per, n)
    return rows[start:end]