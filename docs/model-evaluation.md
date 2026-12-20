# Model evaluation and held-out split provenance

**Last updated:** 2026-12-13 (Brief J2 / S0 E15)

## Dataset

| Field | Value |
| --- | --- |
| Dataset | [`roneneldan/TinyStories`](https://huggingface.co/datasets/roneneldan/TinyStories) |
| Revision (pinned) | `f54c09fd23315a6f9c86f9dc80f725de7d8f9c64` |
| Hardware vocab | 32 characters (`model/checkpoint/vocab.json`) |

## Split policies

### Official held-out (Brief J — PR #38)

- **Train:** HF `train` split, streamed in order up to the training budget (default 6M folded characters for `make train-real`).
- **Validation / metrics:** HF `validation` split only (`split_mode: official_hf_validation`).
- **Disjointness:** Story-level SHA-256 hashes of normalized text are compared when building the train prefix and validation stream; overlap raises an error (`model/dataset_tinystories.py`).
- **Manifest:** `model/val_windows_manifest.json` — four paired windows for cross-path fidelity (QAT, exported PyTorch, integer reference, Q16.16). Regenerate with `python model/val_windows.py`.
- **Mass eval:** `results/model_accuracy.json` → `official_validation_mass_eval` — **measured software**, uniform random windows on the validation stream (101,600 next-character predictions at `seq_len=127`).

### S0 registered story evaluation (Brief J2 — E15)

- **Manifest:** `model/s0_eval_manifest.json` — frozen before metrics (`manifest_sha256`, `manifest_frozen_at_utc`).
- **Selection:** evaluation seed **701**; one non-crossing **128-token** window per eligible validation story (127 scored next-character predictions each); **800** stories → **101,600** predictions.
- **Training prefix:** first **6,000,000** folded characters from HF `train` (primary checkpoint budget).
- **Checks:** story hash disjointness, 128-gram train-window fingerprint overlap, folded five-gram Jaccard near-duplicate screen (≥0.8 on first 512 chars; deterministic candidate cap 48 train stories per validation row).
- **Metrics:** `results/model_accuracy_s0.json` — **measured software** on the frozen manifest. Integer and exported paths cover all windows; Q16.16 is evaluated on a strided subset (32/800) plus the four-window paired report in `model_accuracy.json`.
- **Regenerate:** `python model/s0_story_manifest.py` then `python model/s0_evaluation.py` (tens of minutes on CPU for the full eval pass).

### Legacy training-run validation (not held-out)

The committed primary checkpoint (`model/checkpoint/train_meta.json`) used a tail of the **train** stream for validation CE. Those metrics remain in `results/model_accuracy.json` as `training_run_val_*` and must **not** be cited as held-out quality.

## Numerical paths

| Path | Label | Notes |
| --- | --- | --- |
| Frozen export (`ExportedTernaryLM`) | `measured_software` | Shipped safetensors; no reload re-quantization |
| Integer reference (`TinyModel`) | `measured_software` | Teacher-forced `forward_parallel` |
| Re-quantized reload (`load_ternary_lm_latent`) | `measured_software` | `requantized_export`; not live QAT |
| Q16.16 twin (`FixedModel`) | `measured_software` | Logits divided by 65536 for CE/logit error; full paired windows in PR #38 mass file |
| Live QAT / full-precision checkpoints | `unverified` | Not stored for the primary hardware checkpoint |
| Verilator / UART logits | `simulated` | CI: `results/logit_bitexact_ci.json` |

## Evidence labels

| Result | Label | Location |
| --- | --- | --- |
| Official validation mass BPC / top-1 | `measured_software` | `results/model_accuracy.json` → `official_validation_mass_eval` |
| S0 story manifest metrics | `measured_software` | `results/model_accuracy_s0.json` → `aggregate` |
| Paired window BPC incl. Q16 | `measured_software` | `paired_validation_windows` |
| Training-run val CE / BPC | `measured_software_legacy_split_not_held_out` | `training_run_val_*` |
| E24 dimension/seed training matrix | `projected` | `model_accuracy_s0.json` → `e24_prospective_training_configurations` |

## Golden vectors and weight digests

- **Primary** (`fpga/test_vectors/primary_once_upon.json`): binds `fpga/gen/weights.hex` digest per checkpoint ROM.
- **Regression** (`regression_golden.json`): software-only integer/Q16 logits for `checkpoint_regression`; **no** `weights_hex` binding (regression weights are not the shipped Nexys ROM image).
- **S0 corpus** (`fpga/test_vectors/s0_corpus.json`): S0 §11.5 prescribed 32-prompt workload (2,606 processed positions, 83,392 signed logit comparisons per pass); evidence label `measured_software`. Includes sequence scenarios for board-protocol rehearsal. Golden vectors are not `measured_board` operation.

Regenerate: `python fpga/gen_test_vectors.py` (also refreshes `s0_corpus.json`).

Full corpus re-validation: `python eval/test_s0_goldens.py --full`. Immutable checkpoint CI: `.github/workflows/frozen-checkpoint.yml`.

## Commands

```bash
python model/val_windows.py              # refresh four-window held-out manifest
python model/metrics.py                 # PR #38 mass eval + model_accuracy.json
python model/s0_story_manifest.py       # S0 E15 frozen story manifest
python model/s0_evaluation.py           # S0 metrics → model_accuracy_s0.json
python model/test_held_out_split.py
python model/test_s0_evaluation.py
make test
```