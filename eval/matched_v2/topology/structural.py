#!/usr/bin/env python3
"""Coefficient-aware structural comparison: topology vs payload vs physical placement."""

from __future__ import annotations

import copy
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from tools import netlist_topology_compare as ntc

ROOT = Path(__file__).resolve().parents[3]
HIST_NETLIST_DIR = ROOT / "runs" / "fpga" / "netlist_topology_v1"
HIST_OUT = ROOT / "results" / "matched_v2" / "topology" / "historical_p16_s7_v1.json"
MATCHED_V2_OUT = ROOT / "results" / "matched_v2" / "topology"


@dataclass(frozen=True)
class StructuralPairVerdict:
    """Reuse decision from post-synthesis structure, excluding proven coefficient payloads."""

    storage_style: str
    topology_identical: bool
    content_digest_identical: bool
    structural_reuse_allowed: bool
    reuse_class: str
    note: str


def classify_pair(pair: dict[str, Any], *, storage_style: str) -> StructuralPairVerdict:
    topo = bool(pair.get("topology_identical"))
    content = bool(pair.get("content_digest_identical"))
    if storage_style == ntc.STYLE_LOGIC:
        # Inferred LOGIC: LUT INIT encodes coefficients; WL hash can move with ABC. Conservative.
        if not topo:
            reuse_class = "logic_restructure"
            allowed = False
            note = (
                "LOGIC flatten+abc9 netlist topology differs; treat aggregate LUT counts and "
                "timing as unreliable for coefficient transfer without per-cell equivalence."
            )
        elif content:
            reuse_class = "identical"
            allowed = True
            note = "Rare: identical topology and content digests."
        else:
            reuse_class = "logic_conservative"
            allowed = False
            note = "Topology WL match with differing INIT digests on LOGIC is not sufficient for reuse."
    elif topo and not content:
        reuse_class = "payload_only"
        allowed = True
        note = (
            "Connectivity and control structure match; only INIT/RAM coefficient fields differ — "
            "packed resource characterization may transfer; timing/occupancy still need placement evidence."
        )
    elif topo and content:
        reuse_class = "identical"
        allowed = True
        note = "Full structural and content match (unexpected for distinct coefficient images)."
    else:
        reuse_class = "topology_change"
        allowed = False
        note = "Graph structure differs; require fresh synthesis characterization."

    return StructuralPairVerdict(
        storage_style=storage_style,
        topology_identical=topo,
        content_digest_identical=content,
        structural_reuse_allowed=allowed,
        reuse_class=reuse_class,
        note=note,
    )


def structural_inventory(doc: dict[str, Any]) -> dict[str, Any]:
    """Primitive / reader instance roll-up beyond raw type counts."""
    inv = ntc.cell_type_inventory(doc)
    bram_storage = sum(
        n for t, n in inv.items() if "weight_storage_bram" in t or t.startswith("RAMB")
    )
    dist_storage = sum(
        n for t, n in inv.items() if "weight_storage_dist" in t or t == "RAM64M"
    )
    init_markers = sum(
        n for t, n in inv.items() if "weight_init" in t or "weight_storage_aligned" in t
    )
    logic_markers = sum(n for t, n in inv.items() if "weight_logic" in t)
    return {
        "cell_type_inventory": inv,
        "storage_reader_markers": {
            "bram_family_cells": bram_storage,
            "distributed_family_cells": dist_storage,
            "explicit_init_markers": init_markers,
            "logic_read_markers": logic_markers,
        },
    }


def bram_aligned_confusion_note() -> dict[str, str]:
    return {
        "question": (
            "Does LOGIC netlist contain weight_storage_bram_aligned_p (+1 vs T16)?"
        ),
        "answer": (
            "No. weight_storage_bram_aligned_p appears in BRAM-family post-synthesis netlists "
            "(T16/PR16 bram pairs share the same BRAM paramod inventory). LOGIC uses "
            "g_logic / weight_logic_* only. A +1 in JSON is almost certainly the BRAM pair block, "
            "not LOGIC."
        ),
        "published_logic_receipts": (
            "Historical logic_inferred receipts: yosys_synth_cells list LUT6 only; RAMB36E1 count 0."
        ),
    }


