#!/usr/bin/env python3
"""Physical mechanism rows, crossover regimes, and modeled reservation sweeps."""

from __future__ import annotations

import json
import math
import statistics
from collections import defaultdict
from pathlib import Path
from typing import Any, Iterable, Sequence

from eval.storage_model import DEVICE_LUT_POSITIONS, DEVICE_RAMB36, DEVICE_SLICEM_SLICES
from eval.track_c.attribution import classify_critical_path, mapper_policy_row
from eval.track_c.model import FAMILY_ORDER, _analytic_style
from eval.storage_model import predict as structural_predict
from eval.track_c.receipt_gate import ram_primitive_counts

ROOT = Path(__file__).resolve().parents[2]
MACRO_TRITS = 2048
BITS_PER_TRIT = 2
RAMB36_STORAGE_BITS = 36 * 1024

RESERVATION_SCENARIOS: tuple[tuple[str, dict[str, Any]], ...] = (
    ("baseline", {}),
    ("bram_modeled_50pct", {"bram_budget": 0.5 * DEVICE_RAMB36, "reservation_kind": "modeled_budget"}),
    ("bram_modeled_90pct", {"bram_budget": 0.9 * DEVICE_RAMB36, "reservation_kind": "modeled_budget"}),
    (
        "slicem_modeled_50pct",
        {"slicem_budget": 0.5 * DEVICE_SLICEM_SLICES, "reservation_kind": "modeled_budget"},
    ),
    (
        "slicem_modeled_90pct",
        {"slicem_budget": 0.9 * DEVICE_SLICEM_SLICES, "reservation_kind": "modeled_budget"},
    ),
)


def _bel(receipt: dict[str, Any]) -> dict[str, Any]:
    return (receipt.get("resources") or {}).get("routed_physical_bels") or {}


def _yosys_mux_depth(cells: dict[str, int]) -> int | None:
    """Proxy mux tree depth from synthesis MUXF/LUT5–LUT2 inventory (unverified vs routed)."""
    muxf = int(cells.get("MUXF7", 0)) + int(cells.get("MUXF8", 0))
    if muxf:
        return max(1, int(math.ceil(math.log2(muxf + 1))))
    small = sum(int(cells.get(f"LUT{k}", 0)) for k in range(2, 6))
    if small:
        return max(1, int(math.ceil(math.log2(small + 1))))
    return None


def _ram_fragmentation_label(r18: int, r36: int) -> str:
    if r18 <= 0 and r36 <= 0:
        return "no_bram"
    if r36 > 0 and r18 == 0:
        return "ramb36_only"
    if r18 > 0 and r36 == 0:
        return "ramb18_fragmented"
    return "mixed_bram"


def _df_max(lutx: float, ramb_eq: float, ffx: float) -> float:
    return max(lutx / DEVICE_LUT_POSITIONS, ramb_eq / DEVICE_RAMB36, ffx / 269_200.0)


