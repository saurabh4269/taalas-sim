# Extension 1 — Independent coefficient populations (matched_v2)

**Branch:** `cursor/fccm-matched-v2-ext1`  
**Evidence:** derived  
**Last updated:** 2026-12-31 (UTC)

## Preregistration (v3 active)

| Version | File |
|---|---|
| v1 | `ext1_populations_prereg_v1.json` (all exploration) |
| v2 | `ext1_populations_prereg_v2.json` (+ confirmatory on corpus-overfit indep) |
| **v3** | `ext1_populations_prereg.json` (+ TinyStories-matched retrains) |

### Roles (v3)

| Role | Images |
|---|---|
| **Confirmatory holdout** (no EDA until predictions seal) | `train_b3_q`, `indep_ts_seed_202_b0_q` |
| **Exploration** | `train_b0_k`, `train_b0_v`, `train_b1_k`, `indep_ts_seed_101_b0_q`, `indep_ts_seed_303_b0_q`, three `synth_*` |
| **Archived exploration only** | `indep_ckpt_seed_{101,202}_b0_q` (699-char corpus overfit; manifests under `manifests/archive/`) |

## TinyStories-matched independent training

Trainer: `eval/matched_v2/populations/train_tinystories_indep.py` (ternary-only `train_real` regime: 6M train chars, 2500 steps, batch 32, seq 127, lr 3e-3, vocab 32).

**Sequential wall (3 seeds, this cloud VM):** ~2714 s total (~906 s per seed); parallel triple ran ~11 s/step and was **not** used.

Validation (derived): `results/matched_v2/populations/validation/tinystories_training_validation.json`

| Seed | Training-run val BPC | Official HF val exported BPC (seed=42, same protocol as primary) | Wall (s) |
|---:|---:|---:|---:|
| Primary (seed 42) | **1.51** | **1.486** | 381 (historical) |
| 101 | 1.47 | 1.517 | 890 |
| 202 | 1.42 | 1.492 | 904 |
| 303 | 1.48 | 1.476 | 915 |

`b0_q` trit histograms remain ternary-shaped (dominant zeros, balanced ±1); coefficients differ across seeds (distinct `canonical_logical_trits_sha256` per manifest).

## Commands

```bash
bash results/matched_v2/populations/checkpoints/run_tinystories_sequential.sh
python3 eval/matched_v2/populations/validate_tinystories.py
python3 -m eval.matched_v2.populations.generate
python3 eval/matched_v2/populations/test_ext1_populations.py
```