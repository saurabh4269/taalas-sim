# Content vs implementation seed (WP02 pre-acceptance, XC7A100T P8)

WP02 commit a270789; known backpressure defect — rerun pending (not acceptance RTL).

## Corrected-series pattern (timing at matched seed)

Same-seed T16 vs PR16 (explicit families): nextpnr-timed Δfmax=0 on 100T pre-accept matrix; robust with historical 200T matched-seed receipts. Placement/routing identity is unresolved (EXT2 PR #148 vs WP11b; Agent D adjudicating) — do not assert FASM/BEL sameness as settled cross-image identity.

Across seeds 7/13/29: large fmax spread (12–49 MHz on 100T) while packed LUT census often constant; seed dominates |Δfmax| vs same-seed T16↔PR16 timing deltas.

**Placement/routing identity:** `unresolved` — Phrase same-seed T16 vs PR16 identity in terms of nextpnr-timed timing only (Δfmax=0 where observed). Do not assert placement/routing identity.

## Historical 200T linear-layout audit

For non-LOGIC families, T16 vs PR16 at the same implementation seed shows zero nextpnr-timed fmax delta (timing identity) wherever both receipts exist; placement/routing FASM identity remains unresolved. Large timing moves align with PR16 seed changes and with mixed-seed T16↔PR16 comparisons — not with coefficient replacement at fixed seed.

## Paper #115 mixed-seed retraction register

Writer checklist: `paper/matched_v2/generated/historical_linear_layout/paper_115_mixed_seed_retraction_register.md`

Figure: `figures/fig_content_vs_seed.pdf` (nextpnr_timed measured_eda). Panels use |Δfmax| only (MHz).

