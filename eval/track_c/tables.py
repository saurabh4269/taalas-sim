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

# Paper-facing rows from evaluation_membership.json (ADR-119); order is authoritative.
_MEMBERSHIP_PAPER_ROWS: tuple[tuple[str, str, str], ...] = (
    ("multi_image_calibration", "Production grouped-ridge fit", "Fit"),
    ("loo_train_t16_test_t2", "T16 cal-width rows in LOO train", "Fit (LOO)"),
    ("t2_holdout_width", "T2 \\texttt{holdout\\_width} scoring", "Score"),
    ("loo_train_t2_test_t16", "LOO T2$\\rightarrow$T16 (seed 7)", "Score"),
    ("t16_holdout_all_seeds", "T16 \\texttt{holdout\\_size} (all seeds)", "Score / diagnostic"),
    ("t32_holdout", "T32 sealed holdout", "Score (replay freeze)"),
    ("tournament", "Tournament scorer (results+T32)", "Score (policy)"),
    ("paired_replication_pilot7_p8", "PILOT7 $P{=}8$ paired replication", "Replication"),
    ("paired_replication_t16_p16", "T16 $P{=}16$ paired replication", "Replication"),
    ("paired_replication_t16_p64", "T16 $P{=}64$ INIT-S vs BRAM (ten seeds)", "Replication"),
)


