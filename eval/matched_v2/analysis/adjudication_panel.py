#!/usr/bin/env python3
"""BEL/PIP Jaccard panel data: cross-image (Agent D adjudication) vs cross-seed proxies."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.analysis.placement_metrics import DEFAULT_PLACEMENT_JSON, iter_cells, load_placement_metrics

ROOT = Path(__file__).resolve().parents[3]
ADJ_100T = ROOT / "results/matched_v2/topology/fasm_adjudication_xc7a100tcsg324_P16_s7.json"
ADJ_200T = ROOT / "results/matched_v2/topology/fasm_adjudication_xc7a200tsbg484_P16_s7.json"
HIST_TOPO = ROOT / "results/matched_v2/topology/historical_p16_s7_v1.json"

SEEDS = (7, 13, 29)
FAMILY_ORDER = ("bram", "lutram", "init_p", "init_s", "logic")
HIST_FAMILY_MAP = {"lutram": "dist", "logic": "logic_inferred"}


def _load_adj(path: Path) -> dict[str, dict[str, Any]]:
    if not path.is_file():
        return {}
    doc = json.loads(path.read_text(encoding="utf-8"))
    return {str(r["family"]): r for r in doc.get("rows") or []}


def _min_pairwise_bel_fp_jaccard(cells: list[dict[str, Any]], *, family: str, image: str) -> float | None:
    by_seed = {
        int(r["implementation_seed"]): r.get("bel_fp")
        for r in cells
        if r["storage_family"] == family and r["image_id"] == image
    }
    if len(by_seed) < 2:
        return None
    scores: list[float] = []
    for a in SEEDS:
        for b in SEEDS:
            if b <= a:
                continue
            if a not in by_seed or b not in by_seed:
                continue
            scores.append(1.0 if by_seed[a] == by_seed[b] else 0.0)
    return min(scores) if scores else None


def _cross_seed_occupancy_jaccard_min(family: str) -> float | None:
    if not HIST_TOPO.is_file():
        return None
    doc = json.loads(HIST_TOPO.read_text(encoding="utf-8"))
    block = (doc.get("pr16_seed_placement_topology") or {}).get(HIST_FAMILY_MAP.get(family, family))
    if not block:
        return None
    val = block.get("pairwise_jaccard_min")
    return float(val) if val is not None else None


def build_jaccard_panel_data(
    *,
    placement_path: Path | None = None,
) -> dict[str, Any]:
    adj_100 = _load_adj(ADJ_100T)
    adj_200 = _load_adj(ADJ_200T)
    cells: list[dict[str, Any]] = []
    if (placement_path or DEFAULT_PLACEMENT_JSON).is_file():
        cells = iter_cells(load_placement_metrics(placement_path))

    families: dict[str, Any] = {}
    for fam in FAMILY_ORDER:
        row_100 = adj_100.get(fam) or adj_100.get("logic_inferred" if fam == "logic" else "")
        row_200 = adj_200.get(fam) or adj_200.get("logic_inferred" if fam == "logic" else "")
        cross_img_bel = row_100.get("bel_binding_jaccard") if row_100 else None
        cross_img_pip = row_100.get("pip_set_jaccard") if row_100 else None
        if cross_img_bel is None and row_200:
            cross_img_bel = row_200.get("bel_binding_jaccard")
            cross_img_pip = row_200.get("pip_set_jaccard")
        bel_t16 = _min_pairwise_bel_fp_jaccard(cells, family=fam, image="T16") if cells else None
        bel_pr16 = _min_pairwise_bel_fp_jaccard(cells, family=fam, image="PR16") if cells else None
        cross_seed_bel_vals = [x for x in (bel_t16, bel_pr16) if x is not None]
        cross_seed_bel = min(cross_seed_bel_vals) if cross_seed_bel_vals else None
        cross_seed_pip_proxy = _cross_seed_occupancy_jaccard_min(fam)
        families[fam] = {
            "cross_image_same_seed": {
                "bel_binding_jaccard": cross_img_bel,
                "pip_set_jaccard": cross_img_pip,
                "device_adjudication": row_100.get("device") if row_100 else row_200.get("device") if row_200 else None,
                "read_parallelism_p": 16,
                "implementation_seed": 7,
                "placement_routing_identical_non_coefficient_fasm": (
                    row_100.get("placement_routing_identical_non_coefficient_fasm") if row_100 else None
                ),
                "coefficient_fasm_only_differences": (
                    row_100.get("coefficient_fasm_only_differences") if row_100 else None
                ),
                "evidence_label": "measured_eda fasm_adjudication_agent_d",
            },
            "cross_seed_same_image": {
                "bel_fingerprint_min_pairwise_jaccard_p8": cross_seed_bel,
                "pip_or_lut_occupancy_jaccard_min_pr16_p16_200t": cross_seed_pip_proxy,
                "evidence_label": (
                    "cross_seed_bel: wp02_preaccept bel_fp P8 100T; "
                    "cross_seed_pip_proxy: historical PR16 P16 LUT-half occupancy (pending fixed-RTL FASM shadow)"
                ),
            },
            "adjudication_200t": {
                "bel_binding_jaccard": row_200.get("bel_binding_jaccard") if row_200 else None,
                "pip_set_jaccard": row_200.get("pip_set_jaccard") if row_200 else None,
            },
        }

    non_logic_resolved = all(
        families[f]["cross_image_same_seed"].get("bel_binding_jaccard") == 1.0
        and families[f]["cross_image_same_seed"].get("pip_set_jaccard") == 1.0
        for f in ("bram", "lutram", "init_p", "init_s")
        if families[f]["cross_image_same_seed"].get("bel_binding_jaccard") is not None
    )
    return {
        "schema": "matched_v2_jaccard_panel/1",
        "placement_routing_identity": {
            "non_logic": "resolved_identical_placement_routing_preaccept_rtl_p16_s7"
            if non_logic_resolved
            else "partial",
            "logic": "content_sensitive_placement_routing",
            "adjudication_pr": 141,
            "rtl_commit": "a270789",
            "extend_when": "fixed RTL shadow matrices rerun (P8 full FASM cross-seed)",
        },
        "sources": {
            "fasm_adjudication_100t": str(ADJ_100T),
            "fasm_adjudication_200t": str(ADJ_200T),
            "placement_metrics": str(placement_path or DEFAULT_PLACEMENT_JSON),
            "historical_topology": str(HIST_TOPO),
        },
        "per_family": families,
    }


def summarize_adjudication_verdict(panel: dict[str, Any]) -> str:
    ident = panel.get("placement_routing_identity") or {}
    return (
        "Non-LOGIC T16 vs PR16 at matched seed: BEL and PIP Jaccard 1.0 on 100T and 200T (PR #141); "
        "FASM diffs are coefficient INIT/INITP values only (512 LUT INITs; 144 BRAM INIT/INITP). "
        "LOGIC: BEL ~0.24 and PIP ~0.06 (P16 seed 7). "
        f"Scope: pre-acceptance RTL `{ident.get('rtl_commit', 'a270789')}`; "
        f"{ident.get('extend_when', '')}"
    )