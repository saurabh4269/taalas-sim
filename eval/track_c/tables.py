#!/usr/bin/env python3
"""LaTeX table fragments for Track C (evidence-tagged, no fabricated numbers)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.track_c.attribution import mapper_policy_table
from eval.track_c.matrix import TRACK_C_WIDTHS
from eval.track_c.model import try_fit_or_pending

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "paper" / "track_c" / "generated"


def _tex_escape(s: str) -> str:
    return (
        s.replace("\\", "\\textbackslash{}")
        .replace("_", "\\_")
        .replace("%", "\\%")
        .replace("&", "\\&")
    )


def calibration_status_table(status_doc: dict[str, Any]) -> str:
    status = status_doc.get("status", "unknown")
    count = status_doc.get("eligible_count", 0)
    if status == "pending_clean_calibration_receipts":
        body = (
            "\\textbf{Status:} pending clean calibration receipts "
            f"({count} post-ADR-081 calibration rows in tree). "
            "Model coefficients are \\emph{not} fit until "
            "\\texttt{pilot7\\_clean\\_v1} and \\texttt{t2\\_clean\\_v1} merge."
        )
        evidence = "projected"
    else:
        lam = status_doc.get("model", {}).get("lambda")
        body = (
            f"\\textbf{{Status:}} fitted on {count} calibration receipts "
            f"($\\lambda={lam}$ grouped ridge). "
            "Blind validation rows evaluated separately."
        )
        evidence = "projected"
    return (
        "% auto-generated; evidence: " + evidence + "\n"
        "\\begin{tabular}{@{}p{0.92\\linewidth}@{}}\n"
        "\\toprule\n"
        f"{body} \\\\\n"
        "\\bottomrule\n"
        "\\end{tabular}\n"
    )


def mapper_policy_tex(rows: list[dict[str, Any]]) -> str:
    if not rows:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l l@{}}\n"
            "\\toprule\n"
            "$P$ & Winner (pending calibration) \\\\\n"
            "\\midrule\n"
            + "\n".join(f"{p} & --- \\\\" for p in TRACK_C_WIDTHS)
            + "\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: measured_eda when receipts present else projected",
        "\\begin{tabular}{@{}r l r r r@{}}",
        "\\toprule",
        "$P$ & Winner & SLICE\\_LUTX & RAMB36 eq. & Fmax (MHz) \\\\",
        "\\midrule",
    ]
    for row in rows:
        p = row.get("read_parallelism_p")
        winner = row.get("winner") or "---"
        cand = next((c for c in row.get("candidates") or [] if c.get("storage_style") == winner), None)
        if cand:
            lines.append(
                f"{p} & {_tex_escape(str(winner))} & {int(cand['slice_lutx'])} & "
                f"{cand['ramb36_equiv']:.2f} & {cand['routed_fmax_mhz']:.2f} \\\\"
            )
        else:
            lines.append(f"{p} & --- & --- & --- & --- \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def blind_error_tex(blind_report: dict[str, Any] | None) -> str:
    if not blind_report or not blind_report.get("by_storage_family"):
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r r@{}}\n\\toprule\n"
            "Family & $|\\Delta$ LUT$|$ MAE & $|\\Delta$ Fmax$|$ MAE (MHz) \\\\\n"
            "\\midrule\n--- & --- & --- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: projected blind holdout on measured_eda receipts",
        "\\begin{tabular}{@{}l r r r@{}}",
        "\\toprule",
        "Family & $n$ & LUT MAE & Fmax MAE (MHz) \\\\",
        "\\midrule",
    ]
    for fam, stats in sorted(blind_report["by_storage_family"].items()):
        lines.append(
            f"{_tex_escape(fam)} & {stats['n']} & "
            f"{stats['slice_lutx_mae']:.1f} & {stats['routed_fmax_mhz_mae']:.2f} \\\\"
        )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def mechanism_summary_tex(aggregates: list[dict[str, Any]]) -> str:
    if not aggregates:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}r l r r r l@{}}\n\\toprule\n"
            "$P$ & Family & LUT pos.\\ \\% & RAMB36 eq. & Fmax & Mechanism \\\\\n"
            "\\midrule\n--- & --- & --- & --- & --- & --- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: measured_eda (routed BEL census); "
        "mux depth and fanout proxies labeled in JSON",
        "\\begin{tabular}{@{}r l r r r l@{}}",
        "\\toprule",
        "$P$ & Family & LUT pos.\\ \\% & RAMB36 eq. & Fmax (MHz) & Binding \\\\",
        "\\midrule",
    ]
    for row in aggregates:
        p = row["read_parallelism_p"]
        style = _tex_escape(str(row["storage_style"]))
        lut_pct = row.get("physical_lut_fraction_pct_median")
        ramb = row.get("ramb36_equiv_median")
        fmax = row.get("routed_fmax_mhz_median")
        bind = _tex_escape(str(row.get("binding_class_mode") or "---"))
        lut_s = f"{lut_pct:.2f}" if lut_pct is not None else "---"
        ramb_s = f"{ramb:.2f}" if ramb is not None else "---"
        fmax_s = f"{fmax:.2f}" if fmax is not None else "---"
        lines.append(f"{p} & {style} & {lut_s} & {ramb_s} & {fmax_s} & {bind} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def blind_compare_tex(compare: dict[str, Any] | None) -> str:
    if not compare:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r r r r@{}}\n\\toprule\n"
            "Model & Features & $n$ & LUT MAE & Fmax MAE (MHz) \\\\\n"
            "\\midrule\n--- & --- & --- & --- & --- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; projected blind holdout (measured_eda receipts, holdout_width P4/16)",
        "\\begin{tabular}{@{}l r r r r@{}}",
        "\\toprule",
        "Model & Features & $n$ & LUT MAE & Fmax MAE (MHz) \\\\",
        "\\midrule",
    ]
    for label, key in (("Full ridge", "full_model"), ("Trimmed ridge", "trimmed_model")):
        blob = compare.get(key) or {}
        pooled = blob.get("pooled_holdout_mae") or {}
        n = pooled.get("n") or 0
        lut = pooled.get("slice_lutx_mae")
        fmax = pooled.get("routed_fmax_mhz_mae")
        nf = blob.get("feature_count")
        lut_s = f"{lut:.1f}" if lut is not None else "---"
        fmax_s = f"{fmax:.2f}" if fmax is not None else "---"
        lines.append(f"{label} & {nf} & {n} & {lut_s} & {fmax_s} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def reservation_policy_tex(regime_doc: dict[str, Any]) -> str:
    scenarios = regime_doc.get("scenarios") or {}
    names = ["baseline", "bram_modeled_50pct", "bram_modeled_90pct", "slicem_modeled_50pct"]
    lines = [
        "% auto-generated; evidence: measured_eda census + modeled reservation budgets",
        "\\begin{tabular}{@{}l r l@{}}",
        "\\toprule",
        "Scenario & $P$ & Winner \\\\",
        "\\midrule",
    ]
    for name in names:
        for row in scenarios.get(name, []):
            p = row.get("read_parallelism_p")
            w = _tex_escape(str(row.get("winner") or "---"))
            scen = _tex_escape(name.replace("_", "\\_"))
            lines.append(f"{scen} & {p} & {w} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def blind_mae_by_seed_tex(compare: dict[str, Any] | None) -> str:
    if not compare:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r r r@{}}\\toprule\n"
            "Seed & Model & LUT MAE & Fmax MAE \\\\\n\\midrule\n--- \\\\ \\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; projected per-seed holdout MAE",
        "\\begin{tabular}{@{}r l r r@{}}",
        "\\toprule",
        "Seed & Model & LUT MAE & Fmax MAE (MHz) \\\\",
        "\\midrule",
    ]
    for model_label, key in (("Full", "full_model"), ("Trimmed", "trimmed_model")):
        by_seed = (compare.get(key) or {}).get("by_implementation_seed") or {}
        for seed, stats in sorted(by_seed.items()):
            lut = stats.get("slice_lutx_mae")
            fmax = stats.get("routed_fmax_mhz_mae")
            lines.append(
                f"{seed} & {model_label} & {lut:.1f} & {fmax:.2f} \\\\"
                if lut is not None and fmax is not None
                else f"{seed} & {model_label} & --- & --- \\\\"
            )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def write_tables(
    *,
    calibration_receipts: list[dict[str, Any]],
    policy_receipts: list[dict[str, Any]],
    blind_report: dict[str, Any] | None = None,
    blind_compare: dict[str, Any] | None = None,
    feature_selection: dict[str, Any] | None = None,
    out_dir: Path | None = None,
    regime_doc: dict[str, Any] | None = None,
    mechanism_aggregates: list[dict[str, Any]] | None = None,
) -> dict[str, Path]:
    out = out_dir or OUT_DIR
    out.mkdir(parents=True, exist_ok=True)
    status = try_fit_or_pending(calibration_receipts)
    policy_rows = mapper_policy_table(policy_receipts) if policy_receipts else []

    agg = mechanism_aggregates if mechanism_aggregates is not None else []
    if regime_doc and not agg:
        agg = regime_doc.get("aggregates") or []

    paths = {
        "calibration_status": out / "table_calibration_status.tex",
        "mapper_policy": out / "table_mapper_policy.tex",
        "blind_errors": out / "table_blind_holdout_errors.tex",
        "mechanism_summary": out / "table_mechanism_summary.tex",
        "reservation_policy": out / "table_reservation_policy.tex",
        "fit_status_json": out / "fit_status.json",
    }
    paths["calibration_status"].write_text(calibration_status_table(status))
    paths["mapper_policy"].write_text(mapper_policy_tex(policy_rows))
    paths["blind_errors"].write_text(blind_error_tex(blind_report))
    paths["mechanism_summary"].write_text(mechanism_summary_tex(agg))
    if regime_doc:
        paths["reservation_policy"].write_text(reservation_policy_tex(regime_doc))
    else:
        paths["reservation_policy"].write_text(
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r l@{}}\n\\toprule\n"
            "Scenario & $P$ & Winner \\\\\n\\midrule\n"
            "--- & --- & pending \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    paths["fit_status_json"].write_text(json.dumps(status, indent=2) + "\n")
    if blind_report:
        paths["blind_eval_json"] = out / "blind_eval_t2_clean_v1.json"
        paths["blind_eval_json"].write_text(json.dumps(blind_report, indent=2) + "\n")
    if blind_compare:
        paths["blind_compare"] = out / "table_blind_holdout_mae_compare.tex"
        paths["blind_compare"].write_text(blind_compare_tex(blind_compare))
        paths["blind_mae_by_seed"] = out / "table_blind_holdout_mae_by_seed.tex"
        paths["blind_mae_by_seed"].write_text(blind_mae_by_seed_tex(blind_compare))
        paths["blind_compare_json"] = out / "blind_eval_full_vs_trimmed.json"
        paths["blind_compare_json"].write_text(json.dumps(blind_compare, indent=2) + "\n")
    if feature_selection:
        paths["feature_selection_json"] = out / "feature_selection.json"
        paths["feature_selection_json"].write_text(json.dumps(feature_selection, indent=2) + "\n")
    return paths