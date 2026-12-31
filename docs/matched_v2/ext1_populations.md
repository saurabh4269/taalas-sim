# Extension 1 — Independent coefficient populations (matched_v2)

**Package:** Ext1 populations  
**Base commit:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`  
**Branch:** `cursor/fccm-matched-v2-ext1`  
**Evidence:** derived (checkpoint decode and deterministic transforms)  
**Last updated:** 2026-12-31 (UTC)

## Purpose

Preregister and publish additional 128×128 (N=16 384) coefficient images for the corrected matched matrix, holding geometry and S0 output-parallel OP access fixed (`word = g·128 + i`, lane `k` → `W[i, g·P+k]`), with WP01 digest naming.

Supports Codex orchestration **Extension 1 — Independent coefficient populations** (section 9 of the 31 Dec plan).

## Preregistration ordering

| Artifact | Role |
|---|---|
| `ext1_populations_prereg_v1.json` (+ sha256) | Archived v1 (all nine exploration). |
| `ext1_populations_prereg.json` (+ sha256) | **Active v2** — exploration vs confirmatory holdout. |
| `manifests/*.json` | Digests and stats (may follow v2 once prereg sha is frozen). |

Generator refuses to run if active prereg changes without updating its sha256 sidecar.

## Roles (v2)

| Role | Count | `image_id`s |
|---|---:|---|
| **Confirmatory holdout** | 2 | `train_b3_q`, `indep_ckpt_seed_202_b0_q` — **no EDA** until Ext1 predictions seal + orchestrator release |
| **Exploration** | 7 | `train_b0_k`, `train_b0_v`, `train_b1_k`, `indep_ckpt_seed_101_b0_q`, `synth_*` (three) |

**Selection rationale (prespecified, mechanism coverage):** `train_b3_q` is the only deep-layer trained projection in Ext1; `indep_ckpt_seed_202_b0_q` is the second independent-training replicate while seed **101** stays exploration. Not chosen from any EDA outcome.

**Other held-out (not Ext1 manifests):** `b2_q` (WP10 / PR #144), core `b0_q`/`b1_q`, WP04 lane-sort intervention.

## Published populations

```bash
python3 -m eval.matched_v2.populations.generate
python3 eval/matched_v2/populations/test_ext1_populations.py
python3 eval/matched_v2/populations/validate_independent.py
```

Index: `results/matched_v2/populations/population_index.json` (includes per-image `role`).

## Independent training validation (derived)

Report: `results/matched_v2/populations/validation/independent_training_validation.json`

Compares primary `model/checkpoint` vs Ext1 `seed_{101,202}`:

- Training metadata (steps, corpus size, recorded training loss).  
- **Derived** cross-entropy / BPC on shared `model/corpus.txt` (fair paired eval; primary was trained on TinyStories — numbers are not directly comparable to `train_meta.final_loss`).  
- `b0_q` row-major trit histograms (codes 0/1/2).

Checkpoints: `results/matched_v2/populations/checkpoints/seed_{101,202}/` (~51 s wall per CPU run at early-stop).

## Coordination with WP04

WP04: per-lane sort within 64-word blocks (T16 P8). Ext1 synthetics: global shuffle, block motif repeat, zero-dominant resample.

## Handoff

Exploration images may enter corrected-matrix pilots when WP07 accepts them. Confirmatory pair stays EDA-gated until predictions seal exists. WP10 `b2_q` remains separate.