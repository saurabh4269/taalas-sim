#!/usr/bin/env python3
"""Bin BRAM decode mismatches by tile/key/word for physical-update root cause."""

from __future__ import annotations

from collections import Counter, defaultdict
from typing import Any

from fpga.matched_v2.reuse.decode_words import trit_mismatch_words
from fpga.p_storage.layout import trit_at_packed_word


def bin_trit_mismatches(
    decoded: list[int],
    oracle: list[int],
    *,
    p: int,
    depth: int,
) -> dict[str, Any]:
    """Per (word_addr, lane) mismatches with aggregate bins."""
    if len(decoded) < depth or len(oracle) < depth:
        return {"error": "depth_short", "label": "derived"}
    by_word: Counter[int] = Counter()
    by_lane: Counter[int] = Counter()
    samples: list[dict[str, Any]] = []
    total = 0
    for addr in range(depth):
        for lane in range(p):
            try:
                a = trit_at_packed_word(decoded, p, addr, lane)
                b = trit_at_packed_word(oracle, p, addr, lane)
            except ValueError:
                a, b = -1, -2
            if a != b:
                total += 1
                by_word[addr] += 1
                by_lane[lane] += 1
                if len(samples) < 24:
                    samples.append({"addr": addr, "lane": lane, "decoded": a, "oracle": b})
    top_words = by_word.most_common(16)
    return {
        "label": "measured_eda",
        "trit_mismatch_total": total,
        "words_with_any_mismatch": len(by_word),
        "top_word_addrs": [{"addr": w, "lane_mm": c} for w, c in top_words],
        "lane_mm_histogram": dict(sorted(by_lane.items())),
        "sample_mismatches": samples,
    }


def map_case_bins_from_adjudicated(
    *,
    mismatch_bins: dict[str, Any],
    p: int,
    depth: int,
    adjudicated_perms: dict[str, Any],
) -> dict[str, Any]:
    """Rough attribution: map word addresses to INIT key via fasm_row (256 Y per key at P64)."""
    if mismatch_bins.get("error"):
        return {"label": "derived", "note": "no bins"}
    keys_by_tile: dict[str, list[str]] = defaultdict(list)
    for lk, spec in (adjudicated_perms or {}).items():
        tile = str(spec.get("tile") or lk.split(":", 1)[0])
        key = str(spec.get("param") or lk.split(":", 1)[-1])
        keys_by_tile[tile].append(key)
    # At RW72 P64 each depth word uses dual RAMB36; without per-bit perm inverse we only
    # count how many mismatched addrs fall in each 256-word band (init key row proxy).
    bands: Counter[str] = Counter()
    for entry in mismatch_bins.get("top_word_addrs") or []:
        addr = int(entry["addr"])
        band = addr // 256 if depth > 256 else 0
        bands[f"word_band_{band}"] += int(entry["lane_mm"])
    return {
        "label": "derived",
        "note": "word_band uses addr//256 proxy for INIT row; see per_tile_key from arbiter for ground truth",
        "word_band_lane_mm": dict(bands),
        "tiles_in_map": sorted(keys_by_tile.keys()),
        "keys_per_tile": {t: len(k) for t, k in keys_by_tile.items()},
    }


def summarize_parent_primitive_selfcheck(
    *,
    parent_primitive_mm: int,
    parent_calibrated_mm: int,
    depth_trits: int = 16384,
) -> str:
    if parent_calibrated_mm == 0 and parent_primitive_mm == 0:
        return "parent_T16_calibrated_and_primitive_both_zero"
    if parent_calibrated_mm == 0 and parent_primitive_mm > 0:
        return (
            "checker_primitive_RW72_needs_adjudicated_segment_perm"
            " (calibrated parent decode OK; raw linear_nine_bit_from_fasm wrong)"
        )
    if parent_calibrated_mm > 0:
        return "parent_calibrated_decode_already_wrong_for_T16"
    return "unverified"