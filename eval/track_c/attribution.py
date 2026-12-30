#!/usr/bin/env python3
"""Physical BEL attribution and mapper policy tables for Track C."""

from __future__ import annotations

import math
from typing import Any, Iterable, Sequence

from eval.storage_model import DEVICE_LUT_POSITIONS, DEVICE_RAMB36, predict as structural_predict
from eval.track_c.model import FAMILY_ORDER, STYLE_TO_STRUCTURAL, _analytic_style
from eval.track_c.receipt_gate import ram_primitive_counts

BOTTLENECK_ROUTING = "routing_limited"
BOTTLENECK_LOGIC = "logic_limited"
BOTTLENECK_BRAM = "bram_or_lutram_access"
BOTTLENECK_UNKNOWN = "unverified"


def _yosys_cells(receipt: dict[str, Any]) -> dict[str, int]:
    res = receipt.get("resources") or {}
    yosys = res.get("yosys_synth_cells") or {}
    raw = yosys.get("cells_by_type") or res.get("cells_by_type") or {}
    return {str(k): int(v) for k, v in raw.items()}


def _lut_leaf_count(cells: dict[str, int]) -> int:
    return int(cells.get("LUT6_2", 0)) + int(cells.get("LUT6", 0))


def decompose_storage_overhead(receipt: dict[str, Any]) -> dict[str, Any]:
    """Storage vs datapath decomposition from synthesis + routed BEL fields."""
    style = str(receipt.get("storage_style") or "").lower()
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    cells = _yosys_cells(receipt)
    r18, r36, dist_cells = ram_primitive_counts(receipt)

    storage_lut_leaves = _lut_leaf_count(cells)
    if style in ("init_p", "lut") and cells.get("LUT6_2"):
        storage_lut_leaves = int(cells.get("LUT6_2", storage_lut_leaves))
    elif style == "init_s" and cells.get("LUT6"):
        storage_lut_leaves = int(cells.get("LUT6", storage_lut_leaves))

    slice_lutx = int(bel.get("slice_lutx") or res.get("slice_lutx") or 0)
    overhead_lutx = max(0, slice_lutx - storage_lut_leaves)

    return {
        "label": bel.get("label", "measured_eda"),
        "configuration_id": receipt.get("configuration_id"),
        "read_parallelism_p": receipt.get("read_parallelism_p"),
        "storage_style": style,
        "storage_lut_leaves_yosys": storage_lut_leaves,
        "overhead_slice_lutx": overhead_lutx,
        "slice_lutx_routed": slice_lutx,
        "slice_ffx": bel.get("slice_ffx"),
        "carry4": bel.get("carry4"),
        "ramb18e1": bel.get("ramb18e1") if bel.get("ramb18e1") is not None else r18,
        "ramb36e1": bel.get("ramb36e1") if bel.get("ramb36e1") is not None else r36,
        "distributed_ram_cells_yosys": dist_cells,
        "ramd_bel": bel.get("ramd"),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "note": (
            "overhead_slice_lutx = routed SLICE_LUTX minus Yosys storage leaf count "
            "(approximate; SLICE_LUTX counts packed logical cells)."
        ),
    }


def classify_critical_path(receipt: dict[str, Any]) -> dict[str, Any]:
    res = receipt.get("resources") or {}
    cp = res.get("critical_path_breakdown") or {}
    if cp.get("label") != "measured_eda":
        return {"label": "unverified", "bottleneck_class": BOTTLENECK_UNKNOWN, "detail": cp}

    endpoint = str(cp.get("endpoint") or "")
    startpoint = str(cp.get("startpoint") or "")
    routing_share = cp.get("routing_share_pct")
    share = float(routing_share) if routing_share is not None else None

    ep_u = endpoint.upper()
    if any(tok in ep_u for tok in ("RAMB", "RAMD", "RAM64", "RAM32")):
        bottleneck = BOTTLENECK_BRAM
    elif share is not None and share >= 55.0:
        bottleneck = BOTTLENECK_ROUTING
    elif share is not None and share < 45.0:
        bottleneck = BOTTLENECK_LOGIC
    else:
        bottleneck = BOTTLENECK_ROUTING if (share or 0) >= 50 else BOTTLENECK_LOGIC

    from fpga.p_storage.physical_census import critical_path_owner  # noqa: PLC0415

    return {
        "label": "measured_eda",
        "bottleneck_class": bottleneck,
        "cp_owner": cp.get("cp_owner") or critical_path_owner(cp),
        "routing_share_pct": routing_share,
        "logic_delay_ns": cp.get("logic_delay_ns"),
        "routing_delay_ns": cp.get("routing_delay_ns"),
        "startpoint": startpoint,
        "endpoint": endpoint,
    }


