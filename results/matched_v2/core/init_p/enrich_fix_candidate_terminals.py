#!/usr/bin/env python3
"""Backfill terminal_receipt metrics from published taalas-experiment-v2 JSON."""

from __future__ import annotations

import json
from pathlib import Path

SHADOW = Path("/agent/repos/taalas-sim")


def experiment_paths(root: Path) -> list[Path]:
    return sorted(root.glob("**/p_storage_*.json"))


def metrics_from_experiment(doc: dict) -> dict:
    res = doc.get("resources") or {}
    yosys_cells = res.get("yosys_synth_cells") or {}
    bel = doc.get("routed_physical_bels") or {}
    return {
        "nextpnr_fmax_mhz": res.get("routed_fmax_mhz"),
        "timing_evidence": res.get("routed_fmax_mhz_label"),
        "eda_label": doc.get("label"),
        "legal_route": (doc.get("route") or {}).get("legal"),
        "primitive_census": yosys_cells if yosys_cells else None,
        "packed_lutx": res.get("slice_lutx"),
        "occupied_sites_digest": bel.get("occupied_sites_digest") or bel.get("digest"),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "occupied_slices": bel.get("occupied_slices"),
    }


def enrich_dir(term_path: Path, exp_path: Path) -> None:
    term = json.loads(term_path.read_text())
    exp = json.loads(exp_path.read_text())
    term.update(metrics_from_experiment(exp))
    term_path.write_text(json.dumps(term, indent=2) + "\n")


def main() -> None:
    roots = [
        SHADOW / "results/matched_v2/core/init_p/fix_candidate_shadow",
        SHADOW / "results/matched_v2/replication/P16/init_p/fix_candidate_shadow",
        SHADOW
        / "results/matched_v2/intervention_runs/init_p/fix_candidate_shadow/t16_p8_s7_rearranged_synthetic",
    ]
    for root in roots:
        if not root.is_dir():
            continue
        for exp in experiment_paths(root):
            term = exp.parent / "terminal_receipt.json"
            if term.is_file():
                enrich_dir(term, exp)
        term_only = root / "terminal_receipt.json"
        if term_only.is_file() and not list(root.glob("p_storage_*.json")):
            att_pub = list((root / "attempt/receipt_publish").glob("p_storage_*.json"))
            if att_pub:
                enrich_dir(term_only, att_pub[0])
                dest_exp = root / att_pub[0].name
                if not dest_exp.is_file():
                    dest_exp.write_text(att_pub[0].read_text())
    summary_path = SHADOW / "results/matched_v2/core/init_p/fix_candidate_shadow/shadow_matrix_summary.json"
    if summary_path.is_file():
        summary = json.loads(summary_path.read_text())
        for cell in summary.get("cells", []):
            attempt = cell.get("attempt_dir")
            if not attempt:
                continue
            att = Path(attempt)
            pub = list((att / "receipt_publish").glob("p_storage_*.json"))
            if pub:
                cell.update(metrics_from_experiment(json.loads(pub[0].read_text())))
        summary_path.write_text(json.dumps(summary, indent=2) + "\n")


if __name__ == "__main__":
    main()