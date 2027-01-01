#!/usr/bin/env python3
"""Deltas: single_slot_shadow vs a270789 (pre-acceptance) and vs 1266d14 (fix_candidate_shadow)."""

from __future__ import annotations

import json
from pathlib import Path

SHADOW = Path("/agent/repos/taalas-sim")
SLOT_CORE = SHADOW / "results/matched_v2/core/init_p/single_slot_shadow"
BASE_A270 = SHADOW / "results/matched_v2/core/init_p"
BASE_1266 = SHADOW / "results/matched_v2/core/init_p/fix_candidate_shadow"
SLOT_INTERV = (
    SHADOW
    / "results/matched_v2/intervention_runs/init_p/single_slot_shadow/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
)
BASE_A270_INTERV = SHADOW / "results/matched_v2/intervention_runs/init_p/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
BASE_1266_INTERV = (
    SHADOW
    / "results/matched_v2/intervention_runs/init_p/fix_candidate_shadow/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
)


def load_metrics(term_path: Path) -> dict | None:
    if not term_path.is_file():
        return None
    term = json.loads(term_path.read_text())
    if term.get("nextpnr_fmax_mhz") is None:
        for exp in term_path.parent.glob("p_storage_*.json"):
            doc = json.loads(exp.read_text())
            res = doc.get("resources") or {}
            term["nextpnr_fmax_mhz"] = res.get("routed_fmax_mhz")
            term["primitive_census"] = res.get("yosys_synth_cells")
            term["packed_lutx"] = res.get("slice_lutx")
            break
    census = term.get("primitive_census") or {}
    return {
        "terminal_status": term.get("terminal_status"),
        "fmax_mhz": term.get("nextpnr_fmax_mhz"),
        "lut_cells": census.get("lut_cells"),
        "packed_lutx": term.get("packed_lutx"),
        "ooc_top_sha256": (term.get("implementation_closure") or {}).get("ooc_top_sha256"),
    }


def delta_pair(cell_id: str, a: dict | None, b: dict | None, baseline_name: str) -> dict:
    af, bf = (a or {}).get("fmax_mhz"), (b or {}).get("fmax_mhz")
    al, bl = (a or {}).get("lut_cells"), (b or {}).get("lut_cells")
    ap, bp = (a or {}).get("packed_lutx"), (b or {}).get("packed_lutx")
    return {
        "cell": cell_id,
        f"baseline_{baseline_name}_fmax_mhz": af,
        "single_slot_fmax_mhz": bf,
        f"delta_vs_{baseline_name}_fmax_mhz": (bf - af) if af is not None and bf is not None else None,
        f"baseline_{baseline_name}_lut_cells": al,
        "single_slot_lut_cells": bl,
        f"delta_vs_{baseline_name}_lut_cells": (bl - al) if al is not None and bl is not None else None,
        f"baseline_{baseline_name}_packed_lutx": ap,
        "single_slot_packed_lutx": bp,
        f"delta_vs_{baseline_name}_packed_lutx": (bp - ap) if ap is not None and bp is not None else None,
    }


def main() -> None:
    rows: list[dict] = []
    for slot_path in sorted(SLOT_CORE.glob("P*/s*/*/terminal_receipt.json")):
        rel = slot_path.relative_to(SLOT_CORE)
        key = str(rel.parent)
        slot = load_metrics(slot_path)
        a270 = load_metrics(BASE_A270 / rel)
        f1266 = load_metrics(BASE_1266 / rel)
        row = {"cell": key}
        row.update(delta_pair(key, a270, slot, "a270789"))
        row.update(delta_pair(key, f1266, slot, "1266d14"))
        rows.append(row)

    for slot_path in sorted((SHADOW / "results/matched_v2/replication/P16/init_p/single_slot_shadow").glob("s*/*/terminal_receipt.json")):
        rel = slot_path.relative_to(SHADOW / "results/matched_v2/replication/P16/init_p/single_slot_shadow")
        key = f"replication/P16/{rel.parent}"
        slot = load_metrics(slot_path)
        row = {"cell": key, "note": "no INIT-P baseline for WP08 P16 in prior passes"}
        row.update(delta_pair(key, None, slot, "a270789"))
        row.update(delta_pair(key, None, slot, "1266d14"))
        rows.append(row)

    slot_i = load_metrics(SLOT_INTERV)
    row = {"cell": "intervention/t16_p8_s7_rearranged_synthetic"}
    row.update(delta_pair("intervention", load_metrics(BASE_A270_INTERV), slot_i, "a270789"))
    row.update(delta_pair("intervention", load_metrics(BASE_1266_INTERV), slot_i, "1266d14"))
    rows.append(row)

    out = SLOT_CORE / "delta_vs_baselines.json"
    doc = {
        "single_slot_rtl": "5ac4cf63f32954251e6b462a64df86587f4fdaa5",
        "baseline_a270789_rtl": "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1",
        "baseline_1266d14_rtl": "1266d14bad106f6367b400dde8422bce7d3ae787",
        "wrapper_note": (
            "single_slot_shadow uses TAG_W=16 OOC emit_ooc @ 5ac4cf6 on coordinator VM. "
            "Archived a270789 and fix_candidate_shadow receipts used fda3e11 8-bit OOC tags."
        ),
        "rows": rows,
    }
    out.write_text(json.dumps(doc, indent=2) + "\n")
    print(out.read_text())


if __name__ == "__main__":
    main()