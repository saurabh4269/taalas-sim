# Prospective multi-image v2: prediction reference vs implementation closure

## Frozen primary analysis

- **Predictions** (`prospective_multi_image_v2_predictions.json` at seal **`796ca554`**) copy historical **T16 `t16_clean_v1`** packed triplets (linear row-major emit).
- **Target EDA** runs **matched WP02** acceptance **`0a5d430`** (`run_prospective_v2_cell.sh`).

These are **not the same geometry/emit closure**. All seed-7 baselines can differ between the frozen prediction reference and a matched-WP02 receipt for the same nominal cell.

Example (user-verified): **P8 BRAM** frozen prediction `(780, 1208, 1.0)` vs matched-WP02 routed `(1114, 1156, 1.0)`.

## Policy at 50/50

1. Run **only** the frozen `eval/matched_v2/prospective_v2/score.py` (pin **`5824116d…`**) against sealed predictions — interpret as **H1/H2 under the preregistered T16-copy prediction contract**, not as “WP02 should match exactly.”
2. **Disclose** this reference mismatch in the protocol amendment and score report metadata (`prediction_reference_mismatch_disclosed: true`).
3. Publish **`score_supplementary_wp02_matched_reference.py`** output separately (clearly labelled supplementary; **not** merged into frozen H1/H2 counts).

## Boundary image `MI2_DEG_Z`

Report all-zero degenerate boundary predictions **separately** from the five holdout image cohort rows (see score sidecar `boundary_degenerate_image_id`).

## Loaded memory

Gated cells must have non-empty `loaded_memory_parts` archives for BRAM/LUTRAM; INIT-P/S and LOGIC bind **emitted literal SV / hex / readmemh** files at publish time (`fingerprint_loaded_memory` + archive push). Reconcile with `reconcile_gated_memory_archives.py` before scoring.