# FCCM 2027 Track C — referee report and integrity audit

**Recommendation: Reject in its current form. Salvageable as a characterization paper.**

The underlying experimental work is substantially stronger than the manuscript. There is a potentially publishable result about the physical cost of immutable FPGA storage, the limitations of architecture-based prediction, and the instability of timing rankings. The current paper undermines that result through inconsistent experimental populations, overstated validation claims, and a weak explanation of the hardware mechanisms.

**Most urgent finding:** the purported T2-only T16 prediction table is actually generated using a model that includes 15 T16 observations. The manuscript also reports 64 calibration rows from a grid containing at most 60, and its device-fraction equation has the wrong BRAM capacity.

I reviewed the checkout at `038f934`, including the complete manuscript, decision records, status, table generator, relevant scoring and model code, experiment specification, lint, and anonymity scripts. Generated TeX and the rendered PDF were absent. I used static inspection and targeted receipt checks. I did not run the pipeline, tournament, or EDA flows, and changed no files.

---

# 1. Referee report

## Summary

The paper compares five implementations of immutable ternary weight storage, plus a diagnostic control, on an Artix-7 FPGA using an open-source implementation flow. It evaluates routed resources and estimated clock frequency across multiple parallelism settings, trained weight images, and implementation seeds. A structural-feature ridge predictor estimates implementation cost, and a storage selection policy is compared against fixed-family heuristics.

The central empirical result is that BRAM is a strong resource-oriented default, timing leadership depends on configuration and placement seed, and a learned storage selector fails to demonstrate an advantage over simple policies.

## Strengths

1. **Real implementation evidence.** The 90 T2, 30 T16 and 90 T32 receipts are substantially more convincing than synthesis-only estimates. The distinction between attempted implementations and successful routes must remain explicit.
2. **Matched computation.** The common streaming storage-plus-MAC interface is a better experimental design than comparing unrelated accelerators.
3. **Physical resource accounting.** Separating synthesis inventories from routed BEL occupancy addresses a genuine weakness in FPGA cost estimation.
4. **Implementation-seed replication.** The ten-seed experiment provides useful evidence that single-seed timing rankings can be misleading.
5. **Negative results retained.** The failure of the calibrated mapper and the poor size extrapolation are scientifically useful.
6. **Reproducibility infrastructure.** The T32 replay mechanism, receipt provenance and integrity gates demonstrate unusually serious attention to reproducibility.

## Weaknesses

### W1. The principal predictive claim fails

The mapper does not establish an advantage over fixed BRAM. That is acceptable for a characterization paper, but the manuscript continues to organize itself around predictive mapping as its central contribution.

The paper needs to explain **why prediction fails, when the simple policy is sufficient, and which physical effects determine the exceptions**.

### W2. The physical objective makes the main result unsurprising

At small macro sizes, a BRAM implementation consumes very little of the available block-memory capacity. Meanwhile, the common MAC and control circuitry contribute substantially to LUT utilization for every family.

A maximum-device-fraction objective can therefore reward BRAM almost automatically. Showing five BRAM winners without revealing the winning margins, binding resources, or incremental storage costs establishes little.

The most important missing analysis is the decomposition of common compute cost versus storage-specific cost.

### W3. Validation integrity is presently inadequate

The paper mixes prospective language, retrospective evaluation, overlapping training and evaluation populations, and an inconsistently described calibration set. These are material validity problems, detailed below.

### W4. Limited generalization

Three trained images from one small checkpoint, one device, one implementation flow, and one nominal clock constraint cannot sustain broad conclusions about FPGA LLM architecture.

Image size also changes simultaneously with layer identity and coefficient contents. The results cannot isolate size as the sole cause of transfer error.

### W5. The study lacks a compelling mechanism narrative

The reader learns that winners change, but receives too little explanation of the underlying mapping behavior. The paper should establish how memory geometry, selector depth, output packing, primitive inference, MAC routing and placement variability produce the observations.

### W6. No independent timing validation

Neither Vivado nor board measurements are available. This is survivable for a carefully scoped open-flow characterization paper. It substantially weakens technology-independent timing and deployment claims.

## Novelty and related work

