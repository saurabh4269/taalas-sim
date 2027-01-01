#!/usr/bin/env python3
"""Incremental encode/patch/decode/verify core (template + parent route pre-exist)."""

from __future__ import annotations

import json
import tempfile
import time
from pathlib import Path
from typing import Any

InitPCalib = Any  # calib_lut6 / calib_lut5 from init_p_prjxray_calib

from fpga.matched_v2.reuse.decode_words import trit_mismatch_words
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal
from fpga.matched_v2.reuse.fasm_physical_decode import apply_patched_fasm_to_routed_doc
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.verified_update_encode import (
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.verified_update_routed import apply_words_to_routed_doc

N_TRITS = 16384


def run_incremental_core(
    *,
    family: str,
    p: int,
    parent_run: Path,
    tpl: dict[str, Any],
    target_words: list[int],
    patched_fasm: Path,
    use_routed_json_decode: bool,
    init_p_cal6: InitPCalib | None = None,
    init_p_cal5: InitPCalib | None = None,
    bram_calibration: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Wall-clock phases for one independent update (no negative control / Verilator)."""
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    writes = 0
    n_applied = 0
    encode_s = 0.0
    patch_s = 0.0
    decode_s = 0.0
    verify_s = 0.0
    trit_mm = -1
    patch_detail: dict[str, Any] = {}

    merged_path: Path
    if use_routed_json_decode:
        t0 = time.perf_counter()
        merged, n_applied = apply_words_to_routed_doc(
            parent_doc,
            family=family,
            words=target_words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
        )
        patched_fasm.write_text((parent_run / "routed.fasm").read_text())
        noninit_ok = noninit_placement_kv_equal(parent_run / "routed.fasm", patched_fasm)
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged))
            merged_path = Path(tmp.name)
        patch_s = time.perf_counter() - t0
        patch_detail = {
            "nonzero_fasm_writes": 0,
            "routed_json_init_writes": n_applied,
            "noninit_symdiff": 0 if noninit_ok else 1,
        }
    else:
        t0 = time.perf_counter()
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
        if family == "bram" and bram_calibration is not None:
            from fpga.matched_v2.reuse.bram_fasm_decode import encode_bram_fasm_from_calibration

            encoded = encode_bram_fasm_from_calibration(
                words=target_words,
                p=p,
                calibration=bram_calibration,
                parent_fasm_map=parent_map,
                template_entries=tpl["entries"],
            )
        elif family == "init_p" and init_p_cal6 is not None and init_p_cal5 is not None:
            from fpga.matched_v2.reuse.run_init_p_boundary import _encode_init_p_calibrated

            encoded = _encode_init_p_calibrated(
                words=target_words,
                p=p,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        else:
            encoded = encode_fasm_values_from_words(
                family=family,
                words=target_words,
                p=p,
                n_trits=N_TRITS,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
            )
        encode_s = time.perf_counter() - t0
        t0 = time.perf_counter()
        parent_lines = (parent_run / "routed.fasm").read_text().splitlines()
        patched_lines, writes = apply_encoded_literals_to_parent_fasm(parent_lines, encoded)
        patched_fasm.write_text("\n".join(patched_lines) + "\n")
        if family == "init_p" and init_p_cal6 is not None and init_p_cal5 is not None:
            from fpga.matched_v2.reuse.init_p_prjxray_calib import apply_calibrated_fasm_to_routed_init_p

            merged, n_applied = apply_calibrated_fasm_to_routed_init_p(
                parent_doc,
                patched_fasm=patched_fasm,
                lhs_to_cell=lhs_to_cell,
                template_entries=tpl["entries"],
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        else:
            merged, n_applied = apply_patched_fasm_to_routed_doc(
                parent_doc,
                patched_fasm=patched_fasm,
                lhs_to_cell=lhs_to_cell,
            )
        noninit_ok = noninit_placement_kv_equal(parent_run / "routed.fasm", patched_fasm)
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged))
            merged_path = Path(tmp.name)
        patch_s = time.perf_counter() - t0
        patch_detail = {
            "nonzero_fasm_writes": writes,
            "noninit_symdiff": 0 if noninit_ok else 1,
        }

    try:
        t0 = time.perf_counter()
        if family == "bram" and bram_calibration is not None:
            from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_from_fasm

            words_b = read_op_words_bram_from_fasm(
                patched_fasm,
                calibration=bram_calibration,
                parent_doc=parent_doc,
                template_entries=tpl["entries"],
                depth_words=len(target_words),
                p=p,
            )
            decoded = {
                "words": words_b,
                "method": "patched_fasm_direct (bram FASM calibration inverse)",
            }
        else:
            decoded = read_op_words_from_patched_routed(
                merged_path, family=family, p=p, depth_words=len(target_words)
            )
        decode_s = time.perf_counter() - t0
        words = decoded.get("words") or []
        t0 = time.perf_counter()
        trit_mm = trit_mismatch_words(
            words[: len(target_words)], target_words, p=p, depth=len(target_words)
        )
        verify_s = time.perf_counter() - t0
    finally:
        merged_path.unlink(missing_ok=True)

    total = encode_s + patch_s + decode_s + verify_s
    return {
        "encode_s": round(encode_s, 3),
        "patch_s": round(patch_s, 3),
        "decode_s": round(decode_s, 3),
        "verify_s": round(verify_s, 3),
        "wall_s": round(total, 3),
        "trit_mismatch_16384": trit_mm,
        "decoder": decoded.get("method"),
        "patch_detail": patch_detail,
        "decode_pass": trit_mm == 0 and bool(words),
    }