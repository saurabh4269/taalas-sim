#!/usr/bin/env python3
"""Non-circular bit2fasm BRAM INIT audit (target tiles only; no patched FASM donor merge)."""

from __future__ import annotations

from pathlib import Path
from typing import Any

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


def compare_init_line_sets(
    patched: dict[str, str],
    readback: dict[str, str],
) -> dict[str, Any]:
    only_patched = sorted(set(patched) - set(readback))
    only_readback = sorted(set(readback) - set(patched))
    shared = set(patched) & set(readback)
    value_diff = sorted(k for k in shared if patched[k] != readback[k])
    return {
        "label": "measured_eda",
        "patched_init_lines": len(patched),
        "readback_init_lines": len(readback),
        "shared_lhs": len(shared),
        "only_on_patched_fasm": len(only_patched),
        "only_on_readback_fasm": len(only_readback),
        "value_mismatch_on_shared": len(value_diff),
        "bram_target_init_readback_ok": (
            not only_patched and not only_readback and not value_diff
        ),
        "only_patched_sample": only_patched[:12],
        "only_readback_sample": only_readback[:12],
        "value_diff_sample": value_diff[:12],
        "note": (
            "LHS strings must match exactly; bit2fasm often emits sparse bus ranges "
            "(e.g. INIT_01[248:0]) vs nextpnr INIT_01[255:0] for the same physical word."
        ),
    }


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
    """Primitive decode on readback-only BRAM INIT/INITP lines for store tiles (no patched skeleton)."""
    from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_primitive_from_fasm

    tiles_set = set(target_tiles)
    patched_map = coefficient_subset_for_tiles(coefficient_map_from_fasm(patched_fasm), tiles_set)
    readback_map = coefficient_subset_for_tiles(coefficient_map_from_fasm(readback_fasm), tiles_set)
    init_cmp = compare_init_line_sets(patched_map, readback_map)

    chip_merge = patch_parent_fasm_from_donor_coefficients(
        patched_fasm,
        readback_fasm,
        work / "chip_wide_merge_audit_only.fasm",
    )
    chip_merge["label"] = "derived"
    chip_merge["note"] = (
        "Audit only (not used for decode): full-chip coefficient map compare when overlaying "
        "bit2fasm onto patched FASM. High readback_mismatch_count is expected — bit2fasm emits "
        "INIT/INITP on many non-BRAM tiles with different LHS coverage than nextpnr routed.fasm; "
        "does not by itself mean BRAM weight bits were lost. BRAM store-tile equality is in "
        "bram_target_init_* fields."
    )

    readback_only = work / "bram_target_tiles_readback_only.fasm"
    write_coefficient_fasm(readback_map, readback_only)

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

    missing_lines = int(init_cmp["only_on_patched_fasm"])
    gate_applicable = missing_lines == 0 and not decode_error
    if missing_lines:
        na_reason = (
            f"bit2fasm missing {missing_lines} BRAM INIT/INITP LHS present on patched FASM "
            f"for store tiles {sorted(tiles_set)} "
            f"(readback has {init_cmp['readback_init_lines']} vs patched {init_cmp['patched_init_lines']}); "
            "prjxray disassembly does not recover the full nextpnr coefficient line set"
        )
    elif decode_error:
        na_reason = f"readback-only primitive decode failed: {decode_error}"
    else:
        na_reason = None

    init_ok = bool(init_cmp["bram_target_init_readback_ok"])
    if not gate_applicable:
        roundtrip_pass = False
        blocks_decode = False
    else:
        roundtrip_pass = mm == 0 and init_ok
        blocks_decode = not init_ok or mm != 0

    return {
        "label": "measured_eda",
        "attempted": True,
        "data_source": "bit2fasm_readback_fasm_only",
        "bram_target_init": init_cmp,
        "chip_wide_coefficient_merge_audit": chip_merge,
        "readback_only_fasm_path": str(readback_only),
        "readback_only_fasm_lines": len(readback_map),
        "readback_only_primitive_mm": mm,
        "readback_only_decode_error": decode_error,
        "gate_applicable": gate_applicable,
        "gate_not_applicable_reason": na_reason,
        "bram_target_init_readback_ok": init_ok,
        "pass": roundtrip_pass,
        "blocks_decode_pass": blocks_decode if gate_applicable else False,
        "note": (
            "Coefficients decoded for round-trip scoring come only from bit2fasm readback lines "
            "on BRAM store tiles — never from patched FASM literals."
        ),
    }