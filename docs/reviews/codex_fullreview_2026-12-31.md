# FCCM 2027 referee report

**Score: 2/5 — Reject**

**Estimated acceptance probability: 10% on current `main`, 20% with PR #115 as presently written, 35–45% after substantial revision.**

**Reviewer confidence: 4/5.** Acceptance probabilities are subjective judgments.

| Criterion | Score |
|---|---:|
| Relevance to FCCM | 5/5 |
| Experimental effort | 4.5/5 |
| Novelty | 2.5/5 |
| Technical soundness | 2.5/5 |
| Reproducibility | 3/5 |
| Presentation on `main` | 1.5/5 |
| Presentation in PR #115 | 3/5 |

The repository contains a potentially publishable characterization study. Its strongest results concern the relationship between memory geometry and coefficient content, the physical overhead of explicit LUT initialization, and the instability of apparent timing advantages across placement seeds.

The paper still gives disproportionate prominence to a predictor that loses to a trivial baseline, understates inconsistencies in its experimental populations, and leaves some of its most interesting results outside the manuscript. There are also two serious submission-compliance problems.

### Scope of this audit

I reviewed `main` at **`e0d3450`**, including PR #128, and separately inspected the locally available PR #115 branch at **`e88aa37`**, which incorporates that main revision.

I independently recalculated the ridge fits, holdout errors, prospective scores, tournament scenarios, paired statistics, receipt populations and geometry comparisons. I checked the sealed receipt and preregistered file digests. I also inspected the manuscript generators, anonymous-export scripts, CI configuration and earlier referee report.

The environment prevented a writable clean-copy build, and `pdflatex` was unavailable. I therefore cannot certify the rendered PDF, page count or actual exported tarball. Live GitHub access was unavailable. The build and export defects below are established from source inspection. No repository files were modified.

---

# Findings ordered by severity

## 1. Critical — The anonymous export directly discloses the author's identity

**Files:** `tools/anon_mirror_manifest.txt`, `tools/scrub_anon_mirror.py`, `tools/scrub_anon_content.py`, `tools/scan_anon_leaks.py`

This is a submission blocker.

The export explicitly includes the scrubber and scanner source files. Those files contain the author's name, GitHub identifier, institution and alternative identifiers as literal strings.

The scrubber deliberately excludes these files from substitution. The scanner deliberately excludes them from scanning.

Consequently, the exported artifact can pass its own anonymity check while providing a reviewer with the author's identity.

There are additional problems:

- `tools/anon_hash_pinned_paths.py` excludes entire `sealed/`, `preregistered/` and `anon_snapshots/` trees from the leak scan.
- The export contains host-specific paths in preserved receipts.
- Binary PDFs and build products can be copied recursively from the working directory.
- The exporter defaults to a directory name containing the repository name.

**Exact fix:** Keep identity-aware tooling exclusively in the private repository. Ship a separate identity-neutral verification tool. Scan the complete final archive from outside the archive, including filenames, PDF metadata, extracted PDF text and hash-pinned content. Separate the requirement to preserve bytes from the requirement to inspect them.

Add an integration test that extracts the submitted tarball and searches every included file for the private identity dictionary.

**Do not distribute the current export.**

## 2. Critical — PR #115 has a demonstrable clean-build defect

**Files:** PR #115 `paper/track_c/main.tex:315`, `paper/track_c/Makefile:17–24`, `eval/track_c/evaluation_membership.py`, `eval/track_c/pipeline.py`

The PR introduces:

```tex
\input{generated/table_evaluation_membership.tex}
```

There is no committed file at that path and no generator for it in the PR snapshot.

The membership implementation writes JSON only. Searching the entire PR tree finds that TeX filename solely in the manuscript.

Further, the anonymous Makefile prefixes every LaTeX and BibTeX invocation with `-`, suppressing failures, and then checks only whether a PDF exists. A partially generated or stale PDF can therefore satisfy this check.

I also found two unresolved bibliography keys:

- `yosysnextpnr_fccm2019`
- `symbiflow_micro2020`

And an unresolved section reference, `sec:geometry-posthoc`.

**Exact fix:**

1. Implement `evaluation_membership_tex()` and invoke it from the pipeline.
2. Generate the membership table from the same manifest used for scoring.
3. Add the missing bibliography entries and section label.
4. Remove ignored LaTeX and BibTeX errors.
5. Build from an empty generated directory with `-halt-on-error`.
6. Fail CI on missing inputs, undefined references, unresolved citations and multiply defined labels.

The current PR must pass a fresh-checkout build before merge.

## 3. Critical — AI disclosure in the anonymous submission violates the stated FCCM policy

**Files:** `paper/track_c/main.tex`, PR #115 `paper/track_c/main.tex:532–542`

Current `main` discusses AI assistance in Threats to Validity and withholds the acknowledgment in anonymous mode. PR #115 removes the anonymous acknowledgment entirely.

