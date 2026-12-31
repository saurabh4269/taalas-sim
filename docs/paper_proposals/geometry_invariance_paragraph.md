# Geometry invariance framing (paper contribution sketch)

**Evidence labels:** Routed LUTX, occupied LUT positions, RAMB36E1, FFX, and **nextpnr-timed** fmax are **measured_eda**. The copy-T16-seed-7 PR16 predictor is **post-hoc** (Codex N5), not preregistered.

## Claim shape

1. **Geometry-controlled families** (INIT-P, INIT-S, BRAM, LUTRAM/distributed, FREE): For a fixed read width `P`, storage family, and implementation seed, changing only the coefficient tensor (T16 vs PR16 holdout) leaves the routed resource and timing coordinates invariant. Placement seed ties the physical solution; INIT retargeting does not alter macro topology.

2. **Content-controlled family** (LOGIC / inferred LUTROM): Synthesis expands different coefficient patterns into different LUT/FF inventories, so coordinates **differ** across images even at the same seed. This is the empirical boundary between "storage geometry" and "coefficient content" in the cost model.

3. **Predictive consequence:** A naive **copy** of T16 seed-7 measurements at the same `(P, family)` beats the preregistered ridge model on PR16 holdout rows restricted to T16 calibration widths — because ridge extrapolates cross-image size/content whereas geometry is already determined at implementation time.

4. **Placement variability:** Apparent timing advantages (e.g. T16 INIT-S +36 MHz vs BRAM at P=64 on seed 7) are not stable across implementation seeds; ten-seed evidence is required before claiming robust winner margins (PR #126).

## Suggested paragraph placement

- **Abstract / characterization:** One sentence on geometry invariance vs LOGIC content dependence.
- **Methods:** Cite `explicit_init.py` leaf formulas and `explicit_init_attribution()` instead of subtractive "common compute" proxies.
- **Results:** Table from `table_geometry_invariance.tex`; copy baseline in limitations or predictor audit (post-hoc).
- **Mechanism:** INIT-P vs INIT-S table (`table_init_mechanism.tex`) — same explicit weight leaves, different packing/routing overhead.

## Sources

- `eval/track_c/geometry_invariance.py`
- `paper/track_c/generated/geometry_invariance.json`
- Codex review N5/N8 (`codex_review_2026-12-31b.md`)
