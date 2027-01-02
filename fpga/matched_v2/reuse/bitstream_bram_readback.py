#!/usr/bin/env python3
"""Non-circular bit2fasm BRAM INIT audit (target tiles only; no patched FASM donor merge)."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_bit_canonical import (
    audit_bram_tiles_bit_level,
    bram_init_ones_from_map,
    reconstruct_full_init_fasm,
)
from fpga.matched_v2.reuse.decode_words import trit_mismatch_words
from fpga.matched_v2.reuse.fasm_coefficient import (
    coefficient_map_from_fasm,
    patch_parent_fasm_from_donor_coefficients,
)


def _tile_of(lhs: str) -> str:
    return lhs.split(".", 1)[0]


def coefficient_subset_for_tiles(cmap: dict[str, str], tiles: set[str]) -> dict[str, str]:
    return {k: v for k, v in cmap.items() if _tile_of(k) in tiles}


def write_coefficient_fasm(coeffs: dict[str, str], dest: Path) -> int:
    dest.parent.mkdir(parents=True, exist_ok=True)
    lines = [f"{k} = {coeffs[k]}" for k in sorted(coeffs)]
    dest.write_text("\n".join(lines) + ("\n" if lines else ""))
    return len(lines)


def score_bitstream_bram_readback(
    *,
    patched_fasm: Path,
    readback_fasm: Path,
    work: Path,
    parent_doc: dict[str, Any],
    template_entries: list[dict[str, Any]],
    target_tiles: list[str],
    target_words: list[int],
    p: int,
    segment_perm_calibration: dict[str, Any] | None,
) -> dict[str, Any]:
    """Bit-level INIT/INITP compare + primitive decode from reconstructed readback image."""
    from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_primitive_from_fasm

    tiles_set = set(target_tiles)
    audit = audit_bram_tiles_bit_level(
        patched_fasm=patched_fasm,
        readback_fasm=readback_fasm,
        store_tiles=tiles_set,
    )
    required_bases = audit.pop("required_bases")
    init_cmp = audit

    chip_merge = patch_parent_fasm_from_donor_coefficients(
        patched_fasm,
        readback_fasm,
        work / "chip_wide_merge_audit_only.fasm",
    )
    chip_merge["label"] = "derived"
    chip_merge["note"] = (
        "Audit only (not used for decode): full-chip coefficient map compare when overlaying "
        "bit2fasm onto patched FASM. High readback_mismatch_count is expected — bit2fasm emits "
        "INIT/INITP on many non-BRAM tiles with different LHS coverage than nextpnr routed.fasm. "
        "BRAM store-tile equality is bram_target_init bit_level_diff_total."
    )

    readback_map = coefficient_subset_for_tiles(
        coefficient_map_from_fasm(readback_fasm), tiles_set
    )
    readback_ones = bram_init_ones_from_map(readback_map)

    readback_only = work / "bram_target_tiles_readback_reconstructed.fasm"
    recon = reconstruct_full_init_fasm(
        ones=readback_ones,
        required_bases=required_bases,
        dest=readback_only,
    )

    decode_error: str | None = None
    mm: int | None = None
    try:
        decoded = read_op_words_bram_primitive_from_fasm(
            readback_only,
            parent_doc=parent_doc,
            template_entries=template_entries,
            depth_words=len(target_words),
            p=p,
            segment_perm_calibration=segment_perm_calibration,
        )
        mm = trit_mismatch_words(
            decoded[: len(target_words)], target_words, p=p, depth=len(target_words)
        )
    except Exception as exc:  # noqa: BLE001
        decode_error = f"{type(exc).__name__}: {exc}"[:400]

    bit_diff = int(init_cmp["bit_level_diff_total"])
    init_ok = bool(init_cmp["bram_target_init_readback_ok"])
    gate_applicable = True
    roundtrip_pass = bit_diff == 0 and mm == 0 and not decode_error

    return {
        "label": "measured_eda",
        "attempted": True,
        "data_source": "bit2fasm_readback_fasm_bit_canonical",
        "bram_target_init": init_cmp,
        "chip_wide_coefficient_merge_audit": chip_merge,
        "readback_reconstructed_fasm_path": str(readback_only),
        "readback_reconstructed_lines": recon.get("lines"),
        "readback_only_fasm_path": str(readback_only),
        "readback_only_fasm_lines": recon.get("lines"),
        "readback_only_primitive_mm": mm,
        "readback_only_decode_error": decode_error,
        "gate_applicable": gate_applicable,
        "gate_not_applicable_reason": None,
        "bram_target_init_readback_ok": init_ok,
        "pass": roundtrip_pass,
        "blocks_decode_pass": not roundtrip_pass,
        "note": (
            "INIT/INITP canonicalized to (tile, RAMB18_Y0/Y1, INIT_xx|INITP_xx, bit_index) ones; "
            "sparse prjxray ranges expanded. Decode uses full [255:0] lines zero-filled from "
            "readback ones only (fixes sparse INITP IndexError)."
        ),
    }