#!/usr/bin/env python3
"""Publication figure: geometry-determined vs content-dependent storage (Codex finding 12)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import matplotlib.pyplot as plt

from eval.track_c.figure_population import CB_PALETTE
from eval.track_c.geometry_invariance import (
    copy_baseline_report,
    exhaustive_geometry_comparison,
    write_geometry_bundle,
)

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated" / "figures"

IEEE_TWOCOL_WIDTH_IN = 7.16
IEEE_TWOCOL_HEIGHT_IN = 3.35


def _geometry_panel_data(geom: dict[str, Any]) -> dict[str, Any]:
    nl = geom.get("non_logic_inferred") or {}
    lg = geom.get("logic_inferred") or {}
    return {
        "non_logic_n": int(nl.get("n") or 0),
        "non_logic_exact": int(nl.get("exact_coordinate_matches") or 0),
        "logic_n": int(lg.get("n") or 0),
        "logic_exact": int(lg.get("exact_coordinate_matches") or 0),
        "label": "measured_eda nextpnr-timed",
    }


def _copy_baseline_bars(copy_doc: dict[str, Any]) -> dict[str, Any]:
    by_id = {s["scenario_id"]: s for s in copy_doc.get("scenarios") or []}
    sc = by_id.get("all_widths_primary_rules") or by_id.get("calibration_widths_primary_rules") or {}
    ridge = sc.get("ridge_production") or {}
    copy = sc.get("copy_t16_seed7_measurement") or {}
    return {
        "scenario_id": sc.get("scenario_id"),
        "n": copy.get("n") or ridge.get("n"),
        "ridge_lutx_mae": ridge.get("slice_lutx_mae"),
        "copy_lutx_mae": copy.get("slice_lutx_mae"),
        "ridge_fmax_mae": ridge.get("routed_fmax_mhz_mae"),
        "copy_fmax_mae": copy.get("routed_fmax_mhz_mae"),
        "label": "post-hoc copy vs frozen ridge (projected predictions)",
    }


def render_geometry_content_figure(
    geom: dict[str, Any],
    copy_doc: dict[str, Any],
    dest: Path,
    *,
    figsize: tuple[float, float] = (IEEE_TWOCOL_WIDTH_IN, IEEE_TWOCOL_HEIGHT_IN),
) -> dict[str, Any]:
    panel_a = _geometry_panel_data(geom)
    panel_b = _copy_baseline_bars(copy_doc)

    fig, axes = plt.subplots(1, 2, figsize=figsize, gridspec_kw={"width_ratios": [1.05, 1.2]})

    # Panel A: coordinate identity rates
    ax = axes[0]
    categories = ["Non-LOGIC\nmatched", "LOGIC\nmatched"]
    totals = [panel_a["non_logic_n"], panel_a["logic_n"]]
    exact = [panel_a["non_logic_exact"], panel_a["logic_exact"]]
    differ = [totals[0] - exact[0], totals[1] - exact[1]]
    xs = [0, 1]
    ax.bar(xs, exact, color=CB_PALETTE[0], label="Exact coord. match")
    ax.bar(xs, differ, bottom=exact, color=CB_PALETTE[2], label="Content differs")
    for i, (t, e) in enumerate(zip(totals, exact)):
        ax.text(i, t + 0.4, f"{e}/{t}", ha="center", va="bottom", fontsize=9)
    ax.set_xticks(xs)
    ax.set_xticklabels(categories, fontsize=9)
    ax.set_ylabel("Matched T16/PR16 pairs")
    ax.set_title("(a) Geometry vs content (seeds 7/13/29)", fontsize=10)
    ax.set_ylim(0, max(totals) + 2)
    ax.legend(loc="upper right", fontsize=7)

    # Panel B: ridge vs copy MAE on PR16 primary rules
    ax = axes[1]
    metrics = ["LUTX MAE", "Fmax MAE (MHz)"]
    ridge_vals = [panel_b["ridge_lutx_mae"], panel_b["ridge_fmax_mae"]]
    copy_vals = [panel_b["copy_lutx_mae"], panel_b["copy_fmax_mae"]]
    x = [0, 1]
    w = 0.35
    ax.bar([i - w / 2 for i in x], ridge_vals, width=w, color=CB_PALETTE[4], label="Ridge (frozen)")
    ax.bar([i + w / 2 for i in x], copy_vals, width=w, color=CB_PALETTE[1], label="Copy T16 s7")
    ax.set_xticks(x)
    ax.set_xticklabels(metrics, fontsize=9)
    n = panel_b.get("n") or 0
    ax.set_title(f"(b) PR16 holdout predictors ($n={n}$)", fontsize=10)
    ax.legend(loc="upper right", fontsize=7)

    fig.suptitle(
        "Immutable storage: geometry determines resources; coefficient content matters for LOGIC",
        fontsize=11,
        y=1.02,
    )
    fig.text(
        0.01,
        -0.02,
        "Left: measured_eda routed coordinates (T16 vs PR16). "
        "Right: post-hoc MAE; ridge=projected, copy=measured_eda T16 seed 7.",
        fontsize=8,
        color="#444444",
    )
    fig.tight_layout()
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(dest, format="pdf", bbox_inches="tight")
    png = dest.with_suffix(".png")
    fig.savefig(png, dpi=200, bbox_inches="tight")
    plt.close(fig)

    meta = {
        "figure_id": "fig_geometry_vs_content",
        "pdf": str(dest),
        "png": str(png),
        "panel_a": panel_a,
        "panel_b": panel_b,
        "evidence_label": "measured_eda + post-hoc projected",
        "population_note": (
            f"T16/PR16 exhaustive pairing; copy baseline n={n} PR16 primary-rule rows"
        ),
    }
    return meta


def write_geometry_content_figure(*, out_dir: Path | None = None) -> dict[str, Any]:
    out_dir = out_dir or DEFAULT_OUT
    geom = exhaustive_geometry_comparison()
    copy_doc = copy_baseline_report()
    pdf_path = out_dir / "fig_geometry_vs_content.pdf"
    meta = render_geometry_content_figure(geom, copy_doc, pdf_path)
    meta_path = out_dir / "fig_geometry_vs_content_meta.json"
    meta_path.write_text(json.dumps(meta, indent=2) + "\n")
    tex_path = ROOT / "paper" / "track_c" / "generated" / "macros_fig_geometry_content.tex"
    nl = meta["panel_a"]
    pb = meta["panel_b"]
    tex_lines = [
        "% auto-generated main geometry figure macros",
        f"\\providecommand{{\\FigGeomNonLogicExact}}{{{nl['non_logic_exact']}}}",
        f"\\providecommand{{\\FigGeomNonLogicN}}{{{nl['non_logic_n']}}}",
        f"\\providecommand{{\\FigGeomLogicExact}}{{{nl['logic_exact']}}}",
        f"\\providecommand{{\\FigGeomLogicN}}{{{nl['logic_n']}}}",
        f"\\providecommand{{\\FigGeomCopyN}}{{{pb.get('n')}}}",
        f"\\providecommand{{\\FigGeomRidgeLutxMae}}{{{pb.get('ridge_lutx_mae')}}}",
        f"\\providecommand{{\\FigGeomCopyLutxMae}}{{{pb.get('copy_lutx_mae')}}}",
        "",
    ]
    tex_path.write_text("\n".join(tex_lines))
    meta["meta_json"] = str(meta_path)
    meta["macros_tex"] = str(tex_path)
    return meta


def main() -> None:
    write_geometry_bundle()
    meta = write_geometry_content_figure()
    print(json.dumps(meta, indent=2))


if __name__ == "__main__":
    main()