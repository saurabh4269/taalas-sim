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


def explicit_init_attribution(receipt: dict[str, Any]) -> dict[str, Any]:
    """INIT-family physical breakdown using explicit leaf math (not LUTX subtraction).

    Weight leaves: projected from ``explicit_init.py`` and/or counted on named Yosys
    cells. Selector/mux overhead is ``yosys`` LUT primitive inventory minus measured
    weight leaves (inferred, not a routed BEL census). Registers and routing share are
    reported separately; this does not establish causal MAC vs storage attribution.
    """
    from fpga.p_storage.explicit_init import (
        expected_init_p_leaves,
        expected_init_s_leaves,
        word_depth,
    )

    style = str(receipt.get("storage_style") or "").lower()
    p = int(receipt.get("read_parallelism_p") or 0)
    n_trits = int(receipt.get("macro_trits") or 2048)
    dw = word_depth(n_trits, p)
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    cells = _yosys_cells(receipt)

    explicit_leaves: int | None = None
    if style in ("init_p", "lut"):
        explicit_leaves = expected_init_p_leaves(p, dw)
    elif style == "init_s":
        explicit_leaves = expected_init_s_leaves(p, dw)

    weight_measured = res.get("weight_init_leaves")
    measured_label = "measured_yosys_named_cells"
    if weight_measured is None and style in ("init_p", "init_s", "lut"):
        weight_measured = _lut_leaf_count(cells)
        measured_label = "inferred_yosys_lut_inventory"

    lut6_total = int(cells.get("LUT6_2", 0)) + int(cells.get("LUT6", 0))
    selector_mux: int | None = None
    if weight_measured is not None:
        selector_mux = max(0, lut6_total - int(weight_measured))

    cp = res.get("critical_path_breakdown") or {}
    return {
        "configuration_id": receipt.get("configuration_id"),
        "read_parallelism_p": p,
        "storage_style": style,
        "explicit_weight_leaves_projected": explicit_leaves,
        "explicit_weight_leaves_label": "projected"
        if explicit_leaves is not None
        else "not_applicable",
        "weight_init_leaves_measured": weight_measured,
        "weight_init_leaves_label": measured_label,
        "packed_slice_lutx": bel.get("slice_lutx") or res.get("slice_lutx"),
        "packed_slice_lutx_label": bel.get("slice_lutx_label", "measured_eda"),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "occupied_lut_positions_label": "measured_eda",
        "yosys_lut_primitive_total": lut6_total,
        "yosys_lut_primitive_label": "measured_eda_pre_route",
        "selector_mux_overhead_lut_yosys": selector_mux,
        "selector_mux_label": "inferred_lut_primitives_minus_weight_leaves",
        "registers_fdre_yosys": int(cells.get("FDRE", 0)),
        "registers_fdre_label": "measured_eda_pre_route",
        "registers_slice_ffx_routed": bel.get("slice_ffx"),
        "registers_slice_ffx_label": bel.get("slice_ffx_label", "measured_eda"),
        "routing_share_pct": cp.get("routing_share_pct"),
        "routing_share_label": cp.get("label", "unverified"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "fmax_label": res.get("routed_fmax_mhz_label", "nextpnr_timed"),
    }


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


def df_max_fraction(
    lutx: float,
    ramb_eq: float,
    ffx: float,
    *,
    occupied_lut_positions: float | None = None,
) -> float:
    """Three-resource device fraction: max(LUTX/134600, RAMB36eq/365, FFX/269200).

    Primary LUT numerator is packed ``SLICE_LUTX`` (nextpnr logical cells). When
    ``occupied_lut_positions`` is supplied, an alternate LUT share uses physical
    half-position occupancy (see receipt ``routed_physical_bels`` notes).
    """
    lut_num = float(lutx)
    if occupied_lut_positions is not None and occupied_lut_positions > 0:
        lut_share_packed = lut_num / DEVICE_LUT_POSITIONS
        lut_share_occ = float(occupied_lut_positions) / DEVICE_LUT_POSITIONS
        lut_num_eff = lut_num  # primary remains packed for policy tables
        _ = lut_share_occ
        return max(
            lut_share_packed,
            ramb_eq / DEVICE_RAMB36,
            ffx / 269_200.0,
        )
    return max(
        lut_num / DEVICE_LUT_POSITIONS,
        ramb_eq / DEVICE_RAMB36,
        ffx / 269_200.0,
    )


_df_max_fraction = df_max_fraction  # legacy alias


def df_max_breakdown(
    lutx: float,
    ramb_eq: float,
    ffx: float,
    *,
    occupied_lut_positions: float | None = None,
) -> dict[str, Any]:
    """Per-coordinate device fraction and which axis binds DF_max."""
    lut_share = lutx / DEVICE_LUT_POSITIONS
    occ_share = (
        float(occupied_lut_positions) / DEVICE_LUT_POSITIONS
        if occupied_lut_positions is not None
        else None
    )
    bram_share = ramb_eq / DEVICE_RAMB36 if ramb_eq else 0.0
    ff_share = ffx / 269_200.0
    shares = {"lut_packed": lut_share, "bram": bram_share, "ff": ff_share}
    if occ_share is not None:
        shares["lut_occupied_positions"] = occ_share
    primary = {"lut_packed": lut_share, "bram": bram_share, "ff": ff_share}
    binding = max(primary, key=primary.get)  # type: ignore[arg-type]
    return {
        "df_max": df_max_fraction(lutx, ramb_eq, ffx, occupied_lut_positions=occupied_lut_positions),
        "df_max_alt_lut_occupied": (
            max(occ_share or 0.0, bram_share, ff_share) if occ_share is not None else None
        ),
        "denominators": {
            "lut_positions": DEVICE_LUT_POSITIONS,
            "ramb36_equiv": DEVICE_RAMB36,
            "slice_ff": 269_200,
        },
        "lut_fraction": round(lut_share, 6),
        "bram_fraction": round(bram_share, 6),
        "ff_fraction": round(ff_share, 6),
        "binding_resource": binding,
        "label": "measured_eda",
    }


def match_free_control(
    receipt: dict[str, Any],
    free_receipts: Sequence[dict[str, Any]],
) -> dict[str, Any] | None:
    """Same image, P, and implementation seed as a FREE diagnostic receipt."""
    image = str(receipt.get("image_id") or "")
    p = int(receipt.get("read_parallelism_p") or 0)
    seed = (receipt.get("seed") or {}).get("implementation")
    for rec in free_receipts:
        if str(rec.get("image_id") or "") != image:
            continue
        if int(rec.get("read_parallelism_p") or 0) != p:
            continue
        if (rec.get("seed") or {}).get("implementation") != seed:
            continue
        if str(rec.get("storage_style") or "").lower() != "free":
            continue
        return rec
    return None


def mac_control_floor_lutx(cohort_at_p: Sequence[dict[str, Any]]) -> int | None:
    """Minimum MAC/control LUT proxy among non-FREE families at the same image/P/seed."""
    floors: list[int] = []
    for rec in cohort_at_p:
        if str(rec.get("storage_style") or "").lower() in ("free", ""):
            continue
        floors.append(int(decompose_storage_overhead(rec)["overhead_slice_lutx"]))
    return min(floors) if floors else None


def estimate_free_lfsr_producer_lut(free_receipt: dict[str, Any], mac_floor_lutx: int | None) -> int:
    """FREE pseudo-weight producer: Yosys storage leaves plus overhead above MAC floor."""
    fdec = decompose_storage_overhead(free_receipt)
    floor = mac_floor_lutx if mac_floor_lutx is not None else int(fdec["overhead_slice_lutx"])
    return int(fdec["storage_lut_leaves_yosys"] + max(0, int(fdec["overhead_slice_lutx"]) - floor))


def incremental_vs_free(
    receipt: dict[str, Any],
    free_receipt: dict[str, Any] | None,
    *,
    mac_floor_lutx: int | None = None,
    free_producer_lut_estimate: int | None = None,
) -> dict[str, Any]:
    """Storage vs MAC decomposition; FREE deltas use producer estimate, not wholesale LUT subtract."""
    dec = decompose_storage_overhead(receipt)
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    lutx = float(bel.get("slice_lutx") or res.get("slice_lutx") or 0)
    r18 = float(bel.get("ramb18e1") or 0)
    r36 = float(bel.get("ramb36e1") or 0)
    ramb_eq = r36 + 0.5 * r18
    ffx = float(bel.get("slice_ffx") or 0)
    own = df_max_breakdown(lutx, ramb_eq, ffx)

    out: dict[str, Any] = {
        "label": dec.get("label", "measured_eda"),
        "configuration_id": receipt.get("configuration_id"),
        "image_id": receipt.get("image_id"),
        "read_parallelism_p": receipt.get("read_parallelism_p"),
        "storage_style": receipt.get("storage_style"),
        "seed": (receipt.get("seed") or {}).get("implementation"),
        "storage_lut_leaves_yosys": dec["storage_lut_leaves_yosys"],
        "common_mac_lutx_proxy": dec["overhead_slice_lutx"],
        "common_mac_note": dec["note"],
        "slice_lutx_routed": dec["slice_lutx_routed"],
        "ramb36_equiv": round(ramb_eq, 3),
        "df_max": own["df_max"],
        "binding_resource": own["binding_resource"],
        "lut_fraction": own["lut_fraction"],
        "bram_fraction": own["bram_fraction"],
        "ff_fraction": own["ff_fraction"],
        "free_matched": free_receipt is not None,
        "mac_control_floor_lutx": mac_floor_lutx,
        "free_lfsr_producer_lut_estimate": free_producer_lut_estimate,
    }
    if mac_floor_lutx is not None:
        out["mac_above_floor_lutx"] = max(0, int(dec["overhead_slice_lutx"]) - mac_floor_lutx)
    if free_receipt is None:
        out["incremental_label"] = "unverified"
        out["incremental_note"] = "no matched FREE receipt for image/P/seed"
        return out

    fdec = decompose_storage_overhead(free_receipt)
    fbel = (free_receipt.get("resources") or {}).get("routed_physical_bels") or {}
    flutx = float(fbel.get("slice_lutx") or 0)
    fr18 = float(fbel.get("ramb18e1") or 0)
    fr36 = float(fbel.get("ramb36e1") or 0)
    framb = fr36 + 0.5 * fr18
    fffx = float(fbel.get("slice_ffx") or 0)
    free_df = df_max_breakdown(flutx, framb, fffx)
    producer = free_producer_lut_estimate
    if producer is None and mac_floor_lutx is not None:
        producer = estimate_free_lfsr_producer_lut(free_receipt, mac_floor_lutx)
    out.update(
        {
            "incremental_label": "measured_eda",
            "incremental_note": (
                "Use storage_lut_leaves + ramb36_equiv + mac_above_floor for attribution; "
                "delta_slice_lutx is diagnostic-only (wholesale FREE subtract, LFSR not stripped)."
            ),
            "free_slice_lutx": int(flutx),
            "free_common_mac_lutx_proxy": fdec["overhead_slice_lutx"],
            "delta_slice_lutx_diagnostic": int(lutx - flutx),
            "delta_ram_b36_equiv": round(ramb_eq - framb, 3),
            "delta_df_max_diagnostic": round(own["df_max"] - free_df["df_max"], 6),
            "free_df_max": free_df["df_max"],
            "free_lfsr_producer_lut_estimate": producer,
        }
    )
    return out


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
        occ_lut = bel.get("occupied_lut_positions")
        r18 = float(bel.get("ramb18e1") or 0)
        r36 = float(bel.get("ramb36e1") or 0)
        ramb_eq = r36 + 0.5 * r18
        ffx = float(bel.get("slice_ffx") or 0)
        fmax = float(res.get("routed_fmax_mhz") or 0)
        occ = float(occ_lut) if occ_lut is not None else None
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
                "receipt_row_key": (
                    f"{rec.get('configuration_id')}|s"
                    f"{int((rec.get('seed') or {}).get('implementation') or 0)}"
                ),
                "df_max": df_max_fraction(lutx, ramb_eq, ffx, occupied_lut_positions=occ),
                "slice_lutx": lutx,
                "occupied_lut_positions": float(occ_lut) if occ_lut is not None else None,
                "ramb36_equiv": ramb_eq,
                "routed_fmax_mhz": fmax,
                "feasible": feasible,
                "excluded_reasons": reasons,
                "receipt_path": rec.get("_path"),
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


def filter_receipts_for_image_seed(
    receipts: Iterable[dict[str, Any]],
    *,
    image_id: str,
    seed: int,
) -> list[dict[str, Any]]:
    iid = image_id.strip().upper()
    out: list[dict[str, Any]] = []
    for rec in receipts:
        if str(rec.get("image_id") or "").upper() != iid:
            continue
        if int((rec.get("seed") or {}).get("implementation") or 0) != seed:
            continue
        if str(rec.get("storage_style") or "").lower() == "free":
            continue
        out.append(rec)
    return out


def mapper_policy_table(
    receipts: Iterable[dict[str, Any]],
    *,
    lut_budget: int | None = None,
    bram_budget: float | None = None,
    fmax_mhz: float | None = 100.0,
    image_id: str | None = None,
    implementation_seed: int | None = None,
) -> list[dict[str, Any]]:
    pool = list(receipts)
    if image_id is not None and implementation_seed is not None:
        pool = filter_receipts_for_image_seed(
            pool, image_id=image_id, seed=implementation_seed
        )
    by_p: dict[int, list[dict[str, Any]]] = {}
    for rec in pool:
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