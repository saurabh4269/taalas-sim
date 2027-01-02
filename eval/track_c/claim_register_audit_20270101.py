#!/usr/bin/env python3
"""Emit Track C surviving-claim register after Codex evidence audit (2027-01-01)."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AUDIT = "docs/matched_v2/audits/codex_audit_receipts_20270101.md"

SURVIVING: list[dict[str, str]] = [
    {
        "claim_id": "t2_blind_mae_selected",
        "claim": "T2 width holdout projected MAE (selected v2): 324.9 SLICE_LUTX, 13.53 MHz fmax (n=30, seeds 7/13/29).",
        "receipt": "paper/track_c/generated/table_blind_holdout_mae_compare.tex",
        "label": "projected",
    },
    {
        "claim_id": "loo_t2_to_t16",
        "claim": "T2-cal → T16-holdout LOO: fmax MAE 39.42 MHz, LUTX MAE 1315.9 (honest extrapolation).",
        "receipt": "paper/track_c/generated/loo_image_size_cv.json",
        "label": "projected on measured_eda",
    },
    {
        "claim_id": "loo_t16_to_t2",
        "claim": "T16-cal → T2-cal LOO: fmax MAE 24.42 MHz, LUTX MAE 893.9.",
        "receipt": "paper/track_c/generated/loo_image_size_cv.json",
        "label": "projected on measured_eda",
    },
    {
        "claim_id": "t32_blind_mae_59",
        "claim": "T32 blind MAE on 59 scored routed timing_met rows: LUTX MAE 1305, fmax MAE 28.8 MHz vs ce734aa freeze.",
        "receipt": "paper/track_c/generated/table_t32_blind_extrapolation.tex",
        "label": "measured_eda observations / projected freeze",
    },
    {
        "claim_id": "t32_cohort_accounting",
        "claim": "T32 sealed cohort: 90 implementation attempts, 75 routed, 74 timing_met, 15 LOGIC datapath_pruned, 1 timing_miss, 15 FREE diagnostic, 59 scored.",
        "receipt": "sealed/t32_clean_v1/seed7/p_storage_P16_logic_inferred_s7_t32_clean_v1.json (example pruned); sealed manifests",
        "label": "measured_eda",
    },
    {
        "claim_id": "tournament_12_groups",
        "claim": "Tournament uses 12 blind workload groups (9 fit-disjoint PRIMARY + 3 retrospective T16 cal widths); scenario-dependent evaluable-oracle denominators (e.g. 2 PRIMARY at 225 MHz / 0% BRAM preconsume).",
        "receipt": "paper/track_c/generated/table_tournament_populations.tex",
        "label": "measured_eda holdout + modeled scenarios",
    },
    {
        "claim_id": "tournament_100mhz_tie",
        "claim": "At 100 MHz / 0% modeled BRAM preconsume, mapper_calibrated ties always_bram (median bounded loss 0) over 12 workload groups in Table tournament-summary.",
        "receipt": "paper/track_c/generated/table_tournament_summary.tex",
        "label": "measured_eda",
    },
    {
        "claim_id": "t2_dfmax_census_seed7",
        "claim": "Descriptive DF_max minima on T2 seed-7 clean_v1: BRAM at every P (no crossover on this cohort).",
        "receipt": "paper/track_c/generated/table_mapper_policy.tex",
        "label": "measured_eda nextpnr-timed",
    },
    {
        "claim_id": "t16_holdout_fmax_seed7",
        "claim": "T16 holdout_size seed-7 routed fmax table (INIT-S vs BRAM at P=64 on that receipt grid).",
        "receipt": "paper/track_c/generated/table_t16_routed_fmax.tex",
        "label": "measured_eda nextpnr-timed (historical linear-layout microbenchmarks)",
    },
    {
        "claim_id": "pilot7_seed_variance",
        "claim": "PILOT7 fmax spread across seeds 7/13/29 at P∈{8,16,32} with stable packed resource columns.",
        "receipt": "paper/track_c/generated/table_seed_variance.tex",
        "label": "measured_eda nextpnr-timed (historical linear-layout)",
    },
    {
        "claim_id": "model_bpc_anchor",
        "claim": "S0 character model held-out BPC 1.57312 (95% CI [1.556,1.590]).",
        "receipt": "results/model_accuracy_s0.json",
        "label": "measured_software",
    },
    {
        "claim_id": "pr16_primary_mae",
        "claim": "PR16 prospective primary MAE 434.65 LUTX / 23.46 MHz on 45 scored rows (88 receipt attempts).",
        "receipt": "paper/track_c/generated/prospective_v1_score.md",
        "label": "measured_eda / frozen preregistered",
    },
    {
        "claim_id": "logic_exclusion_t32",
        "claim": "T32 LOGIC monolithic arms datapath_pruned (15/90); not scored in T32 blind MAE denominator.",
        "receipt": "results/t32_logic_banked_v1_cohort_report.json",
        "label": "measured_eda",
    },
    {
        "claim_id": "o01_t16_logic_diagnosis",
        "claim": "T16 LOGIC O-01 diagnosed as pre-L-95 RAM inference; committed t16_clean_v1 uses readmemh logic style.",
        "receipt": "results/logic_synth_diagnosis.json",
        "label": "measured_eda / simulated diagnosis",
    },
]

WITHDRAWN: list[dict[str, str]] = [
    {
        "claim_id": "matched_mac_functional_ranking",
        "claim": "Equal-work performance ranking across storage families with only weight realization varying.",
        "audit_ref": "P0 §1",
        "reason": "Linear vs OP packing breaks MAC operand schedule; exact-path functional 0/15 at P8/P32/P64.",
    },
    {
        "claim_id": "only_weight_realization_varies",
        "claim": "OOC cohort holds streaming MAC fixed while only weight realization changes.",
        "audit_ref": "P0 §1",
        "reason": "Retract; label rows historical linear-layout microbenchmarks.",
    },
    {
        "claim_id": "logic_rearranged_intervention",
        "claim": "LOGIC coefficient-rearrangement intervention effect sizes.",
        "audit_ref": "P0 §3",
        "reason": "Both runs loaded original T16 ROM banks; treatments ineffective.",
    },
    {
        "claim_id": "vivado_six_comparisons",
        "claim": "Six (or ten-of-ten) Vivado cross-check speed leadership claims.",
        "audit_ref": "P0 §4",
        "reason": "18 P16 arms reported 3 LUT / 9 FF empty designs; withdraw six comparisons and 10/10 validation.",
    },
    {
        "claim_id": "ext2_patched_verified_reuse",
        "claim": "EXT2 patched FASM verified + demonstrated P8/P64 route reuse time savings.",
        "audit_ref": "P0 §5",
        "reason": "Zero donor INIT sites written; scoreboard oracle self-check.",
    },
    {
        "claim_id": "t32_90_90_nextpnr",
        "claim": "T32 blind scoring against 90/90 nextpnr-timed receipts.",
        "audit_ref": "P1 §8",
        "reason": "90 attempts, 75 routed, 74 met, 59 scored.",
    },
    {
        "claim_id": "t16_never_in_production_fit",
        "claim": "Universal statement that T16 holdout_size never enters any production fit.",
        "audit_ref": "P1 §8",
        "reason": "Production 64-row pool includes 15 T16 cal-width rows.",
    },
    {
        "claim_id": "func_equiv_coverage_yes",
        "claim": "Functional-equivalence table implies executed pass per image.",
        "audit_ref": "P2 §11",
        "reason": "Coverage inventory only; exact-path failures dominate.",
    },
    {
        "claim_id": "pnr_identical_rerun",
        "claim": "Repeated nextpnr on frozen netlist always reproduces identical fmax/LUT inventories.",
        "audit_ref": "P1 §7 / §9",
        "reason": "Withdrawn sentence; no repeated identical-seed P&R pair evidenced.",
    },
    {
        "claim_id": "t16_p16_bram_10_10_generalization",
        "claim": "Ten-seed BRAM vs LUTRAM at T16 P=16 as frozen-netlist experiment.",
        "audit_ref": "P1 §7",
        "reason": "10/10 at P16 is descriptive; INIT-S only 5/10 wins at P64; source guards differ.",
    },
]


def build_register() -> dict:
    return {
        "schema": "track_c_claim_register/1",
        "audit_document": AUDIT,
        "audit_pr": 177,
        "date": "2027-01-01",
        "historical_series_label": "historical linear-layout microbenchmarks",
        "surviving_claims": SURVIVING,
        "withdrawn_claims": WITHDRAWN,
    }


def write_register(out_dir: Path) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    doc = build_register()
    json_path = out_dir / "track_c_claim_register_20270101.json"
    md_path = out_dir / "track_c_claim_register_20270101.md"
    json_path.write_text(json.dumps(doc, indent=2) + "\n")
    lines = [
        "# Track C claim register (post Codex audit 2027-01-01)",
        "",
        f"Audit: [`{AUDIT}`](../../{AUDIT}). PR **#177**.",
        "",
        f"Historical PILOT7/T2/T16/PR16/T32 **clean_v1** receipts cited in the paper are labeled "
        f"**{doc['historical_series_label']}** unless a footnote states otherwise (linear packed "
        f"coefficients; OP MAC schedule equivalence not established).",
        "",
        "## Surviving claims",
        "",
        "| ID | Claim | Receipt | Label |",
        "|---|---|---|---|",
    ]
    for row in SURVIVING:
        lines.append(
            f"| `{row['claim_id']}` | {row['claim']} | `{row['receipt']}` | {row['label']} |"
        )
    lines += ["", "## Withdrawn claims (do not restate in manuscript)", ""]
    for row in WITHDRAWN:
        lines.append(f"- **{row['claim_id']}** ({row['audit_ref']}): {row['reason']}")
    md_path.write_text("\n".join(lines) + "\n")
    return {"json": json_path, "markdown": md_path}


def main() -> None:
    paths = write_register(ROOT / "paper" / "track_c" / "generated")
    paths.update(write_register(ROOT / "docs" / "matched_v2" / "audits"))
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()