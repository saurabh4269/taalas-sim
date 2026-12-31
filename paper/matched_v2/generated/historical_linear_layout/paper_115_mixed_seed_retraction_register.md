# Paper #115 WIP — mixed-seed T16 vs PR16 claim register

Snapshot `20ce092` (`paper/track_c/main.tex` on `cursor/fccm-paper-results-figures-036d`).

**Placement/routing identity:** unresolved (EXT2 PR #148 vs WP11b; Agent D adjudicating).

## Same-seed identity (allowed wording)

nextpnr-timed timing identity: Δfmax=0 at matched (P, family, implementation_seed)

## Prose claims using mixed-seed T16↔PR16 comparison (retract or qualify)

### `contrib_geometry_bullet` (paper/track_c/main.tex L90–92)

> Geometry versus coefficient content: matched T16/PR16 coordinate comparison and copy-from-T16 baselines show when routed resources are invariant to weight digests (non-LOGIC) versus when LOGIC inference and INIT packing drive gaps.

**Guidance:** Split claims: (1) matched-seed timing — non-LOGIC Δfmax=0 is supported on 200T historical and 100T WP02 pre-accept receipts; (2) placement/routing identity — mark unresolved (EXT2 PR #148 vs WP11b; Agent D adjudicating). Retract or qualify 'routed resources are invariant to weight digests' as timing/placement-colocation without proving cross-image FASM identity. Copy baseline is not a matched-seed T16↔PR16 geometry test.

### `geometry_posthoc_copy_baseline_prose` (paper/track_c/main.tex L387–388)

> Post-hoc copy-from-T16-seed-7 baselines versus frozen ridge on PR16 (explicitly not preregistered) appear in the tables below.

**Guidance:** Keep as post-hoc, but add footnote: copy predictor always uses T16 measured_eda at implementation seed 7 while PR16 rows include seeds 13 and 29 — timing and LUTX MAE aggregate mixed-seed T16↔PR16 contrasts. Do not attribute copy-vs-ridge fmax MAE gaps to coefficient content without controlling implementation seed.

### `generated_table_copy_baseline` (paper/track_c/generated/table_copy_baseline.tex L1–14)

> Copy T16 s7 rows with n∈{27,45,75} vs Ridge on same PR16 populations.

**Guidance:** Table is valid as reported MAE; caption must state copy arm is anchored to T16 seed 7 for all PR16 implementation seeds. For n=45 primary rules, 30/45 scored cells are T16_s7 prediction vs PR16 at seed 13 or 29 (see programmatic register).

### `generated_geometry_invariance_md_copy_mae` (paper/track_c/generated/geometry_invariance.md L12–17)

> Copy baseline MAE bullets (ridge vs copy LUTX/fmax) for n=27/45/75.

**Guidance:** Regenerate or annotate: copy fmax MAE (~8–10 MHz) blends matched-seed (s7) and mixed-seed (s13/29) errors. Not evidence that coefficient change moves fmax at fixed seed.

## Matched-seed claims (timing OK; placement caveat)

- **geometry_posthoc_matched_corners** (paper/track_c/main.tex L382–386): Not a mixed-seed claim. Retain timing identity (Δfmax=0 non-LOGIC on historical 200T). Soften 'resource and timing coordinates agree' to timing + packed-resource census where receipts support it; mark placement/routing FASM identity unresolved pending Agent D.
- **generated_geometry_invariance_md_nonlogic** (paper/track_c/generated/geometry_invariance.md L5–8): Coordinate-exact on 200T linear-layout receipts; placement FASM symdiff contested (EXT2 vs WP11b). Prefer Δfmax=0 wording for cross-image same-seed identity.

## Copy-baseline mixed-seed cell counts

- `calibration_widths_primary_rules`: **18/27** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `calibration_widths_init_inclusive`: **30/45** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `all_widths_primary_rules`: **30/45** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `all_widths_init_inclusive`: **50/75** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
