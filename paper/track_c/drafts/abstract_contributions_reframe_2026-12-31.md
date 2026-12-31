# Draft (not applied): abstract + contributions reframe for Track C

Per Codex review 2026-12-31b. **Do not merge into `main.tex` until owner accepts framing and #127/#128/#121 numbers stabilize.**

Constraints when applied: abstract ≤180 words (whitespace tokens); anon body ≤8 pages (`lastbodypage`).

---

## Proposed abstract (≈165 words)

Frozen ternary (BitNet-style) weights turn an FPGA mapping question into a storage geometry problem under a fixed streaming MAC contract.
We route matched openXC7/nextpnr out-of-context Artix-7 cohorts that vary only how immutable coefficients are stored (BRAM, distributed RAM, INIT LUT styles, inferred logic).
**Geometry dominates implementation cost** for non-LOGIC families: across matched T16/PR16 checkpoints, routed LUTX, RAMB36-equivalent, and nextpnr-timed \(f_{\max}\) are identical for the same family and width while coefficient digests differ (measured\_eda).
**Coefficient content matters for LOGIC**, where inference paths absorb weight patterns into distinct leaf and RAM structure.
**Placement seed changes apparent timing leadership** without moving packed resource tallies on several corners (e.g. T16 \(P{=}64\) single-seed INIT-S vs BRAM \(\Delta{=}36\) MHz vs null replication over ten seeds when available).
Grouped ridge on a frozen 64-row fit pool and honest image-size holdouts quantify extrapolation error; tournament policies under modeled BRAM reservations show objective ties among zero-BRAM families rather than adaptive mapper dominance.
We report trade-offs and membership-bound errors without throughput claims.

## Proposed contributions (replace enumerated list in Introduction)

1. **Geometry-controlled benchmark** — Five storage realizations with explicit primitive-validity gates and routed BEL census under one MAC contract (measured\_eda).
2. **Geometry vs content** — Document when routed coordinates are invariant to coefficient digests (INIT/BRAM/dist) versus when LOGIC inference changes structure (measured\_eda; same-geometry lookup baseline for prospective holdouts when #121 lands).
3. **Variability-aware timing claims** — Ten-seed matched replication and seed-variance panels that separate resource plateaus from \(f_{\max}\) swings (measured\_eda; membership-bound populations only).
4. **Honest prediction limits** — Frozen evaluation membership, LOO size transfer, replay-verified T32 freeze, and prospective PR16 scoring without conflating retrospective width holdouts with prospective content holdouts (projected MAE layers).

## Notes for integration

- Drop or soften “automatic mapper beats heuristics” unless tournament #127 reports separate comparator W/T/L with physically constrained BRAM predictions.
- Pair abstract claim (36 MHz single seed) with explicit “not replicated” until `paired_replication_t16_p64` membership is complete.
- INIT-S geometry sentence must stay aligned with `explicit_init.py` (two bit planes per 64 symbols).