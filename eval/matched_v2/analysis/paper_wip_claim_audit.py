#!/usr/bin/env python3
"""
Inventory paper #115 WIP claims that compare T16 vs PR16 at mixed implementation seeds.

Snapshot: PR #115 branch commit 20ce092 (paper/track_c/main.tex). Do not edit main.tex here —
emit a retraction register for the paper writer.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.track_c.geometry_invariance import (
    SEALED_PR16,
    T16_CAL_WIDTHS,
    WIDTHS_P,
    _score_rows,
    load_frozen_artifacts,
    load_prospective_receipts,
)

PAPER_SNAPSHOT_SHA = "20ce09271d51ad59fc3bfebc847e70cd8b03a5cb"
PAPER_SNAPSHOT_BRANCH = "cursor/fccm-paper-results-figures-036d"
PAPER_MAIN_TEX = "paper/track_c/main.tex"
PR_NUMBER = 115

def _placement_verdict() -> dict[str, Any]:
    from eval.matched_v2.analysis.adjudication_panel import build_jaccard_panel_data, summarize_adjudication_verdict

    panel = build_jaccard_panel_data()
    ident = panel["placement_routing_identity"]
    return {
        "status": "resolved_agent_d_pr_141",
        "non_logic": ident.get("non_logic"),
        "logic": ident.get("logic"),
        "summary": summarize_adjudication_verdict(panel),
        "dispute_resolution": (
            "EXT2 multiset symdiff inflated because INIT tokens are suffix paths in himbaechel FASM; "
            "WP11 compared non-INIT keys only. Independent comparator: BEL Jaccard 1.0, PIP Jaccard 1.0 "
            "on 100T/200T; coefficient INIT/INITP value diffs only (512 LUT INITs; 144 BRAM INIT/INITP)."
        ),
        "mixed_seed_copy_baseline": (
            "Copy T16 seed-7 vs PR16 seeds 13/29 remains a mixed-seed confound for timing MAE — "
            "unchanged by placement identity."
        ),
    }


def placement_routing_identity_label() -> str:
    v = _placement_verdict()
    return str(v.get("non_logic") or "resolved_identical_placement_routing")

# Prose claims at 20ce092 that use or imply T16 seed-7 vs PR16 multi-seed timing/resource comparison.
_STATIC_MIXED_SEED_CLAIMS: list[dict[str, Any]] = [
    {
        "claim_id": "contrib_geometry_bullet",
        "source": PAPER_MAIN_TEX,
        "lines": [90, 92],
        "comparison": "T16_s7_copy_baseline vs PR16_all_seeds plus matched-seed geometry framing",
        "excerpt": (
            "Geometry versus coefficient content: matched T16/PR16 coordinate comparison and "
            "copy-from-T16 baselines show when routed resources are invariant to weight digests "
            "(non-LOGIC) versus when LOGIC inference and INIT packing drive gaps."
        ),
        "retraction_guidance": (
            "Non-LOGIC: cite PR #141 FASM adjudication — identical placement/routing (BEL/PIP Jaccard 1.0) "
            "with coefficient INIT/INITP-only diffs; Δfmax=0 at matched seeds. LOGIC differs. "
            "Copy baseline arm still mixes T16 seed 7 with PR16 seeds 13/29 — qualify timing MAE, not geometry."
        ),
    },
    {
        "claim_id": "geometry_posthoc_copy_baseline_prose",
        "source": PAPER_MAIN_TEX,
        "lines": [387, 388],
        "comparison": "copy_from_T16_seed_7 vs PR16_holdout_at_seeds_7_13_29",
        "excerpt": (
            "Post-hoc copy-from-T16-seed-7 baselines versus frozen ridge on PR16 (explicitly not "
            "preregistered) appear in the tables below."
        ),
        "retraction_guidance": (
            "Keep as post-hoc, but add footnote: copy predictor always uses T16 measured_eda at "
            "implementation seed 7 while PR16 rows include seeds 13 and 29 — timing and LUTX MAE "
            "aggregate mixed-seed T16↔PR16 contrasts. Do not attribute copy-vs-ridge fmax MAE gaps "
            "to coefficient content without controlling implementation seed."
        ),
    },
    {
        "claim_id": "generated_table_copy_baseline",
        "source": "paper/track_c/generated/table_copy_baseline.tex",
        "lines": [1, 14],
        "comparison": "copy_T16_s7_predictor_scored_on_PR16_mixed_seeds",
        "excerpt": "Copy T16 s7 rows with n∈{27,45,75} vs Ridge on same PR16 populations.",
        "retraction_guidance": (
            "Table is valid as reported MAE; caption must state copy arm is anchored to T16 seed 7 "
            "for all PR16 implementation seeds. For n=45 primary rules, 30/45 scored cells are "
            "T16_s7 prediction vs PR16 at seed 13 or 29 (see programmatic register)."
        ),
    },
    {
        "claim_id": "generated_geometry_invariance_md_copy_mae",
        "source": "paper/track_c/generated/geometry_invariance.md",
        "lines": [12, 17],
        "comparison": "copy_T16_s7_vs_PR16_mixed_seeds",
        "excerpt": "Copy baseline MAE bullets (ridge vs copy LUTX/fmax) for n=27/45/75.",
        "retraction_guidance": (
            "Regenerate or annotate: copy fmax MAE (~8–10 MHz) blends matched-seed (s7) and "
            "mixed-seed (s13/29) errors. Not evidence that coefficient change moves fmax at fixed seed."
        ),
    },
]

_MATCHED_SEED_PLACEMENT_CAVEAT: list[dict[str, Any]] = [
    {
        "claim_id": "geometry_posthoc_matched_corners",
        "source": PAPER_MAIN_TEX,
        "lines": [382, 386],
        "comparison": "matched_(P,family,seed)_T16_vs_PR16",
        "excerpt": (
            "Across matched T16 versus sealed PR16 corners at identical (P,family,seed), "
            "non-logic_inferred resource and timing coordinates agree; logic_inferred pairs differ."
        ),
        "retraction_guidance": (
            "Not mixed-seed. Non-LOGIC: timing Δfmax=0 plus PR #141 placement/routing identity (BEL/PIP 1.0; "
            "INIT value diffs only). LOGIC pairs differ as stated."
        ),
    },
    {
        "claim_id": "generated_geometry_invariance_md_nonlogic",
        "source": "paper/track_c/generated/geometry_invariance.md",
        "lines": [5, 8],
        "comparison": "matched_seed_coordinate_exact",
        "excerpt": "28/28 exact on seeds 7/13/29 where both receipts exist (non-LOGIC).",
        "retraction_guidance": (
            "Coordinate-exact on 200T linear-layout receipts; align with PR #141 FASM adjudication for "
            "placement/routing identity at matched seeds (pre-accept RTL P16 s7)."
        ),
    },
]


def _mixed_seed_copy_cells(
    *,
    width_filter: list[int] | None,
    init_inclusive: bool,
) -> list[dict[str, Any]]:
    prereg = Path("paper/track_c/preregistered/prospective_v1")
    _manifest, production, _mapper = load_frozen_artifacts(prereg)
    receipts = load_prospective_receipts(None, sealed_cohort_dir=SEALED_PR16)
    rows = _score_rows(
        receipts,
        production=production,
        predictor="copy_t16_seed7",
        width_filter=width_filter,
        init_inclusive=init_inclusive,
    )
    out: list[dict[str, Any]] = []
    for r in rows:
        pr_seed = int(r["implementation_seed"])
        out.append(
            {
                "read_parallelism_p": int(r["read_parallelism_p"]),
                "storage_style": str(r["storage_style"]),
                "t16_anchor_seed": 7,
                "pr16_implementation_seed": pr_seed,
                "mixed_seed": pr_seed != 7,
                "predictor": "copy_t16_seed7",
                "observed_pr16": r["observed"],
                "predicted_from_t16_s7": r["predicted"],
                "abs_error": r["abs_error"],
                "comparison_label": f"T16_s7_copy_vs_PR16_s{pr_seed}",
            }
        )
    return out


def build_paper_115_retraction_register() -> dict[str, Any]:
    scenarios = [
        ("calibration_widths_primary_rules", list(T16_CAL_WIDTHS), False),
        ("calibration_widths_init_inclusive", list(T16_CAL_WIDTHS), True),
        ("all_widths_primary_rules", None, False),
        ("all_widths_init_inclusive", None, True),
    ]
    programmatic: list[dict[str, Any]] = []
    for sid, wf, init_inc in scenarios:
        cells = _mixed_seed_copy_cells(width_filter=wf, init_inclusive=init_inc)
        mixed = [c for c in cells if c["mixed_seed"]]
        programmatic.append(
            {
                "scenario_id": sid,
                "width_filter": wf if wf is not None else list(WIDTHS_P),
                "init_inclusive": init_inc,
                "total_copy_rows": len(cells),
                "mixed_seed_row_count": len(mixed),
                "matched_seed_row_count": len(cells) - len(mixed),
                "mixed_seed_cells": mixed,
            }
        )

    hist_mixed_note = (
        "Historical 200T linear-layout audit (not prose in 20ce092 main.tex): comparing T16 seed 7 "
        "to PR16 at seeds 13/29 yields |Δfmax| up to ~32 MHz on non-LOGIC — confounds coefficient "
        "narratives if seeds are not matched."
    )

    verdict = _placement_verdict()
    return {
        "schema": "paper_wip_mixed_seed_retraction_register/2",
        "paper_snapshot": {
            "pr_number": PR_NUMBER,
            "git_sha": PAPER_SNAPSHOT_SHA,
            "branch": PAPER_SNAPSHOT_BRANCH,
            "main_tex": PAPER_MAIN_TEX,
        },
        "placement_routing_identity": verdict["non_logic"],
        "placement_adjudication": verdict,
        "same_seed_identity_wording": {
            "allowed": (
                "Non-LOGIC matched-seed: nextpnr-timed Δfmax=0; placement/routing identical "
                "(BEL/PIP Jaccard 1.0, coefficient INIT/INITP only) per PR #141."
            ),
            "logic": "LOGIC: content-sensitive placement/routing (BEL ~0.24, PIP ~0.06 at P16 s7).",
            "mixed_seed_copy": verdict["mixed_seed_copy_baseline"],
        },
        "mixed_seed_t16_vs_pr16_prose_claims": _STATIC_MIXED_SEED_CLAIMS,
        "matched_seed_claims_needing_placement_caveat": _MATCHED_SEED_PLACEMENT_CAVEAT,
        "copy_baseline_mixed_seed_cells": programmatic,
        "analyst_notes": [hist_mixed_note, verdict["summary"]],
        "figure_guidance": (
            "fig_content_vs_seed.pdf: panel (a) |Δfmax|; panel (b) BEL/PIP Jaccard cross-image vs cross-seed."
        ),
    }


def write_paper_115_retraction_bundle(out_dir: Path) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_paper_115_retraction_register()
    json_path = out_dir / "paper_115_mixed_seed_retraction_register.json"
    json_path.write_text(json.dumps(doc, indent=2) + "\n")
    md_path = out_dir / "paper_115_mixed_seed_retraction_register.md"
    v = doc["placement_adjudication"]
    lines = [
        "# Paper #115 WIP — mixed-seed T16 vs PR16 claim register",
        "",
        f"Snapshot `{PAPER_SNAPSHOT_SHA[:7]}` (`{PAPER_MAIN_TEX}` on `{PAPER_SNAPSHOT_BRANCH}`).",
        "",
        f"**Placement/routing identity (non-LOGIC):** `{doc['placement_routing_identity']}` (PR #141).",
        "",
        v.get("summary", ""),
        "",
        "## Same-seed identity (allowed wording)",
        "",
        doc["same_seed_identity_wording"]["allowed"],
        "",
        doc["same_seed_identity_wording"].get("logic", ""),
        "",
        "## Prose claims using mixed-seed T16↔PR16 comparison (retract or qualify)",
        "",
    ]
    for c in _STATIC_MIXED_SEED_CLAIMS:
        lines.append(f"### `{c['claim_id']}` ({c['source']} L{c['lines'][0]}–{c['lines'][1]})")
        lines.append("")
        lines.append(f"> {c['excerpt']}")
        lines.append("")
        lines.append(f"**Guidance:** {c['retraction_guidance']}")
        lines.append("")
    lines.append("## Matched-seed claims (updated after PR #141)")
    lines.append("")
    for c in _MATCHED_SEED_PLACEMENT_CAVEAT:
        lines.append(f"- **{c['claim_id']}** ({c['source']} L{c['lines'][0]}–{c['lines'][1]}): {c['retraction_guidance']}")
    lines.append("")
    lines.append("## Copy-baseline mixed-seed cell counts")
    lines.append("")
    for block in doc["copy_baseline_mixed_seed_cells"]:
        lines.append(
            f"- `{block['scenario_id']}`: **{block['mixed_seed_row_count']}/{block['total_copy_rows']}** "
            f"rows are T16 seed 7 copy vs PR16 at seed 13 or 29"
        )
    md_path.write_text("\n".join(lines) + "\n")
    return {"json": json_path, "markdown": md_path}


def main() -> None:
    root = Path(__file__).resolve().parents[3]
    paths = write_paper_115_retraction_bundle(
        root / "paper" / "matched_v2" / "generated" / "historical_linear_layout"
    )
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()