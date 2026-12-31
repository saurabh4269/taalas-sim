#!/usr/bin/env python3
"""Physical attribution evidence table (Codex review finding 10): receipts, not subtraction proxies."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.attribution import (
    classify_critical_path,
    decompose_storage_overhead,
    explicit_init_attribution,
)
from eval.track_c.geometry_invariance import load_t16_receipt

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"

ANCHOR_P = 8
ANCHOR_SEED = 7
COMPARE_STYLES = ("init_p", "init_s", "bram", "dist", "logic_inferred")


def _bel_utilisation_summary(log: Any) -> dict[str, Any]:
    """Summarise nextpnr BEL utilisation (dict or log text)."""
    if not log:
        return {"label": "measured_eda_post_route"}
    if isinstance(log, dict):
        lut = log.get("SLICE_LUTX") or {}
        used = lut.get("used")
        avail = lut.get("avail")
        pct = round(100.0 * float(used) / float(avail), 4) if used is not None and avail else None
        return {
            "slice_lutx_used": used,
            "slice_lutx_avail": avail,
            "slice_lutx_util_pct": pct,
            "label": "measured_eda_post_route",
        }
    used = avail = None
    for line in str(log).splitlines():
        m = re.search(r"Used wire segments\s*:\s*(\d+)", line)
        if m:
            used = float(m.group(1))
        m = re.search(r"Available wire segments\s*:\s*(\d+)", line)
        if m:
            avail = float(m.group(1))
    pct = round(100.0 * used / avail, 3) if used is not None and avail else None
    return {
        "wire_used": used,
        "wire_available": avail,
        "wire_util_pct": pct,
        "label": "measured_eda_post_route",
    }


def evidence_row(receipt: dict[str, Any]) -> dict[str, Any]:
    expl = explicit_init_attribution(receipt)
    dec = decompose_storage_overhead(receipt)
    cp = classify_critical_path(receipt)
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    census = bel.get("bel_census") or {}
    cells = (res.get("yosys_synth_cells") or {}).get("cells_by_type") or res.get("cells_by_type") or {}
    wire = _bel_utilisation_summary(bel.get("utilisation_log"))
    lut6_2 = int(cells.get("LUT6_2", 0))
    lut6 = int(cells.get("LUT6", 0))
    style = str(receipt.get("storage_style") or "").lower()
    return {
        "configuration_id": receipt.get("configuration_id"),
        "read_parallelism_p": receipt.get("read_parallelism_p"),
        "storage_style": style,
        "implementation_seed": (receipt.get("seed") or {}).get("implementation"),
        "image_id": receipt.get("image_id"),
        "explicit_weight_leaves_projected": expl.get("explicit_weight_leaves_projected"),
        "yosys_lut6_2": lut6_2,
        "yosys_lut6": lut6,
        "yosys_lut_primitive_total": expl.get("yosys_lut_primitive_total"),
        "packed_slice_lutx": expl.get("packed_slice_lutx"),
        "packed_slice_lutx_label": expl.get("packed_slice_lutx_label"),
        "occupied_lut_positions": expl.get("occupied_lut_positions"),
        "occupied_lut_positions_label": expl.get("occupied_lut_positions_label"),
        "cells_with_bel": census.get("cells_with_bel"),
        "occupied_slices": census.get("occupied_slices"),
        "routed_cell_types": census.get("routed_cell_types"),
        "ramb36e1_bel": bel.get("ramb36e1"),
        "ramb18e1_bel": bel.get("ramb18e1"),
        "wire_overuse": bel.get("wire_overuse") or res.get("wire_overuse"),
        "bel_utilisation": wire,
        "routing_share_pct": expl.get("routing_share_pct"),
        "routing_share_label": expl.get("routing_share_label"),
        "logic_delay_ns": (res.get("critical_path_breakdown") or {}).get("logic_delay_ns"),
        "routing_delay_ns": (res.get("critical_path_breakdown") or {}).get("routing_delay_ns"),
        "cp_owner": cp.get("cp_owner"),
        "cp_bottleneck": cp.get("bottleneck_class"),
        "routed_fmax_mhz": expl.get("routed_fmax_mhz"),
        "fmax_label": expl.get("fmax_label"),
        "subtractive_mac_proxy_lutx": dec.get("overhead_slice_lutx"),
        "subtractive_mac_proxy_note": dec.get("note"),
        "subtractive_mac_proxy_label": "inferred_yosys_minus_packed_lutx",
    }


def attribution_claims(rows: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    """Support or weaken manuscript attribution statements using anchored rows."""
    by_style = {str(r["storage_style"]): r for r in rows}
    init_p = by_style.get("init_p")
    init_s = by_style.get("init_s")
    bram = by_style.get("bram")
    claims: list[dict[str, Any]] = []

    if init_p and init_s:
        same_leaves = init_p.get("explicit_weight_leaves_projected") == init_s.get(
            "explicit_weight_leaves_projected"
        )
        lut_gap = int(init_p.get("packed_slice_lutx") or 0) - int(init_s.get("packed_slice_lutx") or 0)
        claims.append(
            {
                "claim_id": "equal_leaves_different_packed_lutx",
                "statement": (
                    "Equal explicit INIT weight leaves can yield markedly different "
                    "packed SLICE_LUTX and timing at the same P and seed."
                ),
                "verdict": "supported" if same_leaves and lut_gap > 500 else "weakened",
                "evidence_class": "measured_eda nextpnr-timed",
                "detail": {
                    "init_p_lutx": init_p.get("packed_slice_lutx"),
                    "init_s_lutx": init_s.get("packed_slice_lutx"),
                    "delta_lutx": lut_gap,
                    "weight_leaves": init_p.get("explicit_weight_leaves_projected"),
                    "init_p_routing_pct": init_p.get("routing_share_pct"),
                    "init_s_routing_pct": init_s.get("routing_share_pct"),
                    "init_p_fmax_mhz": init_p.get("routed_fmax_mhz"),
                    "init_s_fmax_mhz": init_s.get("routed_fmax_mhz"),
                },
            }
        )

    if init_p:
        rtg = float(init_p.get("routing_share_pct") or 0)
        claims.append(
            {
                "claim_id": "init_p_routing_limited_cp",
                "statement": "INIT-P critical path is routing-dominated at the anchor corner.",
                "verdict": "supported" if rtg >= 55.0 else "weakened",
                "evidence_class": "measured_eda nextpnr-timed",
                "detail": {
                    "routing_share_pct": rtg,
                    "logic_delay_ns": init_p.get("logic_delay_ns"),
                    "routing_delay_ns": init_p.get("routing_delay_ns"),
                    "cp_bottleneck": init_p.get("cp_bottleneck"),
                    "cp_owner": init_p.get("cp_owner"),
                },
            }
        )

    if bram:
        bram_lutx = int(bram.get("packed_slice_lutx") or 0)
        claims.append(
            {
                "claim_id": "bram_carries_substantial_lut_datapath",
                "statement": (
                    "BRAM storage still occupies hundreds of routed LUTs in the shared datapath "
                    "(not LUT-free storage)."
                ),
                "verdict": "supported" if bram_lutx >= 200 else "weakened",
                "evidence_class": "measured_eda post-route BEL census",
                "detail": {
                    "packed_slice_lutx": bram_lutx,
                    "occupied_lut_positions": bram.get("occupied_lut_positions"),
                    "ramb36e1_bel": bram.get("ramb36e1_bel"),
                    "ramb18e1_bel": bram.get("ramb18e1_bel"),
                },
            }
        )

    if init_p:
        proxy = int(init_p.get("subtractive_mac_proxy_lutx") or 0)
        claims.append(
            {
                "claim_id": "subtractive_common_mac_fraction",
                "statement": (
                    "Subtracting Yosys storage leaves from packed SLICE_LUTX isolates a "
                    "interpretable common MAC/control share of routed resources."
                ),
                "verdict": "weakened",
                "evidence_class": "inferred proxy (mixes synthesis vs post-route accounting)",
                "detail": {
                    "subtractive_mac_proxy_lutx": proxy,
                    "packed_slice_lutx": init_p.get("packed_slice_lutx"),
                    "yosys_lut6_2": init_p.get("yosys_lut6_2"),
                    "note": init_p.get("subtractive_mac_proxy_note"),
                    "preferred_method": "explicit_init_attribution() + bel_census; not residual subtraction",
                },
            }
        )

    bel_util = init_p.get("bel_utilisation") if init_p else {}
    if init_p and bel_util.get("slice_lutx_util_pct") is not None:
        claims.append(
            {
                "claim_id": "bel_util_reported_nextpnr",
                "statement": (
                    "Post-route BEL utilisation (SLICE_LUTX used/available) is reported from nextpnr."
                ),
                "verdict": "supported",
                "evidence_class": "measured_eda post-route",
                "detail": bel_util,
            }
        )

    return claims


def build_anchor_evidence(
    *,
    p: int = ANCHOR_P,
    seed: int = ANCHOR_SEED,
    styles: Sequence[str] = COMPARE_STYLES,
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for style in styles:
        rec = load_t16_receipt(p, style, seed)
        if rec is None:
            continue
        rows.append(evidence_row(rec))
    return {
        "label": "measured_eda",
        "anchor": {"image_id": "T16", "read_parallelism_p": p, "implementation_seed": seed},
        "rows": rows,
        "attribution_claims": attribution_claims(rows),
    }


def write_physical_attribution_table(doc: dict[str, Any], path: Path) -> None:
    lines = [
        "% auto-generated; evidence: measured_eda (BEL census, nextpnr-timed); ADR-123",
        "\\begin{tabular}{@{}l r r r r r r r@{}}",
        "\\toprule",
        "Style & Wt.\\ leaves & LUT6\\_2 & LUTX & Occ.\\ LUT & Wire\\% & Rtg.\\% & Fmax \\\\",
        "\\midrule",
    ]
    for row in doc.get("rows") or []:
        style = str(row.get("storage_style") or "").replace("_", "\\_")
        leaves = row.get("explicit_weight_leaves_projected")
        lut62 = row.get("yosys_lut6_2")
        lutx = row.get("packed_slice_lutx")
        occ = row.get("occupied_lut_positions")
        wire = (row.get("bel_utilisation") or {}).get("slice_lutx_util_pct")
        rtg = row.get("routing_share_pct")
        fmax = row.get("routed_fmax_mhz")
        wire_s = f"{wire:.2f}" if wire is not None else "---"
        rtg_s = f"{float(rtg):.2f}" if rtg is not None else "---"
        fmax_s = f"{float(fmax):.2f}" if fmax is not None else "---"
        leaves_s = str(leaves) if leaves is not None else "---"
        lines.append(
            f"{style} & {leaves_s} & {lut62} & {lutx} & {occ} & {wire_s} & {rtg_s} & {fmax_s} \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}", ""]
    path.write_text("\n".join(lines))


def write_attribution_claim_macros(doc: dict[str, Any], path: Path) -> None:
    lines = ["% auto-generated attribution claim verdicts (measured/simulated/nextpnr-timed)"]
    for claim in doc.get("attribution_claims") or []:
        cid = str(claim.get("claim_id") or "unknown").replace("-", "_")
        verdict = str(claim.get("verdict") or "unverified")
        lines.append(f"\\providecommand{{\\AttrClaim{cid}}}{{{verdict}}}")
        detail = claim.get("detail") or {}
        if claim.get("claim_id") == "equal_leaves_different_packed_lutx":
            lines.append(f"\\providecommand{{\\AttrInitPLutx}}{{{detail.get('init_p_lutx')}}}")
            lines.append(f"\\providecommand{{\\AttrInitSLutx}}{{{detail.get('init_s_lutx')}}}")
            lines.append(f"\\providecommand{{\\AttrInitDeltaLutx}}{{{detail.get('delta_lutx')}}}")
        if claim.get("claim_id") == "init_p_routing_limited_cp":
            lines.append(f"\\providecommand{{\\AttrInitPRoutingPct}}{{{detail.get('routing_share_pct')}}}")
    lines.append("")
    path.write_text("\n".join(lines))


def write_physical_attribution_bundle(*, out_dir: Path | None = None) -> dict[str, Path]:
    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_anchor_evidence()
    json_path = out_dir / "physical_attribution_evidence.json"
    tex_table = out_dir / "table_physical_attribution_evidence.tex"
    tex_macros = out_dir / "macros_physical_attribution.tex"
    from eval.track_c.repo_paths import write_generated_json

    write_generated_json(json_path, doc)
    write_physical_attribution_table(doc, tex_table)
    write_attribution_claim_macros(doc, tex_macros)
    return {"json": json_path, "table": tex_table, "macros": tex_macros}


def main() -> None:
    paths = write_physical_attribution_bundle()
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()