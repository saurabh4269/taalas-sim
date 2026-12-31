# Paper #115 WIP — mixed-seed T16 vs PR16 claim register

Snapshot `20ce092` (`paper/track_c/main.tex` on `cursor/fccm-paper-results-figures-036d`).

**Placement/routing identity (non-LOGIC):** `resolved_identical_placement_routing_preaccept_rtl_p16_s7` (PR #141).

Non-LOGIC T16 vs PR16 at matched seed: BEL and PIP Jaccard 1.0 on 100T and 200T (PR #141); FASM diffs are coefficient INIT/INITP values only (512 LUT INITs; 144 BRAM INIT/INITP). LOGIC: BEL ~0.24 and PIP ~0.06 (P16 seed 7). Scope: pre-acceptance RTL `a270789`; fixed RTL shadow matrices rerun (P8 full FASM cross-seed)

## Same-seed identity (allowed wording)

Non-LOGIC matched-seed: nextpnr-timed Δfmax=0; placement/routing identical (BEL/PIP Jaccard 1.0, coefficient INIT/INITP only) per PR #141.

LOGIC: content-sensitive placement/routing (BEL ~0.24, PIP ~0.06 at P16 s7).

## Prose claims using mixed-seed T16↔PR16 comparison (retract or qualify)

### `contrib_geometry_bullet` (paper/track_c/main.tex L90–92)

> Geometry versus coefficient content: matched T16/PR16 coordinate comparison and copy-from-T16 baselines show when routed resources are invariant to weight digests (non-LOGIC) versus when LOGIC inference and INIT packing drive gaps.

**Guidance:** Non-LOGIC: cite PR #141 FASM adjudication — identical placement/routing (BEL/PIP Jaccard 1.0) with coefficient INIT/INITP-only diffs; Δfmax=0 at matched seeds. LOGIC differs. Copy baseline arm still mixes T16 seed 7 with PR16 seeds 13/29 — qualify timing MAE, not geometry.

### `geometry_posthoc_copy_baseline_prose` (paper/track_c/main.tex L387–388)

> Post-hoc copy-from-T16-seed-7 baselines versus frozen ridge on PR16 (explicitly not preregistered) appear in the tables below.

**Guidance:** Keep as post-hoc, but add footnote: copy predictor always uses T16 measured_eda at implementation seed 7 while PR16 rows include seeds 13 and 29 — timing and LUTX MAE aggregate mixed-seed T16↔PR16 contrasts. Do not attribute copy-vs-ridge fmax MAE gaps to coefficient content without controlling implementation seed.

### `generated_table_copy_baseline` (paper/track_c/generated/table_copy_baseline.tex L1–14)

> Copy T16 s7 rows with n∈{27,45,75} vs Ridge on same PR16 populations.

**Guidance:** Table is valid as reported MAE; caption must state copy arm is anchored to T16 seed 7 for all PR16 implementation seeds. For n=45 primary rules, 30/45 scored cells are T16_s7 prediction vs PR16 at seed 13 or 29 (see programmatic register).

### `generated_geometry_invariance_md_copy_mae` (paper/track_c/generated/geometry_invariance.md L12–17)

> Copy baseline MAE bullets (ridge vs copy LUTX/fmax) for n=27/45/75.

**Guidance:** Regenerate or annotate: copy fmax MAE (~8–10 MHz) blends matched-seed (s7) and mixed-seed (s13/29) errors. Not evidence that coefficient change moves fmax at fixed seed.

## Matched-seed claims (updated after PR #141)

- **geometry_posthoc_matched_corners** (paper/track_c/main.tex L382–386): Not mixed-seed. Non-LOGIC: timing Δfmax=0 plus PR #141 placement/routing identity (BEL/PIP 1.0; INIT value diffs only). LOGIC pairs differ as stated.
- **generated_geometry_invariance_md_nonlogic** (paper/track_c/generated/geometry_invariance.md L5–8): Coordinate-exact on 200T linear-layout receipts; align with PR #141 FASM adjudication for placement/routing identity at matched seeds (pre-accept RTL P16 s7).

## Copy-baseline mixed-seed cell counts

- `calibration_widths_primary_rules`: **18/27** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `calibration_widths_init_inclusive`: **30/45** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `all_widths_primary_rules`: **30/45** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
- `all_widths_init_inclusive`: **50/75** rows are T16 seed 7 copy vs PR16 at seed 13 or 29
