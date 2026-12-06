#!/usr/bin/env python3
"""First-principles Artix-7 storage / read-parallelism cost model.

Documented in docs/storage-cost-model.md and docs/specs/crossover-hypothesis.md.
Predictions are estimated or projected unless compared to P-sweep receipts.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any, Literal

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"

StorageStyle = Literal["lut_init", "distributed_rom", "bram", "constant_folded"]

# 7-series xc7a200t (datasheet counts; not from a placement run).
DEVICE_LUT_SITES = 134_600
DEVICE_FF = 269_200
DEVICE_RAMB36 = 365
RAMB36_BITS = 36 * 1024
TRITS_PER_LUT6_2 = 32
BITS_PER_TRIT = 2
FULL_MODEL_TRITS = 655_360
MACRO_TRITS = 64 * 32

# Conservative timing (ns) — estimated fmax bound only.
T_CLK_BUF_NS = 0.50
T_LUT_NS = 0.35
T_FF_SETUP_NS = 0.10

# RTL ternary-only token cycle count (simulated), from efficiency.md.
TERNARY_TOKEN_CYCLES = 92_160

STYLES: tuple[StorageStyle, ...] = (
    "lut_init",
    "distributed_rom",
    "bram",
    "constant_folded",
)

P_SWEEP = (1, 8, 32, 64, 128)

# Max trits per RAMB36 read per cycle in the optimistic device ceiling.
BRAM_WIDE_TRITS_PER_BLOCK = 32


def _ceil_div(num: int, den: int) -> int:
    return (num + den - 1) // den


def storage_bits(n_trits: int) -> int:
    return n_trits * BITS_PER_TRIT


def ramb36_for_bits(bits: int) -> int:
    return _ceil_div(bits, RAMB36_BITS)


def lut_storage_cells(style: StorageStyle, n_trits: int) -> int:
    if style == "lut_init":
        return _ceil_div(n_trits, TRITS_PER_LUT6_2)
    return 0


def bram_equiv_for_storage(style: StorageStyle, n_trits: int) -> float:
    if style == "lut_init":
        return 0.0
    return float(ramb36_for_bits(storage_bits(n_trits)))


def lut_read_path(style: StorageStyle, p: int, n_trits: int) -> tuple[int, int, float]:
    """Return (lut_read_sites, logic_depth, trits_per_cycle_sustained)."""
    if p < 1:
        raise ValueError("p must be >= 1")
    if style == "lut_init":
        depth = 1 + (0 if p <= 1 else math.ceil(math.log2(p)))
        lut_mux = 0 if p <= 1 else 2 * p * math.ceil(math.log2(p))
        return lut_mux, depth, float(p)

    bits_need = 2 * p
    w_bits = min(bits_need, 512)
    r = max(1, _ceil_div(bits_need, w_bits))
    ramb_blocks = ramb36_for_bits(storage_bits(n_trits))
    r = min(r, max(1, ramb_blocks))
    depth = 2 + (0 if r <= 1 else math.ceil(math.log2(r)))
    lut_mux = 4 * r + 2 * math.ceil(math.log2(p))
    if style == "distributed_rom":
        lut_mux = int(lut_mux * 1.15)
    elif style == "constant_folded":
        lut_mux = int(lut_mux * 1.05)
    sustained = min(p, (r * w_bits) / BITS_PER_TRIT)
    return lut_mux, depth, sustained


def lut_control_overhead() -> int:
    return 8


def predict(
    style: StorageStyle,
    p: int,
    *,
    n_trits: int = MACRO_TRITS,
    addr_w: int = 11,
) -> dict[str, Any]:
    storage_lut = lut_storage_cells(style, n_trits)
    bram_eq = bram_equiv_for_storage(style, n_trits)
    lut_read, depth, sustained = lut_read_path(style, p, n_trits)
    lut_total = storage_lut + lut_read + lut_control_overhead()
    ff = p * BITS_PER_TRIT + addr_w

    t_min = T_CLK_BUF_NS + depth * T_LUT_NS + T_FF_SETUP_NS
    fmax_bound = 1000.0 / t_min
    tok_s = fmax_bound * 1e6 / TERNARY_TOKEN_CYCLES

    bram_device_ceiling = DEVICE_RAMB36 * BRAM_WIDE_TRITS_PER_BLOCK

    return {
        "storage_style": style,
        "read_parallelism_p": p,
        "n_trits": n_trits,
        "label": "estimated",
        "lut_sites": lut_total,
        "lut_storage_sites": storage_lut,
        "lut_read_sites": lut_read,
        "lut_control_sites": lut_control_overhead(),
        "ff": ff,
        "ramb36_equiv": bram_eq,
        "read_path_depth": depth,
        "read_path_depth_label": "estimated",
        "trits_per_cycle_sustained": sustained,
        "fmax_bound_mhz": round(fmax_bound, 2),
        "fmax_bound_label": "estimated",
        "tokens_per_s_ternary_only": round(tok_s, 4),
        "tokens_per_s_label": "projected",
        "bram_bandwidth_device_trits_per_cycle": bram_device_ceiling,
        "bram_bandwidth_device_label": "projected",
        "device": {
            "part": "xc7a200t",
            "lut_sites": DEVICE_LUT_SITES,
            "ff": DEVICE_FF,
            "ramb36": DEVICE_RAMB36,
            "label": "published",
        },
    }


def crossover_p(
    n_trits: int,
    p_values: tuple[int, ...] = P_SWEEP,
) -> int | None:
    for p in sorted(p_values):
        lut = predict("lut_init", p, n_trits=n_trits)["lut_sites"]
        bram = predict("bram", p, n_trits=n_trits)["lut_sites"]
        if lut > bram:
            return p
    return None


def bandwidth_crossover_p(
    tokens_per_cycle_target: float,
    p_values: tuple[int, ...] = P_SWEEP,
) -> int | None:
    """Smallest P where P exceeds projected device BRAM trit/cycle ceiling."""
    ceiling = DEVICE_RAMB36 * BRAM_WIDE_TRITS_PER_BLOCK
    for p in sorted(p_values):
        if p > ceiling:
            return p
    return None


def build_document(
    *,
    n_trits: int = MACRO_TRITS,
    p_values: tuple[int, ...] = P_SWEEP,
) -> dict[str, Any]:
    rows = [predict(s, p, n_trits=n_trits) for s in STYLES for p in p_values]
    full_model_lut_storage = lut_storage_cells("lut_init", FULL_MODEL_TRITS)
    return {
        "label": "estimated",
        "source": "eval/storage_model.py",
        "documentation": "docs/storage-cost-model.md",
        "crossover_hypothesis": "docs/specs/crossover-hypothesis.md",
        "n_trits": n_trits,
        "full_model_trits": FULL_MODEL_TRITS,
        "full_model_lut6_2_storage_only": full_model_lut_storage,
        "crossover_lut_vs_bram_p": crossover_p(n_trits, p_values),
        "bandwidth_crossover_p": bandwidth_crossover_p(1.0, p_values),
        "p_sweep": list(p_values),
        "styles": list(STYLES),
        "predictions": rows,
        "notes": (
            "Compare slice_lutx in results/p_storage_P{P}_{style}.json "
            "to lut_sites here. fmax_bound_mhz is not nextpnr fmax."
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
    print(
        f"crossover_lut_vs_bram_p={doc['crossover_lut_vs_bram_p']} "
        f"full_model_lut_storage={doc['full_model_lut6_2_storage_only']}"
    )
    print(f"wrote {out}")


if __name__ == "__main__":
    main()