def evaluation_membership_summary_tex(
    manifest: dict[str, Any],
    *,
    t2_width_holdout_n: int | None = None,
) -> str:
    pops = manifest.get("populations") or {}
    lines = [
        "% auto-generated from evaluation_membership.json; evidence: measured_eda / projected per row",
        "\\begin{tabular}{@{}p{0.40\\linewidth}r p{0.18\\linewidth}@{}}",
        "\\toprule",
        "Population (ADR-119) & $n$ & Role \\\\",
        "\\midrule",
    ]
    for key, title, role in _MEMBERSHIP_PAPER_ROWS:
        if key == "t2_holdout_width":
            n = t2_width_holdout_n
            if n is None:
                continue
        else:
            pop = pops.get(key) or {}
            n = len(pop.get("receipts") or [])
        lines.append(f"{title} & {n} & {role} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def write_evaluation_membership_table(
    manifest_path: Path,
    *,
    out_dir: Path | None = None,
    t2_width_holdout_n: int | None = None,
) -> Path:
    out = out_dir or OUT_DIR
    out.mkdir(parents=True, exist_ok=True)
    manifest = json.loads(manifest_path.read_text())
    path = out / "table_evaluation_membership.tex"
    path.write_text(
        evaluation_membership_summary_tex(
            manifest, t2_width_holdout_n=t2_width_holdout_n
        )
    )
    return path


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
        "\\begin{tabular}{@{}r l r r r r@{}}",
        "% T2 t2_clean_v1 implementation seed 7; one receipt per (P,family); see population_manifest.json",
        "\\toprule",
        "$P$ & Winner & Packed LUTX & Occ.\\ LUT pos. & RAMB36 eq. & Fmax (MHz) \\\\",
        "\\midrule",
    ]
    for row in rows:
        p = row.get("read_parallelism_p")
        winner = row.get("winner") or "---"
        cand = next((c for c in row.get("candidates") or [] if c.get("storage_style") == winner), None)
        if cand:
            occ = cand.get("occupied_lut_positions")
            occ_s = f"{int(occ)}" if occ is not None else "---"
            lines.append(
                f"{p} & {_tex_escape(str(winner))} & {int(cand['slice_lutx'])} & {occ_s} & "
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


def cost_decomposition_tex(margin_agg: list[dict[str, Any]]) -> str:
    """Winner, DF_max margin, and binding axis per image and P (median across seeds)."""
    if not margin_agg:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r l r r l@{}}\n\\toprule\n"
            "Image & $P$ & Winner & Winner DF\\% & Margin (pp) & Binds \\\\"
            "\n\\midrule\n--- & --- & --- & --- & --- & --- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: measured_eda (routed BEL census, nextpnr-timed); "
        "margins median over implementation seeds where present",
        "\\begin{tabular}{@{}l r l r r l@{}}",
        "\\toprule",
        "Image & $P$ & Winner & Winner DF (\\%) & Margin (pp) & DF binds \\\\",
        "\\midrule",
    ]
    for row in sorted(margin_agg, key=lambda r: (str(r["image_id"]), int(r["read_parallelism_p"]))):
        img = _tex_escape(str(row["image_id"]))
        p = row["read_parallelism_p"]
        winner = _tex_escape(str(row.get("winner_mode") or "---"))
        w_df_pct = row.get("winner_df_max_pct_median")
        bind = _tex_escape(str(row.get("binding_resource_mode") or "---"))
        margin_s = f"{row['df_max_margin_pp_median']:.2f}" if row.get("df_max_margin_pp_median") is not None else "---"
        df_s = f"{w_df_pct:.2f}" if w_df_pct is not None else "---"
        lines.append(f"{img} & {p} & {winner} & {df_s} & {margin_s} & {bind} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def cost_decomposition_detail_tex(rows: list[dict[str, Any]], *, image_id: str, seed: int) -> str:
    subset = [
        r
        for r in rows
        if str(r.get("image_id")) == image_id and int(r.get("seed") or seed) == seed
    ]
    subset.sort(key=lambda r: (int(r["read_parallelism_p"]), str(r["storage_style"])))
    if not subset:
        return cost_decomposition_tex([])
    lines = [
        "% auto-generated; evidence: measured_eda decomposition (Yosys leaves + routed LUTX)",
        "\\begin{tabular}{@{}r l r r r r l@{}}",
        "\\toprule",
        "$P$ & Family & Storage LUT & MAC/ctl & RAMB36 eq. & DF (\\%) & Binds \\\\",
        "\\midrule",
    ]
    for row in subset:
        p = row["read_parallelism_p"]
        fam = _tex_escape(str(row["storage_style"]))
        stor = int(row["storage_lut_leaves_yosys"])
        mac = int(row["common_mac_lutx_proxy"])
        ramb = row.get("ramb36_equiv")
        df_pct = round(100.0 * float(row["df_max"]), 2)
        bind = _tex_escape(str(row.get("binding_resource") or "---"))
        ramb_s = f"{ramb:.2f}" if ramb is not None else "---"
        lines.append(f"{p} & {fam} & {stor} & {mac} & {ramb_s} & {df_pct:.2f} & {bind} \\\\")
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
        block = scenarios.get(name) or []
        for idx, row in enumerate(block):
            p = row.get("read_parallelism_p")
            w = _tex_escape(str(row.get("winner") or "---"))
            scen_cell = _tex_escape(name.replace("_", "\\_"))
            if idx > 0:
                scen_cell = ""
            lines.append(f"{scen_cell} & {p} & {w} \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def t16_routed_fmax_tex(receipts: list[dict[str, Any]]) -> str:
    """Nextpnr-timed fmax grid for t16_clean_v1 holdout_size cohort (seed 7)."""
    by_p: dict[int, dict[str, float]] = {}
    for doc in receipts:
        if int((doc.get("seed") or {}).get("implementation") or -1) != 7:
            continue
        if doc.get("storage_style") == "free":
            continue
        p = int(doc["read_parallelism_p"])
        style = str(doc["storage_style"])
        fmax = float((doc.get("resources") or {})["routed_fmax_mhz"])
        by_p.setdefault(p, {})[style] = fmax
    cols = ["init_p", "init_s", "logic_inferred", "dist", "bram"]
    lines = [
        "% auto-generated; evidence: measured_eda nextpnr-timed OOC (t16_clean_v1 seed 7)",
        "\\begin{tabular}{@{}r r r r r r@{}}",
        "\\toprule",
        "$P$ & INIT-P & INIT-S & LOGIC & LUTRAM & BRAM \\\\",
        "\\midrule",
    ]
    for p in sorted(by_p):
        cells = [f"{p}"]
        for style in cols:
            v = by_p[p].get(style)
            cells.append(f"{v:.1f}" if v is not None else "---")
        lines.append(" & ".join(cells) + " \\\\")
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def seed10_replication_tex(report: dict[str, Any]) -> str:
    lines = [
        "% auto-generated; evidence: measured_eda nextpnr-timed; ten implementation seeds",
        "\\begin{tabular}{@{}l r l r r r r r r@{}}",
        "\\toprule",
        "Cohort & $P$ & Family & $n$ & Min & Q1 & Median & Max & IQR \\\\",
        "\\midrule",
    ]
    for row in report.get("per_corner") or []:
        lines.append(
            f"{_tex_escape(str(row['attempt']))} & {row['read_parallelism_p']} & "
            f"{_tex_escape(str(row['storage_label']))} & {row['n']} & "
            f"{row['fmax_mhz_min']:.2f} & {row['fmax_mhz_q1']:.2f} & "
            f"{row['fmax_mhz_median']:.2f} & {row['fmax_mhz_max']:.2f} & "
            f"{row['fmax_mhz_iqr']:.2f} \\\\"
        )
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


def matched_seed_delta_tex(aggregates: list[dict[str, Any]]) -> str:
    if not aggregates:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r l l r r@{}}\n\\toprule\n"
            "Image & $P$ & A & B & $\\Delta$ med (MHz) & $n$ seeds \\\\\n\\midrule\n--- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: measured_eda nextpnr-timed; matched implementation seeds",
        "\\begin{tabular}{@{}l r l l r r@{}}",
        "\\toprule",
        "Image & $P$ & A & B & $\\Delta$ med (MHz) & Seeds \\\\",
        "\\midrule",
    ]
    for row in aggregates:
        lines.append(
            f"{_tex_escape(str(row['image_id']))} & {row['read_parallelism_p']} & "
            f"{_tex_escape(str(row['family_a']))} & {_tex_escape(str(row['family_b']))} & "
            f"{row['delta_median_mhz']:.2f} & {row['n_seeds']} \\\\"
        )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def recommendation_failure_tex(report: dict[str, Any]) -> str:
    policies = (report.get("recommendation_failures") or report).get("policies") or {}
    if not policies:
        return (
            "% auto-generated; evidence: unverified\n"
            "\\begin{tabular}{@{}l r r r@{}}\n\\toprule\n"
            "Policy & Abstain & Infeasible & Missing meas. \\\\\n\\midrule\n--- \\\\\n\\bottomrule\n\\end{tabular}\n"
        )
    lines = [
        "% auto-generated; evidence: measured_eda tournament holdout (matched seeds)",
        "\\begin{tabular}{@{}l r r r@{}}",
        "\\toprule",
        "Policy & Abstentions & Infeasible rec. & Missing meas. \\\\",
        "\\midrule",
    ]
    for name, stats in sorted(policies.items()):
        if name == "mapper_calibrated":
            label = name
        else:
            label = name
        lines.append(
            f"{_tex_escape(label)} & {stats.get('abstentions', 0)} & "
            f"{stats.get('infeasible_recommendations', 0)} & "
            f"{stats.get('missing_measured_recommendations', 0)} \\\\"
        )
    lines.append("\\bottomrule")
    lines.append("\\end{tabular}")
    return "\n".join(lines) + "\n"


