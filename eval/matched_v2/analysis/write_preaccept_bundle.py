#!/usr/bin/env python3
"""Emit corrected pre-acceptance content-vs-seed analysis + figure."""

from __future__ import annotations

import json
from pathlib import Path

from eval.matched_v2.analysis.adjudication_panel import build_jaccard_panel_data
from eval.matched_v2.analysis.content_vs_seed import build_preaccept_decomposition
from eval.matched_v2.analysis.figure_content_vs_seed import render_content_vs_seed_figure
from eval.matched_v2.analysis.historical_confound import historical_timing_confound_audit
from eval.matched_v2.analysis.paper_wip_claim_audit import write_paper_115_retraction_bundle

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "paper" / "matched_v2" / "generated" / "preaccept_wp02_100t"


def write_preaccept_content_vs_seed_bundle(*, out_dir: Path | None = None) -> dict[str, Path]:
    out_dir = out_dir or OUT
    out_dir.mkdir(parents=True, exist_ok=True)
    decomp = build_preaccept_decomposition()
    jaccard = build_jaccard_panel_data()
    confound = historical_timing_confound_audit()
    hist_dir = ROOT / "paper" / "matched_v2" / "generated" / "historical_linear_layout"
    retraction_paths = write_paper_115_retraction_bundle(hist_dir)
    json_path = out_dir / "content_vs_seed_decomposition.json"
    jacc_path = out_dir / "jaccard_panel.json"
    conf_path = out_dir / "historical_200t_confound_audit.json"
    json_path.write_text(json.dumps(decomp, indent=2) + "\n")
    jacc_path.write_text(json.dumps(jaccard, indent=2) + "\n")
    conf_path.write_text(json.dumps(confound, indent=2) + "\n")
    fig = render_content_vs_seed_figure(
        decomp,
        historical_confound=confound,
        jaccard_panel=jaccard,
        dest=out_dir / "figures" / "fig_content_vs_seed.pdf",
    )
    md = out_dir / "content_vs_seed_summary.md"
    md.write_text(
        "\n".join(
            [
                "# Content vs implementation seed (WP02 pre-acceptance, XC7A100T P8)",
                "",
                decomp["rtl_note"],
                "",
                "## Corrected-series pattern (timing at matched seed)",
                "",
                decomp["headline_pattern"]["explicit_families_timing_same_seed"],
                "",
                decomp["headline_pattern"]["seed_effect"],
                "",
                f"**Placement/routing identity:** `{decomp['placement_routing_identity']}` — "
                f"{decomp['placement_adjudication'].get('summary', '')}",
                "",
                "## Historical 200T linear-layout audit",
                "",
                confound["summary"]["interpretation"],
                "",
                "## Paper #115 mixed-seed retraction register",
                "",
                f"Writer checklist: `{retraction_paths['markdown'].relative_to(ROOT)}`",
                "",
                f"Figure: `figures/fig_content_vs_seed.pdf` ({fig['evidence_label']}). "
                "Panels (a) |Δfmax|; (b) BEL/PIP Jaccard.",
                "",
            ]
        )
        + "\n"
    )
    return {
        "decomposition_json": json_path,
        "jaccard_panel_json": jacc_path,
        "confound_json": conf_path,
        "retraction_json": retraction_paths["json"],
        "retraction_md": retraction_paths["markdown"],
        "summary_md": md,
        "figure_pdf": Path(fig["pdf"]),
    }


def main() -> None:
    paths = write_preaccept_content_vs_seed_bundle()
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()