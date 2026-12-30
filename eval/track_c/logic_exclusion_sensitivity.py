#!/usr/bin/env python3
"""Headline Track C metrics with and without LOGIC / datapath_pruned rows (Codex C6/C7)."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any, Sequence

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.track_c.analysis import (
    load_t16_size_holdout_pool,
    load_t2_preregistered_blind_pool,
    load_t32_all_sealed_receipts,
)
from eval.track_c.receipt_gate import is_t32_clean_v1
from eval.track_c.sealed_cohorts import load_committed_t32_freeze
from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout

def _filter_non_logic(receipts: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for rec in receipts:
        style = str(rec.get("storage_style") or "").lower()
        if style in ("logic_inferred", "logic"):
            continue
        if rec.get("failure_class") == "datapath_pruned":
            continue
        out.append(rec)
    return out


def _t32_mae_variants(
    receipts: Sequence[dict[str, Any]], freeze_doc: dict[str, Any]
) -> dict[str, Any]:
    full = evaluate_t32_frozen_holdout(freeze_doc, receipts)
    no_logic_receipts = _filter_non_logic(
        [r for r in receipts if is_t32_clean_v1(r)]
    )
    no_logic = evaluate_t32_frozen_holdout(freeze_doc, no_logic_receipts)
    return {
        "all_scored_rows": full.get("pooled_holdout_mae"),
        "excluding_logic_and_pruned": no_logic.get("pooled_holdout_mae"),
        "scored_count_all": full.get("scored_count"),
        "scored_count_no_logic": no_logic.get("scored_count"),
        "exclusion_reason_counts_all": full.get("exclusion_reason_counts"),
        "exclusion_reason_counts_no_logic": no_logic.get("exclusion_reason_counts"),
    }


def _t16_blind_mae_no_logic(
    receipts: Sequence[dict[str, Any]], model_predictions: dict[str, Any] | None = None
) -> dict[str, Any]:
    """Placeholder: T16 uses projected blind JSON on disk; compare counts only here."""
    logic_rows = [
        r
        for r in receipts
        if str(r.get("storage_style") or "").lower() in ("logic_inferred", "logic")
    ]
    routed_logic = [r for r in logic_rows if r.get("route_completed")]
    return {
        "holdout_rows_total": len(receipts),
        "logic_rows": len(logic_rows),
        "logic_routed": len(routed_logic),
        "note": "T16 blind MAE lives in paper/track_c/generated/t16_holdout_size_blind.json",
    }


def build_logic_exclusion_report(results_dir: Path | None = None) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    freeze_doc, _freeze_lookup = load_committed_t32_freeze()
    t32_all = load_t32_all_sealed_receipts()
    t16 = load_t16_size_holdout_pool(results_dir)
    t2_blind = load_t2_preregistered_blind_pool(results_dir)

    t32_variants = _t32_mae_variants(t32_all, freeze_doc)
    t32_note = (
        "T32 pooled MAE is unchanged when excluding LOGIC because LOGIC rows were "
        "already excluded from the 59 scored timing-met rows (15 datapath_pruned + "
        "15 FREE + 1 timing_miss)."
    )

    return {
        "label": "projected",
        "evidence": (
            "T32 MAE recomputed from sealed receipts + ad7e0db freeze; "
            "tournament rows cite existing matched-seed tournament.json"
        ),
        "o01_diagnosis_summary": {
            "root_cause": (
                "Pre-L-95 T16 LOGIC used inline unique-case ROM at N>2048; Yosys inferred "
                "RAMB36 → datapath_pruned. Mid-sweep readmemh+rom_style fix (ADR-087) "
                "makes t16_clean_v1 closure deterministic. O-01 flake was mixed closure, not "
                "placement seed entropy."
            ),
            "t32_logic": (
                "Monolithic readmemh arrays at N=32768 exceed Yosys BRAM inference threshold; "
                "rom_style=logic is ignored → honest datapath_pruned (L-111). Banked ROM + "
                "case-ROM for shallow Dw attempts in ADR-103 cohort t32_logic_banked_v1."
            ),
        },
        "t32_holdout_mae": t32_variants,
        "t16_holdout_logic_presence": _t16_blind_mae_no_logic(t16),
        "t2_blind_logic_rows": len(
            [
                r
                for r in t2_blind
                if str(r.get("storage_style") or "").lower() in ("logic_inferred", "logic")
            ]
        ),
        "t32_mae_sensitivity_note": t32_note,
        "tournament_logic_note": (
            "Mapper may recommend logic_inferred on T32 workloads where measured rows "
            "are absent; matched-seed tournament (ADR-102) counts those as bounded "
            "loss 1.0 when an oracle exists. Removing LOGIC as a policy arm shifts "
            "recommendations toward BRAM/LUTRAM — see tournament_report.json after "
            "make track-c-pipeline."
        ),
    }


def write_logic_exclusion_bundle(out_dir: Path | None = None) -> Path:
    out_dir = out_dir or (ROOT / "paper" / "track_c" / "generated")
    out_dir.mkdir(parents=True, exist_ok=True)
    report = build_logic_exclusion_report()
    path = out_dir / "logic_exclusion_sensitivity.json"
    path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    _write_tex_table(report, out_dir / "table_logic_exclusion_sensitivity.tex")
    return path


def _write_tex_table(report: dict[str, Any], path: Path) -> None:
    t32 = report.get("t32_holdout_mae") or {}
    all_mae = (t32.get("all_scored_rows") or {}) if t32 else {}
    nl_mae = (t32.get("excluding_logic_and_pruned") or {}) if t32 else {}

    def _fmt(m: dict[str, Any], key: str) -> str:
        v = m.get(key)
        return f"{float(v):.1f}" if v is not None else "---"

    lines = [
        "% generated by eval/track_c/logic_exclusion_sensitivity.py",
        "\\begin{tabular}{@{}lrr@{}}",
        "\\toprule",
        "Population & LUT MAE & $f_{\\max}$ MAE (MHz) \\\\",
        "\\midrule",
        f"T32 scored (59 timing-met rows) & {_fmt(all_mae, 'slice_lutx_mae')} & "
        f"{_fmt(all_mae, 'routed_fmax_mhz_mae')} \\\\",
        f"T32 excl.\\ LOGIC / pruned & {_fmt(nl_mae, 'slice_lutx_mae')} & "
        f"{_fmt(nl_mae, 'routed_fmax_mhz_mae')} \\\\",
        "\\bottomrule",
        "\\end{tabular}",
        "",
    ]
    path.write_text("\n".join(lines))


if __name__ == "__main__":
    p = write_logic_exclusion_bundle()
    print(p)