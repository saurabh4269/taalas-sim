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

1. `results/matched_v2/populations/preregistration/ext1_populations_prereg.json` — roles and mechanisms **without** per-image digests.  
2. Sidecar `ext1_populations_prereg.json.sha256` — generator refuses to run if JSON changes without updating the sidecar.  
3. Manifests under `results/matched_v2/populations/manifests/` — produced only after step 1–2 are frozen.

## Exploration vs held out

| Role | Images | Notes |
|---|---|---|
| **Prospective holdout (do not materialize)** | `b2_q` (B2Q) | WP10 / `geometry_reuse_corrected_v1` on PR #144 branch `cursor/geometry-reuse-v1-d574`. |
| **Reference used (not Ext1)** | `b0_q` (T16), `b1_q` (PR16) | Core / WP01 anchors. |
| **WP04 intervention (not Ext1)** | Histogram-preserving lane sort on T16 P8 | PR #145 `cursor/fccm-matched-v2-wp04`; block-local 64×word mechanism — Ext1 uses different constructs. |
| **Exploration (nine manifests)** | See index below | Eligible for corrected-matrix expansion once WP02+ matrix accepts additional `image_id`s. |

## Published populations (index)

Regenerate: `python3 -m eval.matched_v2.populations.generate`  
Tests: `python3 eval/matched_v2/populations/test_ext1_populations.py`

| `image_id` | Source | Mechanism axis |
|---|---|---|
| `train_b0_k` | Primary checkpoint | Alternate trained projection |
| `train_b0_v` | Primary checkpoint | Alternate trained projection |
| `train_b1_k` | Primary checkpoint | Layer-1 K (not used `b1_q`) |
| `train_b3_q` | Primary checkpoint | Deep-layer Q |
| `indep_ckpt_seed_101_b0_q` | `model/train.py` seed 101 | Independent training |
| `indep_ckpt_seed_202_b0_q` | `model/train.py` seed 202 | Independent training |
| `synth_global_hist_shuffle_b0q` | Constructed | Global histogram match, destroy arrangement (≠ WP04) |
| `synth_block_repeat_b0q` | Constructed | OP segment motif repeat (INIT collapse) |
| `synth_zero_dominant_b0q` | Constructed | ~75% zeros, balanced ±1 among nonzeros |

Each manifest lists per `P ∈ {8,16,32,64}`:

- `canonical_logical_trits_sha256` (row-major `W[i,j]` bytes)  
- `scheduled_op_codes_sha256` (OP issue-order bytes)  
- `packed_words_op_payload_sha256` (WP01 hex-line packed words)  
- Trit histogram on the OP stream and `distinct_init_{p,s}_payloads` vs nominal leaf counts.

## Independent training

Checkpoints live under `results/matched_v2/populations/checkpoints/seed_{101,202}/` (~55 s wall per 400-step CPU run; export parity step may warn without `ankhdjet` — `model.safetensors` is written before parity).

## Coordination with WP04

WP04 applies **per-lane sorting inside each 64-word block** on the T16 P8 OP stream (histogram preserved per block-lane). Ext1 synthetic images use **global** shuffle, **block motif repetition**, and **sparsity resampling** instead — no duplicate of the WP04 transform.

## Handoff

Matrix orchestration (WP07) can register these `image_id`s once WP02 corrected RTL closure accepts additional coefficient streams. Holdout `b2_q` remains E-only until WP10 scoring completes.