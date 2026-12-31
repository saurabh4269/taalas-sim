# Content vs implementation seed (WP02 pre-acceptance, XC7A100T P8)

WP02 commit a270789; known backpressure defect — rerun pending (not acceptance RTL).

## Corrected-series pattern (timing at matched seed)

Non-LOGIC T16 vs PR16 at matched seed: BEL and PIP Jaccard 1.0 on 100T and 200T (PR #141); FASM diffs are coefficient INIT/INITP values only (512 LUT INITs; 144 BRAM INIT/INITP). LOGIC: BEL ~0.24 and PIP ~0.06 (P16 seed 7). Scope: pre-acceptance RTL `a270789`; fixed RTL shadow matrices rerun (P8 full FASM cross-seed)

Across seeds 7/13/29: large fmax spread (12–49 MHz on 100T) while packed LUT census often constant; seed dominates |Δfmax| vs same-seed T16↔PR16 timing deltas.

**Placement/routing identity:** `resolved_identical_placement_routing_preaccept_rtl_p16_s7` — Non-LOGIC T16 vs PR16 at matched seed: BEL and PIP Jaccard 1.0 on 100T and 200T (PR #141); FASM diffs are coefficient INIT/INITP values only (512 LUT INITs; 144 BRAM INIT/INITP). LOGIC: BEL ~0.24 and PIP ~0.06 (P16 seed 7). Scope: pre-acceptance RTL `a270789`; fixed RTL shadow matrices rerun (P8 full FASM cross-seed)

## Historical 200T linear-layout audit

For non-LOGIC families, T16 vs PR16 at the same implementation seed shows zero nextpnr-timed fmax delta and identical placement/routing (PR #141). Large timing moves align with PR16 seed changes and mixed-seed T16↔PR16 contrasts — not coefficient replacement at fixed seed.

## Paper #115 mixed-seed retraction register

Writer checklist: `paper/matched_v2/generated/historical_linear_layout/paper_115_mixed_seed_retraction_register.md`

Figure: `figures/fig_content_vs_seed.pdf` (nextpnr_timed measured_eda fasm_adjudication). Panels (a) |Δfmax|; (b) BEL/PIP Jaccard.

