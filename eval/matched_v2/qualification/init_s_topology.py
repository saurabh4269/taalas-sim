"""INIT-S mapped-netlist topology audit (measured_eda / derived)."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

# WP02 release candidate T16 P8 init_s synth matrix (PR #147, a270789)
EXPECTED_INIT_S_LUT6_T16_P8 = 1042
EXPECTED_LOGIC_LUT6_T16_P8 = 1044


@dataclass
class TopoResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _count_cells(netlist: dict) -> dict[str, int]:
    counts: dict[str, int] = {}
    for mod in netlist.get("modules", {}).values():
        for cell in mod.get("cells", {}).values():
            ctype = str(cell.get("type", "unknown"))
            counts[ctype] = counts.get(ctype, 0) + 1
    return counts


def _count_init_literals(netlist: dict) -> int:
    n = 0
    blob = json.dumps(netlist)
    n += len(re.findall(r'"INIT":"[01x]+"', blob))
    return n


def audit_init_s_emitter(source_sv: Path, *, init_s_leaves: int = 512) -> TopoResult:
    label = "derived"
    if not source_sv.is_file():
        return TopoResult("init_s_emitter_sv", False, label, f"missing {source_sv}")
    text = source_sv.read_text()
    planes = text.count("lut6_bit_plane")
    ok = planes == init_s_leaves
    return TopoResult(
        "init_s_emitter_lut6_bit_planes",
        ok,
        label,
        f"lut6_bit_plane instances={planes} (expect {init_s_leaves} explicit INIT planes; "
        f"maps to {EXPECTED_INIT_S_LUT6_T16_P8} LUT6 in WP02 synth rollup, vs LOGIC {EXPECTED_LOGIC_LUT6_T16_P8})",
        None if ok else {"planes": planes, "init_s_leaves": init_s_leaves},
    )


def audit_init_s_netlist(
    *,
    netlist_json: Path,
    p: int = 8,
    logic_lut6_reference: int = EXPECTED_LOGIC_LUT6_T16_P8,
) -> list[TopoResult]:
    label = "measured_eda"
    if not netlist_json.is_file():
        return [
            TopoResult(
                "init_s_lut6_inventory",
                False,
                label,
                f"missing {netlist_json}",
            )
        ]
    net = json.loads(netlist_json.read_text())
    counts = _count_cells(net)
    lut6 = counts.get("LUT6", 0)
    lut62 = counts.get("LUT6_2", 0)
    ramb = counts.get("RAMB36E1", 0) + counts.get("RAMB18E1", 0)
    init_fields = _count_init_literals(net)

    out = [
        TopoResult(
            "init_s_lut6_count",
            lut6 == EXPECTED_INIT_S_LUT6_T16_P8,
            label,
            f"LUT6 cells={lut6} expected={EXPECTED_INIT_S_LUT6_T16_P8} "
            f"(LOGIC reference={logic_lut6_reference})",
            None
            if lut6 == EXPECTED_INIT_S_LUT6_T16_P8
            else {"lut6": lut6, "counts": counts},
        ),
        TopoResult(
            "init_s_not_logic_rom",
            lut62 == 0 and ramb == 0,
            label,
            f"LUT6_2={lut62} BRAM={ramb} (expect explicit LUT6-only plane readers)",
            {"counts": counts} if lut62 or ramb else None,
        ),
        TopoResult(
            "init_s_init_planes_present",
            init_fields >= lut6,
            label,
            f"INIT parameters in netlist JSON: {init_fields} (LUT6={lut6})",
        ),
        TopoResult(
            "init_s_near_logic_but_distinct",
            lut6 < logic_lut6_reference and lut6 > 0,
            label,
            f"topology distinct from LOGIC LUT6 wall ({logic_lut6_reference}): init_s={lut6}",
        ),
    ]
    return out