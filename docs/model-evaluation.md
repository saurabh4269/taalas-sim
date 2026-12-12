# Model evaluation and held-out split provenance

**Last updated:** 2026-12-12 (Brief J)

## Dataset

| Field | Value |
| --- | --- |
| Dataset | [`roneneldan/TinyStories`](https://huggingface.co/datasets/roneneldan/TinyStories) |
| Revision (pinned) | `f54c09fd23315a6f9c86f9dc80f725de7d8f9c64` |
| Hardware vocab | 32 characters (`model/checkpoint/vocab.json`) |

## Split policies

### Official held-out (current)

- **Train:** HF `train` split, streamed in order up to the training budget (default 6M folded characters for `make train-real`).
- **Validation / metrics:** HF `validation` split only (`split_mode: official_hf_validation`).
- **Disjointness:** Story-level SHA-256 hashes of normalized text are compared when building the train prefix and validation stream; overlap raises an error (`model/dataset_tinystories.py`).
- **Manifest:** `model/val_windows_manifest.json` — four paired windows for cross-path fidelity (QAT, exported PyTorch, integer reference, Q16.16). Regenerate with `python model/val_windows.py`.

### Legacy training-run validation (not held-out)

The committed primary checkpoint (`model/checkpoint/train_meta.json`) was trained with `load_tinystories` **legacy** behavior: validation was the last 2% tail of the **same** `train` stream prefix, not the official validation split. Metrics in `results/training_curves.json` (`training_run_val_*` in `results/model_accuracy.json`) are **measured software** on that legacy split and must **not** be cited as held-out quality.

The pre-Brief-J paired windows are preserved in `model/val_windows_manifest_legacy.json` for numerical regression only.

## Evidence labels

| Result | Label | Location |
| --- | --- | --- |
| Official validation mass BPC / top-1 (exported, QAT, integer) | `measured_software` | `results/model_accuracy.json` → `official_validation_mass_eval` |
| Paired window BPC incl. Q16 | `measured_software` | `paired_validation_windows` |
| Training-run val CE / BPC | `measured_software_legacy_split_not_held_out` | `training_run_val_*` |
| Verilator / chip logits | `measured` (when CI runs) | `results/logit_bitexact_ci.json` |

## Golden vectors and weight digests

- **Primary** (`fpga/test_vectors/primary_once_upon.json`): binds `fpga/gen/weights.hex` digest per checkpoint ROM.
- **Regression** (`regression_golden.json`): software-only integer/Q16 logits for `checkpoint_regression`; **no** `weights_hex` binding (regression weights are not the shipped Nexys ROM image).
- **S0 corpus** (`fpga/test_vectors/s0_corpus.json`): S0 §11.5 prescribed 32-prompt workload (2,606 processed positions, 83,392 signed logit comparisons per pass); evidence label `measured_software`. Includes sequence scenarios for board-protocol rehearsal. Golden vectors are not `measured_board` operation.

Regenerate: `python fpga/gen_test_vectors.py` (also refreshes `s0_corpus.json`).

Full corpus re-validation: `python eval/test_s0_goldens.py --full`. Immutable checkpoint CI: `.github/workflows/frozen-checkpoint.yml`.

## Commands

```bash
python model/val_windows.py          # refresh held-out manifest
python model/metrics.py             # full mass eval + model_accuracy.json (slow integer pass)
python model/test_held_out_split.py   # disjointness + manifest reproducibility
make test                             # CI uses run_mass_eval=False in logit agreement
```