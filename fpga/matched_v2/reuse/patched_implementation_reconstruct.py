#!/usr/bin/env python3
"""Reconstruct a post-route structural netlist from patched prjxray FASM (measured_eda)."""

from __future__ import annotations

import copy
import json
import shutil
import subprocess
from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal
from fpga.matched_v2.reuse.fasm_physical_decode import apply_patched_fasm_to_routed_doc
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.verified_update_encode import (
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.verified_update_template import extract_template, save_template
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA, run_wp03_single

N_TRITS = 16384
TARGET_IMAGE = "B2Q"


def probe_fasm2bels() -> dict[str, Any]:
    """Report whether RapidWright fasm2bels is available (optional netlist path)."""
    for name in ("fasm2bels", "rapidwright"):
        path = shutil.which(name)
        if path:
            return {"available": True, "binary": path, "label": "derived"}
    return {
        "available": False,
        "label": "derived",
        "reason": (
            "fasm2bels/RapidWright not on PATH; use nextpnr routed.json INIT merge "
            "(apply_patched_fasm_to_routed_doc) as the simulatable structural netlist"
        ),
    }


def ensure_parent_route(
    family: str,
    *,
    p: int,
    seed: int,
    bootstrap: bool,
    root: Path,
) -> Path:
    adir = bound_t16_attempt_dir(family, p=p, seed=seed)
    if (adir / "routed.json").is_file():
        return adir
    if not bootstrap:
        raise FileNotFoundError(f"missing parent route artifacts under {adir}")
    run_wp03_single(
        image_id="T16",
        family=family,
        out_root=root / "results/matched_v2/reuse/bound_wp02_0a5d430" / family,
        attempt_id=f"bound_wp02_t16_{family}_s{seed}",
        candidate_label=f"patched-impl sim parent @ {WP02_ACCEPTANCE_SHA[:12]}",
        p=p,
        seed=seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    if not (adir / "routed.json").is_file():
        raise FileNotFoundError(f"bootstrap failed: {adir}")
    return adir


def logical_oracle_words(
    *,
    family: str,
    p: int,
    work: Path,
    root: Path,
) -> tuple[list[int], Path]:
    gen = work / "logical_oracle" / TARGET_IMAGE
    emit_one_cell(
        image=TARGET_IMAGE,
        p=p,
        family=family,
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    words = load_words_hex(gen / "weight_words.hex")
    meta = json.loads((gen / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    return words[:depth], gen


def independent_b2q_patch(
    *,
    family: str,
    p: int,
    seed: int,
    parent_run: Path,
    target_words: list[int],
    work: Path,
    swap_apply_cell_targets_for_first_two_lhs: bool = False,
) -> dict[str, Any]:
    """Encode B2Q logical words → patched FASM → merged routed.json (no donor route)."""
    tpl_path = work / f"template_{family}_P{p}_s{seed}.json"
    tpl = extract_template(parent_run, family=family)
    save_template(tpl, tpl_path)
    entries = list(tpl["entries"])

    parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    encoded = encode_fasm_values_from_words(
        family=family,
        words=target_words,
        p=p,
        n_trits=N_TRITS,
        template_entries=entries,
        parent_fasm_map=parent_map,
    )
    patched_fasm = work / f"patched_{family}_P{p}_s{seed}.fasm"
    patched_lines, writes = apply_encoded_literals_to_parent_fasm(
        (parent_run / "routed.fasm").read_text().splitlines(),
        encoded,
    )
    patched_fasm.write_text("\n".join(patched_lines) + "\n")

    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in entries if e.get("lhs")}
    if swap_apply_cell_targets_for_first_two_lhs:
        keys = sorted(lhs_to_cell.keys())
        if len(keys) >= 2:
            a, b = keys[0], keys[len(keys) // 2]
            lhs_to_cell[a], lhs_to_cell[b] = lhs_to_cell[b], lhs_to_cell[a]
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    merged, n_applied = apply_patched_fasm_to_routed_doc(
        parent_doc,
        patched_fasm=patched_fasm,
        lhs_to_cell=lhs_to_cell,
    )
    merged_path = work / f"patched_routed_{family}_P{p}_s{seed}.json"
    merged_path.write_text(json.dumps(merged))

    decoded = read_op_words_from_patched_routed(
        merged_path, family=family, p=p, depth_words=len(target_words)
    )
    words = decoded.get("words") or []
    try:
        trit_mm = trit_mismatch_words(
            words[: len(target_words)], target_words, p=p, depth=len(target_words)
        )
    except ValueError:
        trit_mm = N_TRITS

    return {
        "label": "measured_eda",
        "method": (
            "prjxray patched.fasm coefficient literals applied to parent nextpnr routed.json "
            "(structural netlist + placed INIT parameters); independent of donor B2Q P&R"
        ),
        "fasm2bels_probe": probe_fasm2bels(),
        "patched_fasm": str(patched_fasm),
        "patched_routed_json": str(merged_path),
        "nonzero_fasm_writes": writes,
        "init_fields_applied": n_applied,
        "noninit_symdiff": 0
        if noninit_placement_kv_equal(parent_run / "routed.fasm", patched_fasm)
        else 1,
        "decode_trit_mismatch_16384": trit_mm,
        "decode_ok": trit_mm == 0 and bool(words),
        "patched_storage_word_digest_words": len(words[: len(target_words)]),
        "template_path": str(tpl_path),
        "apply_cell_target_swap": swap_apply_cell_targets_for_first_two_lhs,
    }


def parent_template_words(
    *,
    family: str,
    p: int,
    parent_run: Path,
    depth_words: int,
) -> list[int]:
    """Unpatched T16 coefficient image from parent route (negative control oracle)."""
    rep = read_op_words_from_patched_routed(
        parent_run / "routed.json",
        family=family,
        p=p,
        depth_words=depth_words,
    )
    words = rep.get("words") or []
    if not rep.get("ok") or len(words) < depth_words:
        raise RuntimeError(f"parent decode failed: {rep.get('reason')}")
    return words[:depth_words]