The [FCCM 2027 Call for Papers](https://www.wp.fccm.org/call-for-papers-2027/) explicitly requires disclosure of generated article content in the acknowledgments section and identifies inadequate disclosure as a potential desk-rejection reason.

**Exact fix:** Include an anonymous acknowledgment in both builds describing the actual AI contribution to RTL, experiment scripts, analysis and manuscript drafting. Identify the tools and affected material accurately, following IEEE requirements. Remove the owner-confirmation placeholder before submission.

The official long-paper limit is **eight pages excluding references**. PR #115's seven-body-page and eight-total-page limits are self-imposed. Use the available space for scientific results.

## 4. Critical — The prospective experiment's main result is effectively absent from the paper

**Files:** `paper/track_c/main.tex`, PR #115 `paper/track_c/main.tex:494–497`, `paper/track_c/generated/prospective_v1_score.json`, `eval/score_prospective_v1.py`, `docs/decisions.md` ADR-117/118

The prospective experiment is arguably the strongest validation improvement since the previous review. Current `main` omits it. PR #115 allocates approximately one sentence to the primary sample count.

I reproduced the following results directly from the sealed receipts and frozen predictions.

| PR16 prospective result | Original primary | Corrected-gate sensitivity |
|---|---:|---:|
| Available receipts | 88 | 88 |
| Scored observations | 45 | 75 |
| Excluded INIT observations | 30 | 0 |
| Excluded FREE observations | 13 | 13 |
| LUTX MAE | 434.65 | 451.69 |
| Nextpnr fmax MAE | 23.46 MHz | 25.14 MHz |
| Winner agreement | 15/15 | 15/15 |
| Mean bounded loss | 0 | 0 |

The original 45 observations consist exclusively of BRAM, LUTRAM and LOGIC. All 30 INIT observations were excluded because the receipt writer used the incorrect macro size for its expected leaf count.

This matters because the historical T16 and T32 evaluations admitted comparable INIT observations despite their failed stored gate flags.

**Exact fix:** Give PR16 a dedicated results subsection and include the table above, with confidence intervals, exclusion counts, the receipt-writer defect and the explicitly post-hoc correction.

Preserve the original 45-row endpoint. Present the corrected 75-row endpoint alongside it.

Also disclose that the 88 receipts comprise all 75 planned weight-bearing observations and 13 diagnostic FREE observations. The missing FREE observations are P64 seeds 7 and 29.

## 5. Critical — The new all-seed T16 result is already stale

**Files:** PR #115 `paper/track_c/main.tex:208–210`, `eval/track_c/analysis.py:289–312`, `eval/track_c/evaluation_membership.py:210–216`, `results/datapath_reeval_v1.json`, `paper/track_c/generated/t16_blind_score_sensitivity_initfix.json`

PR #115 reports the all-seed T16 secondary diagnostic using 43 observations.

The P64 paired replication added another 18 qualifying observations. The current loader returns **61**.

My independent recomputation gives:

| T2-only model evaluated on T16 | Rows | LUTX MAE | fmax MAE |
|---|---:|---:|---:|
| Primary seed-7 evaluation | 25 | 1,315.91 | 39.42 MHz |
| Historical secondary evaluation | 43 | 974.88 | 32.11 MHz |
| Current all-seed loader | 61 | 872.57 | 26.18 MHz |

The current 61-row workload-clustered fmax interval is approximately **[18.44, 33.69] MHz**, using the existing bootstrap convention.

The datapath correction sidecar has also drifted:

| Census | Receipts | Corrected flags |
|---|---:|---:|
| Committed sidecar | 424 | 70 |
| Current receipt census | 442 | 79 |

The extra observations are concentrated in selected families and widths. The apparent improvement in pooled accuracy reflects changed sampling weights.

**Exact fix:** Freeze explicit historical membership if retaining the 43-row result. Otherwise regenerate the 61-row diagnostic, correction sidecar and confidence intervals together. Keep the 25-row seed-7 evaluation as the primary transfer result.

Add a balanced, equal-weight-per-family-and-width secondary statistic to avoid rewarding opportunistic replication.

## 6. Critical — The tournament narrative does not describe the implemented scoring population

**Files:** `eval/track_c/tournament.py:361–421,1022–1250`, `eval/track_c/pipeline.py`, `eval/track_c/tournament_accounting.py`, `docs/decisions.md` ADR-119/120, `paper/track_c/main.tex:403–427`

The accounting now correctly loads 130 receipts. However, the main tournament explicitly selects implementation seed 7.

The actual denominators are:

| Population | Count |
|---|---:|
| Results-directory receipts loaded | 70 |
| T32 receipts loaded | 60 |
| Total receipts loaded | 130 |
| Seed-7 family observations used | 55 |
| Primary fit-disjoint family observations used | 40 |
| Retrospective workload groups | 12 |
| Primary workload groups | 9 |

Current `main` claims matched-seed scoring at seeds 7/13/29. PR #115 says the scorer evaluates 130 receipts without explaining the seed-7 reduction.

The matched-seed sensitivity aggregates the minimum available fmax. Of 55 family groups, 34 have three seeds and 21 have one. This produces an asymmetric conservatism penalty.

**Exact fix:** Generate separate `loaded_receipt_count`, `used_receipt_count`, `workload_count` and `feasible_oracle_count` fields for every policy population. State seed 7 explicitly in the primary tournament caption.

For a matched-seed comparison, restrict every family within a workload to the intersection of available seeds, or provide separate complete-grid analyses.

Remove `independent_workload_count` from the pipeline manifest. It currently copies the retrospective group count of 12, contradicting the tournament's primary count of nine.

## 7. Major — The actual tournament result is less favorable than the manuscript suggests

**Files:** `eval/track_c/tournament.py`, `paper/track_c/main.tex`, `docs/decisions.md` ADR-120

I reran the scenario scoring functions. The primary seed-7 results are:

| Target | BRAM preconsumed | Evaluable groups | Mapper vs BRAM W/T/L | Mapper median loss |
|---|---:|---:|---:|---:|
| 100 MHz | 0% | 9 | 0/9/0 | 0 |
| 100 MHz | 25% | 9 | 9/0/0 | 0 |
| 100 MHz | 50% | 9 | 9/0/0 | 0 |
| 200 MHz | 0% | 6 | 0/6/0 | 0 |
| 200 MHz | 25% | 6 | 1/0/5 | 1 |
| 200 MHz | 50% | 6 | 1/0/5 | 1 |
| 225 MHz | 0% | 2 | 0/2/0 | 0 |
| 225 MHz | 25% | 2 | 1/0/1 | 0.5 |
| 225 MHz | 50% | 2 | 1/0/1 | 0.5 |

At 100 MHz with BRAM preconsumption, the mapper ties fixed LUTRAM and INIT-S on all nine groups. At 200 MHz with reservation, its median bounded loss is the worst possible value.

ADR-120's **1/0/4** result corresponds to the matched-seed calculation I reproduced, whereas the primary calculation yields **1/0/5**.

**Exact fix:** Put the primary results in the paper. Explicitly describe the 200 MHz failure, the baseline-policy ties and the insufficient 225 MHz sample size. Label the nine scenarios as correlated policy sensitivities.

The statement that the mapper fails to demonstrate superiority over the strongest heuristic is supported. A general claim that BRAM is always the best policy is unsupported.

## 8. Major — The reservation objective creates artificial ties, and the model predicts impossible resources

**Files:** `eval/track_c/tournament.py:112–129,490–493,574–605,686–701`, `paper/track_c/preregistered/tournament_predictions_t32_sealed.json`

The reservation objective adds 25% or 50% to the BRAM device fraction. These storage macros are small enough that the reservation dominates the maximum for every zero-BRAM implementation.

All such implementations can consequently obtain the identical objective value, regardless of substantial differences in LUT utilization or timing.

I also found **26 negative predicted BRAM-equivalent values among the 60 tournament predictions**. The first T32 prediction already contains a negative count.

Clipping changes the primary 225 MHz reserved comparison against BRAM from **1/0/1 to 0/0/2**.

The implemented tournament tie-break uses `FAMILY_ORDER`, whereas the manuscript describes lower BRAM followed by lower LUTX.

**Exact fix:**

- Preserve the historical frozen comparison.
- Report the nonnegative-clamped sensitivity.
- Implement a physically constrained predictor for future versions.
- Publish separate reservation experiments using remaining capacity, for example \(B/[365(1-r)]\).
- Report tie counts and the actual tie-breaking rule.
- Separate resource feasibility from predicted clock feasibility.

The objective's degeneracy is a substantive explanation for the mapper outcome and belongs in the paper.

## 9. Major — The size-descriptor sensitivity implementation is mathematically broken

**File:** `eval/track_c/size_descriptor_sensitivity.py:64–77`

The prediction routine standardizes each individual test observation against itself.

```python
xz_row, _, _ = _standardize(x)
```

A single-row feature matrix has its own value as its mean. Every standardized feature becomes zero, so every test observation receives the training intercept.

I reproduced identical T32 errors for raw \(N\) and \(\log_2 N\) under the broken implementation.

After using the training normalization parameters in an independent calculation, the distinction reappears.

| Descriptor | T32 timing-met LUTX MAE | fmax MAE |
|---|---:|---:|
| \(\log_2 N\) | 1,304.64 | 28.85 MHz |
| Raw \(N\) | 1,119.65 | 27.17 MHz |

These are post-hoc model sensitivities.

**Exact fix:**

```python
xz_row = (x - mu) / sigma
```

Prefer reusing `TrackCPredictiveModel.predict()` directly. Add a regression test comparing sensitivity predictions against the production predictor when their feature sets coincide.

Also replace the unrestricted T2 and T32 test loaders with the declared scored memberships.

## 10. Major — The claimed physical attribution is insufficiently supported

**Files:** `eval/track_c/attribution.py:99–136,267–359`, `eval/track_c/mechanism.py:523–558`, `paper/track_c/sections/mechanism.tex`

The decomposition assumes that subtracting a synthesis LUT inventory from packed logical LUT counts yields a common MAC/control cost.

This mixes two different accounting stages and can attribute ordinary compute and selector LUTs to storage. BRAM implementations themselves contain hundreds of LUTs in the shared datapath.

The newer `explicit_init_attribution()` is substantially more defensible, but the older subtraction remains active in the pipeline.

The strongest mechanism evidence is already available:

| T16, P8, seed 7 | INIT-P | INIT-S |
|---|---:|---:|
| Explicit weight leaves | 512 | 512 |
| Packed LUTX | 4,062 | 2,575 |
| Occupied LUT positions | 2,918 | 2,448 |
| Critical-path routing share | 83.15% | 66.50% |
| Nextpnr-timed fmax | 140.41 MHz | 166.53 MHz |

Source: `paper/track_c/generated/table_init_mechanism.tex`.

Equal weight-leaf counts produce markedly different packed costs. This is interesting FPGA design evidence.

**Exact fix:** Put this table in the manuscript. Explain word depth, bit-plane representation, selector structure and physical packing. Label residual cost as an inferred proxy unless a hierarchy-preserving census or matched compute-only implementation directly measures it.

Remove unsupported claims that the common MAC accounts for a particular fraction of routed resources.

## 11. Major — Several generated figures use the wrong populations

**Files:** `eval/track_c/matrix.py:10–11`, `eval/track_c/figures.py:58–87,226–258,778–825`, `eval/track_c/pipeline.py:175–244`, `eval/track_c/seed_variance.py:26–47`

Three separate defects remain.

**Wrong width grid.** `TRACK_C_WIDTHS` remains `(1,8,32,64,128)`. The study reports `(4,8,16,32,64)`. The legacy LUT plot additionally picks the first matching calibration receipt without conditioning on image or implementation seed.

**Wrong winner-margin cohort.** The pipeline calculates margins using PILOT7 receipts and requests a T2 margin figure. The generated table identifies PILOT7. The plot's T2 filter consequently reaches its pending-data branch. The manuscript attributes it to T2.

**Wrong replication counts.** The T2 variance generator includes all available seeds, although its caption specifies 7/13/29. The discrepancy changes the reported mean:

| T2 BRAM | Three-seed mean | Current generator mean |
|---|---:|---:|
| P16 | 206.21 MHz | 203.33 MHz |
| P32 | 168.48 MHz | 170.83 MHz |

**Exact fix:** Make the frozen evaluation manifest the sole source of figure membership. Assert image, width set, seed set and row count in every figure generator. Fail the publication pipeline if a figure uses fixture data, has no rows or contains incomplete series.

The T2 seed-7 BRAM winner margins themselves check out at approximately **0.063–0.129 percentage points**.

## 12. Major — The geometry result should anchor the paper

**Files:** `eval/track_c/geometry_invariance.py`, `paper/track_c/generated/geometry_invariance.json`, `paper/track_c/generated/table_copy_baseline.tex`, `docs/decisions.md` ADR-121

I independently verified the matched T16/PR16 results.

- Non-LOGIC matched observations: **28/28 identical** across the reported resource and timing coordinates.
- LOGIC matched observations: **0/5 identical**.
- The corresponding documents still claim 24/24.

The P64 replication accounts for the additional four matched observations.

The post-hoc baseline is particularly damaging to the learned predictor:

| PR16 population | Ridge LUTX MAE | Copy LUTX MAE | Ridge fmax MAE | Copy fmax MAE |
|---|---:|---:|---:|---:|
| Calibration widths, 27 rows | 503.46 | 19.11 | 22.06 | 10.20 |
| All primary rows, 45 | 434.65 | 17.73 | 23.46 | 10.01 |
| INIT-inclusive, 75 | 451.69 | 10.64 | 25.14 | 8.68 |

I additionally found that PILOT7 and T2 share identical packed LUTX, FFX, occupied-position, fmax and routing-share values for **44/44** corresponding non-LOGIC observations at the available common 7/13/29 seeds. All eleven corresponding LOGIC observations differ on that coordinate tuple.

That additional comparison is a reviewer-derived post-hoc result and should be independently integrated into the generator.

**Exact fix:** Lead the paper with the geometry/content distinction. Explain that copying a previously implemented geometry can substantially outperform ridge estimation on another coefficient image of the same shape.

Explicitly bound the conclusion to the tested images and flow. Equality of reported coordinates does not prove identical routed netlists.

Also fix `_coords_match()`, which currently accepts some floating-point differences below 0.5 as exact matches. The actual committed non-LOGIC values I checked were equal.

## 13. Major — The prospective statistics exaggerate the amount of independent evidence

**Files:** `eval/bootstrap_track_c.py`, `eval/score_prospective_v1.py:503–655`, `paper/track_c/generated/prospective_v1_score.json`

The 45 primary rows represent three families, five widths and three implementation seeds on **one new coefficient image**.

The bootstrap correctly improves upon the earlier IID-row procedure by resampling workload clusters. Nevertheless, width and implementation seed are crossed factors, and many resource observations are invariant to seed.

The actual uncertainty depends considerably on the resampling unit.

| PR16 primary MAE | Workload-clustered 95% interval | Width-clustered sensitivity |
|---|---:|---:|
| LUTX | 360.15–516.42 | 313.43–587.47 |
| fmax | 18.57–28.41 MHz | 15.77–31.24 MHz |

The current checked-in prospective Markdown omits the newer width-cluster result.

The **15/15 winner agreement** also has limited evidentiary value. The mapper chooses BRAM in every case, and fixed BRAM achieves the same result. A bootstrap of fifteen zero losses necessarily gives `[0,0]`, providing little information about unseen workloads.

**Exact fix:** Report the intervals as conditional descriptive uncertainty. Include both clustering conventions, the fixed-BRAM comparator and the number of distinct coefficient images. Avoid claiming statistically established generalization from this experiment.

## 14. Major — The null replications need stronger statistical treatment

**Files:** `eval/track_c/t16_p64_paired_replication.py:72–120,150–203`, `eval/track_c/wilcoxon_exact.py`, `results/*paired*.json`, `docs/status.md`

I independently reconstructed all three paired comparisons.

| Comparison | Median paired Δ | Wins | Exact two-sided Wilcoxon p |
|---|---:|---:|---:|
| PILOT7 P8 LUTRAM − BRAM | +6.885 MHz | 7/10 | 0.083984 |
| T16 P16 BRAM − LUTRAM | +31.22 MHz | 10/10 | 0.001953 |
| T16 P64 INIT-S − BRAM | +2.555 MHz | 5/10 | 1.000000 |

The P64 generator still uses a normal approximation and reports approximately 0.959. ADR-119 claims exact small-sample testing.

The T16 P64 experiment was motivated by an observed seed-7 advantage of 36.08 MHz. Removing that discovery seed leaves nine additional pairs with a **−3.32 MHz median**, INIT-S winning four of nine and exact \(p=0.652344\).

The full-sample bootstrap interval of **[−17.76, +16.34] MHz** allows practically meaningful differences in either direction.

**Exact fix:**

- Use the shared exact test for every ten-seed comparison.
- Report the discovery-excluded sensitivity.
- State the selection procedure and exploratory multiplicity.
- Distinguish failure to reproduce an advantage from evidence of equivalence.
- Derive the P64 seed-7 reference from receipts. It is presently hardcoded.
- Correct the tied-rank implementation in `wilcoxon_exact.py`, which discards duplicate absolute differences before assigning ranks.

The T16 P16 result is persuasive within this implementation setting. The other two experiments remain inconclusive about population-level timing superiority.

## 15. Major — The prospective seal is credible, but the paper needs a precise chronology

**Files:** `paper/track_c/preregistered/prospective_v1/`, `sealed/prospective_v1/`, `eval/score_prospective_v1.py`, `docs/decisions.md`

I verified the stored preregistration file digests and sealed receipt digests without finding mismatches.

The chronology supports prospective prediction:

- The phase-1 prediction bundle existed at `d62bc3f` on December 30 at 15:09 UTC.
- The same bundle is present at `3d6c1c3`.
- The earliest PR16 receipt timestamp is 16:48 UTC.
- The phase-2 scorer was subsequently committed at 17:53 UTC.

The prediction file predates the recorded measurements. The complete scoring implementation does not.

T32 has a different chronology. Its committed prediction artifact followed the measured receipts. Replay establishes a deterministic model fitted without T32 training rows.

**Exact fix:** Include the following protocol classification in the paper.

| Evaluation | Defensible classification |
|---|---|
| T2 width holdout | Retrospective, fit-disjoint |
| T16 25-row T2-only fold | Retrospective cross-image transfer |
| T16 production calibration widths | In training |
| T32 | Retrospective, replay-verified frozen prediction |
| PR16 | Prospectively frozen content predictions |
| PR16 corrected-gate score | Post-hoc sensitivity |
| Banked T32 LOGIC | Post-hoc implementation experiment |

Remove blanket references to a preregistered experiment across all cohorts.

## 16. Major — T32's 90 attempts are incorrectly described as 90 timed implementations

**Files:** `paper/track_c/main.tex:75–85`, `sealed/t32_clean_v1/`, `eval/track_c/t32_holdout.py`, `results/t32_logic_banked_v{1,2}_cohort_report.json`

The actual flow is:

| Stage | Count |
|---|---:|
| Attempted corners | 90 |
| LOGIC pruned before routing | 15 |
| Completed routes | 75 |
| Routes meeting target | 74 |
| Diagnostic FREE routes | 15 |
| Primary prediction-error observations | 59 |

The timing miss is INIT-P, P64, seed 29, **95.81 MHz**.

I reproduced the 59-row pooled MAEs of **1,304.64 LUTX and 28.845 MHz**. Including the legal timing miss gives 60-row MAEs of **1,340.09 LUTX and 28.414 MHz**.

The conclusion that T32 LOGIC remains infeasible is outdated. Banked v1 routed 6/15 and banked v2 routed all nine remaining tested high-width cases without RAMB36 inference.

**Exact fix:** Replace “90/90 nextpnr-timed receipts” with the stage accounting above. Report the legal-miss sensitivity. Describe monolithic LOGIC failure and banked recovery separately. Preserve the original sealed exclusions.

PR #115's 127.47 MHz banked example is valid for P8 seed 7. It should specify the seed and implementation version.

## 17. Major — Functional equivalence is overstated by the evidence generator

**Files:** `eval/functional_equivalence_coverage.py:12–51,85–96`, `eval/test_weight_storage_p.py`, `eval/test_e04_streaming.py`, `eval/test_t16_consumer.py`, `eval/test_t32_consumer.py`

The functional-equivalence matrix is assembled from a hardcoded list of test filenames. Its TeX generator prints `yes` for every listed cohort.

It does not consume successful test receipts.

The T2 entry cites PILOT7-depth tests as supporting evidence. The T16/T32 consumer coverage is limited to selected widths. PR16 is absent. No post-synthesis simulation or formal equivalence is recorded.

**Exact fix:** Generate a per-image, per-family, per-width matrix from actual test outcomes, including input digest, test command, simulator version and skip status. Add direct T2 and PR16 coverage. Separate RTL simulation, INIT decoding, synthesis preservation and post-route functional verification.

Until that exists, claim shared intended MAC semantics and documented RTL test coverage.

## 18. Major — Anonymous reproduction from a fresh clone remains broken

**Files:** `requirements.txt`, `tools/make_anon_mirror.sh`, `tools/make_anon_export.sh`, `tools/verify_anon_export_repro.sh`, `tools/anon_mirror_manifest.txt`

I identified several independent failures.

- Applying the actual scrub function to `requirements.txt` produces `ankhdjet @ git+[REDACTED_REPO_URL]`, an invalid installation dependency.
- The export includes only selected receipt JSONs from `results/`.
- PR #115 requires `results/t16_p64_init_s_bram_paired_seed10.json`, which the mirror excludes.
- PR #115 requires `tools/build_refs_anon_bib.py`, which the allowlist excludes.
- The mirror copies only Python files from `fpga/`, excluding RTL and implementation drivers.
- The reproduction script silently ignores dependency-installation failures.
- The export instructions create a virtual environment but invoke system `python3` through Make.
- The pipeline and the prospective scorer have separate regeneration commands.

**Exact fix:** Ship a dedicated, pinned analysis environment containing only dependencies required by the scorer and paper pipeline. Generate paired summaries directly from included receipts. Include every required bibliography generator. Test the exported archive in a clean container without the original working directory, installed EDA tools or Git history.

Describe the delivered artifact accurately as analysis reproduction if the complete hardware implementation closure remains unavailable.

## 19. Major — Production CV still leaks inner-fold preprocessing information

**Files:** `eval/track_c/model.py:290–325,471–501`, `paper/track_c/main.tex`

The historical production model globally standardizes both predictors and targets before inner grouped cross-validation. Consequently, the held-out inner fold contributes to feature and target scaling.

The 57-row balanced sensitivity uses fold-local normalization, but simultaneously changes the sample population.

I independently separated these two effects:

| Calibration rows | Inner normalization | T2 LUTX MAE | T2 fmax MAE |
|---|---|---:|---:|
| 64 | Global | 324.86 | 13.53 |
| 64 | Fold-local | 324.86 | 13.53 |
| 57 | Global | 333.76 | 13.07 |
| 57 | Fold-local | 333.76 | 13.07 |

This is reassuring. The preprocessing correction does not change the selected model at either fixed membership in this checkout.

**Exact fix:** Publish the controlled sensitivity. Make fold-local normalization standard for future training while retaining frozen historical predictions.

There are only six distinct `(image, P)` calibration groups. Avoid implying that 64 rows provide 64 independent examples of geometry generalization.

## 20. Major — The numerical linting system does not substantively verify the manuscript

**Files:** `eval/lint_track_c_manifest.py`, `eval/lint_paper_numbers.py:130–188`, `paper/track_c/main.tex`, `paper/track_c/sections/mechanism.tex`

The current linter searches for formatted numeric substrings. A match anywhere in the manuscript can satisfy a requirement. A missing tournament report can produce a successful skip.

Most headline numbers remain manually typed. PR #115 introduces useful tournament and P64 macros, but leaves numerous other claims disconnected from their generators.

My headline numerical audit was:

| Claim | Recalculated or source value | Verdict |
|---|---:|---|
| Full-model ternary weights | 655,360 | Correct, `results/compile_tiny.json` |
| Character-model layers | 4 | Correct, `model/checkpoint/config.json` |
| Integer BPC | 1.5731198 | Correct, measured software |
| BPC 95% CI | [1.55574, 1.59032] | Correct |
| Production calibration | 64 | Correct |
| Balanced sensitivity | 57 | Correct |
| Candidate / full / selected features | 15 / 13 / 6 | Correct |
| Production λ | 1.0 | Correct |
| T2 selected MAE | 324.86 / 13.53 MHz | Correct |
| T2 full-model MAE | 1,285.11 / 16.25 MHz | Correct |
| T2→T16 primary MAE | 1,315.91 / 39.42 MHz | Correct |
| T16→T2 MAE | 893.85 / 24.42 MHz | Correct |
| T2→T16 BRAM fmax MAE | 10.98 MHz | Correct |
| T16 all-seed MAE | 872.57 / 26.18 MHz | PR stale |
| T16 P8 BRAM path | 4.39 ns, 53.53% routing | Correct |
| T16 P64 seed-7 INIT-S vs BRAM | 152.18 / 116.10 MHz | Correct |
| PILOT7 P8 BRAM ten-seed range | 173.40–243.37 MHz | Correct |
| T32 primary MAE | 1,304.64 / 28.85 MHz | Correct |
| T32 INIT-P LUTX MAE | 3,114.67 | Correct |
| T32 timed implementations | 75 | Main incorrect |
| T16/PR16 non-LOGIC equality | 28/28 | Documentation stale |
| Historical 29-row and 45-row ablations | 51.99, 3,150, 86.6 | Unverified by current generator |
| Historical tournament regret | 7.4% | Unverified by current generator |

**Exact fix:** Generate all experimental scalar claims into one TeX macro file from a machine-readable claim manifest. Each entry should specify source artifact, JSON field, population, unit, evidence class and rounding.

Delete unverified historical numbers or provide immutable, reproducible snapshots for them.

## 21. Moderate — Physical resource terminology and timing labels need tightening

**Files:** `eval/track_c/attribution.py:173–206`, `eval/track_c/paired_family_replication.py`, `results/nexys_bringup_openxc7.json`, `results/cloud_nexys_video_openxc7_cloud.json`, `results/vivado_e12_crosscheck_summary.json`

The corrected capacities of 134,600 LUT positions, 269,200 FFs and 365 RAMB36 equivalents are consistent with the device assumptions and [AMD's 7-series documentation](https://docs.amd.com/r/en-US/ug474_7Series_CLB/7-Series-FPGA-CLB-Resources).

However:

- `df_max_fraction()` calculates the occupied-position alternative and discards it.
- The paired PILOT7 report's FF value of 75 is a synthesis count. The corresponding routed `slice_ffx` at P8 BRAM is 1,150.
- Physical occupied positions vary across seeds even when packed LUT counts remain identical.
- The 100 MHz clock is an imposed constraint.
- The 200/225 MHz scenarios are post-hoc feasibility thresholds.

The manuscript's statement that resources are identical across seeds should specify which counts.

For system-level evidence:

- `nexys_bringup_openxc7.json` records a routed smoke bitstream without weight ROM content.
- Both Nexys checker attempts in `results/nexys_fallback_t16_p{8,16}_bram_checker.json` are route-incomplete.
- The cloud full-chip placement estimate remains pre-route.
- `vivado_e12_crosscheck_summary.json` records zero Vivado runs.

**Exact fix:** Use a visible evidence legend throughout the manuscript.

| Quantity | Required label |
|---|---|
| Yosys primitive inventory | Measured EDA, synthesis |
| Packed utilization and occupied BELs | Measured EDA, post-route |
| Successful routed fmax | Nextpnr-timed, OOC |
| Placement-stage frequency | Pre-route estimate |
| RTL/oracle agreement | Simulated |
| Model accuracy | Measured software |
| Ridge predictions and reservation scenarios | Projected |
| Physical-device operation | Unverified |

There is no support for a board-measured performance claim.

## 22. Moderate — Novelty is still underdeveloped against the closest literature

**Files:** `paper/sections/fccm_related_work.tex`, `paper/track_c/sections/related_work_additions.tex`, `paper/refs.bib`

The earlier review's missing memory-mapping citations have been added. This is progress. The new discussion remains too compressed to establish the contribution.

The paper must explain its relationship to:

- [Tessier et al.](https://www.eecg.toronto.edu/~vaughn/papers/tcad2007_ram_mapping.pdf), logical-to-physical FPGA memory mapping.
- [Kroes et al.](https://arxiv.org/abs/2003.12449), grouping neural-network parameter memories under FPGA-specific constraints.
- [Petrica et al.](https://arxiv.org/abs/2011.07317), throughput-driven memory shapes and physical packing.
- [Sekertzis and Dimitrakopoulos](https://arxiv.org/abs/2611.32288), hybrid bit-level BRAM/LUT weight storage and mapping.
- [Yosys+nextpnr](https://arxiv.org/abs/1903.10407), the implementation framework. The [nextpnr project](https://github.com/YosysHQ/nextpnr) describes its Xilinx 7-series support as experimental, reinforcing the need for scoped timing claims.

**Exact fix:** Replace the citation inventory with a compact comparison table covering logical-weight mutability, supported storage families, mapping objective, post-route evidence, seed replication and cross-content validation.

The defensible novelty is the controlled experimental isolation of **coefficient content, storage representation and physical implementation behavior under a common ternary MAC**.

Neither ternary weights, BRAM-versus-LUT selection, explicit INIT encoding nor ridge regression independently establishes sufficient novelty.

## 23. Moderate — The manuscript reads like a development log

**Files:** `paper/track_c/main.tex`, `paper/track_c/sections/mechanism.tex`, PR #115 `paper/track_c/main.tex`

The current abstract is roughly 500 whitespace-delimited words and contains internal model identifiers, Git hashes, policy details and historical ablations.

Other defects include:

- Markdown `**152**` syntax in LaTeX.
- Visible TODOs for completed experiments.
- Duplicate Related Work headings.
- Incorrect INIT-P and INIT-S geometry on `main`.
- “Six production families” despite FREE being diagnostic.
- Repeated assertions of honesty and integrity.
- References to ADR numbers and internal filenames in place of scientific explanation.
- Repeated use of a private project-management designation, “Track C.”

PR #115 improves the abstract and title considerably, but removes too much substantive results presentation. It references several figures and tables by their filenames without including them.

**Exact fix:** Retain the characterization framing. Remove development history, implementation-specific filenames and internal review terminology from the submission.

Use the paper to explain the experimental question, mechanisms, numerical results and consequences for FPGA designers.

## 24. Moderate — Documentation has become internally inconsistent

**Files:** `docs/status.md`, `docs/decisions.md`, `paper/track_c/generated/geometry_invariance.md`

Examples include:

- Multiple competing `Last updated` lines.
- Two different decisions numbered ADR-117.
- Historical PILOT7 \(p\approx0.074\) despite the current exact result of 0.083984.
- Geometry equality reported as 24/24 despite the generated 28/28.
- A 43-row all-seed evaluation despite 61 qualifying rows.
- The geometry report describes the 75-row INIT-inclusive cohort as including FREE, which it excludes.
- T32 results described as withheld despite their committed scoring artifacts.

**Exact fix:** Maintain one current status table generated from the analysis manifests. Preserve historical decision records with dated amendments and unique identifiers. Clearly mark superseded statistics.

---

# What improved since the December 30 review?

The comparison is against `docs/reviews/codex_fullreview_2026-12-30.md`, which reviewed `038f934`.

There has been substantial experimental progress.

| Earlier finding | Current assessment |
|---|---|
| T16 T2-only table contaminated by T16 training observations | **Fixed.** Reproduced the 49-train/25-test fold. |
| Unexplained 64-row calibration population | **Fixed.** Membership and frozen byte digest verify. |
| Incorrect BRAM capacity | **Fixed.** 365 RAMB36 equivalents. |
| Incorrect seed-7 descriptive mapper selection | **Fixed.** T2 seed-7 census is isolated. |
| Twelve supposedly independent blind workloads | **Partially fixed.** Nine fit-disjoint groups are separated, but reporting remains inconsistent. |
| Missing infeasibility penalties | **Substantially fixed.** Bounded-loss accounting is improved. |
| Inner-CV preprocessing | **Partially fixed.** Fold-local sensitivity exists and independently checks out. |
| No genuine prospective experiment | **Major improvement.** PR16 prediction freeze and measured receipts exist. |
| No matched T16 P64 replication | **Fixed.** The null result is valuable. |
| T16 LOGIC failure unexplained | **Fixed.** Diagnosis and post-hoc banked experiments exist. |
| Weak physical characterization | **Improved.** Geometry and explicit INIT studies are promising. |
| Missing memory-mapping literature | **Improved.** Citations added, synthesis still shallow. |
| Anonymous artifact unsafe | **Still critical.** Identity leaks remain. |
| Lack of independent timing validation | **Unresolved.** No Vivado or board timing evidence. |
| Paper framing | **Improved in #115.** Current `main` remains unsuitable. |

The earlier review's most serious model-contamination finding has been addressed correctly. The scientific evidence is considerably stronger today. The manuscript and its publication infrastructure have failed to keep pace.

---

# What PR #115 must contain before submission

## Recommended title

**Where Should Immutable Ternary Weights Live? A Routed Characterization of FPGA Storage Trade-offs**

The PR's revised title is appropriate.

## Recommended central argument

Under a fixed streaming ternary MAC, implementation geometry predicts much of the physical resource cost of immutable storage. Explicit initialization strategies with equal logical capacity can produce substantially different packed utilization. Timing rankings depend on placement seeds, and a learned mapping policy fails to consistently improve upon simple storage policies.

## Required results presentation

I would require four figures and three tables.

| Item | Required content |
|---|---|
| Figure 1 | Actual matched datapath, pipeline stages, ROM width/depth and INIT packing |
| Figure 2 | Resource–timing frontiers across T2, T16 and T32 |
| Figure 3 | All three ten-seed paired comparisons, including null replications |
| Figure 4 | Ridge versus copy baseline, with PR16 geometry/content evidence |
| Table 1 | Exact calibration, evaluation and exclusion populations |
| Table 2 | INIT leaf counts, physical occupancy, routing contribution and timing |
| Table 3 | Compact tournament results with evaluable counts and strict W/T/L |

The prospective primary and corrected-gate scores must be visible in the paper. The negative result at 200 MHz must be discussed. The banked LOGIC recovery must remain separated from the historical sealed cohort.

## Suggested replacement abstract

> Immutable ternary weights can be implemented using block RAM, distributed RAM, explicitly initialized LUTs, or inferred logic. We characterize these five realizations under a common streaming multiply–accumulate interface on an Artix-7 FPGA using openXC7 and nextpnr. Across matched coefficient images, all 28 available non-logic pairs have identical reported resource and timing coordinates at fixed implementation seeds, while inferred logic differs in all five matched pairs. Equal logical storage capacity also produces substantially different implementation costs. At one 16,384-weight configuration, two explicit initialization strategies require 4,062 and 2,575 packed LUTs despite identical weight-leaf counts. Timing advantages are seed-sensitive. An apparent 36.1 MHz advantage for single-output initialization over block RAM falls to a 2.55 MHz median across ten paired seeds. A prospectively frozen ridge predictor achieves 434.65 LUT and 23.46 MHz mean absolute error on 45 eligible observations, while a post-hoc matched-geometry baseline achieves 17.73 LUT and 10.01 MHz. These results identify practical limits of geometry-based prediction and storage selection under tool-reported out-of-context timing.

## Suggested eight-page allocation

| Section | Pages |
|---|---:|
| Introduction and contributions | 0.75 |
| Background and related work | 0.75 |
| Matched hardware and storage architectures | 1.25 |
| Experimental protocol and populations | 1.00 |
| Physical mechanisms and geometry | 1.50 |
| Seed replication and timing variability | 1.00 |
| Predictor and tournament evaluation | 1.25 |
| Limitations, conclusion and disclosure | 0.50 |
| **Total excluding references** | **8.00** |

---

# Final recommendation

**Reject in its present form.**

I would reconsider this paper after the authors resolve the anonymity and build failures, reconcile the evaluation populations, and rewrite the manuscript around the geometry and implementation results.

The most valuable remaining experiment would be a second independently frozen coefficient-content test that prospectively compares the ridge predictor against a geometry-copy baseline, with replicated LOGIC observations. Independent Vivado timing validation would further strengthen the hardware conclusions.

The strongest paper available from this repository is a careful characterization of **when immutable weight storage is geometry-determined, when coefficient contents matter, and when placement variability invalidates apparently attractive implementation choices**. That is a substantially more credible FCCM contribution than the predictive mapper currently emphasized on `main`.