def _df_max_fraction(lutx: float, ramb_eq: float, ffx: float) -> float:
    return max(
        lutx / DEVICE_LUT_POSITIONS,
        ramb_eq / DEVICE_RAMB36,
        ffx / 269_200.0,
    )


def mapper_policy_row(
    receipts_at_p: Sequence[dict[str, Any]],
    *,
    lut_budget: int | None = None,
    bram_budget: float | None = None,
    fmax_mhz: float | None = None,
) -> dict[str, Any]:
    """Pick the family minimizing DF_max under optional budgets (same P)."""
    if not receipts_at_p:
        return {"read_parallelism_p": None, "winner": None, "label": "unverified"}
    p = int(receipts_at_p[0].get("read_parallelism_p") or 0)
    candidates: list[dict[str, Any]] = []
    for rec in receipts_at_p:
        style = str(rec.get("storage_style") or "").lower()
        if style not in FAMILY_ORDER:
            continue
        res = rec.get("resources") or {}
        bel = res.get("routed_physical_bels") or {}
        lutx = float(bel.get("slice_lutx") or res.get("slice_lutx") or math.inf)
        r18 = float(bel.get("ramb18e1") or 0)
        r36 = float(bel.get("ramb36e1") or 0)
        ramb_eq = r36 + 0.5 * r18
        ffx = float(bel.get("slice_ffx") or 0)
        fmax = float(res.get("routed_fmax_mhz") or 0)
        feasible = True
        reasons: list[str] = []
        if lut_budget is not None and lutx > lut_budget:
            feasible = False
            reasons.append("lut_budget")
        if bram_budget is not None and ramb_eq > bram_budget:
            feasible = False
            reasons.append("bram_budget")
        if fmax_mhz is not None and fmax < fmax_mhz:
            feasible = False
            reasons.append("fmax_constraint")
        occ_lut = bel.get("occupied_lut_positions")
        candidates.append(
            {
                "storage_style": style,
                "configuration_id": rec.get("configuration_id"),
                "receipt_row_key": f"{rec.get('configuration_id')}|s{int((rec.get('seed') or {}).get('implementation') or 0)}",
                "df_max": _df_max_fraction(lutx, ramb_eq, ffx),
                "slice_lutx": lutx,
                "occupied_lut_positions": float(occ_lut) if occ_lut is not None else None,
                "ramb36_equiv": ramb_eq,
                "routed_fmax_mhz": fmax,
                "feasible": feasible,
                "excluded_reasons": reasons,
            }
        )

    feasible_rows = [c for c in candidates if c["feasible"]]
    pool = feasible_rows if feasible_rows else candidates
    pool.sort(key=lambda r: (r["df_max"], r["ramb36_equiv"], r["slice_lutx"], r["storage_style"]))
    winner = pool[0] if pool else None
    return {
        "read_parallelism_p": p,
        "lut_budget": lut_budget,
        "bram_budget": bram_budget,
        "fmax_mhz": fmax_mhz,
        "winner": winner["storage_style"] if winner else None,
        "winning_configuration_id": winner.get("configuration_id") if winner else None,
        "winning_receipt_row_key": winner.get("receipt_row_key") if winner else None,
        "candidates": candidates,
        "label": "measured_eda" if feasible_rows else "projected",
        "df_max_denominator": {
            "lut_positions": DEVICE_LUT_POSITIONS,
            "ramb36_equiv": DEVICE_RAMB36,
            "slice_ffx": 269_200.0,
            "note": "three-coordinate routed DF_max (LUTX, RAMB36eq, FFX); S0 six-resource objective deferred",
        },
    }


def mapper_policy_table(
    receipts: Iterable[dict[str, Any]],
    *,
    lut_budget: int | None = None,
    bram_budget: float | None = None,
    fmax_mhz: float | None = 100.0,
) -> list[dict[str, Any]]:
    by_p: dict[int, list[dict[str, Any]]] = {}
    for rec in receipts:
        p = int(rec.get("read_parallelism_p") or 0)
        by_p.setdefault(p, []).append(rec)
    rows: list[dict[str, Any]] = []
    for p in sorted(by_p):
        rows.append(
            mapper_policy_row(
                by_p[p],
                lut_budget=lut_budget,
                bram_budget=bram_budget,
                fmax_mhz=fmax_mhz,
            )
        )
    return rows


def attribution_bundle(receipt: dict[str, Any]) -> dict[str, Any]:
    return {
        "decomposition": decompose_storage_overhead(receipt),
        "critical_path": classify_critical_path(receipt),
        "structural_anchor": structural_predict(
            _analytic_style(str(receipt.get("storage_style") or "init_p")),
            int(receipt.get("read_parallelism_p") or 8),
            n_trits=int(receipt.get("macro_trits") or 2048),
        ),
    }