#!/usr/bin/env python3
"""Compare full-route FASM between two implementations (mechanism: seed vs content)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.topology.fasm_adjudication import (
    adjudicate_run_pair,
    is_coefficient_fasm_key,
    noninit_fasm_kv,
    wp11_noninit_keys,
)

def strip_content_fasm_features(line: str) -> str:
    """Drop coefficient features from one FASM line (nextpnr ``tile.bel.INIT[63:0]`` aware)."""
    line = line.strip()
    if not line or line.startswith("#"):
        return ""
    if " = " in line or ("=" in line and not line.endswith("=")):
        key, _, val = line.partition("=")
        if " = " in line:
            key, val = line.split(" = ", 1)
        key = key.strip()
        if is_coefficient_fasm_key(key):
            return ""
        return f"{key}={val.strip()}" if val.strip() else key
    # Legacy prjxray: SITE feat=val feat=val
    parts = line.split()
    if not parts:
        return ""
    site = parts[0]
    kept: list[str] = []
    for tok in parts[1:]:
        t = tok.split("=")[0].upper()
        if t == "INIT" or t.startswith("INIT[") or t.startswith("INIT_") or t.startswith("INITP_"):
            continue
        kept.append(tok)
    return site + (" " + " ".join(kept) if kept else "")


def _seed_and_device(run: Path) -> tuple[int | None, str]:
    summary = run / "status_summary.json"
    seed: int | None = None
    device = "xc7a200t"
    if summary.is_file():
        doc = json.loads(summary.read_text())
        sci = doc.get("scientific_inputs") or {}
        seed = sci.get("implementation_seed")
        dev = (doc.get("device") or {}).get("part") or ""
        if dev:
            device = str(dev).lower()
    return seed, device


def compare_full_route_fasm(
    *,
    image_a_run: Path,
    image_b_run: Path,
    label_a: str = "T16",
    label_b: str = "PR16",
    family: str = "unknown",
) -> dict[str, Any]:
    """At the same seed, placement/routing vs coefficient-only FASM diffs (Agent D adjudication)."""
    seed, device = _seed_and_device(image_a_run)
    if seed is None:
        seed, _ = _seed_and_device(image_b_run)
    if seed is None:
        return {"ok": False, "label": "unverified", "error": "missing implementation_seed"}

    row = adjudicate_run_pair(
        t16_dir=image_a_run,
        pr16_dir=image_b_run,
        family=family,
        device=device,
        seed=seed,
    )
    if row.get("error"):
        return {**row, "ok": False}

    wp11_diff = int(row.get("legacy_wp11_noninit_key_symdiff", 0))
    placement_identical = bool(row.get("placement_routing_identical_non_coefficient_fasm"))
    return {
        "ok": placement_identical and wp11_diff == 0,
        "label_a": label_a,
        "label_b": label_b,
        "placement_seed": seed,
        "device": device,
        "bel_binding_jaccard": row.get("bel_binding_jaccard"),
        "pip_set_jaccard": row.get("pip_set_jaccard"),
        "noninit_feature_key_symdiff_count": wp11_diff,
        "noninit_positional_byte_identical": wp11_diff == 0,
        "legacy_ext2_inflated_symdiff_count": row.get("legacy_ext2_noninit_multiset_symdiff"),
        "placement_routing_identical_non_coefficient_fasm": placement_identical,
        "coefficient_fasm_only_differences": row.get("coefficient_fasm_only_differences"),
        "fasm_category_symmetric_diff_features": row.get("fasm_category_symmetric_diff_features"),
        "fasm_category_value_mismatch_on_shared_keys": row.get(
            "fasm_category_value_mismatch_on_shared_keys"
        ),
        "nextpnr_fmax_mhz_a": row.get("nextpnr_fmax_mhz_t16"),
        "nextpnr_fmax_mhz_b": row.get("nextpnr_fmax_mhz_pr16"),
        "interpretation": (
            "At fixed placement seed, identical BEL+PIP binding and zero non-coefficient "
            "FASM symdiff: reuse is placement-equivalent to re-implementing the donor image; "
            "engineering value is wall-time saved and keeping a known-good seed/timing lottery."
        ),
        "method": (
            "eval.matched_v2.topology.fasm_adjudication (WP11 non-INIT keys + BEL/PIP Jaccard); "
            "legacy EXT2 token-strip symdiff retained as legacy_ext2_inflated_symdiff_count"
        ),
        "label": "measured_eda",
        # Back-compat field names
        "noninit_multiset_symmetric_difference_count": wp11_diff,
        "noninit_multiset_symmetric_difference_sample": [],
    }


def noninit_placement_kv_equal(path_a: Path, path_b: Path) -> bool:
    return noninit_fasm_kv(path_a) == noninit_fasm_kv(path_b)