def mechanism_row(receipt: dict[str, Any]) -> dict[str, Any]:
    res = receipt.get("resources") or {}
    bel = _bel(receipt)
    label_bel = bel.get("label", "unverified")
    cells = (
        (res.get("yosys_synth_cells") or {}).get("cells_by_type")
        or res.get("cells_by_type")
        or {}
    )
    cells_i = {str(k): int(v) for k, v in cells.items()}
    r18_s, r36_s, dist_cells = ram_primitive_counts(receipt)
    r18 = int(bel.get("ramb18e1") if bel.get("ramb18e1") is not None else r18_s)
    r36 = int(bel.get("ramb36e1") if bel.get("ramb36e1") is not None else r36_s)
    ramb_eq = float(r36) + 0.5 * float(r18)
    lutx = float(bel.get("slice_lutx") or res.get("slice_lutx") or 0)
    ffx = float(bel.get("slice_ffx") or 0)
    occ_lut = bel.get("occupied_lut_positions")
    occ_slices = bel.get("occupied_slices")
    ramd = bel.get("ramd")
    if ramd is None and dist_cells:
        ramd = dist_cells
    style = str(receipt.get("storage_style") or "").lower()
    p = int(receipt.get("read_parallelism_p") or 0)
    struct = structural_predict(_analytic_style(style), p, n_trits=int(receipt.get("macro_trits") or MACRO_TRITS))
    mux_routed = bel.get("muxf7")
    if mux_routed is not None and bel.get("muxf8"):
        mux_routed = int(mux_routed) + int(bel.get("muxf8"))
    mux_depth = _yosys_mux_depth(cells_i)
    cp = classify_critical_path(receipt)

    trits = float(receipt.get("macro_trits") or MACRO_TRITS)
    bram_bits_cap = ramb_eq * float(RAMB36_STORAGE_BITS) if ramb_eq else None
    bram_fill = None
    if bram_bits_cap and bram_bits_cap > 0:
        bram_fill = round(100.0 * (trits * BITS_PER_TRIT) / bram_bits_cap, 2)  # type: ignore[name-defined]

    return {
        "configuration_id": receipt.get("configuration_id"),
        "image_id": receipt.get("image_id"),
        "storage_style": style,
        "read_parallelism_p": p,
        "seed": (receipt.get("seed") or {}).get("implementation"),
        "label": label_bel,
        "physical_lut_positions": occ_lut,
        "physical_lut_fraction_pct": round(100.0 * float(occ_lut) / DEVICE_LUT_POSITIONS, 3)
        if occ_lut is not None
        else None,
        "slice_lutx_packed": int(lutx),
        "slice_ffx": int(ffx) if ffx else None,
        "slicem_demand_proxy": ramd,
        "slicem_demand_label": "ramd_bel_or_yosys_dist" if ramd is not None else "unverified",
        "occupied_slices": occ_slices,
        "ramb18e1": r18,
        "ramb36e1": r36,
        "ramb36_equiv": round(ramb_eq, 3),
        "bram_fragmentation": _ram_fragmentation_label(r18, r36),
        "bram_fill_pct_projected": bram_fill,
        "bram_fill_label": "projected_from_macro_trits" if bram_fill is not None else "not_applicable",
        "mux_cells_routed": mux_routed,
        "mux_depth_proxy": mux_depth,
        "mux_depth_label": "yosys_inventory_proxy",
        "structural_read_depth": struct.get("read_path_depth"),
        "max_fanout": None,
        "max_fanout_label": "unverified",
        "max_fanout_note": "nextpnr --write JSON omits per-net sink lists; no fanout census without run tree",
        "df_max": round(_df_max(lutx, ramb_eq, ffx), 6),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "fmax_label": res.get("routed_fmax_mhz_label", "nextpnr_timed"),
        "critical_path": cp,
        "binding_class": _binding_class(lutx, ramb_eq, ffx, cp),
    }


def _binding_class(
    lutx: float, ramb_eq: float, ffx: float, cp: dict[str, Any]
) -> str:
    shares = {
        "lut": lutx / DEVICE_LUT_POSITIONS,
        "bram": ramb_eq / DEVICE_RAMB36 if ramb_eq else 0.0,
        "ff": ffx / 269_200.0,
    }
    dominant = max(shares, key=shares.get)  # type: ignore[arg-type]
    if cp.get("bottleneck_class") == "bram_or_lutram_access":
        return "timing_bram_access"
    if cp.get("bottleneck_class") == "routing_limited" and shares["lut"] > 0.02:
        return f"routing_on_{dominant}"
    return f"device_{dominant}_limited"


def aggregate_by_family_p(
    receipts: Iterable[dict[str, Any]],
    *,
    numeric_fields: Sequence[str] = (
        "physical_lut_fraction_pct",
        "slice_lutx_packed",
        "ramb36_equiv",
        "mux_depth_proxy",
        "df_max",
        "routed_fmax_mhz",
    ),
) -> list[dict[str, Any]]:
    buckets: dict[tuple[int, str], list[dict[str, Any]]] = defaultdict(list)
    for rec in receipts:
        row = mechanism_row(rec)
        buckets[(int(row["read_parallelism_p"]), str(row["storage_style"]))].append(row)

    out: list[dict[str, Any]] = []
    for p in sorted({k[0] for k in buckets}):
        for style in FAMILY_ORDER:
            rows = buckets.get((p, style), [])
            if not rows:
                continue
            agg: dict[str, Any] = {
                "read_parallelism_p": p,
                "storage_style": style,
                "n": len(rows),
                "label": "measured_eda",
            }
            for field in numeric_fields:
                vals = [r[field] for r in rows if r.get(field) is not None]
                if vals:
                    agg[f"{field}_median"] = round(statistics.median(vals), 4)
                    if len(vals) > 1:
                        agg[f"{field}_min"] = min(vals)
                        agg[f"{field}_max"] = max(vals)
            modes = [r["binding_class"] for r in rows]
            agg["binding_class_mode"] = max(set(modes), key=modes.count)
            out.append(agg)
    return out


