#!/usr/bin/env python3
"""Routed nextpnr walking-one Y probes as ground truth vs learned / synthetic BRAM perms."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_decode import (
    _calibration_for_tile,
    bram_tiles_for_store_blocks,
    calibrate_bram_yosys_perms,
)
from fpga.matched_v2.reuse.bram_independent_perm import build_independent_bram_calibration
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.physical_routed_probes import (
    _ramb36_default_params,
    build_bram_perm_from_routed_probes,
)
from fpga.matched_v2.reuse.ram_post_route import _ramb36_store_cells
from fpga.matched_v2.reuse.verified_update_template import extract_template
from fpga.matched_v2.reuse.wp03_runner import toolchain_env


def _perm_agreement(routed: list[int | None], other: list[int]) -> dict[str, Any]:
    compared = [(i, a) for i, a in enumerate(routed) if a is not None]
    mism = [i for i, a in compared if i >= len(other) or a != other[i]]
    return {
        "keys_equal": len(compared) > 0 and len(mism) == 0 and len(compared) == len(other),
        "subset_equal": len(compared) > 0 and len(mism) == 0,
        "y_indices_compared": len(compared),
        "bit_mismatches": len(mism),
        "mismatch_y_indices_sample": mism[:16],
    }


def arbiter_tile_key(
    *,
    parent_run: Path,
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
    tile: str,
    key: str,
    read_width: int,
    store_width: int,
    depth_words: int,
    work: Path,
    learned_cal: dict[str, Any],
    independent_cal: dict[str, Any],
    sample_y_step: int = 1,
    y_start: int | None = None,
    y_end: int | None = None,
    probe_workers: int | None = None,
) -> dict[str, Any]:
    """Route walking-one Y probes; compare perm to learned + independent maps."""
    env = toolchain_env()
    ramb_params = _ramb36_default_params(read_width=read_width, ram_mode="SDP")
    routed = build_bram_perm_from_routed_probes(
        tile=tile,
        parent_doc=parent_doc,
        pmap=pmap,
        read_width=read_width,
        depth_words=depth_words,
        store_width=store_width,
        work=work,
        key=key,
        sample_step=sample_y_step,
        y_start=y_start,
        y_end=y_end,
        probe_workers=probe_workers,
        env=env,
        ramb_params=ramb_params,
    )
    routed["ramb_params"] = ramb_params
    routed["label"] = "measured_eda"
    rp_raw = routed["perm"]
    rp: list[int | None] = [None if x in (None, -1) else int(x) for x in rp_raw]
    if not any(x is not None for x in rp):
        routed["pass"] = False
        routed["reason"] = "no_routed_probe_hits"
        return routed
    lk = learned_cal.get("perms", {}).get(f"{tile}:{key}") or learned_cal.get("perms", {}).get(key)
    ik = _calibration_for_tile(independent_cal, tile)["perms"].get(key)
    learned_p = (lk or {}).get("perm") or []
    indep_p = (ik or {}).get("perm") or []
    vs_learned = _perm_agreement(rp, learned_p) if learned_p else {"keys_equal": False, "note": "missing_learned"}
    vs_indep = _perm_agreement(rp, indep_p) if indep_p else {"keys_equal": False, "note": "missing_independent"}
    if vs_learned.get("keys_equal") or (
        vs_learned.get("subset_equal") and not vs_indep.get("subset_equal")
    ):
        winner = "learned_greedy_subseq"
    elif vs_indep.get("keys_equal") or (
        vs_indep.get("subset_equal") and not vs_learned.get("subset_equal")
    ):
        winner = "independent_zero_baseline"
    elif vs_learned.get("subset_equal") and vs_indep.get("subset_equal"):
        winner = "both_on_sampled_y"
    else:
        winner = "neither_on_sampled_y"
    routed.update(
        {
            "vs_learned": vs_learned,
            "vs_independent": vs_indep,
            "winner": winner,
            "learned_perm_head": learned_p[:8],
            "indep_perm_head": indep_p[:8],
            "routed_perm_head": rp[:8],
            "pass": winner
            in (
                "learned_greedy_subseq",
                "independent_zero_baseline",
                "both_on_sampled_y",
            ),
        }
    )
    return routed


def run_p64_bram_arbiter(
    *,
    parent_run: Path,
    seed: int = 7,
    work: Path,
    init_keys: list[str] | None = None,
    sample_y_step: int = 1,
) -> dict[str, Any]:
    """Dual RAMB36 RW72: routed probes vs learned and independent perms."""
    parent_run = Path(parent_run)
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    tpl = extract_template(parent_run, family="bram")
    learned = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
    rw = 72
    sw = 128
    depth = 2048
    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    indep_sub: dict[str, Any] = {"perms": {}}
    for tile in tiles:
        sub = build_independent_bram_calibration(
            pmap, tile=tile, depth_words=depth, read_width=rw, store_width=sw
        )
        for k, v in sub["perms"].items():
            indep_sub["perms"][k] = v
    indep_sub["tile"] = tiles[0] if tiles else ""
    indep_sub["tiles"] = tiles
    keys = init_keys or ["INIT_00"]
    per_key: list[dict[str, Any]] = []
    for tile in tiles:
        for key in keys:
            rep = arbiter_tile_key(
                parent_run=parent_run,
                parent_doc=parent_doc,
                pmap=pmap,
                tile=tile,
                key=key,
                read_width=rw,
                store_width=sw,
                depth_words=depth,
                work=work / f"arbiter_{tile}_{key}",
                learned_cal=learned,
                independent_cal=indep_sub,
                sample_y_step=sample_y_step,
            )
            per_key.append({**rep, "tile": tile, "key": key})
    learned_wins = sum(1 for r in per_key if r.get("winner") == "learned_greedy_subseq")
    indep_wins = sum(1 for r in per_key if r.get("winner") == "independent_zero_baseline")
    neither = sum(1 for r in per_key if r.get("winner") == "neither_full_match")
    return {
        "schema": "bram_routed_map_arbiter_v1",
        "label": "measured_eda",
        "p": 64,
        "seed": seed,
        "read_width": rw,
        "tiles": tiles,
        "ramb_mode": "SDP",
        "zero_baseline_note": (
            "Independent synthetic map uses prjxray zip on zeroed INIT literals; "
            "RW72 parity-hole fill can diverge from greedy subseq when parent y==f but causal wiring is permuted."
        ),
        "per_key": per_key,
        "summary": {
            "n_cases": len(per_key),
            "learned_wins": learned_wins,
            "independent_wins": indep_wins,
            "neither": neither,
        },
        "verdict": (
            "learned_greedy_subseq"
            if learned_wins >= len(per_key) and learned_wins > 0
            else (
                "independent_zero_baseline"
                if indep_wins >= len(per_key) and indep_wins > 0
                else (
                    "lean_learned_on_sampled_y"
                    if learned_wins > indep_wins and learned_wins > 0
                    else (
                        "lean_independent_on_sampled_y"
                        if indep_wins > learned_wins and indep_wins > 0
                        else "split_or_inconclusive"
                    )
                )
            )
        ),
    }