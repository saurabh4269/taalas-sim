#!/usr/bin/env python3
"""Per-cell fmax and LUT deltas: fix_candidate_shadow vs pre-acceptance a270789 receipts."""

from __future__ import annotations

import json
from pathlib import Path

SHADOW = Path("/agent/repos/taalas-sim")
BASE_CORE = SHADOW / "results/matched_v2/core/init_p"
FIX_CORE = BASE_CORE / "fix_candidate_shadow"
BASE_INTERV = SHADOW / "results/matched_v2/intervention_runs/init_p/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
FIX_INTERV = (
    SHADOW
    / "results/matched_v2/intervention_runs/init_p/fix_candidate_shadow/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
)


def load_terminal(path: Path) -> dict | None:
    if not path.is_file():
        return None
    term = json.loads(path.read_text())
    if term.get("nextpnr_fmax_mhz") is None:
        for exp in path.parent.glob("p_storage_*.json"):
            doc = json.loads(exp.read_text())
            res = doc.get("resources") or {}
            term["nextpnr_fmax_mhz"] = res.get("routed_fmax_mhz")
            term["primitive_census"] = res.get("yosys_synth_cells")
            term["packed_lutx"] = res.get("slice_lutx")
            break
    return term


def lut_cells(term: dict | None) -> int | None:
    if not term:
        return None
    census = term.get("primitive_census") or {}
    return census.get("lut_cells")


def fmax(term: dict | None) -> float | None:
    if not term:
        return None
    v = term.get("nextpnr_fmax_mhz")
    return float(v) if v is not None else None


def delta_row(cell_id: str, base: dict | None, fix: dict | None) -> dict:
    bf, ff = fmax(base), fmax(fix)
    bl, fl = lut_cells(base), lut_cells(fix)
    bp, fp = base.get("packed_lutx") if base else None, fix.get("packed_lutx") if fix else None
    return {
        "cell": cell_id,
        "baseline_fmax_mhz": bf,
        "fix_fmax_mhz": ff,
        "delta_fmax_mhz": (ff - bf) if bf is not None and ff is not None else None,
        "baseline_lut_cells": bl,
        "fix_lut_cells": fl,
        "delta_lut_cells": (fl - bl) if bl is not None and fl is not None else None,
        "baseline_packed_lutx": bp,
        "fix_packed_lutx": fp,
        "delta_packed_lutx": (fp - bp) if bp is not None and fp is not None else None,
        "baseline_status": base.get("terminal_status") if base else None,
        "fix_status": fix.get("terminal_status") if fix else None,
    }


def main() -> None:
    rows: list[dict] = []
    for fix_path in sorted(FIX_CORE.glob("P*/s*/*/terminal_receipt.json")):
        rel = fix_path.relative_to(FIX_CORE)
        base_path = BASE_CORE / rel
        rows.append(delta_row(str(rel.parent), load_terminal(base_path), load_terminal(fix_path)))

    for fix_path in sorted((SHADOW / "results/matched_v2/replication/P16/init_p/fix_candidate_shadow").glob("s*/*/terminal_receipt.json")):
        rel = fix_path.relative_to(SHADOW / "results/matched_v2/replication/P16/init_p/fix_candidate_shadow")
        rows.append(
            delta_row(
                f"replication/P16/{rel.parent}",
                None,
                load_terminal(fix_path),
            )
        )

    fix_interv = load_terminal(FIX_INTERV)
    if fix_interv and fix_interv.get("nextpnr_fmax_mhz") is None:
        rpath = fix_interv.get("receipt_path")
        if rpath and Path(rpath).is_file():
            doc = json.loads(Path(rpath).read_text())
            res = doc.get("resources") or {}
            fix_interv["nextpnr_fmax_mhz"] = res.get("routed_fmax_mhz")
            fix_interv["primitive_census"] = res.get("yosys_synth_cells")
            fix_interv["packed_lutx"] = res.get("slice_lutx")
    rows.append(
        delta_row(
            "intervention/t16_p8_s7_rearranged_synthetic",
            load_terminal(BASE_INTERV),
            fix_interv,
        )
    )

    out = FIX_CORE / "delta_vs_a270789.json"
    out.write_text(json.dumps({"baseline_rtl": "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1", "rows": rows}, indent=2) + "\n")
    print(out.read_text())


if __name__ == "__main__":
    main()