def crossover_winners_at_p(
    receipts_at_p: Sequence[dict[str, Any]],
    *,
    lut_budget: int | None = None,
    bram_budget: float | None = None,
    slicem_budget: float | None = None,
    fmax_mhz: float = 100.0,
) -> dict[str, Any]:
    """Winner by minimum df_max among feasible families (measured_eda)."""
    policy = mapper_policy_row(
        list(receipts_at_p),
        lut_budget=lut_budget,
        bram_budget=bram_budget,
        fmax_mhz=fmax_mhz,
    )
    if slicem_budget is not None:
        filtered: list[dict[str, Any]] = []
        for c in policy.get("candidates") or []:
            style = c["storage_style"]
            rec = next(
                (r for r in receipts_at_p if str(r.get("storage_style")).lower() == style),
                None,
            )
            if rec is None:
                continue
            m = mechanism_row(rec)
            demand = float(m.get("slicem_demand_proxy") or 0)
            feasible = demand <= slicem_budget
            if not feasible:
                c = dict(c)
                c["feasible"] = False
                c.setdefault("excluded_reasons", []).append("slicem_budget")
            filtered.append(c)
        feasible_rows = [c for c in filtered if c.get("feasible")]
        pool = feasible_rows if feasible_rows else filtered
        pool.sort(
            key=lambda r: (r["df_max"], r["ramb36_equiv"], r["slice_lutx"], r["storage_style"])
        )
        winner = pool[0] if pool else None
        policy = {
            **policy,
            "candidates": filtered,
            "winner": winner["storage_style"] if winner else None,
            "slicem_budget": slicem_budget,
            "label": "measured_eda" if feasible_rows else "projected",
        }
    winner_style = policy.get("winner")
    mech = None
    if winner_style:
        rec = next(
            (r for r in receipts_at_p if str(r.get("storage_style")).lower() == winner_style),
            None,
        )
        if rec:
            mech = mechanism_row(rec)
    return {
        "read_parallelism_p": int(receipts_at_p[0].get("read_parallelism_p") or 0) if receipts_at_p else None,
        "winner": winner_style,
        "policy": policy,
        "winner_mechanism": mech,
        "reservation_lut_budget": lut_budget,
        "reservation_bram_budget": bram_budget,
        "reservation_slicem_budget": slicem_budget,
    }


def crossover_regime_table(
    receipts: Sequence[dict[str, Any]],
    *,
    fmax_mhz: float = 100.0,
) -> dict[str, Any]:
    by_p: dict[int, list[dict[str, Any]]] = defaultdict(list)
    for rec in receipts:
        by_p[int(rec.get("read_parallelism_p") or 0)].append(rec)

    scenarios: dict[str, list[dict[str, Any]]] = {}
    for scen_name, scen_kw in RESERVATION_SCENARIOS:
        rows: list[dict[str, Any]] = []
        extra = {k: v for k, v in scen_kw.items() if k != "reservation_kind"}
        for p in sorted(by_p):
            row = crossover_winners_at_p(by_p[p], fmax_mhz=fmax_mhz, **extra)
            row["scenario"] = scen_name
            row["reservation_kind"] = scen_kw.get("reservation_kind", "none")
            rows.append(row)
        scenarios[scen_name] = rows

    baseline = scenarios.get("baseline", [])
    crossovers: list[dict[str, Any]] = []
    prev_winner = None
    for row in baseline:
        w = row.get("winner")
        if prev_winner is not None and w != prev_winner:
            crossovers.append(
                {
                    "p": row["read_parallelism_p"],
                    "from": prev_winner,
                    "to": w,
                    "label": "measured_eda",
                }
            )
        prev_winner = w

    return {
        "label": "measured_eda",
        "reservation_note": (
            "BRAM and SLICEM reservations are modeled budgets on measured census counts "
            "(not Vivado pblocks); physical reservation unverified on this toolchain."
        ),
        "crossover_events": crossovers,
        "scenarios": scenarios,
        "aggregates": aggregate_by_family_p(receipts),
    }


def write_mechanism_bundle(
    receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path,
    cohort: str,
) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    rows = [mechanism_row(r) for r in receipts]
    regime = crossover_regime_table(receipts)
    paths = {
        "rows_json": out_dir / f"mechanism_rows_{cohort}.json",
        "regime_json": out_dir / f"crossover_regime_{cohort}.json",
    }
    paths["rows_json"].write_text(json.dumps(rows, indent=2) + "\n")
    paths["regime_json"].write_text(json.dumps(regime, indent=2) + "\n")
    return paths


def main() -> None:
    from eval.track_c.analysis import load_calibration_pool, load_pilot7_clean_replication

    out = ROOT / "paper" / "track_c" / "generated"
    cal = load_calibration_pool()
    p7 = load_pilot7_clean_replication()
    for cohort, pool in (("t2_clean_v1", cal), ("pilot7_clean_v1", p7)):
        if pool:
            write_mechanism_bundle(pool, out_dir=out, cohort=cohort)
            print(cohort, len(pool), "rows")


if __name__ == "__main__":
    main()