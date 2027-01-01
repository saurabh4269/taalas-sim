# WP10 — Prospective geometry-reuse holdout (agent E)

**Last updated:** 2027-01-01 (UTC)

## Seal hold (WP03 bound closure)

**Predictions finalize is held** per Codex evidence audit [PR #177](https://github.com/saurabh4269/taalas-sim/pull/177) and [codex_audit_receipts_20270101.md](audits/codex_audit_receipts_20270101.md). Pre-WP03 core receipts cannot prove which RTL was synthesized (foreign absolute paths, no `matched_weight_unit.sv` digest in closure). **All 30** T16 reference cells must rerun under the WP03 bound runner with `resolved_sources` (per-file SHA-256, clean tree, tool/chipdb digests, no tag resize, family primitive gate). Receipts landed before that rerun are **provisional** only.

**Intervention (WP09, separate path):** `eval/matched_v2/validate_intervention_receipts.py` / `intervention_validation.py` enforce WP04 loaded-memory digests for `rearranged_synthetic` treatments (must differ from T16 P8 control `word_hex.svh` and match rearranged packed/scheduled hashes). Not part of the T16 core predictions seal; intervention receipts **fail** until fixed (INIT-S rearranged gate vs memory mismatch per **L-169**).

`validate_core_receipts.py` and `build_predictions_seal.py` **require** bound `resolved_sources` **and** a qualified routed outcome (`terminal_status: qualified`, legal route, nonzero routed LUTX, routed fmax, yosys/nextpnr exit 0, `wp02_acceptance_sha: 0a5d430…`) before indexing receipts for finalize. **2027-01-01:** **30/30** bound receipts vendored; draft `seal_held` cleared; frozen predictions `predictions_sha256` **`d998a49fbf13606df6a5b3cb11b5ca65f74e95984674adcd9b5ee6b5cb133995`** (`geometry_reuse_corrected_v1_predictions.json`).

**Scope (not in scope for WP10 predictions):** This holdout tests **implementation-cost transfer** on packed nextpnr resources for WP02-pinned matched_v2 OOC builds. It does **not** assert functional MAC equivalence, **EXT2** FASM patch verification (audit §5: zero feature writes ≠ hardware proof), or Track **C** blind-pool / integrity-gate universals (audit §8).

## Bound reference progress (2027-01-01)

| Family | Bound | Source | Notes |
|--------|------:|--------|--------|
| LOGIC | **6/6** | [PR #170](https://github.com/saurabh4269/taalas-sim/pull/170) `cursor/fccm-matched-v2-wp02-acceptance-logic-4250` @ `50a83c0` | `validate_bound_core_receipt` (**#144** `5d7a012`) **0** issues × **6**; P8 LUTX **1719**, P64 **6197** (same as provisional) |
| INIT-P | **6/6** | [PR #173](https://github.com/saurabh4269/taalas-sim/pull/173) `cursor/fccm-single-slot-shadow-init-p-3fc7` @ `59e8083` | **0** issues × **6**; P8 LUTX **2225**, P64 **6706** (same as provisional) |
| INIT-S | **6/6** | [PR #171](https://github.com/saurabh4269/taalas-sim/pull/171) `cursor/fccm-matched-v2-shadow-init_s-single-slot-3d90` @ `1cae766` | **0** issues × **6**; P8 LUTX **1483**, P64 **5936** (same as provisional) |
| LUTRAM (`dist`) | **6/6** | [PR #167](https://github.com/saurabh4269/taalas-sim/pull/167) `cursor/fccm-matched-v2-shadow-lutram-single-slot-c183` @ `490aefcb` | **0** issues × **6**; P8 LUTX **1363** / FFX **1225**; P64 LUTX **5937** / FFX **8051**; **128** dist RAM (`RAM256X1S`); P64 s13/s29 **new** (no provisional). **Caveat:** runner `assert_clean_tree` ignores dirty `weight_words*.hex` basenames and `.matched_v2_gen/` only — RTL/`emit_ooc` digests in `resolved_sources` still gate WP02 closure. |
| BRAM | **6/6** | [PR #172](https://github.com/saurabh4269/taalas-sim/pull/172) `cursor/fccm-matched-v2-shadow-bram` @ `4bfb0eb` | **0** issues × **6**; P8 LUTX **780** / FFX **1208** / **1.0** RAMB36; P64 **5298** / **7922** / **2.0**; routed fmax sample P8 s7 **216.5** MHz |

**Overall: 30/30.** Machine-readable: [`bound_core_reference_progress.json`](../../results/matched_v2/prospective/bound_core_reference_progress.json). B2Q targets: `fpga/matched_v2/runner/run_prospective_b2q_cell.sh` (bound WP02 runner) → `results/matched_v2/prospective/runs/B2Q/…`. Legacy `run_geometry_reuse_corrected_sweep.sh` is **invalid** (quarantined under `runs/_invalid_b2q_batch_legacy_p_storage_20270101/`).

## Two-series policy

| Series | Architecture | Protocol | Predictions | Target EDA |
|---|---|---|---|---|
| `geometry_reuse_v1` | Historical `t16_clean_v1` / pre–matched_v2 | `preregistered/geometry_reuse_v1_protocol_historical.json` | `preregistered/geometry_reuse_v1_predictions_historical.json` | Halted unless `GEOMETRY_REUSE_HISTORICAL_EDA=1` |
| `geometry_reuse_corrected_v1` | Corrected matched_v2 aligned closure (WP02 **`0a5d430`**) | `results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json` | Draft skeleton `geometry_reuse_corrected_v1_predictions_draft.json`; frozen `geometry_reuse_corrected_v1_predictions.json` after T16 core receipts | Only after predictions seal + orchestrator release |

Numerical predictions from the historical architecture **must not** be transferred to the corrected series.

## Release sequence (binding)

1. **By 1 Jan 06:00 IST** — Commit immutable **protocol** (hypotheses, B2Q eligibility, grid P8/P64 × five families × seeds 7/13/29, baselines, exclusions, corrected-reference rule, analysis script hash). **No numerical predictions** in this commit.
2a. **Before source receipts land** — Commit **predictions draft** (`geometry_reuse_corrected_v1_predictions_draft.json` + `draft_skeleton_sha256`) pinning WP02 acceptance **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`**, B2Q holdout bytes, and **30** keyed rows with expected `results/matched_v2/core/<family>/P<P>/s<seed>/T16/` paths (**no `predicted` triplets**).

2b. **After 30/30 bound T16 reference receipts pass `validate_core_receipts.py`** — Clear `seal_held`, then `make geometry-reuse-corrected-predictions` writes frozen predictions seal (exact packed metrics from WP02-pinned **bound** receipts only; seed-7 fallback for non-LOGIC documented per row).
3. **Only then** — Dispatch corrected B2Q implementation jobs into `results/matched_v2/prospective/runs/`.

### Post-audit amendment (2027-01-01, does not edit sealed protocol)

Codex audit required WP02-format loaded-memory bytes (`@0` readmemh marker + family `store_word_bits` padding) and a non-stub scorer. Amendment: [`geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T051500Z.json`](../../results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T051500Z.json) (`00e93e08…`) supersedes sealed `analysis_script_sha256` with `b7bcbbe…` and discloses one pre-amendment B2Q proof receipt (P8 BRAM, seed 7). Disclosure-only amendment [`geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T073000Z.json`](../../results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T073000Z.json) records parallel **xc7a100t** B2Q replication ([PR #184](https://github.com/saurabh4269/taalas-sim/pull/184), **30** receipts committed ~**2027-01-01 07:30 UTC** before **xc7a200t** scoring): packed LUTX is device-independent (H1-relevant); orchestrator has not viewed area/fmax; **200T** bound sweep remains the sole scored test. Paper must cite amendments. Cohort claims require `target_loaded_memory_gate.py` audit digests on every target gen.

## Holdout image

- Projection: `b2_q` (128×128, N=16 384)
- `logical_trits_sha256`: `076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2`
- Unused in prior `results/` / `sealed/` p_storage outcomes at protocol freeze

## Commands

```bash
# Stage 1 protocol (corrected)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py --write-protocol

# Stage 2a draft (skeleton only; B2Q still unobserved)
make geometry-reuse-corrected-predictions-draft

# Stage 2b freeze (after 30/30 WP02-pinned T16 core receipts)
make geometry-reuse-corrected-predictions

# Stage 3 B2Q target grid (30 corners; bound matched_v2 runner)
make geometry-reuse-corrected-target-sweep

# Scoring (after target receipts)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py
```

## Scoring deadline

Corrected prospective scoring target: **3 Jan 18:00 IST** (per orchestration WP10).

Functional equivalence of families remains a separate qualification track; this holdout tests **implementation-cost transfer** on packed LUTX/FFX/BRAM (nextpnr-timed / post-synth labels on timing fields).