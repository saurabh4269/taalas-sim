#!/usr/bin/env python3
"""POST-HOC T16/T32 scoring with uniform INIT datapath gates (ADR-118 referee scope)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.bootstrap_track_c import dual_bootstrap_mae
from eval.datapath_reeval import (
    DEFAULT_OUT as REEVAL_PATH,
    apply_corrected_datapath_flags,
    lookup_corrected_flags,
    run_reeval,
)
from eval.track_c.analysis import (
    load_multi_image_calibration_pool,
    load_t16_calibration_fit_rows,
    load_t16_size_holdout_pool,
    load_t32_all_sealed_receipts,
)
from eval.track_c.model import evaluate_blind_extended, fit_production_model
from eval.track_c.sealed_cohorts import load_committed_t32_freeze
from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout

ROOT = Path(__file__).resolve().parents[1]
T16_JSON = ROOT / "paper" / "track_c" / "generated" / "t16_blind_score_sensitivity_initfix.json"
T16_MD = ROOT / "paper" / "track_c" / "generated" / "t16_blind_score_sensitivity_initfix.md"
T32_JSON = ROOT / "paper" / "track_c" / "generated" / "t32_holdout_score_sensitivity_initfix.json"
T32_MD = ROOT / "paper" / "track_c" / "generated" / "t32_holdout_score_sensitivity_initfix.md"


def _audit_init_rows(
    receipts: list[dict[str, Any]],
    corrected: dict[str, bool],
    *,
    label: str,
) -> dict[str, Any]:
    init_rows = [
        r
        for r in receipts
        if str(r.get("storage_style") or "").lower() in ("init_p", "init_s")
    ]
    patched = apply_corrected_datapath_flags(init_rows, corrected)
    rows_detail: list[dict[str, Any]] = []
    for raw, fix in zip(init_rows, patched):
        stored = (raw.get("resources") or {}).get("datapath_gate_ok")
        corr = (fix.get("resources") or {}).get("datapath_gate_ok")
        rows_detail.append(
            {
                "path": raw.get("_path"),
                "storage_style": raw.get("storage_style"),
                "read_parallelism_p": raw.get("read_parallelism_p"),
                "partition": raw.get("partition"),
                "stored_datapath_gate_ok": stored,
                "corrected_datapath_gate_ok": corr,
                "used_in_historical_pools": True,
            }
        )
    n_stored_false = sum(1 for d in rows_detail if d["stored_datapath_gate_ok"] is False)
    n_corrected_true = sum(1 for d in rows_detail if d["corrected_datapath_gate_ok"] is True)
    return {
        "cohort": label,
        "init_receipt_count": len(rows_detail),
        "stored_datapath_gate_ok_false": n_stored_false,
        "corrected_datapath_gate_ok_true": n_corrected_true,
        "rows": rows_detail,
    }


def _t16_blind_reports(corrected: dict[str, bool]) -> tuple[dict[str, Any], dict[str, Any]]:
    holdout = load_t16_size_holdout_pool()
    calibration = load_multi_image_calibration_pool()
    cal_t2_only = [r for r in calibration if str(r.get("image_id")) == "T2"]
    model, _ = fit_production_model(cal_t2_only)

    historical = evaluate_blind_extended(model, holdout)
    historical["scoring_rule"] = "historical_post_adr081_no_datapath_gate_filter"
    historical["analysis_kind"] = "frozen_historical_reference"
    historical["note"] = (
        "Receipt gate (`post_adr081_verified` in receipt_gate.py) does not check datapath_gate_ok; "
        "INIT rows with false stamps remain in blind MAE."
    )

    from eval.track_c.datapath_uniform_scoring import prospective_style_datapath_exclusion

    patched_hold = apply_corrected_datapath_flags(holdout, corrected)
    filtered = []
    exclusions: list[dict[str, Any]] = []
    for rec in patched_hold:
        reason = prospective_style_datapath_exclusion(rec)
        if reason:
            exclusions.append(
                {
                    "path": rec.get("_path"),
                    "storage_style": rec.get("storage_style"),
                    "read_parallelism_p": rec.get("read_parallelism_p"),
                    "exclusion_reason": reason,
                }
            )
            continue
        filtered.append(rec)
    sensitivity = evaluate_blind_extended(model, filtered)
    sensitivity["scoring_rule"] = (
        "post_hoc_uniform_datapath_gate_corrected_flags_prospective_style"
    )
    sensitivity["analysis_kind"] = "post_hoc_sensitivity_protocol_deviation"
    sensitivity["exclusion_count_datapath_uniform"] = len(exclusions)
    sensitivity["uniform_exclusions"] = exclusions
    scored = sensitivity["evaluations"]
    dual = dual_bootstrap_mae(scored, seed=10)
    sensitivity["bootstrap_ci"] = {
        "slice_lutx_mae": dual["slice_lutx_mae"]["primary"],
        "routed_fmax_mhz_mae": dual["routed_fmax_mhz_mae"]["primary"],
    }
    sensitivity["bootstrap_ci_secondary"] = dual
    sensitivity["scored_count"] = len(scored)
    return historical, sensitivity


def _t32_holdout_reports(
    corrected: dict[str, bool],
) -> tuple[dict[str, Any], dict[str, Any]]:
    freeze_doc, _ = load_committed_t32_freeze()
    receipts = load_t32_all_sealed_receipts()

    historical = evaluate_t32_frozen_holdout(freeze_doc, receipts, enforce_datapath_gate=False)
    historical["scoring_rule"] = "historical_t32_holdout_no_datapath_gate_filter"
    historical["analysis_kind"] = "frozen_historical_reference"
    historical["note"] = (
        "t32_holdout._exclusion_reason does not check datapath_gate_ok; INIT stamped false "
        "remain in sealed holdout MAE (59 scored rows on committed freeze)."
    )

    patched = apply_corrected_datapath_flags(receipts, corrected)
    sensitivity = evaluate_t32_frozen_holdout(
        freeze_doc, patched, enforce_datapath_gate=True
    )
    sensitivity["scoring_rule"] = (
        "post_hoc_uniform_datapath_gate_stored_or_corrected_prospective_style"
    )
    sensitivity["analysis_kind"] = "post_hoc_sensitivity_protocol_deviation"
    scored = sensitivity["evaluations"]
    dual = dual_bootstrap_mae(scored, seed=20)
    sensitivity["bootstrap_ci"] = {
        "slice_lutx_mae": dual["slice_lutx_mae"]["primary"],
        "routed_fmax_mhz_mae": dual["routed_fmax_mhz_mae"]["primary"],
    }
    sensitivity["bootstrap_ci_secondary"] = dual
    return historical, sensitivity


def _render_t16_md(hist: dict[str, Any], sens: dict[str, Any], audit: dict[str, Any]) -> str:
    cal_audit = audit.get("t16_calibration_fit_init") or {}
    lines = [
        "# T16 blind POST-HOC sensitivity (uniform INIT datapath gates)",
        "",
        "> **Protocol deviation:** historical blind scoring ignores `datapath_gate_ok`; "
        "sensitivity applies prospective-style gates on **corrected** census flags.",
        "",
        "## Historical (unchanged rule)",
        "",
        f"- Scored rows: **{hist.get('evaluations') and len(hist['evaluations'])}**",
        f"- Pooled LUT MAE: **{(hist.get('pooled_holdout_mae') or {}).get('slice_lutx_mae')}**",
        f"- Pooled fmax MAE (MHz): **{(hist.get('pooled_holdout_mae') or {}).get('routed_fmax_mhz_mae')}**",
        "",
        "## Sensitivity (corrected INIT gates)",
        "",
        f"- Scored rows: **{sens.get('scored_count')}**",
    ]
    mae = sens.get("pooled_holdout_mae") or {}
    lut = (sens.get("bootstrap_ci") or {}).get("slice_lutx_mae") or {}
    fmax = (sens.get("bootstrap_ci") or {}).get("routed_fmax_mhz_mae") or {}
    lines.extend(
        [
            f"- Pooled LUT MAE: **{mae.get('slice_lutx_mae')}** "
            f"(95% clustered CI [{lut.get('ci95_low')}, {lut.get('ci95_high')}])",
            f"- Pooled fmax MAE (MHz): **{mae.get('routed_fmax_mhz_mae')}** "
            f"(95% clustered CI [{fmax.get('ci95_low')}, {fmax.get('ci95_high')}])",
            "",
            "## T16 calibration-fit INIT audit (multi_image pool)",
            "",
            f"- INIT rows in cal-width fit pool: **{cal_audit.get('init_receipt_count')}**",
            f"- Stored `datapath_gate_ok=false`: **{cal_audit.get('stored_datapath_gate_ok_false')}**",
            f"- Corrected gate pass: **{cal_audit.get('corrected_datapath_gate_ok_true')}**",
            "",
        ]
    )
    return "\n".join(lines) + "\n"


def _render_t32_md(hist: dict[str, Any], sens: dict[str, Any], audit: dict[str, Any]) -> str:
    hold_audit = audit.get("t32_holdout_init") or {}
    lines = [
        "# T32 sealed holdout POST-HOC sensitivity (uniform INIT datapath gates)",
        "",
        "> **Protocol deviation:** historical `evaluate_t32_frozen_holdout` ignores datapath; "
        "sensitivity enforces gate on corrected receipts.",
        "",
        "## Historical (committed freeze)",
        "",
        f"- Scored rows: **{hist.get('scored_count')}**",
        f"- Pooled LUT MAE: **{(hist.get('pooled_holdout_mae') or {}).get('slice_lutx_mae')}**",
        f"- Pooled fmax MAE (MHz): **{(hist.get('pooled_holdout_mae') or {}).get('routed_fmax_mhz_mae')}**",
        "",
        "## Sensitivity (corrected INIT gates)",
        "",
        f"- Scored rows: **{sens.get('scored_count')}**",
    ]
    mae = sens.get("pooled_holdout_mae") or {}
    lut = (sens.get("bootstrap_ci") or {}).get("slice_lutx_mae") or {}
    fmax = (sens.get("bootstrap_ci") or {}).get("routed_fmax_mhz_mae") or {}
    lines.extend(
        [
            f"- Pooled LUT MAE: **{mae.get('slice_lutx_mae')}** "
            f"(95% clustered CI [{lut.get('ci95_low')}, {lut.get('ci95_high')}])",
            f"- Pooled fmax MAE (MHz): **{mae.get('routed_fmax_mhz_mae')}** "
            f"(95% clustered CI [{fmax.get('ci95_low')}, {fmax.get('ci95_high')}])",
            "",
            "## T32 holdout INIT audit",
            "",
            f"- INIT receipts (all sealed): **{hold_audit.get('init_receipt_count')}**",
            f"- Stored `datapath_gate_ok=false`: **{hold_audit.get('stored_datapath_gate_ok_false')}**",
            f"- Corrected gate pass: **{hold_audit.get('corrected_datapath_gate_ok_true')}**",
            "",
        ]
    )
    init_scored_hist = sum(
        1
        for row in hist.get("evaluations") or []
        if str(row.get("storage_style") or "").lower() in ("init_p", "init_s")
    )
    init_scored_sens = sum(
        1
        for row in sens.get("evaluations") or []
        if str(row.get("storage_style") or "").lower() in ("init_p", "init_s")
    )
    lines.append(
        f"- INIT rows in historical scored set: **{init_scored_hist}**; "
        f"sensitivity scored set: **{init_scored_sens}**"
    )
    lines.append("")
    return "\n".join(lines)


def run_all(*, reeval_path: Path | None = None) -> dict[str, Any]:
    rpath = reeval_path or REEVAL_PATH
    if not rpath.is_file():
        run_reeval(out_path=rpath)
    reeval_doc = json.loads(rpath.read_text())
    corrected = lookup_corrected_flags(reeval_doc.get("receipts") or [])

    t16_hold = load_t16_size_holdout_pool()
    t16_cal = load_t16_calibration_fit_rows()
    t32_all = load_t32_all_sealed_receipts()

    audit = {
        "t16_calibration_fit_init": _audit_init_rows(t16_cal, corrected, label="t16_cal_fit"),
        "t16_holdout_init": _audit_init_rows(t16_hold, corrected, label="t16_holdout"),
        "t32_holdout_init": _audit_init_rows(t32_all, corrected, label="t32_sealed"),
    }

    t16_hist, t16_sens = _t16_blind_reports(corrected)
    t32_hist, t32_sens = _t32_holdout_reports(corrected)

    t16_doc = {
        "schema": "taalas-t16-datapath-sensitivity/1",
        "datapath_reeval_sidecar": str(rpath),
        "init_gate_reconciliation_audit": audit,
        "historical": t16_hist,
        "sensitivity": t16_sens,
    }
    t32_doc = {
        "schema": "taalas-t32-datapath-sensitivity/1",
        "datapath_reeval_sidecar": str(rpath),
        "init_gate_reconciliation_audit": audit,
        "historical": t32_hist,
        "sensitivity": t32_sens,
    }

    T16_JSON.parent.mkdir(parents=True, exist_ok=True)
    T16_JSON.write_text(json.dumps(t16_doc, indent=2) + "\n")
    T16_MD.write_text(_render_t16_md(t16_hist, t16_sens, audit))
    T32_JSON.write_text(json.dumps(t32_doc, indent=2) + "\n")
    T32_MD.write_text(_render_t32_md(t32_hist, t32_sens, audit))

    return {
        "t16_historical_scored": len(t16_hist.get("evaluations") or []),
        "t16_sensitivity_scored": t16_sens.get("scored_count"),
        "t32_historical_scored": t32_hist.get("scored_count"),
        "t32_sensitivity_scored": t32_sens.get("scored_count"),
        "t16_json": str(T16_JSON),
        "t32_json": str(T32_JSON),
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="T16/T32 uniform datapath sensitivity (ADR-118)")
    ap.add_argument("--reeval", type=Path, default=None)
    args = ap.parse_args()
    print(json.dumps(run_all(reeval_path=args.reeval), indent=2))


if __name__ == "__main__":
    main()