The existing related work already covers FINN/FINN-R, Tridgell, TLMAC, LogicNets, LUTNet, recent ternary accelerators and the particularly relevant [Sekertzis and Dimitrakopoulos hybrid BRAM/LUT study](https://arxiv.org/abs/2611.32288).

The glaring omission is the literature on **logical-to-physical memory mapping and resource estimation**.

| Missing citation | Why it matters |
|---|---|
| Tessier et al., [Power-Efficient RAM Mapping Algorithms for FPGA Embedded Memory Blocks](https://www.eecg.toronto.edu/~vaughn/papers/tcad2007_ram_mapping.pdf) | Establishes classical FPGA memory mapping and physical design optimization. |
| Kroes et al., [Evolutionary Bin Packing for Memory-Efficient Dataflow Inference Acceleration on FPGA](https://arxiv.org/abs/2003.12449) | Direct precedent for optimizing neural-network parameter-memory organization. |
| Petrica et al., [Memory-Efficient Dataflow Inference for Deep CNNs on FPGA](https://arxiv.org/abs/2011.07317) | Particularly relevant to memory fragmentation, parallelism and throughput-driven memory shapes. |
| Rahimifar et al., [rule4ml](https://arxiv.org/abs/2408.05314) | Relevant baseline literature for learned FPGA resource and latency estimation. |
| AMD [UG474](https://docs.amd.com/r/en-US/ug474_7Series_CLB/7-Series-FPGA-CLB-Resources), [DS180](https://docs.amd.com/api/khub/documents/2LByHkO~nSZXcei2D55fTg/content#page=3) and [UG953](https://docs.amd.com/api/khub/documents/wubMg~8PDt6UMBw~8feZbA/content#page=267) | Authoritative evidence for device capacity and LUT primitive geometry. |

The defensible novelty is the combination of matched immutable storage implementations, routed physical accounting, seed sensitivity, and a documented failure of cross-size prediction.

Ridge regression, BRAM-versus-LUT allocation, immutable ternary coefficients and primitive initialization are individually established ideas.

## Likely score

My subjective assessment on a five-point reviewer scale, assuming the submission passes administrative checks.

| Criterion | Score |
|---|---:|
| Relevance to FCCM | 5/5 |
| Novelty | 2/5 |
| Experimental effort | 4/5 |
| Technical validity as written | 2/5 |
| Reproducibility potential | 4/5 |
| Presentation | 2/5 |
| **Overall** | **2/5 — Reject** |
| Reviewer confidence | 4/5 |

| Submission state | Estimated acceptance odds |
|---|---:|
| Current manuscript | 5–10% |
| Integrity corrections and substantial rewrite | 15–25% |
| Strong mechanism analysis, corrected evaluation, matched replication | 30–40% |
| Above plus convincing independent validation or a fresh prospective test | 40–50% |

These are judgment estimates, not historical FCCM acceptance statistics.

**What would flip my vote:** a cleanly scoped characterization paper demonstrating a non-obvious physical mechanism, supported by matched comparisons, defensible resource accounting, and a genuinely independent test of the resulting engineering guidance.

---

# 2. Integrity audit

Line references below use `paper/track_c/main.tex` unless another file is specified.

## A. Critical findings

### A1. The T16 “T2-only” table is mislabeled

**Severity: Critical**

- Manuscript lines **198–200, 207–220, 435–463**
- `eval/track_c/pipeline.py:62–64,78–90,142–151`
- `eval/track_c/analysis.py:108–138`
- `eval/track_c/receipt_gate.py:117–122,143–165`

The production model is trained using T2 and 15 T16 calibration-width observations. The pipeline subsequently reconstructs that production model and evaluates it against the full T16 pool.

Nevertheless, the table is described as T16 versus a T2-only ridge, and the generated evidence label also says T2 ridge.

Consequently, **15 of the 25 ordinary T16 observations overlap the fit population**.

The separately implemented leave-one-image-size experiment in `model.py:465–503` is the appropriate T2-to-T16 transfer experiment.

**Required correction:** remove the misleading table or regenerate it from the actual T2-only fold. Keep the 39.42 MHz transfer result clearly separated from the mixed-image diagnostic.

This is the most serious manuscript-to-code discrepancy.

### A2. The claimed 64-row calibration population is incorrectly described

**Severity: Critical**

- Manuscript lines **43–46, 198–215**
- `docs/status.md:77–93`
- `eval/track_c/analysis.py:141–158,184–193`
- `eval/track_c/verify_t32_freeze_replay.py:101–113`

The stated fit population cannot yield 64 rows.

The actual accounting reconciles as follows.

| Component | Rows |
|---|---:|
| T2, three calibration widths × five families × three seeds | 45 |
| T2 timing misses | −3 |
| Additional T2 P32 BRAM replication seeds | +7 |
| T16, three calibration widths × five families | +15 |
| **Total** | **64** |

The additional BRAM observations are present at the fit anchor `ce734aa`. The calibration loader does not restrict T2 to seeds 7, 13 and 29.

I also confirmed three calibration failures directly.

| T2 configuration | Reported MHz | Receipt lines |
|---|---:|---|
| P64 LOGIC, seed 7 | 94.80 | `results/p_storage_P64_logic_inferred_s7_t2_clean_v1.json:194–197,245` |
| P64 INIT-P, seed 13 | 98.64 | `results/p_storage_P64_init_p_s13_t2_clean_v1.json:186,237` |
| P64 INIT-S, seed 13 | 93.80 | `results/p_storage_P64_init_s_s13_t2_clean_v1.json:188–191,239` |

The manuscript currently highlights only the seed-7 LOGIC miss.

**Implication:** the production model disproportionately weights one BRAM configuration. It also has only six distinct calibration workload groups despite having 64 rows.

**Required correction:** preserve the original model and its historical scores. Document the actual population and add a balanced-seed sensitivity using the 57 ordinary eligible calibration rows.

### A3. The manuscript uses the wrong BRAM capacity

**Severity: Critical, straightforward correction**

- Manuscript lines **247–255**
- `eval/storage_model.py:23–27`
- `eval/track_c/attribution.py:104–108`

The manuscript divides RAMB36-equivalents by **740**.

The XC7A200T contains **365 RAMB36-equivalent blocks**. The figure 740 is its DSP count, as documented in [AMD DS180](https://docs.amd.com/api/khub/documents/2LByHkO~nSZXcei2D55fTg/content#page=3).

The implementation already uses 365.

The implemented objective is therefore

\[
DF_{\max}^{(3)} =
\max\left(
\frac{LUTX}{134600},
\frac{RAMB36_{\rm eq}}{365},
\frac{FFX}{269200}
\right).
\]

There is a second issue. The proposed S0 specification defines a six-resource physical objective including constrained SLICEM positions, DSP and carry resources (`docs/specs/S0-experiment-spec.md:35,154`). The implementation uses a reduced three-coordinate objective.

Name and justify that reduction. Establish whether packed `SLICE_LUTX` is interchangeable with the occupied physical LUT positions relevant to the hypothesis.

### A4. The descriptive seed-7 mapper table is not reliably restricted to seed 7 or T2

**Severity: Critical**

- Manuscript lines **353–388**
- `eval/track_c/analysis.py:324–340`
- `eval/track_c/pipeline.py:65,109–132`
- `eval/track_c/attribution.py:174–195`
- `eval/track_c/mechanism.py:265–280`
- `eval/track_c/tables.py:74–82`

The policy loader accepts eligible calibration and blind receipts without explicitly restricting image or seed. The mapper groups them by parallelism alone.

The table generator then retrieves the first candidate matching the winning family.

This allows different images and implementation seeds to contribute to a table captioned T2 seed 7. It can even report a different instance of the winning family from the one determining the minimum.

**Required correction:** filter explicitly by image, attempt and seed. Assert one observation per `(image,P,family,seed)` and retain the exact winning receipt identifier. Recheck all crossover claims afterward.

I cannot certify the existing five BRAM winners from this generation path.

### A5. “Twelve independent blind workloads” is false

**Severity: Critical**

- Manuscript lines **58–62, 391–410, 572–574**
- `eval/track_c/tournament.py:139–158,738–764`
- `eval/track_c/analysis.py:108–138`

The 12 workload groups comprise:

| Population | Groups | Interpretation |
|---|---:|---|
| T2 P4/P16 | 2 | Width-held-out, retrospectively scored |
| T16 P4/P16 | 2 | Width-held-out relative to production fit |
| T16 P8/P32/P64 | 3 | Overlap calibration |
| T32 all five widths | 5 | Unseen image with replay-verified predictions |

That is **nine fit-disjoint workload groups**, assuming the stated membership, and three overlapping groups.

Even the nine are correlated observations from a single checkpoint and device.

The 12-group result can survive as a retrospective diagnostic. The principal evaluation should exclude the three overlapping groups and report the changed result separately.

---

## B. Preregistration and provenance

### B1. S0 is a documented experimental proposal, with major deviations

- Manuscript lines **34, 49, 88, 108, 122–125, 331–334, 605–609**
- `docs/status.md:5,352`
- `docs/decisions.md:56`
- `docs/specs/S0-experiment-spec.md:6,34–35,3794–3797,3822–3824,4257–4315`

The repository contains a dated prospective specification. That is valuable evidence of prior intent.

However, the specification remains marked as pending G0 acceptance. It envisages ten calibration workload groups, twenty primary blind groups, a wider parallelism grid, independent prediction seals and restricted access before scoring.

The present experiment materially differs from that contract.

An important nuance is that S0 actually assigns T16 P8/P32/P64 to calibration. Using those observations for fitting is consistent with the proposed width split. Calling those same observations blind size validation is the problem.

**Recommended language:** “We evaluated a reduced subset of a previously documented experimental grid. Prediction results are retrospective except where explicitly identified as replay-verified.”

Include a compact protocol-deviation table.

### B2. T2 is retrospectively evaluated

- Manuscript lines **49–57, 234–239, 331–334**
- `docs/decisions.md:86–87,92`

The manuscript acknowledges that no committed prediction file predates T2 observations. Multiple model variants were subsequently compared, including the 45-row trim achieving 86.6 LUT MAE.

This creates adaptive test-set reuse, even if held-out rows never entered the regression fit.

The original mapper result of **16.48% median regret on two T2 workload groups** in ADR-089 should remain visible alongside later revisions.

Report the selected 324.9 LUT / 13.53 MHz result as retrospective width-held-out performance.

### B3. T32 replay is credible and worth preserving

- Manuscript lines **74–84, 323–334, 466–486**
- `docs/decisions.md:84–86`
- `eval/track_c/verify_t32_freeze_replay.py:96–119,145–180`

The deterministic reconstruction from a pre-receipt fit anchor, calibration-byte hash, zero-T32 check and prediction comparison constitute meaningful evidence.

The mechanism establishes reproducibility of a model independent of T32 fitting observations. It cannot establish that authors had no access to outcomes or that analysis choices were independently sealed.

Use **“replay-verified, out-of-image evaluation.”**

Keep the withdrawn hash in the artifact provenance record. It does not belong in the abstract.

---

## C. Statistical and scoring weaknesses

### C1. The regression equation does not describe the implementation

- Manuscript lines **40–48, 183–209**
- `eval/track_c/model.py:102–127,140–173,194–205,394–407`

The paper describes a geometry prior plus residual regression with a workload-specific term \(b_{g(i)}\).

The implementation constructs structural features and regresses standardized observed coordinates directly. There is no explicit subtraction of an analytical prediction, addition of that prediction at inference, or fitted workload-specific intercept.

The grouping controls cross-validation splits.

**Correction:** describe the implemented method as ridge regression on structural features, or implement a genuine residual model as a separately evaluated revision.

Also explain why INIT-P and INIT-S share the same underlying analytical style (`model.py:62–74`).

### C2. Inner cross-validation preprocessing leaks held-out fold information

- `model.py:270–303,314–333,394–403`

Features and target coordinates are standardized over the whole calibration population before inner grouped cross-validation.

The held-out inner group therefore influences scaling and model selection. This is especially relevant with only six groups.

Further, the regularized regression computes the coefficient matrix before recovering its intercept. For non-centered inner training subsets, that differs from a correctly fitted unpenalized-intercept ridge model.

Recompute normalization within each training fold, fit the intercept correctly, and compare against the preserved historical model.

The outer T32 replay result remains a valid evaluation of the original algorithm.

### C3. Seed imbalance contaminates the tournament

- `analysis.py:184–193`
- `tournament.py:139–158,271–300,311–337,738–743`

T2 MAE explicitly restricts seeds to 7/13/29. The tournament loader lacks that restriction.

Measured family timing is the minimum across available seeds. A ten-seed BRAM candidate is consequently exposed to more opportunities for a bad placement than a three-seed competitor. T16 has just one seed.

The prediction policy also subtracts a PILOT7-derived maximum timing swing by width, with no penalty where replication is unavailable.

These are material policy assumptions omitted from the manuscript.

Use matched seed sets for principal comparisons. Preserve all-seed and worst-seed analyses as sensitivities.

### C4. Infeasible and missing recommendations can disappear from the loss denominator

- Manuscript lines **397–410**
- `tournament.py:574–611,638–685`
- S0 specification lines **4226–4243**

The manuscript defines finite regret but never properly defines its primary bounded-loss statistic.

When a policy chooses a family without a measured row, the implementation can assign `None` to bounded loss. Such cases are subsequently omitted from that policy's median.

T32 LOGIC is the obvious risk. A recommendation for a structurally invalid implementation cannot simply disappear from the denominator.

The implementation also needs separate accounting for workloads with no feasible oracle.

Report:

- Total workload groups.
- Groups with a feasible oracle.
- Successful recommendations.
- Infeasible recommendations.
- Abstentions.
- Unresolved recommendations and their loss bounds.
- Median and mean bounded loss.
- Worst finite regret.

Use identical evaluable populations for policy comparisons.

### C5. “Loses in every scenario” is stronger than the evidence

- Manuscript lines **403–410**
- `tournament.py:492–502,558–571,702–722,948–968`

The code tests strict superiority against the strongest eligible heuristic. Failure of that test includes ties.

The comparator set also includes minimum-wasted-bits, so “strongest uniform heuristic” is imprecise. `always_lutram` and `always_dist` duplicate one another. The purported uncalibrated structural policy uses calibrated feasibility predictions (`tournament.py:428–445`).

The generated scenario table displays finite regret and a Boolean comparison based on bounded loss, without displaying both policies' actual bounded-loss values.

**Use:** “The learned policy did not demonstrate lower median bounded loss than the strongest evaluated heuristic in any scenario.”

Do not claim strict loss to BRAM in all nine scenarios without an explicit paired comparison.

### C6. T32 exclusions are incompletely presented

- Manuscript lines **80–84, 469–480**
- `eval/track_c/t32_holdout.py:34–45`

The correct reconciliation is:

| T32 outcome | Count |
|---|---:|
| Attempted implementations | 90 |
| Diagnostic FREE | −15 |
| LOGIC failed primitive/datapath gate | −15 |
| INIT-P timing miss | −1 |
| **Scored timing-qualified implementations** | **59** |

The abstract omits the 15 FREE exclusions. The body incorrectly calls the attempted grid five-family while reporting 90 attempts.

The resulting MAE is conditional on timing success. Include the legal routed timing miss in an all-routed sensitivity, or explicitly explain why it is excluded from prediction-error evaluation.

The recorded **1304.6 LUT and 28.85 MHz** should be reported consistently with source precision.

### C7. T16 LOGIC reproducibility remains unresolved

- `docs/status.md:11–15`
- Manuscript lines **302–305, 438–444, 574**

The same apparent T16 source closure reportedly produced LOGIC pruning in one run and a routed implementation in another.

This directly threatens the matched-family comparison and the interpretation of T32 LOGIC failure.

The frozen-netlist placement reproducibility statement does not resolve synthesis-stage variability.

Disclose O-01, isolate the tool/environment difference, and report results with LOGIC removed as a sensitivity if unresolved.

Avoid claiming that LOGIC is inherently infeasible at 32K depth. The observed failure is specific to the tested inference flow and integrity gate.

### C8. Ten-seed evidence does not establish ten-seed winner stability

- Manuscript lines **541–557**
- `results/seed_replication_table.md:1–15`

The ten-seed table contains five individually selected corners. It does not contain all families at any matched ten-seed configuration.

For PILOT7 P8 BRAM, the observed range is **173.40–243.37 MHz**, median **220.80 MHz**, IQR **14.06 MHz**.

This supports substantial implementation variation. It cannot estimate a ten-seed BRAM-versus-LUTRAM winner probability.

The saved winner-stability table also reports only one complete T2 seed, apparently predating the T2 replication merge. Refresh its provenance.

---

## D. Numbers the lint does not substantively validate

`eval/lint_paper_numbers.py` is an evidence-vocabulary checker. **It verifies no numerical value against its originating receipt.**

| Manuscript lines | Quantitative claim escaping meaningful verification |
|---|---|
| 43–84 | All headline calibration counts, MAEs, feature counts, workload counts and T32 exclusions |
| 138–139 | 655,360 weights |
| 192–216 | Candidate-feature counts, selected-feature counts, 64 rows and λ |
| 230–239 | Both transfer errors, historical variants and 86.6 LUT result |
| 250–253 | Device capacities, including the erroneous 740 |
| 293–296 | 4.39 ns and 54% routing share |
| 314–318 | T2 success count and fit population |
| 338–339 | BPC and confidence interval |
| 395–410 | Twelve workloads, scenario counts, 0% median regret and 7.4% finite regret |
| 442–456 | Timing comparisons and approximate 18 MHz T16 diagnostic |
| 473–480 | T32 exclusions and family-specific prediction error |
| 549–550 | Ten-seed distribution |

Specific lint weaknesses:

- Lines **74–80, 93–103** check the abstract as a single evidence-labeled block.
- Lines **29–37** require particular numeric and hardware-unit patterns, missing many statistical claims.
- Lines **39–42** exempt entire lines containing several LaTeX commands.
- Lines **108–116** trust broad section labels.
- Lines **57–58** parse captions incorrectly when nested braces occur.
- Lines **126–131** omit generated subdirectory TeX.
- No code checks denominators, population overlap, arithmetic, units, rounding or receipt identity.

Replace manually duplicated results with generated macros and add numerical assertions against one canonical analysis manifest. Retain vocabulary lint as a secondary editorial check.

---

# 3. Strongest honest framing

## Recommended title

**Where Should Immutable Ternary Weights Live? A Routed Characterization of FPGA Storage Trade-offs**

More pointed alternative:

**When BRAM Wins and Timing Rankings Change: Immutable Ternary Weight Storage on Artix-7**

I prefer the first. It retains the intuitive research question and avoids promising a successful optimizer.

## Recommended thesis

> Under a common streaming MAC contract, immutable ternary weight storage exposes a trade-off between physical resource headroom and implementation-dependent timing. BRAM provides a strong resource-oriented baseline, while timing rankings vary across configurations and implementation seeds. A predictor calibrated on smaller projections fails to transfer reliably to larger projections and does not establish a decision advantage over simple storage policies.

## Three contributions

1. **A controlled routed benchmark** of five immutable storage realizations with matched streaming computation and explicit primitive-validity checks.
2. **A physical explanation of resource and timing differences**, including memory fragmentation, structural overhead and implementation variability.
3. **An evaluation of prediction limits**, showing the gap between width interpolation, size transfer and actual storage-selection quality.

The second contribution needs the most additional work.

## Suggested replacement abstract

> Immutable ternary neural-network weights can be implemented using block RAM, distributed RAM, explicit LUT initialization, or inferred logic. Their physical costs depend on memory geometry, read parallelism, and interaction with surrounding arithmetic. We characterize five storage implementations under a common streaming multiply–accumulate interface on an Artix-7 FPGA using an open-source synthesis and routing flow. Three trained weight images span 2,048 to 32,768 ternary coefficients. We distinguish synthesis inventories from routed physical occupancy and examine timing variation across implementation seeds. At one replicated configuration, block RAM timing estimates span 173.4–243.4 MHz across ten seeds. A structural-feature regression model achieves mean absolute errors of 324.9 LUTs and 13.53 MHz on held-out widths of the smallest image. On a larger image excluded from fitting, replay-verified predictions yield errors of 1,304.6 LUTs and 28.85 MHz across 59 timing-qualified implementations. The evaluated learned selector does not establish an advantage over simple storage policies. These results identify limitations of transferring FPGA storage cost models across memory geometries and motivate implementation-aware validation of storage choices.

Retain the numerical results only after the proposed population reconciliation. The abstract is deliberately conservative about the mapper until the evaluation is corrected.

---

# 4. Missing evidence, ranked by value and effort

Approximately 17 days remain to the full-paper deadline. The official [FCCM 2027 call](https://www.fccm.org/call-for-papers-2027/) lists January 10 for abstracts and January 17 for full papers, both AoE.

## Must-have

| Rank | Evidence | Expected value | Estimated effort |
|---|---|---|---|
| 1 | Exact fit/test manifest, disjoint evaluation and corrected tournament denominators | Essential | 1–2 agent-days |
| 2 | Correct physical device fraction and incremental storage-cost analysis | Essential | 1–3 days |
| 3 | Per-image, per-width resource and timing Pareto comparisons | Very high | 1–2 days |
| 4 | Balanced-seed model sensitivity and fold-local preprocessing | Very high | 1–2 days |
| 5 | T16 LOGIC reproducibility diagnosis or exclusion sensitivity | Very high | 1–2 days |
| 6 | Mechanism case studies explaining BRAM and INIT behavior | Very high | 1–2 days |
| 7 | Matched-seed timing differences and recommendation failure counts | High | 1 day |
| 8 | Functional-equivalence coverage matrix, particularly T32 | High | 1–2 days |

These estimates are planning judgments.

### The single most valuable additional analysis

Introduce an **incremental storage-cost comparison**.

For each matched configuration, report:

- Total routed LUT positions and FFs.
- Actual RAMB18/RAMB36 usage and effective fragmentation.
- Storage-leaf contribution.
- Common MAC/control contribution where identifiable.
- Incremental resource cost relative to a suitable matched control.
- Critical-path ownership and routing-delay share.
- Frequency versus parallelism, with seed dispersion.

Existing FREE controls may help, but their producer logic and LFSR cost need explicit correction. Do not silently subtract every FREE resource as common overhead.

This could transform the current descriptive result into a useful architectural explanation.

### The single most valuable additional experiment

Run **matched competing-family replications** at two or three carefully selected configurations, subject to the existing execution restrictions.

Priority candidates:

1. PILOT7 P8, BRAM versus LUTRAM, completing the ten-seed comparison.
2. T16 P64, INIT-S versus BRAM, testing whether the 152.2 versus 116.1 MHz difference survives replication.
3. T16 P16, BRAM versus LUTRAM, examining a much closer comparison.

A paired distribution would be considerably more persuasive than five isolated ten-seed distributions.

## High-value stretch work

### Fresh prospective prediction test

Choose a genuinely untouched trained projection, ideally one with the same dimensions as an existing image but different coefficients.

Freeze the model, exclusions, candidate policies and predictions before implementation. Independently timestamp the predictions and enforce separation of access.

This would help distinguish geometry transfer from coefficient-content transfer. Even one small, correctly executed prospective experiment would materially improve the integrity narrative.

### Board validation

A matched BRAM and INIT-S UART/checker experiment would add credibility, provided it demonstrates correct operation on hardware.

A 25 MHz checker demonstrates functional operation at 25 MHz. It cannot validate a nextpnr estimate around 150–200 MHz.

The existing storage-only bitstreams from PR #88 are implementation evidence. They cannot support an integrated checker or measured-board claim.

## Scope out

| Work | Recommendation |
|---|---|
| Full-chip Nexys routing | Remove as a submission dependency |
| Full-chip Yosys OOM recovery | Defer |
| Vivado installation without an authorized available host | Defer |
| Extensive ASIC comparison | Remove |
| LLM throughput or energy leadership | Remove |
| Additional model training | Defer |
| Large new model-selection searches | Avoid further adaptive validation |
| Broad multi-device characterization | Future work |

I would spend the remaining time establishing the validity and explanatory power of the existing experimental dataset.

---

# 5. Writing, figures, page budget and anonymity

## Writing

The current manuscript reads like a combination of an experiment dashboard, an implementation diary and a research paper.

### Immediate editorial defects

| Lines | Defect |
|---|---|
| 28–85 | Approximately 466 whitespace-delimited source words in the abstract. Reduce to about 170–200. |
| 43–48 | Internal model identifiers and feature inventory dominate the abstract. |
| 56–57, 77–79 | Historical model variants and withdrawn hashes consume headline space. |
| 72, 444 | Markdown `**bold**` syntax in LaTeX. |
| 106–107 | “Six production families” includes a diagnostic family. |
| 147–149 | LUT6_2 described as having dual INIT fields and storing two ternary symbols per site. Explain its single 64-bit INIT and paired 32×1 outputs using actual emitted geometry. |
| 165–166 | TLMAC is grouped too loosely with trained Boolean-function networks. |
| 167 | `sec:related` does not match the included section's label. |
| 285 | “When sealed” is stale for T32. |
| 342–344 | Visible TODOs, including completed T2 replication. |
| 398 | Duplicated wording around measured floors. |
| 453 | “In-sample scoring ... with a T2-only fit” is logically contradictory. |
| 549–550 | Malformed min/max/median range. |
| 568, 612 | Integrated Nexys work remains framed as unfinished submission work. |
| 588–590 | Duplicate Related Work section heading. |
| 592–599 | T2 results appear after Related Work. |
| 605–609 | Conclusion returns to unsupported preregistration and ambiguous T2-only language. |

The included `paper/sections/fccm_related_work.tex:71–78` also ends by describing the receipts as future work.

Remove internal ADR numbers, PR numbers, branch terminology, script filenames, long hashes, model checkpoint filenames and repeated `measured_eda` vocabulary from normal prose. Put detailed provenance in the artifact.

Define evidence terminology once.

## Figures and tables

The manuscript currently references **15 generated table fragments and four figures**. Several fragments are bare `tabular` environments, and the current layout is likely to encounter serious column-width problems.

I would replace the present collection with four central figures.

| Figure | Content |
|---|---|
| 1 | Common storage-plus-MAC datapath, matched boundaries, pipeline latency and physical implementations |
| 2 | Resource Pareto frontiers across T2, T16 and T32, distinguishing storage cost and common compute |
| 3 | Paired implementation-seed timing distributions and rank reversals |
| 4 | Prediction errors by family and image, with decision errors highlighted |

Keep three main tables.

1. Experimental matrix, successes, failures, exclusions and fit/evaluation membership.
2. Physical mechanisms and representative implementation measurements.
3. Policy comparison with feasible coverage, bounded loss, finite regret and worst case.

Move the detailed seed matrices and per-model diagnostics into the artifact.

The current crossover figure communicates little if every point is BRAM. Show **winner margins and alternative costs** instead.

### Generator-specific issues

- `tables.py:177–195` double-escapes scenario names and omits the 90% SLICEM scenario.
- `tables.py:115–144` emits a wide mechanism table without its own caption or explanatory context.
- `tables.py:227–245` emits nine columns into a single-column float.
- `tournament.py:887–909,948–969` emits long identifiers and hides the bounded-loss values central to the claimed result.
- `main.tex:326–327` contains an extremely long unbreakable path and digest.

Actual typesetting and page count remain **unverified** because the generated manuscript was absent.

## Eight-page budget

The official [FCCM submission rules](https://www.fccm.org/call-for-papers-2027/) specify eight pages excluding references, US Letter, IEEE conference format, 10-point type.

| Section | Pages |
|---|---:|
| Abstract and introduction | 0.8 |
| Background and related work | 0.8 |
| Architecture and physical mechanisms | 1.2 |
| Experimental design and validity | 1.1 |
| Routed characterization | 1.8 |
| Prediction and decision evaluation | 1.5 |
| Limitations, conclusion and disclosure | 0.8 |
| **Total** | **8.0** |

The existing `tools/check_track_c_anon_pdf.sh:7–8,22–26` permits ten total pages. This does not enforce eight pages of manuscript content. An overlength nine-page body with a one-page bibliography would pass.

Add a body-end page check and manually inspect the final PDF at normal reading size.

## Anonymity and disclosure

### Potential desk-rejection issue — AI disclosure

`main.tex:584–586,614–621` contains contradictory disclosure behavior.

The threats section states that disclosure is restricted to non-anonymous builds, even though its own text is unconditional. The actual acknowledgment is suppressed under `ANON`.

The [FCCM 2027 AI policy](https://www.fccm.org/call-for-papers-2027/) explicitly requires disclosure of generated content in the acknowledgments, including code, and warns that inadequate disclosure may cause desk rejection.

Keep a truthful, identity-neutral acknowledgment in the anonymous manuscript.

Suggested wording, subject to author verification:

> Generative AI tools assisted with RTL scaffolding, evaluation software, and manuscript drafting. The authors reviewed the generated material and take responsibility for the experimental methodology, results, and conclusions.

### Source mirror is unsafe for external review

**Do not distribute the current mirror without remediation.**

`tools/make_anon_mirror.sh:17–48` copies almost the entire repository and applies best-effort text substitutions.

Specific failures:

- `main.tex:21–23` retains the author's real identity in the source.
- Scrubbing author names applies only to JSON under `results/`.
- T32 receipts under `sealed/` are outside that scrub.
- Markdown and TeX substitutions do not remove author names or institutional affiliations generally.
- Python, bibliography, configuration and workflow files are insufficiently covered.
- Untracked local files can enter the export.
- Substitution failures are silently tolerated.
- Editing receipt bytes can invalidate protocol hashes.
- Removing Git history prevents the worktree-based T32 replay verifier from operating unchanged.

Use a positive allowlist of artifact files, anonymous fixture data or canonicalized receipts, and a portable replay package with an independently verifiable provenance chain.

### PDF anonymity checker is insufficient

`tools/check_track_c_anon_pdf.sh:28–41` checks extracted text against a short denylist.

Also inspect:

- PDF author, creator and XMP metadata.
- Hyperlink destinations and embedded URLs.
- Full institutional names and email addresses.
- Embedded attachments and image metadata.
- Repository-specific identifiers and identifying prose.
- Build paths and document properties.

Change the companion-work wording at lines **97–98** to neutral third-person attribution. Retain ordinary citations to public tools.

---

# 6. Top 15 ranked actions

Effort estimates are approximate engineering time. Cloud eligibility assumes the usual repository restrictions remain in force, including the protected FPGA checkout rule.

| Rank | Action | File or section | Effort | Cloud parallel? |
|---:|---|---|---:|---|
| **1** | Produce canonical fit/evaluation membership manifests and overlap assertions. Reconcile all 64 rows. | `analysis.py`, `receipt_gate.py`, `pipeline.py` | 6–10 h | Yes |
| **2** | Correct T16 evaluation using the actual T2-only fold. Remove misleading diagnostic. | `pipeline.py:142–151`, `main.tex:435–464` | 3–5 h | Yes |
| **3** | Restrict descriptive mapper census to the named image and seed. Preserve exact winning observation. | `analysis.py:324–340`, `attribution.py`, `tables.py` | 4–8 h | Yes |
| **4** | Correct BRAM denominator and document reduced resource objective. Compare occupied physical sites with packed counts. | `main.tex:247–255`, `mechanism.py` | 4–8 h | Yes |
| **5** | Repair tournament missingness, matched populations, seed imbalance and bounded-loss reporting. | `tournament.py:139–158,574–722` | 1–2 days | Yes |
| **6** | Preserve historical predictor. Add balanced 57-row fit, fold-local scaling and correct intercept sensitivity. | `model.py:161–170,270–407` | 1 day | Yes |
| **7** | Replace preregistration and independence claims with a documented protocol-deviation table. | `main.tex:28–85,191–239,307–334,391–410` | 4–6 h | Yes |
| **8** | Build storage-versus-common-compute decomposition and explain binding mechanisms. | `mechanism.py`, `attribution.py`, Results | 1–2 days | Yes, existing receipts |
| **9** | Diagnose T16 LOGIC O-01 and provide an exclusion sensitivity. | `docs/status.md:15`, datapath and synthesis evidence | 1–2 days | Partial, EDA-dependent |
| **10** | Complete matched ten-seed competitor comparisons, prioritizing T16 P64. | Existing replication drivers, Results | 1–3 days | Conditional on authorized EDA environment |
| **11** | Add an untouched projection with independently sealed predictions if feasible. | Experiment manifest, scoring, receipt infrastructure | 2–4 days | Partial, EDA and custodian needed |
| **12** | Replace repetitive figures and tables with four explanatory figures and three main tables. | `tables.py`, figure generator, `main.tex` | 1–2 days | Yes |
| **13** | Rewrite introduction, abstract, related work, technical method and conclusion. | `main.tex`, `fccm_related_work.tex`, `refs.bib` | 1–2 days | Yes |
| **14** | Generate numerical macros, validate quantitative claims, fix anonymous acknowledgment and artifact export. | `lint_paper_numbers.py`, both anonymity scripts | 1–2 days | Yes |
| **15** | Perform clean-room anonymous build, eight-page body check, visual inspection and independent claim-by-claim audit. | Paper build and CI | 0.5–1 day | Yes, independent reviewer preferred |

Any implementation work should preserve historical evidence, record changed outcomes separately, and follow the repository's documentation requirements.

## Suggested submission schedule

| Date | Deliverable |
|---|---|
| Dec 30 – Jan 2 | Resolve population, scoring, metric and provenance defects |
| Jan 3–5 | Complete mechanism analysis and balanced-model sensitivity |
| Jan 6–8 | Matched replications and optional fresh validation |
| Jan 9 | Freeze defensible abstract and title |
| Jan 10 | Abstract submission |
| Jan 11–13 | Complete manuscript, tables and figures |
| Jan 14–15 | Independent technical audit, anonymity and page checks |
| Jan 16 | Submission-ready PDF and artifact |
| Jan 17 | Deadline buffer |

---

# Final verdict

**Submit Track C if the integrity corrections and mechanism analysis are completed. Do not make submission contingent on the full-chip route.**

The project already contains enough implementation work for a serious empirical FPGA paper. Its largest outstanding risk is the interpretation of that evidence.

The strongest result is the interaction between physical storage organization, shared computation, implementation variability and the failure of small-cohort prediction to generalize.

A reviewer can accept an unsuccessful learned selector when the paper explains its failure rigorously and derives useful engineering guidance.

A reviewer is much less likely to forgive mislabeled validation populations, inconsistent denominators, or a claimed blind evaluation containing training observations. Fix those first.