def negative_control_mutations(doc: dict[str, Any]) -> dict[str, bool]:
    """Synthetic edits must flip topology hash but not content-only checks where applicable."""

    base_hash = ntc.topology_multiset_hash(doc)
    base_content = ntc.content_params_digest(doc)

    def _flip_connectivity() -> dict[str, Any]:
        mutated = copy.deepcopy(doc)
        modules = mutated.get("modules") or {}
        for mod_name, mod in modules.items():
            cells = mod.setdefault("cells", {})
            if not isinstance(cells, dict):
                continue
            anchor_net = "\\negative_control_anchor"
            for cell in cells.values():
                ports = cell.get("connections") or cell.get("ports") or {}
                if isinstance(ports, dict):
                    for pv in ports.values():
                        if isinstance(pv, list) and pv and isinstance(pv[0], str) and pv[0].startswith("\\"):
                            anchor_net = pv[0]
                            break
                    else:
                        continue
                    break
            cells["__negative_control_extra_lut6"] = {
                "type": "LUT6",
                "connections": {"I0": [anchor_net], "O": [f"\\{mod_name}__nc_tap"]},
                "parameters": {"INIT": "64'h0"},
            }
            break
        return mutated

    def _flip_init_only() -> dict[str, Any]:
        mutated = copy.deepcopy(doc)
        for mod in (mutated.get("modules") or {}).values():
            for cell in (mod.get("cells") or {}).values():
                params = cell.get("parameters") or {}
                if isinstance(params, dict) and "INIT" in params:
                    params["INIT"] = "64'hdeadbeefdeadbeef"
                    break
            else:
                continue
            break
        return mutated

    m_conn = _flip_connectivity()
    m_init = _flip_init_only()
    return {
        "baseline_topology_hash": base_hash,
        "connectivity_mutation_changes_topology": ntc.topology_multiset_hash(m_conn) != base_hash,
        "connectivity_mutation_preserves_content_digest": ntc.content_params_digest(m_conn)
        == base_content,
        "init_mutation_changes_content_digest": ntc.content_params_digest(m_init) != base_content,
        "init_mutation_may_preserve_topology": ntc.topology_multiset_hash(m_init) == base_hash,
    }


def emit_historical_report(
    *,
    netlist_dir: Path | None = None,
    out: Path | None = None,
    p: int = 16,
    seed: int = 7,
) -> Path:
    netlist_dir = netlist_dir or HIST_NETLIST_DIR
    out = out or HIST_OUT
    out.parent.mkdir(parents=True, exist_ok=True)

    legacy_path = ROOT / "results" / "netlist_topology_v1.json"
    ntc.emit_topology_artifacts(
        out=legacy_path,
        netlist_dir=netlist_dir if netlist_dir.is_dir() else None,
        p=p,
        seed=seed,
    )
    core = json.loads(legacy_path.read_text(encoding="utf-8"))

    verdicts: list[dict[str, Any]] = []
    inventories: dict[str, Any] = {}
    if netlist_dir.is_dir():
        for style in ntc.default_families():
            slug = style.lower()
            left = netlist_dir / f"T16_P{p}_{slug}_s{seed}" / "netlist.json"
            right = netlist_dir / f"PR16_P{p}_{slug}_s{seed}" / "netlist.json"
            if left.is_file():
                inventories[f"T16_{style}"] = structural_inventory(ntc.load_netlist(left))
            if right.is_file():
                inventories[f"PR16_{style}"] = structural_inventory(ntc.load_netlist(right))
            for row in core.get("equal_geometry_pairs") or []:
                if row.get("storage_style") == style and row.get("topology_hash_left"):
                    v = classify_pair(row, storage_style=style)
                    verdicts.append(
                        {
                            "storage_style": v.storage_style,
                            "reuse_class": v.reuse_class,
                            "structural_reuse_allowed": v.structural_reuse_allowed,
                            "topology_identical": v.topology_identical,
                            "content_digest_identical": v.content_digest_identical,
                            "note": v.note,
                        }
                    )
                    break

    neg: dict[str, Any] = {}
    sample = netlist_dir / f"T16_P{p}_bram_s{seed}" / "netlist.json"
    if sample.is_file():
        neg = negative_control_mutations(ntc.load_netlist(sample))

    report: dict[str, Any] = {
        "schema_version": "matched-v2-topology-historical-v1",
        "population": "historical_pilot7_clean_v1_and_pr16_prospective_v1",
        "read_parallelism_p": p,
        "implementation_seed": seed,
        "evidence_labels": {
            "post_synthesis": "Yosys write_json on cloud VM (openXC7 pin 68a64b21…)",
            "post_place": "nextpnr-xilinx --write routed.json, seeds 7/13/29, xc7a200tsbg484",
            "receipt_rollup": "nextpnr_timed from committed receipts",
        },
        "coefficient_images": core.get("coefficient_images"),
        "coefficient_aware_verdicts": verdicts,
        "structural_inventory_by_image_family": inventories,
        "bram_aligned_in_logic_clarification": bram_aligned_confusion_note(),
        "logic_family_hierarchy_audit": core.get("logic_family_hierarchy_audit"),
        "pr16_seed_variability": core.get("pr16_seed_variability"),
        "pr16_seed_placement_topology": core.get("pr16_seed_placement_topology"),
        "placement_lut_rows": core.get("placement_lut_comparisons"),
        "equal_geometry_netlist_pairs": core.get("equal_geometry_pairs"),
        "negative_control_sanity": neg,
        "matched_v2_placeholder": {
            "label": "pending",
            "note": "Re-run emit_historical_report with netlist_dir=results/matched_v2/... when WP06 receipts land.",
        },
    }
    out.write_text(json.dumps(report, indent=2) + "\n")
    return out


def main() -> None:
    path = emit_historical_report()
    print(path)


if __name__ == "__main__":
    main()