def write_matched_seed_tables(
    matched_doc: dict[str, Any] | None,
    *,
    out_dir: Path,
) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    paths: dict[str, Path] = {}
    paths["matched_seed_deltas"] = out_dir / "table_matched_seed_fmax_deltas.tex"
    paths["matched_seed_deltas"].write_text(
        matched_seed_delta_tex((matched_doc or {}).get("aggregates") or [])
    )
    paths["recommendation_failures"] = out_dir / "table_recommendation_failures.tex"
    paths["recommendation_failures"].write_text(
        recommendation_failure_tex(matched_doc or {})
    )
    return paths


def write_cost_decomposition_tables(
    cost_doc: dict[str, Any] | None,
    *,
    out_dir: Path,
) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    paths: dict[str, Path] = {}
    if not cost_doc:
        placeholder = cost_decomposition_tex([])
        paths["cost_decomposition_summary"] = out_dir / "table_cost_decomposition_summary.tex"
        paths["cost_decomposition_summary"].write_text(placeholder)
        paths["cost_decomposition_t2_detail"] = out_dir / "table_cost_decomposition_t2_s7.tex"
        paths["cost_decomposition_t2_detail"].write_text(cost_decomposition_detail_tex([], image_id="T2", seed=7))
        return paths
    paths["cost_decomposition_summary"] = out_dir / "table_cost_decomposition_summary.tex"
    paths["cost_decomposition_summary"].write_text(
        cost_decomposition_tex(cost_doc.get("winner_margin_by_image_p") or [])
    )
    paths["cost_decomposition_t2_detail"] = out_dir / "table_cost_decomposition_t2_s7.tex"
    paths["cost_decomposition_t2_detail"].write_text(
        cost_decomposition_detail_tex(
            cost_doc.get("decomposition_rows") or [],
            image_id="T2",
            seed=7,
        )
    )
    return paths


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
    cost_decomposition_doc: dict[str, Any] | None = None,
) -> dict[str, Path]:
    from eval.track_c.repo_paths import write_generated_json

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
    write_generated_json(paths["fit_status_json"], status)
    paths.update(write_cost_decomposition_tables(cost_decomposition_doc, out_dir=out))
    if blind_report:
        paths["blind_eval_json"] = out / "blind_eval_t2_clean_v1.json"
        write_generated_json(paths["blind_eval_json"], blind_report)
    if blind_compare:
        paths["blind_compare"] = out / "table_blind_holdout_mae_compare.tex"
        paths["blind_compare"].write_text(blind_compare_tex(blind_compare))
        paths["blind_mae_by_seed"] = out / "table_blind_holdout_mae_by_seed.tex"
        paths["blind_mae_by_seed"].write_text(blind_mae_by_seed_tex(blind_compare))
        paths["blind_compare_json"] = out / "blind_eval_full_vs_trimmed.json"
        write_generated_json(paths["blind_compare_json"], blind_compare)
    if feature_selection:
        paths["feature_selection_json"] = out / "feature_selection.json"
        write_generated_json(paths["feature_selection_json"], feature_selection)
    return paths


