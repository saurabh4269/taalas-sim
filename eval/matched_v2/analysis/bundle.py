#!/usr/bin/env python3
"""Write historical linear-layout analysis bundles (figure, JSON, macros, reconciliation)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.analysis.historical_geometry import build_historical_geometry_report
from eval.matched_v2.analysis.loaders import (
    historical_pilot7_loader,
    historical_pr16_loader,
    historical_t16_loader,
    historical_t2_loader,
)
from eval.matched_v2.analysis.population_reconciliation import reconcile_historical_populations
from eval.matched_v2.analysis.series import LINEAR_LAYOUT_HISTORICAL

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_OUT = ROOT / "paper" / "matched_v2" / "generated" / "historical_linear_layout"
TRACK_C_LEGACY_OUT = ROOT / "paper" / "track_c" / "generated"


def codex_meta_discrepancies(report: dict[str, Any]) -> list[dict[str, Any]]:
    """Compare headline ratios to Codex meta / orchestrate historical tables."""
    out: list[dict[str, Any]] = []
    t16pr = report["t16_pr16_transfer"]["seeds_all_available"]
    nl = t16pr["non_logic_inferred"]
    s7 = report["t16_pr16_transfer"]["seed_7_only"]["non_logic_inferred"]
    lg_s7 = report["t16_pr16_transfer"]["seed_7_only"]["logic_inferred"]
    checks = [
        ("t16_pr16_non_logic_seed7", s7["n"], s7["coordinates_exact"], 20, 20),
        ("t16_pr16_non_logic_all", nl["n"], nl["coordinates_exact"], 28, 28),
        ("t16_pr16_logic_seed7", lg_s7["n"], lg_s7["coordinates_exact"], 5, 0),
    ]
    p7 = report["pilot7_t2_transfer"]["transfer"]
    nl2 = p7["non_logic_inferred"]
    lg2 = p7["logic_inferred"]
    checks += [
        ("pilot7_t2_non_logic", nl2["n"], nl2["coordinates_exact"], 44, 44),
        ("pilot7_t2_logic", lg2["n"], lg2["coordinates_exact"], 11, 0),
    ]
    sv = report["pr16_seed_variability"]["summary"]
    n = report["pr16_seed_variability"]["comparison_count"]
    checks += [
        ("pr16_seed_lutx", n, sv["packed_lutx_equal"], 40, 40),
        ("pr16_seed_ffx", n, sv["packed_ffx_equal"], 40, 40),
        ("pr16_seed_bram", n, sv["bram_counts_equal"], 40, 40),
        ("pr16_seed_occupied", n, sv["occupied_lut_positions_equal"], 40, 0),
        ("pr16_seed_fmax", n, sv["routed_fmax_equal"], 40, 0),
    ]
    for name, denom, num, exp_denom, exp_num in checks:
        out.append(
            {
                "metric": name,
                "recomputed": f"{num}/{denom}",
                "codex": f"{exp_num}/{exp_denom}",
                "agrees_with_codex": denom == exp_denom and num == exp_num,
                "series": LINEAR_LAYOUT_HISTORICAL,
            }
        )
    p64 = report["t16_replication"]["t16_p64_init_s_vs_bram"]
    out.append(
        {
            "metric": "t16_p64_init_s_wins",
            "recomputed": f"{p64['init_s_faster_seed_count']}/{p64['seed_count']}",
            "codex": "5/10",
            "agrees_with_codex": p64["init_s_faster_seed_count"] == 5 and p64["seed_count"] == 10,
            "series": LINEAR_LAYOUT_HISTORICAL,
        }
    )
    p16 = report["t16_replication"]["t16_p16_bram_vs_lutram"]
    out.append(
        {
            "metric": "t16_p16_bram_wins",
            "recomputed": f"{p16['bram_faster_seed_count']}/{p16['seed_count']}",
            "codex": "10/10",
            "agrees_with_codex": p16["bram_faster_seed_count"] == p16["seed_count"] == 10,
            "series": LINEAR_LAYOUT_HISTORICAL,
        }
    )
    if sv.get("mean_abs_delta_routed_fmax_mhz") is not None:
        out.append(
            {
                "metric": "pr16_mean_abs_dfmax_mhz",
                "recomputed": sv["mean_abs_delta_routed_fmax_mhz"],
                "codex": 12.01,
                "agrees_with_codex": abs(sv["mean_abs_delta_routed_fmax_mhz"] - 12.01) < 0.05,
                "series": LINEAR_LAYOUT_HISTORICAL,
            }
        )
    lg2_packed = lg2["all_packed_exact"]
    out.append(
        {
            "metric": "pilot7_t2_logic_packed_lutx_ffx_bram_only",
            "recomputed": f"{lg2_packed}/{lg2['n']}",
            "codex": "n/a (full-coordinate 0/11)",
            "agrees_with_codex": True,
            "note": "4/11 corners share packed LUTX/FFX while fmax/occupancy differ.",
            "series": LINEAR_LAYOUT_HISTORICAL,
        }
    )
    return out


def write_geometry_seed_macros(doc: dict[str, Any], path: Path) -> None:
    sv = doc["pr16_seed_variability"]["summary"]
    n = doc["pr16_seed_variability"]["comparison_count"]
    nl = doc["t16_pr16_transfer"]["seeds_all_available"]["non_logic_inferred"]
    s7nl = doc["t16_pr16_transfer"]["seed_7_only"]["non_logic_inferred"]
    lines = [
        "% auto-generated linear-layout historical geometry-vs-seed (measured_eda / nextpnr-timed)",
        f"% series={LINEAR_LAYOUT_HISTORICAL}",
        f"\\providecommand{{\\GeomSeedSeriesLabel}}{{linear-layout historical}}",
        f"\\providecommand{{\\GeomSeedPR16CmpN}}{{{n}}}",
        f"\\providecommand{{\\GeomSeedLUTXEq}}{{{sv['packed_lutx_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedOccEq}}{{{sv['occupied_lut_positions_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedFmaxEq}}{{{sv['routed_fmax_equal']}/{n}}}",
        f"\\providecommand{{\\GeomSeedMeanAbsDfmax}}{{{sv['mean_abs_delta_routed_fmax_mhz']}}}",
        f"\\providecommand{{\\GeomSeedMaxAbsDfmax}}{{{sv['max_abs_delta_routed_fmax_mhz']}}}",
        f"\\providecommand{{\\GeomSeedMeanAbsDocc}}{{{sv['mean_abs_delta_occupied_lut_positions']}}}",
        f"\\providecommand{{\\GeomSeedMaxAbsDocc}}{{{sv['max_abs_delta_occupied_lut_positions']}}}",
        f"\\providecommand{{\\GeomT16PR16NLAll}}{{{nl['coordinates_exact']}/{nl['n']}}}",
        f"\\providecommand{{\\GeomT16PR16NLSeven}}{{{s7nl['coordinates_exact']}/{s7nl['n']}}}",
    ]
    p7 = doc["pilot7_t2_transfer"]["transfer"]["non_logic_inferred"]
    lines.append(f"\\providecommand{{\\GeomPilot7T2NL}}{{{p7['coordinates_exact']}/{p7['n']}}}")
    p64 = doc["t16_replication"]["t16_p64_init_s_vs_bram"]
    lines.append(f"\\providecommand{{\\GeomT16P64InitSWins}}{{{p64['init_s_faster_seed_count']}/{p64['seed_count']}}}")
    p16 = doc["t16_replication"]["t16_p16_bram_vs_lutram"]
    lines.append(f"\\providecommand{{\\GeomT16P16BramWins}}{{{p16['bram_faster_seed_count']}/{p16['seed_count']}}}")
    lines.append("")
    path.write_text("\n".join(lines))


def build_full_historical_bundle_doc() -> dict[str, Any]:
    t16 = historical_t16_loader()
    pr16 = historical_pr16_loader()
    p7 = historical_pilot7_loader()
    t2 = historical_t2_loader()
    report = build_historical_geometry_report(
        t16_loader=t16,
        pr16_loader=pr16,
        pilot7_loader=p7,
        t2_loader=t2,
    )
    pop = reconcile_historical_populations(
        t16_loader=t16,
        pr16_loader=pr16,
        pilot7_loader=p7,
        t2_loader=t2,
    )
    report["population_reconciliation"] = pop
    report["codex_discrepancies"] = codex_meta_discrepancies(report)
    report["coefficient_content_note"] = {
        "label": "derived",
        "series": LINEAR_LAYOUT_HISTORICAL,
        "codex_coefficient_positions_differ_fraction": 0.657,
        "codex_note": "10,772 / 16,384 positions differ (checkpoint decode; not re-run here).",
        "layout_caveat": report["caveat"],
        "same_seed_identity": (
            "Timing: non-LOGIC T16 vs PR16 Δfmax=0 at matched implementation seeds on 200T "
            "linear-layout receipts. Placement/routing FASM identity: unresolved (EXT2 PR #148 vs WP11b; Agent D)."
        ),
    }
    return report


def write_historical_geometry_bundle(
    *,
    out_dir: Path | None = None,
    mirror_track_c: bool = True,
) -> dict[str, Path]:
    from eval.track_c.figure_geometry_seed import render_geometry_seed_figure

    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_full_historical_bundle_doc()
    # Figure renderer expects legacy-shaped keys
    fig_doc = {
        "pr16_seed_variability": doc["pr16_seed_variability"],
        "t16_pr16_transfer": doc["t16_pr16_transfer"],
        "pilot7_t2_transfer": doc["pilot7_t2_transfer"],
        "t16_p64_init_s_vs_bram": doc["t16_replication"]["t16_p64_init_s_vs_bram"],
        "t16_p16_bram_vs_lutram": doc["t16_replication"]["t16_p16_bram_vs_lutram"],
        "series": doc["series"],
    }
    json_path = out_dir / "geometry_seed_analysis.json"
    pop_path = out_dir / "population_reconciliation.json"
    md_path = out_dir / "geometry_seed_analysis.md"
    tex_path = out_dir / "macros_geometry_seed.tex"
    fig_dir = out_dir / "figures"

    try:
        from eval.track_c.repo_paths import write_generated_json

        write_generated_json(json_path, doc)
        write_generated_json(pop_path, doc["population_reconciliation"])
    except ImportError:
        json_path.write_text(json.dumps(doc, indent=2) + "\n")
        pop_path.write_text(json.dumps(doc["population_reconciliation"], indent=2) + "\n")

    write_geometry_seed_macros(doc, tex_path)
    disc = doc["codex_discrepancies"]
    md_lines = [
        "# Geometry vs implementation seed — linear-layout historical series",
        "",
        doc["caveat"],
        "",
        f"**Series:** `{LINEAR_LAYOUT_HISTORICAL}` (not S0 OP packing; see orchestration §1).",
        "",
        "## Population reconciliation",
        "",
        f"- T16 vs PR16: {doc['population_reconciliation']['t16_vs_pr16']['summary']}",
        f"- PILOT7 vs T2: {doc['population_reconciliation']['pilot7_vs_t2']['summary']}",
        f"- PR16 seed change: {doc['population_reconciliation']['pr16_seed_change']['summary']}",
        "",
        "## Codex discrepancy check",
        "",
    ]
    for row in disc:
        flag = "OK" if row["agrees_with_codex"] else "**MISMATCH**"
        md_lines.append(f"- {row['metric']}: recomputed **{row['recomputed']}**, Codex **{row['codex']}** — {flag}")
    md_path.write_text("\n".join(md_lines) + "\n")

    fig_meta = render_geometry_seed_figure(
        fig_doc,
        fig_dir / "fig_geometry_vs_seed.pdf",
    )
    paths = {
        "json": json_path,
        "population": pop_path,
        "markdown": md_path,
        "macros": tex_path,
        "figure_pdf": Path(fig_meta["pdf"]),
    }
    if mirror_track_c:
        legacy = TRACK_C_LEGACY_OUT
        legacy.mkdir(parents=True, exist_ok=True)
        write_historical_geometry_bundle(out_dir=legacy, mirror_track_c=False)
    return paths


def main() -> None:
    paths = write_historical_geometry_bundle()
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()