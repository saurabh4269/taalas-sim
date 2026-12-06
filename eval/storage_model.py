#!/usr/bin/env python3
"""Projected Artix-7 storage / read-parallelism cost model (UG474/UG473/UG953).

Documented in docs/storage-cost-model.md. All analytic outputs are projected
unless compared to measured P-sweep receipts.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Literal

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"

StorageStyle = Literal["lut_init", "distributed_rom", "bram", "constant_folded"]

LABEL = "projected"

# XC7A200T published geometry (UG474 / DS180) — not from placement.
DEVICE_LUT_POSITIONS = 134_600
DEVICE_SLICES = 33_650
DEVICE_SLICEM_SLICES = 11_550
DEVICE_FF = 269_200
DEVICE_RAMB36 = 365

TRITS_PER_LUT6_2_ROW = 32  # 32×2 mode, I5=1, O5/O6 halves (UG953)
LUT6_INIT_BITS = 64
BITS_PER_TRIT = 2
FULL_MODEL_TRITS = 655_360
MACRO_TRITS = 64 * 32
LAYER_TRITS = 163_840  # four layers × one projection plane (review)

# RAMB36E1 SDP/TDP published modes (UG473), data payload only.
RAMB36_SDP_DEPTH = 512
RAMB36_SDP_DATA_BITS = 64  # 32 trits
RAMB36_TDP_DEPTH = 1024
RAMB36_TDP_DATA_BITS = 36
RAMB36_STORAGE_BITS = 36 * 1024

STYLES: tuple[StorageStyle, ...] = (
    "lut_init",
    "distributed_rom",
    "bram",
    "constant_folded",
)

# Anchor points for box receipts; extended grid for paper curves.
P_SWEEP = (1, 8, 16, 32, 64, 128, 256, 512, 1024)
P_SWEEP_BOX = (1, 8, 32, 64, 128)


def _ceil_div(num: int, den: int) -> int:
    return (num + den - 1) // den


def lut6_2_leaf_positions(n_trits: int) -> int:
    """Paired LUT6_2 leaf sites storing n trits (32×2 INIT geometry)."""
    return _ceil_div(n_trits, TRITS_PER_LUT6_2_ROW)


def lut6_64x1_leaf_positions(depth: int, width_bits: int) -> int:
    return width_bits * _ceil_div(depth, 64)


def lut6_32x2_leaf_positions(depth: int, width_bits: int) -> int:
    return _ceil_div(width_bits, 2) * _ceil_div(depth, 32)


def aligned_word_geometry(n_trits: int, p: int) -> tuple[int, int, int]:
    """Return (word_depth D, word_width_bits W, init_bits)."""
    if p < 1:
        raise ValueError("p must be >= 1")
    w_bits = 2 * p
    d_words = _ceil_div(n_trits, p)
    init_bits = n_trits * BITS_PER_TRIT
    return d_words, w_bits, init_bits


def mux_lut6_plain_per_bit(k_inputs: int) -> int:
    """Projected LUT6 count for one K:1 mux (plain binary, before mapping)."""
    if k_inputs <= 1:
        return 0
    return k_inputs - 1


def lut_init_read_mux_lut(
    n_trits: int, p: int, leaf_positions: int
) -> tuple[int, int, int]:
    """Projected read path. Returns (lut6_mux, muxf7_8_equiv, logic_depth)."""
    d_words, w_bits, _ = aligned_word_geometry(n_trits, p)
    leaves = leaf_positions
    lut6_mux = 0
    muxf_equiv = 0
    depth = 2

    if p == 1 and leaves > 1:
        # Two projected 64:1 bit selectors (MUXF tree) before LUT mapping.
        muxf_equiv = 2 * mux_lut6_plain_per_bit(leaves)
        depth = 1 + math.ceil(math.log2(leaves))
    elif p >= 32 and d_words <= TRITS_PER_LUT6_2_ROW:
        # Aligned II=1: parallel trit gather; no depth-bank K:1, charge pack wiring.
        stages = max(1, math.ceil(math.log2(max(d_words, 2))) + 1)
        lut6_mux = w_bits * stages
        depth = 1 + stages
    else:
        k_rows = max(d_words, 2)
        per_bit = max(0, 2 * math.ceil(math.log2(k_rows)) - 1)
        lut6_mux = w_bits * per_bit
        depth = 2 + math.ceil(math.log2(k_rows))

    return lut6_mux, muxf_equiv, depth


def bram_sdp_ramb36_equiv(n_trits: int, p: int) -> float:
    """SDP 512×72-style wide read: 32 trits × 512 words per RAMB36 (UG473)."""
    d_words, _, _ = aligned_word_geometry(n_trits, p)
    width_banks = _ceil_div(p, 32)
    depth_blocks = _ceil_div(d_words, RAMB36_SDP_DEPTH)
    return float(width_banks * depth_blocks)


def bram_storage_ramb36_equiv(n_trits: int) -> float:
    """Minimum RAMB36 to hold 2-bit trits (block storage only)."""
    return float(_ceil_div(n_trits * BITS_PER_TRIT, RAMB36_STORAGE_BITS))


def bram_read_path(
    n_trits: int, p: int, *, wide_aligned: bool
) -> tuple[float, int, int]:
    """Returns (ramb36_equiv, lut6_read_mux, logic_depth)."""
    d_words, w_bits, _ = aligned_word_geometry(n_trits, p)
    storage_blocks = bram_storage_ramb36_equiv(n_trits)
    width_banks = _ceil_div(p, 32)
    depth_blocks = _ceil_div(d_words, RAMB36_SDP_DEPTH)
    stream_blocks = width_banks * depth_blocks

    if wide_aligned:
        ramb_eq = max(storage_blocks, float(stream_blocks))
        lut_read = 4 * width_banks * max(1, depth_blocks) * width_banks
        depth = 2 + math.ceil(math.log2(max(width_banks, 2)))
    else:
        ramb_eq = storage_blocks
        lut_read = 4
        depth = 2
    return ramb_eq, lut_read, depth


def lut_control_overhead() -> int:
    return 8


def capacity_infeasible(
    n_trits: int,
    p: int,
    *,
    lut_leaves: int,
    ramb36: float,
) -> list[str]:
    reasons: list[str] = []
    if lut_leaves > DEVICE_LUT_POSITIONS:
        reasons.append("lut_leaf_positions_exceed_device")
    if ramb36 > DEVICE_RAMB36:
        reasons.append("ramb36_exceed_device")
    return reasons


def predict(
    style: StorageStyle,
    p: int,
    *,
    n_trits: int = MACRO_TRITS,
    addr_w: int = 11,
) -> dict[str, Any]:
    d_words, w_bits, init_bits = aligned_word_geometry(n_trits, p)
    leaves = lut6_2_leaf_positions(n_trits)
    leaves_alt = min(
        lut6_64x1_leaf_positions(d_words, w_bits),
        lut6_32x2_leaf_positions(d_words, w_bits),
    )
    lut_storage = leaves if leaves <= leaves_alt else leaves_alt

    muxf_equiv = 0
    wide_aligned = p >= 32

    if style == "lut_init":
        bram_eq = 0.0
        lut_read, muxf_equiv, depth = lut_init_read_mux_lut(n_trits, p, lut_storage)
        dist_factor = 1.0
    elif style == "bram":
        bram_eq, lut_read, depth = bram_read_path(n_trits, p, wide_aligned=wide_aligned)
        lut_storage = 0
        dist_factor = 1.0
    elif style == "distributed_rom":
        bram_eq = 0.0
        _, lut_read, depth = bram_read_path(n_trits, p, wide_aligned=wide_aligned)
        lut_storage = lut6_2_leaf_positions(n_trits)
        dist_factor = 1.15
    else:  # constant_folded
        bram_eq = 0.0
        lut_read, muxf_equiv, depth = lut_init_read_mux_lut(n_trits, p, lut_storage)
        dist_factor = 1.05

    lut_read = int(lut_read * dist_factor)
    lut_total = lut_storage + lut_read + lut_control_overhead()
    ff = p * BITS_PER_TRIT + addr_w
    infeas = capacity_infeasible(n_trits, p, lut_leaves=lut_storage, ramb36=bram_eq)

    trits_per_cycle = float(min(p, n_trits))

    return {
        "storage_style": style,
        "read_parallelism_p": p,
        "n_trits": n_trits,
        "label": LABEL,
        "word_depth_d": d_words,
        "word_width_bits": w_bits,
        "init_bits": init_bits,
        "lut6_2_leaf_positions": lut_storage,
        "lut_leaf_positions_label": LABEL,
        "lut_read_mux_lut6_projected": lut_read,
        "muxf7_8_read_equiv_projected": muxf_equiv,
        "lut_read_mux_label": LABEL,
        "lut_sites": lut_total,
        "lut_storage_sites": lut_storage,
        "lut_read_sites": lut_read,
        "lut_control_sites": lut_control_overhead(),
        "ff": ff,
        "ramb36_equiv": bram_eq,
        "ramb36_equiv_label": LABEL,
        "read_path_depth": depth,
        "read_path_depth_label": LABEL,
        "trits_per_cycle_sustained": trits_per_cycle,
        "trits_per_cycle_label": LABEL,
        "capacity_infeasible": infeas,
        "device": {
            "part": "xc7a200t",
            "lut_positions": DEVICE_LUT_POSITIONS,
            "slices": DEVICE_SLICES,
            "slicem_slices": DEVICE_SLICEM_SLICES,
            "ff": DEVICE_FF,
            "ramb36": DEVICE_RAMB36,
            "label": "published",
        },
    }


def analyze_lut_vs_bram(
    n_trits: int,
    p_values: tuple[int, ...] = P_SWEEP,
) -> dict[str, Any]:
    """Explicit dominance / tie / first sign-change (not first inequality)."""
    dominance_lut: list[int] = []
    dominance_bram: list[int] = []
    ties: list[int] = []
    infeasible_p: list[int] = []
    diffs: dict[int, int] = {}
    prev_diff: int | None = None
    first_sign_change: int | None = None

    for p in sorted(p_values):
        lut = predict("lut_init", p, n_trits=n_trits)["lut_sites"]
        bram = predict("bram", p, n_trits=n_trits)["lut_sites"]
        inf = predict("lut_init", p, n_trits=n_trits)["capacity_infeasible"]
        inf += predict("bram", p, n_trits=n_trits)["capacity_infeasible"]
        if inf:
            infeasible_p.append(p)
        diff = lut - bram
        diffs[p] = diff
        if diff == 0:
            ties.append(p)
        elif diff < 0:
            dominance_lut.append(p)
        else:
            dominance_bram.append(p)
        if prev_diff is not None and (
            (prev_diff < 0 and diff >= 0)
            or (prev_diff > 0 and diff <= 0)
            or (prev_diff == 0 and diff != 0)
        ):
            if first_sign_change is None:
                first_sign_change = p
        prev_diff = diff

    return {
        "label": LABEL,
        "n_trits": n_trits,
        "dominance_lut_init_lut_sites_lower": dominance_lut,
        "dominance_bram_lut_sites_lower": dominance_bram,
        "ties_lut_eq_bram_lut_sites": ties,
        "first_sign_change_lut_minus_bram": first_sign_change,
        "capacity_infeasible_p": sorted(set(infeasible_p)),
        "diff_lut_minus_bram_lut_sites": {str(k): v for k, v in diffs.items()},
        "notes": (
            "Compares projected LUT-site totals (INIT leaves + read mux + control). "
            "BRAM style charges zero LUT storage; first_sign_change is not reported "
            "when only dominance_bram holds at the lowest P."
        ),
    }


def sdp_banking_table(
    n_trits: int,
    p_values: tuple[int, ...],
) -> list[dict[str, int]]:
    """Aligned II=1 SDP RAMB36 block count (data bits only, projected)."""
    rows: list[dict[str, int]] = []
    for p in p_values:
        d_words, _, _ = aligned_word_geometry(n_trits, p)
        width_banks = _ceil_div(p, 32)
        depth_blocks = _ceil_div(d_words, RAMB36_SDP_DEPTH)
        rows.append(
            {
                "p": p,
                "word_depth_d": d_words,
                "sdp_ramb36_blocks": width_banks * depth_blocks,
            }
        )
    return rows


def build_document(
    *,
    n_trits: int = MACRO_TRITS,
    p_values: tuple[int, ...] = P_SWEEP,
) -> dict[str, Any]:
    rows = [predict(s, p, n_trits=n_trits) for s in STYLES for p in p_values]
    analysis = analyze_lut_vs_bram(n_trits, p_values)
    macro_anchor = analyze_lut_vs_bram(MACRO_TRITS, P_SWEEP_BOX)
    return {
        "label": LABEL,
        "source": "eval/storage_model.py",
        "documentation": "docs/storage-cost-model.md",
        "crossover_hypothesis": "docs/specs/crossover-hypothesis.md",
        "geometry_sources": "AMD UG474, UG473, UG953, DS180 (projected)",
        "n_trits": n_trits,
        "full_model_trits": FULL_MODEL_TRITS,
        "full_model_lut6_2_leaf_positions": lut6_2_leaf_positions(FULL_MODEL_TRITS),
        "lut_vs_bram_lut_sites": analysis,
        "macro_tile_lut_vs_bram": macro_anchor,
        "layer_sdp_banking": sdp_banking_table(LAYER_TRITS, P_SWEEP),
        "full_model_sdp_banking": sdp_banking_table(FULL_MODEL_TRITS, P_SWEEP),
        "p_sweep": list(p_values),
        "p_sweep_box": list(P_SWEEP_BOX),
        "styles": list(STYLES),
        "predictions": rows,
        "notes": (
            "All lut_sites and ramb36_equiv fields are projected from published geometry. "
            "Compare resources.slice_lutx in measured receipts separately."
        ),
    }


def write_json(path: Path | None = None) -> Path:
    doc = build_document()
    out = path or (RESULTS / "storage_model.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(doc, indent=2) + "\n")
    return out


def main() -> None:
    out = write_json()
    doc = json.loads(out.read_text())
    macro = doc["macro_tile_lut_vs_bram"]
    print(
        "first_sign_change_lut_minus_bram(macro)="
        f"{macro['first_sign_change_lut_minus_bram']}"
    )
    print(f"dominance_lut P={macro['dominance_lut_init_lut_sites_lower']}")
    print(f"dominance_bram P={macro['dominance_bram_lut_sites_lower']}")
    print(f"wrote {out}")


if __name__ == "__main__":
    main()