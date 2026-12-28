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


def write_tables(
    *,
    calibration_receipts: list[dict[str, Any]],
    policy_receipts: list[dict[str, Any]],
    blind_report: dict[str, Any] | None = None,
    out_dir: Path | None = None,
) -> dict[str, Path]:
    out = out_dir or OUT_DIR
    out.mkdir(parents=True, exist_ok=True)
    status = try_fit_or_pending(calibration_receipts)
    policy_rows = mapper_policy_table(policy_receipts) if policy_receipts else []

    paths = {
        "calibration_status": out / "table_calibration_status.tex",
        "mapper_policy": out / "table_mapper_policy.tex",
        "blind_errors": out / "table_blind_holdout_errors.tex",
        "fit_status_json": out / "fit_status.json",
    }
    paths["calibration_status"].write_text(calibration_status_table(status))
    paths["mapper_policy"].write_text(mapper_policy_tex(policy_rows))
    paths["blind_errors"].write_text(blind_error_tex(blind_report))
    paths["fit_status_json"].write_text(json.dumps(status, indent=2) + "\n")
    if blind_report:
        paths["blind_eval_json"] = out / "blind_eval_t2_clean_v1.json"
        paths["blind_eval_json"].write_text(json.dumps(blind_report, indent=2) + "\n")
    return paths