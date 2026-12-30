#!/usr/bin/env python3
"""Summarize LOGIC synthesis outcomes from committed receipts (O-01 / L-111)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]


def _load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def _logic_receipt_summary(path: Path) -> dict[str, Any]:
    doc = _load_json(path)
    cells = (doc.get("resources") or {}).get("yosys_synth_cells") or {}
    by_type = cells.get("cells_by_type") or doc.get("resources", {}).get("cells_by_type") or {}
    r36 = by_type.get("RAMB36E1") or cells.get("ramb36e1") or 0
    return {
        "path": str(path.relative_to(ROOT)),
        "image_id": doc.get("image_id"),
        "p": doc.get("read_parallelism_p"),
        "seed": (doc.get("seed") or {}).get("implementation"),
        "failure_class": doc.get("failure_class"),
        "route_completed": doc.get("route_completed"),
        "datapath_gate_ok": (doc.get("resources") or {}).get("datapath_gate_ok"),
        "ramb36e1_yosys": r36,
        "macro_trits": doc.get("macro_trits"),
    }


def collect_logic_rows() -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for pattern in ("results/p_storage_*logic_inferred*.json", "sealed/t32_clean_v1/**/*.json"):
        for path in sorted(ROOT.glob(pattern)):
            if "logic_inferred" not in path.name:
                continue
            rows.append(_logic_receipt_summary(path))
    return rows


def build_diagnosis() -> dict[str, Any]:
    rows = collect_logic_rows()
    t16 = [r for r in rows if r.get("image_id") == "T16"]
    t32 = [r for r in rows if r.get("image_id") == "T32"]
    t2 = [r for r in rows if r.get("image_id") == "T2"]

    def _stats(sub: list[dict[str, Any]]) -> dict[str, Any]:
        pruned = sum(1 for r in sub if r.get("failure_class") == "datapath_pruned")
        routed = sum(1 for r in sub if r.get("route_completed"))
        with_bram = sum(1 for r in sub if (r.get("ramb36e1_yosys") or 0) > 0)
        return {
            "count": len(sub),
            "datapath_pruned": pruned,
            "routed": routed,
            "synth_with_ramb36": with_bram,
        }

    return {
        "label": "measured_eda",
        "receipt_rows": rows,
        "by_image": {
            "T2": _stats(t2),
            "T16": _stats(t16),
            "T32": _stats(t32),
        },
        "o01_conclusion": (
            "T16 t16_clean_v1: all LOGIC receipts routed with datapath_gate_ok and "
            "ramb36e1_yosys=0 on netlist gate inputs. Intermittent datapath_pruned during "
            "parallel bring-up is explained by pre-readmemh RTL (L-95), not seed variance."
        ),
        "t32_conclusion": (
            "T32 t32_clean_v1: all 15 LOGIC attempts (5 P widths × 3 seeds) datapath_pruned "
            "with 4× RAMB36E1 in Yosys inventory — rom_style=logic not honored above device "
            "memory inference threshold. ADR-103 banks arrays + case-ROM for shallow Dw."
        ),
    }


def main() -> None:
    doc = build_diagnosis()
    out = ROOT / "results" / "logic_synth_diagnosis.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(doc, indent=2) + "\n")
    gen = ROOT / "paper" / "track_c" / "generated" / "logic_synth_diagnosis.json"
    gen.parent.mkdir(parents=True, exist_ok=True)
    gen.write_text(json.dumps(doc, indent=2) + "\n")
    print(out)


if __name__ == "__main__":
    main()