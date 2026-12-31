# Content vs implementation seed (WP02 pre-acceptance, XC7A100T P8)

WP02 commit a270789; known backpressure defect — rerun pending (not acceptance RTL).

## Corrected-series pattern (explicit families)

Same-seed T16 vs PR16: BEL fingerprint match and identical nextpnr_timed fmax for bram/lutram/init_p/init_s (coefficient payload differs; topology unchanged).

Across seeds 7/13/29: BEL fingerprints diverge (low Jaccard on 100T) with large fmax spread while Yosys/packed census often constant.

## Historical 200T linear-layout audit

For non-LOGIC families, T16 vs PR16 at the same implementation seed shows zero nextpnr-timed fmax delta wherever both receipts exist; large timing moves align with PR16 seed changes and with mixed-seed T16↔PR16 comparisons — not with coefficient replacement at fixed seed.

Figure: `figures/fig_content_vs_seed.pdf` (nextpnr_timed measured_eda).