def write_supplemental_tables(
    *,
    out_dir: Path,
    t16_holdout_receipts: list[dict[str, Any]] | None = None,
    t16_blind_report: dict[str, Any] | None = None,
    t16_mixed_blind_report: dict[str, Any] | None = None,
    t32_blind_report: dict[str, Any] | None = None,
    seed10_report: dict[str, Any] | None = None,
) -> dict[str, Path]:
    from eval.track_c.repo_paths import write_generated_json

    out = out_dir
    out.mkdir(parents=True, exist_ok=True)
    paths: dict[str, Path] = {}
    if t16_holdout_receipts:
        p = out / "table_t16_routed_fmax.tex"
        p.write_text(t16_routed_fmax_tex(t16_holdout_receipts))
        paths["t16_routed_fmax"] = p
    if t16_blind_report:
        p = out / "table_t16_blind_extrapolation.tex"
        p.write_text(blind_error_tex(t16_blind_report))
        paths["t16_blind_extrapolation"] = p
        j = out / "t16_holdout_size_blind_loo_t2.json"
        write_generated_json(j, t16_blind_report)
        paths["t16_blind_json"] = j
    if t16_mixed_blind_report:
        p = out / "table_t16_mixed_model_diagnostic.tex"
        p.write_text(blind_error_tex(t16_mixed_blind_report))
        paths["t16_mixed_diagnostic"] = p
        j = out / "t16_holdout_size_blind_mixed_model.json"
        write_generated_json(j, t16_mixed_blind_report)
        paths["t16_mixed_json"] = j
    if t32_blind_report:
        p = out / "table_t32_blind_extrapolation.tex"
        p.write_text(blind_error_tex(t32_blind_report))
        paths["t32_blind_extrapolation"] = p
        j = out / "t32_holdout_size_blind.json"
        write_generated_json(j, t32_blind_report)
        paths["t32_blind_json"] = j
    if seed10_report:
        p = out / "table_seed10_replication.tex"
        p.write_text(seed10_replication_tex(seed10_report))
        paths["seed10_replication"] = p
        j = out / "seed10_replication_report.json"
        write_generated_json(j, seed10_report)
        paths["seed10_json"] = j
    return paths