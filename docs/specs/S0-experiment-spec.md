# S0 — Immutable ternary storage and parallel computation on FPGA

**Canonical document:** `docs/specs/S0-experiment-spec.md`  
**Publication-plan alias:** `docs/specs/immutable-storage-experiment.md`  
**Revision:** `S0.2-reconciled`  
**Status:** Candidate for G0. Owner/orchestrator acceptance pending.  
**Date:** 13 December 2026 IST  
**Project:** taalas-sim  
**Research owner:** Saurabh Gupta  
**Work package:** W03  
**Review basis:** `cd94f511f383b601f0076c30e3ce833921d4c4d5`  
**Primary device:** Digilent Nexys Video, XC7A200T-1SBG484C  
**Primary implementation flow:** Yosys 0.71 and openXC7 nextpnr-xilinx 1.0.0, subject to exact toolchain qualification  
**Publication objective:** FPL 2027 regular long paper, internal submission target 19 March 2027. Official deadline unverified.

> **How this document was produced (executor note, 13 Dec 2026 IST).** Work package W03 of [the publication plan](../../plans/publication-plan-2026-12-12.md). GPT-6.3 Astra (Codex CLI 0.177.3, `codex exec -s read-only -c model_reasoning_effort=xhigh`) wrote draft S0.1 at `main` = `cd94f51` (12 Dec 23:40 – 13 Dec 00:11 IST). Claude (Opus, separate account config, read-only tools) reviewed that draft independently (00:11–00:22 IST) and returned *Major revision (targeted)*: 1 blocker, 13 major, 21 minor findings and 14 missing items. Astra then reconciled the review into **S0.2-reconciled** (13 Dec 00:35–00:57 IST, after the ~00:18 IST box reset interrupted the first reconciliation run). The Claude review is reproduced in [S0-claude-review.md](S0-claude-review.md); Astra's disposition of each finding is in Appendix R at the end of this file. The executor changed only the ADR number in §0.4. No EDA job ran, `fpga/` was not edited, and the Nexys route was not touched. The spec contains no experimental results; counts, thresholds and durations in it are preregistered settings or **projected** planning values.

---

# Normative core summary

This specification preregisters a comparison of immutable ternary weight representations under matched computation, physical-resource, timing and correctness requirements.

| Contract | Normative decision | Detail |
|---|---|---|
| Primary scientific outcome | Minimum qualified total physical device fraction at a specified useful throughput | §§1, 9 |
| Primary model | Four layers, 28 projections, 655,360 ternary coefficients | §2 |
| Encoding | `00` zero, `01` positive, `10` negative, `11` illegal | §2.4 |
| Access | Aligned packed words, one registered read stage. Unaligned arbitrary-base reads, two registered stages | §3 |
| Computation | Output-parallel primary, input-parallel secondary, signed activations, 32-bit accumulators | §4 |
| Storage arms | Explicit paired LUT6_2, explicit single-output LUT6, inferred logic, LUTRAM, synchronous BRAM | §5 |
| Controls | Live storage-free compute, storage-only scan wrapper and matched compute observation | §§5.7–5.9 |
| Primary sweep | Three real images, eight widths, five storage realizations, three implementation seeds, shared FREE controls | §§6.1, 7 |
| Blind validation | Ten calibration workloads and 20 primary held-out workloads, with independently timestamped prediction seals | §§6.8, 7.4, 8.9 |
| Physical metric | Maximum fraction of occupied LUT positions, SLICEM-required positions, FFs, RAMB36 equivalents, DSPs and carry sites | §9 |
| Integrated design | Full P1 model and one parallel width chosen at Gate C from P8/P16/P32 using a frozen cycle-based rule | §§6.10–6.11 |
| Clock treatments | OOC 100 MHz primary, 50 MHz and 200 MHz secondary. Integrated 25 MHz followed conditionally by 20 and 12.5 MHz | §§7.5, 11.2 |
| Board evidence | Exact signed Q16.16 logits, hardware phase counters, repeated execution and calibrated whole-board 12 V DC energy | §11 |
| Quality evidence | Story-disjoint evaluation with at least 100,000 next-character predictions | §6.15 |
| Receipts | Immutable `taalas-experiment-v2` attempts with independent stage, timing, provenance and failure validation | §10 |
| Execution | One box EDA job at a time, machine-wide lock, 9 GiB aggregate process-tree RSS plus swap | §13 |
| Queue | W17 pilot → W18 calibration and seal → W18 validation → W19 factorial → W20 mechanisms → Gate C → W23 integrated builds → W25 qualified images → W26 board measurements | §13 |
| Hardware prerequisite | Early physical smoke before bulk integrated implementation, with the limited contingency in §13.6 | §§11.4, 13.6 |
| Review | All 49 independent-review findings have dispositions in Appendix R | Appendix R |

The 12 GiB memory exception discussed in the publication plan is **not authorized by this revision**. The owner/orchestrator must decide whether a narrowly scoped exception may be introduced.

All experimental attempt counts, time allocations, thresholds and expected geometries below are prospective design settings or projections unless explicitly labelled as observations.

---

# 0. Status, scope and evidence discipline

## 0.1 Status and independence

S0.2-reconciled incorporates the independent Claude review of S0.1-draft and the orchestrator's binding memory-policy directive.

The specification defines the research contract. It establishes no successful new FPGA implementation, timing closure, bitstream, board execution or power measurement.

The reconciliation used read-only inspection of the draft, review, publication plan, selected repository sources and checkpoint files. The checkpoint decoder in §2.6 was executed as a lightweight independent software check.

No EDA implementation, hardware operation or protected-route inspection formed part of this reconciliation.

The existing protected Nexys work retains exclusive use of the box and its protected artifacts until its designated executor explicitly releases the reservation. Its current outcome is unverified by S0.

W03 remains open pending G0 acceptance, approved documentation integration and the accompanying architecture decision record.

## 0.2 Research question

> Given an immutable ternary transformer, a required useful weight throughput, heterogeneous FPGA resources and the surrounding computation, which weight representation produces the best verified implementation?

The intended contribution is a reproducible physical decision method supported by matched implementations, blind prediction tests and an integrated transformer.

The study must permit all of the following outcomes.

- Explicit INIT storage wins in identifiable operating regimes.
- Inferred logic, LUTRAM or BRAM dominates the evaluated domain.
- Different projections benefit from different technologies.
- Consumer arithmetic or activation delivery limits exploitable storage bandwidth.
- Physical selection networks erase an apparent raw-storage advantage.
- The proposed predictive model fails to select implementations reliably.
- Execution limits prevent a conclusion about some configurations.

A negative result remains scientifically useful when accompanied by a defensible mechanism and explicit applicability limits.

## 0.3 Normative conventions

| Term | Meaning |
|---|---|
| MUST | Required for the associated acceptance or claim |
| SHOULD | Expected unless a documented technical reason prevents it |
| MAY | Optional, separately identified extension |
| Primary | Included in preregistered principal analysis |
| Secondary | Prespecified supporting analysis |
| Exploratory | Excluded from confirmation of the original hypotheses |
| E | Essential for the intended complete publication |
| S | Strong additional contribution |
| O | Optional extension outside the primary reservation |

An experiment can be correctly executed and yield a negative scientific finding. A failed experimental stage cannot establish the intended result of that stage.

## 0.4 Supersession and repository integration

S0 supersedes conflicting experimental assumptions in the following documents.

| Document | Retained | Superseded |
|---|---|---|
| `docs/specs/p-sweep-storage.md` | Historical receipt interpretation and migration requirements | Single-macro scope, replicated narrow readers, weaker schema and verification |
| `docs/specs/crossover-hypothesis.md` | Falsifiability, ties and dominance reporting | Assumed crossover direction or existence |
| `docs/storage-cost-model.md` | Verified capacities and legal memory geometries | Uncalibrated charges, raw-capacity leaf counts and mixed-boundary comparisons |
| `docs/specs/pack-factorial.md` | Attribution, controls, contrasts, missing-cell rules and deferred execution | Wrong-package assumptions, stale completion claims and superseded replication policy |
| Historical queue recipes | Documented recovery experience | Conflicting clock, concurrency, provenance and programming assumptions |

All new treatment series receive new identifiers.

The documentation builder shall append **ADR-051** (ADR-049 and ADR-050 were taken by Briefs I and A before this spec was integrated), titled **Adopt matched immutable-storage experiments, physical device-fraction accounting and preregistered predictive validation**.

The ADR must address ADR-034 and ADR-040–048, preserving historical observations while revising their interpretation. It must record the two-bit encoding, OP schedule, alternative INIT organizations, receipt obligations, smoke gates, memory policy and withdrawal of unsupported causal claims.

The approved integration must also update:

- `docs/status.md`, including its date and next steps.
- `docs/history.md`, through an appended dated entry.
- `docs/lessons-learned.md`, for newly established problems.
- `docs/README.md`, linking the canonical specification.
- `docs/fpga-flow.md`, when new implementation results become available.

The repository's permanent branch must be preserved. The owner must resolve the conflict between the checkout's ADR-026 instructions and the publication plan's executor note before the first integration. This specification grants no independent authority to change that workflow.

## 0.5 Glossary

| Symbol | Definition |
|---|---|
| Trit | A coefficient in \(\{-1,0,+1\}\) |
| \(N\) | Useful logical trits in an image |
| \(I,J\) | Projection input and output dimensions |
| \(P\) | Useful coefficients per weight transaction |
| \(A\) | Signed activation width |
| \(W\) | Ordinary packed word width, \(2P\) |
| \(D_w\) | Allocated packed depth, \(\lceil N/P\rceil\) |
| \(L_r\) | Storage-response latency in advancing register stages |
| II | Initiation interval under continuous readiness |
| OP | Output-parallel projection computation |
| IP | Input-parallel projection computation |
| OOC | Out-of-context implementation with the prescribed constrained wrapper |
| INIT-P | Explicit paired-output LUT6_2 storage |
| INIT-S | Explicit single-output LUT6 storage |
| INIT | Explicit INIT family, with the organization rule specified for each experiment |
| LOGIC | Behavioral coefficient ROM mapped to ordinary logic |
| LUTRAM | Distributed memory requiring memory-capable LUT positions |
| BRAM | Initialized RAMB18E1 or RAMB36E1 storage |
| FREE | Live computation with independently generated coefficients |
| BEL | Physical basic element occupied by an implemented cell |
| \(DF_{\max}\) | Maximum of six physical utilization fractions |
| \(R_w\) | Sustained useful weight-consumption rate |
| \(R_0\) | Required useful weight-consumption rate |
| QAT | Quantization-aware training with latent trainable weights |
| Q16 | Signed Q16.16 execution under the specified arithmetic contract |
| Configuration | Complete treatment before assignment of implementation seed and attempt |
| Attempt | Immutable execution of a particular configuration and implementation treatment |
| Series | Frozen source, toolchain, device, constraint and methodology identity |

## 0.6 Evidence vocabulary

Every numerical metric carries a machine-readable evidence label, unit, scope, stage, source and derivation record.

| Machine label | Publication interpretation |
|---|---|
| `measured_software` | Observed checkpoint inventory, file analysis, training or software evaluation |
| `measured_eda` | Observed synthesis, mapping, packing, placement, routing resources, runtime or memory at a named valid stage |
| `simulated` | RTL, gate-level, numerical or cycle-model simulation |
| `projected` | Analytical estimate, predicted implementation, hypothetical rate, tool-estimated power or prospective runtime |
| `preroute_estimate` | Static timing estimate before completed routing |
| `nextpnr_timed` | Static timing from a verified completed nextpnr route |
| `measured_board` | Physical observation from an identified board, validated programmed image and retained capture |
| `unverified` | Missing or inadequate evidence |
| `not_applicable` | Metric has no defined meaning for the treatment |

Vivado timing is recorded as `measured_eda`, with `measurement_kind=vivado_postroute_sta` for completed implementation timing and corresponding stage qualification. Pre-route Vivado timing remains `preroute_estimate`.

Publication text must qualify every use of “measured” as software, EDA or board.

`failure`, `censored`, `blocked` and `not_attempted` are attempt or stage outcomes. They are excluded from the evidence enum.

Each derived metric carries:

```json
{
  "derived": true,
  "evidence": "measured_eda",
  "input_evidence": ["measured_eda"],
  "input_metric_ids": [],
  "formula_id": "physical_df_v1"
}
```

The example describes a physical fraction calculated from a verified census.

Derivation must preserve the weakest applicable assurance of the inputs and retain all input evidence labels. In particular:

- Simulated cycles multiplied by an assumed operating frequency produce a projected rate.
- A static-timing estimate cannot become measured-board throughput through arithmetic.
- A fraction calculated entirely from measured-EDA occupancy remains derived measured-EDA.
- Energy calculated from calibrated physical voltage, current and verified generated-character counts remains derived measured-board.
- Any essential unverified input makes the derived result unverified.

A failed attempt may contain valid observations from completed predecessor stages. Those observations retain their own stage labels.

## 0.7 Starting evidence boundary

| Existing observation | Admissible interpretation |
|---|---|
| Four layers, 320 macros and 655,360 projection coefficients | Measured-software inventory |
| Checkpoint hashes and counts in §2.6 | Measured-software inventory |
| Historical exact-logit regressions | Simulated, bounded coverage |
| Historical parallel-width sweep | Historical implementation evidence with invalid matched-comparison controls |
| Historical failed BRAM mappings | Failures with no corresponding mapped BRAM result |
| Historical full-chip divider/I5 factorial | Incomplete, zero validated full-chip treatment cells |
| Historical Nexys placement census | Measured-EDA, placement scope only |
| Historical 29.25 MHz estimate | Pre-route estimate under the historical 12 MHz default |
| Corrected integrated routing, board execution and energy | Unverified |

Historical evidence is excluded from the corrected predictive-model fit and its blind validation.

---

# 1. S0.1 — Scientific hypotheses

## 1.1 Common comparison and decisions

The primary outcome is the physical resource cost of delivering a specified amount of correct useful computation under a fixed operating requirement.

A positive performance comparison requires:

1. Correct numerical and transaction behavior.
2. Verified storage realization.
3. Complete applicable physical census.
4. Legal completed routing.
5. Required clock qualification.
6. Required useful throughput.

Physical occupancy, route completion and timing closure are reported separately.

Unless a hypothesis explicitly states otherwise, thresholds apply to the preregistered **point estimate**. Report 95% intervals where the sampling units support them. An interval overlapping a decision threshold must be disclosed as uncertainty in the conclusion.

No threshold may be changed after observation of its confirmatory population.

## 1.2 H1 — Predictive resource selection

**Hypothesis.** A structural physical-cost model calibrated on a restricted aligned grid selects feasible storage organizations on held-out workloads with low physical-resource regret and better decisions than prespecified heuristics.

Before opening held-out outcomes, predict:

- The six-coordinate resource vector.
- Total and storage-incremental device fraction.
- Binding resource class.
- Clock and throughput feasibility.
- Ranked storage organizations and selected family.

The primary cohort comprises the 20 withheld workload groups in §7.4.

For workload \(w\) with an observed feasible set \(F_w\), total-cost regret is

\[
r_{\mathrm{total}}(w)=
\frac{DF_{\max}(d_{\mathrm{chosen}})
-\min_{d\in F_w}DF_{\max}(d)}
{\min_{d\in F_w}DF_{\max}(d)}.
\]

The analogous incremental regret uses \(DF_{\mathrm{inc}}^+\) from §9.9. It is undefined when the best incremental cost is zero. Report absolute percentage-point loss in those cases.

### Primary targets

| Endpoint | Acceptance target |
|---|---|
| Median finite total-cost regret | Below 10% |
| Feasible recommendation rate among workloads with a feasible choice | At least 90% |
| Binding-class accuracy | At least 80% |
| Binding-class predictive value | Strictly better accuracy than the native-resource heuristic on the same evaluable population |
| Decision loss | Strictly lower median bounded loss than the best prespecified pre-synthesis selection heuristic |
| Storage-incremental sensitivity | Report median, worst and absolute loss, with the producer-corrected control and missingness denominator |

Also report family-stratified binding accuracy and performance on cases where the native-resource heuristic is wrong. If that heuristic is perfect on the evaluable population, the claimed improvement in binding classification cannot be established.

Total device fraction is the primary selection endpoint. Incremental device fraction is the mandatory mechanism endpoint. Report whether conclusions agree.

**Falsification.** Failure of any primary numerical target refutes the combined strong predictive claim. A result supported only by excluding infeasible recommendations cannot establish H1.

If censoring leaves target attainment dependent on unresolved cases, report the affected component as inconclusive.

## 1.3 H2 — Consumer-bound operation

**Hypothesis.** At sufficiently high useful parallelism, the surrounding arithmetic, activation delivery or output path limits usable coefficient throughput.

At a fixed \(N,P,A\), storage organization and clock, an observation is consumer-limited when:

1. The storage-only implementation achieves the required useful read rate.
2. The complete implementation misses that rate, or exceeds at least one preregistered device-fraction budget satisfied by storage-only.
3. The matched FREE control or independently attributed timing/resource evidence identifies a consumer, activation-delivery or writeback limitation.
4. IO timing, unsupported realization and unresolved execution failures have been excluded as the explanation.

The resource budgets are the exact ladder in §7.5. Report all affected budgets. Do not select a favorable one retrospectively.

### Primary test

Use T16, OP, \(A=8\), \(P=32,64,128\), at 100 MHz.

Require the same mechanism in at least two effective implementation realizations at a qualifying point under §8.2.

Repeat the boundary analysis at \(A=4,2\). A precision-dependent shift requires the first qualifying width to move by at least one tested width step, or the disappearance of the limitation across the tested range.

### Secondary tests

- Identical OP comparison at 200 MHz.
- IP versus OP at 100 MHz.
- Resource-pressure treatments at P32.
- Storage-only widths above the transformer's legal output width.

**Falsification.** If no qualifying consumer limitation occurs, H2 is unsupported within the evaluated domain. A change in path ownership without a throughput or resource consequence supports a narrower mechanism observation.

## 1.4 H3 — Preserved selector hierarchy and physical locality

**Hypothesis.** Preserving a hierarchical selector changes physical placement spread and can reduce selection-network cost relative to a global organization.

The primary intervention is logical network organization with verified preservation. Physical locality is an observed response.

The primary contrast is layer-local versus global selection for the complete primary image at P32, OP, A8, INIT-P.

### Primary endpoint

At least 10% lower median selector source-to-sink Manhattan-distance proxy, with:

- Verified distinct implemented selector connectivity.
- Equivalent registered latency and useful throughput.
- No reduction in timing-closure count.
- No more than 5% increase in total \(DF_{\max}\).

### Secondary endpoints

- At least 10% lower median attributed selector-path delay.
- At least 10% lower routed selector wire-length proxy.
- Closure of at least two additional nominally matched seed labels.
- Projection-local versus global and layer-local contrasts.

Timing and routed-wire endpoints require validated extraction support. An unavailable endpoint cannot confirm a benefit.

**Falsification.** If a preserved hierarchy produces no qualifying physical improvement, the primary locality hypothesis is unsupported. If synthesis removes the intervention, classify treatment collapse. Physical floorplanning remains a separately preregistered extension.

## 1.5 H4 — Explicit INIT advantage

**Hypothesis.** An explicit immutable LUT organization provides a reproducible throughput-constrained resource advantage over the best competing ordinary storage family in at least one useful regime.

The primary domain is E01 and E05a.

For each workload, choose between INIT-P and INIT-S using the sealed structural predictor. For calibration workloads use predictions from complete-workload-group-out fitting. For validation workloads use the original sealed prediction.

The choice is made before inspecting that workload's actual implementation outcomes.

A primary INIT win requires:

1. Correct realization and numerical verification.
2. Timing and throughput qualification.
3. At least one feasible non-INIT competitor.
4. At least 5% lower median total \(DF_{\max}\) than the best feasible LOGIC, LUTRAM or BRAM alternative.
5. Positive producer-corrected incremental improvement when that metric is identifiable.
6. Support from at least two effective matched implementations with no contradictory decisive replication.

Report separately:

- INIT-P and INIT-S physical results.
- The predictor-selected INIT result.
- The retrospective best-INIT oracle.
- Incremental improvement of at least 5%, as a secondary storage-specific outcome.
- Cases in which a common consumer or wrapper compresses the total-cost difference.

Differences below the practical margin are ties for headline classification. Preserve raw differences.

**Falsification.** H4 is refuted within the declared domain if every evaluable configuration lacks a qualifying win and unresolved configurations cannot conceal one.

Where censoring prevents that conclusion, report **no demonstrated INIT advantage among evaluated configurations**.

A single architecture's failure does not establish a universal limitation of FPGA ROMs.

## 1.6 H5 — Heterogeneous assignment

**Hypothesis.** Projection-dependent storage assignment can improve the physical frontier of the integrated transformer under heterogeneous resource scarcity.

Compare the frozen optimizer output with the best feasible uniform assignment at the selected integrated width.

Success requires a verified mapping and either:

- At least 5% lower total \(DF_{\max}\) at equivalent complete-request throughput.
- A demonstrated throughput requirement that no qualified evaluated uniform implementation satisfies.

The primary optimizer comparison is seed-1 descriptive evidence. A general replication claim requires separately authorized matched repetitions.

**Falsification.** An infeasible optimized design, a selected uniform solution or an improvement below the threshold refutes the strong heterogeneous-advantage claim for the evaluated workload.

A correctly selected uniform solution may still support H1.

## 1.7 H6 — Integrated parallelism

**Hypothesis.** Output-parallel execution delivers a material improvement in verified end-to-end inference even after accounting for serial quantization, normalization, attention, vocabulary projection, pipeline overhead and communication.

Use the frozen 17-prompt-character plus 32-generated-character benchmark, common checkpoint, common qualified clock and matched storage family.

Before selecting \(P^*\), measure simulated cycle components for P1, P8, P16 and P32.

Define the optimistic projected Amdahl bound

\[
S_{\mathrm{ideal}}(P)=
\frac{C_1}
{C_{\mathrm{serial},1}+C_{\mathrm{parallelizable},1}/P}.
\]

The serial/parallelizable decomposition must be frozen from P1 FSM attribution before examining the P>1 comparison. Only the coefficient-issue and corresponding genuinely parallelizable accumulation work may receive the \(1/P\) factor.

The more detailed projected schedule must additionally account for parallel setup, drains, writeback and pipeline overhead.

Define realized core gain capture as

\[
G_{\mathrm{capture}}=
\frac{S_{\mathrm{core}}-1}
{S_{\mathrm{ideal}}(P^*)-1},
\]

when the denominator is positive.

### Primary thresholds

For a storage family:

- Median verified core generated-character throughput improvement of at least **1.5×**.
- At least **80%** of the projected ideal speedup gain captured.
- Median host-observed benchmark generated-character throughput improvement of at least **1.25×**.
- Exact numerical agreement and unchanged workload semantics.

Report improved projection-only throughput independently.

**Falsification.** Failure of a primary threshold refutes the combined strong acceleration claim for that family.

Missing matched hardware evidence leaves the board hypothesis unverified. Simulated cycle reduction remains a separately reportable architectural observation.

## 1.8 H7 — Divider and I5 packing mechanisms

**Hypothesis.** Divider implementation and LUT I5 treatment have separately identifiable effects on packed-cell population, potentially with an interaction.

The null for each response is a zero matched factorial contrast.

Qualification requires:

- Four valid full-chip treatment cells for an interaction.
- Verified treatment differences at the relevant stage.
- Reconciled packed populations.
- Sufficient attribution coverage.
- Consistent weightless controls for a divider-mechanism claim.

Identical normalized I5 treatments establish treatment collapse at that stage.

Historical two-build differences cannot confirm H7.

---

# 2. S0.2 — Canonical representation and checkpoint identity

## 2.1 Frozen model

| Quantity | Definition |
|---|---:|
| Transformer layers | 4 |
| Model dimension | 128 |
| Attention heads | 4 |
| Head dimension | 32 |
| Intermediate dimension | 256 |
| Vocabulary | 32 characters |
| Projections per layer | 7 |
| Projection count | 28 |
| Macro dimensions | 64 inputs × 32 outputs |
| Trits per macro | 2,048 |
| Macros per layer | 80 |
| Total macros | 320 |
| Total projection trits | 655,360 |
| Ordinary encoded projection bits | 1,310,720 |
| Training maximum position | 128 |
| FPGA execution limit | 160 processed positions |

The 160-position execution capability is an engineering boundary. Quality claims beyond the trained context require separate justification.

Embeddings, normalization parameters, scales, rotary tables, mutable KV storage and the tied vocabulary head are outside the projection-weight count.

## 2.2 Tensor order

Stored exported projection tensors have shape \([J,I]\).

The logical computation tensor is

\[
W_{i,j}=\operatorname{sign}(\mathrm{stored}_{j,i}).
\]

Validate finite values, exact ternarity and common nonzero magnitude separately for every trained projection. Preserve that magnitude as its weight scale.

| Projection | \(I\) | \(J\) | Trits | Macros | Macro offset \(m_p\) | Scale index |
|---|---:|---:|---:|---:|---:|---:|
| q | 128 | 128 | 16,384 | 8 | 0 | 0 |
| k | 128 | 128 | 16,384 | 8 | 8 | 1 |
| v | 128 | 128 | 16,384 | 8 | 16 | 2 |
| o | 128 | 128 | 16,384 | 8 | 24 | 3 |
| gate | 128 | 256 | 32,768 | 16 | 32 | 4 |
| up | 128 | 256 | 32,768 | 16 | 48 | 5 |
| down | 256 | 128 | 32,768 | 16 | 64 | 6 |

Canonical order is layer 0 through 3, projection in table order, increasing input index, increasing output index.

\[
o_{\mathrm{logical}}=163840\ell+2048m_p+iJ+j.
\]

## 2.3 Macro order

\[
\begin{aligned}
g_c&=J/32,\\
i_r&=\lfloor i/64\rfloor,\\
c_m&=\lfloor j/32\rfloor,\\
m&=80\ell+m_p+i_rg_c+c_m,\\
r&=i\bmod64,\\
c&=j\bmod32,\\
a_m&=32r+c,\\
o_{\mathrm{macro}}&=2048m+a_m.
\end{aligned}
\]

The legacy serial controller uses

```systemverilog
macro_i = mbase + (i >> 6) * (n_out >> 5) + (j >> 5);
waddr   = {i[5:0], j[4:0]};
```

The macro index is nine bits. The within-macro address is eleven bits. Only macro indices 0–319 are legal.

The logical tensor stream and the controller's macro stream are distinct permutations and must have distinct digest names.

## 2.4 Trit encoding

| Value | Code | Bit 0 | Bit 1 |
|---|---|---:|---:|
| 0 | `00` | 0 | 0 |
| +1 | `01` | 1 | 0 |
| −1 | `10` | 0 | 1 |
| Illegal | `11` | 1 | 1 |

The code is decoded explicitly. Generic signed two-bit arithmetic is prohibited.

\[
\mathrm{word}[2k+1:2k]=\operatorname{code}(w_k).
\]

Lane zero occupies the least significant pair.

The sequence \([0,+1,-1,0]\) must encode as `8'h24`.

### Illegal-data policy

- Reject illegal codes, out-of-range integers, malformed hex, nonfinite values and unexpected shapes before narrowing.
- Masking an invalid source integer into a valid code is prohibited.
- Simulation assertions reject `11`, `X` and `Z` on accepted coefficient data.
- A malformed request uses the recoverable per-transaction error protocol in §3.7.
- An illegal stored coefficient sets a fatal sticky diagnostic, suppresses the affected numerical result, terminates affected outstanding work through the defined fatal protocol and requires reset.
- A trained all-zero projection requires an explicit format and scale declaration.
- Deliberately degenerate diagnostic images have separate image identifiers.

## 2.5 Digests

Use SHA-256 represented by 64 lowercase hexadecimal characters.

### Logical coefficient digest

`logical_trits_sha256` covers the canonical stream of unsigned single-byte codes 0, 1 and 2.

There are no separators, length fields or padding bytes in that stream.

`logical_layout_sha256` separately covers the ordered tensor names, dimensions and coordinate ranges.

For subsets, the logical digest covers only the selected useful coefficients in their declared order.

### Legacy controller-image digest

`weights_hex_sha256` covers the macro-order coefficient image with:

- One lowercase ASCII digit `0`, `1` or `2` per line.
- LF after every digit, including the final digit.
- No prefix, spaces, blank lines or BOM.

### Physical image digest

`physical_image_sha256` covers a canonical physical-image manifest containing:

- Schema and encoding versions.
- Logical coefficient identity.
- Schedule and physical permutation.
- \(I,J,N,P\), including segment descriptors where applicable.
- Ordered bank identities.
- Useful and allocated depths and widths.
- Lane and bit ordering.
- Padding.
- Absolute coordinate mapping or explicit permutation digest.
- Generated payload hashes.
- Primitive initialization and parity conventions.
- Replication and sharing.

Use UTF-8 canonical JSON, sorted keys, compact separators, ordered arrays and integer geometry fields. Exclude timestamps, absolute paths and machine names.

Each delivered file also has its own byte-for-byte digest.

A matched comparison requires identical logical coefficients. Physical image digests can differ.

## 2.6 Reproduced checkpoint anchors

The following are **measured-software inventory**, independently reproduced during reconciliation from the checkpoint files at the stated review revision.

| Checkpoint | Useful trits | Nonzeros |
|---|---:|---:|
| Primary | 655,360 | 430,398 |
| Sparse | 655,360 | 339,896 |
| Regression | 655,360 | 438,947 |

### Primary checkpoint

```text
model_sha256
ead5edb40f4f704d510655f600e2a80d580ff67998b0cdf757a75bb3a911f900

vocab_sha256
880fd55c1f3fd5873fdd71ea2aa930f4f32236280cd99d8599b3a882630defb8

logical_trits_sha256
e8c58cbdd182134072e20468518c099a765675756b5879d1e4b3e801fb706a00

weights_hex_sha256
964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b
```

### Sparse checkpoint

```text
model_sha256
cdf1978c7961111e2729db0a34358597653c4f4658a61eae3bf63505b757ae2f

vocab_sha256
880fd55c1f3fd5873fdd71ea2aa930f4f32236280cd99d8599b3a882630defb8

logical_trits_sha256
8c8310a53016d1aa547ee1ac0f2dea77d319467ab24343c78f6cdd1385be8ed2

weights_hex_sha256
cc5793cfe881e8f21c4414e89865a492740d3e294950b77e0405f7dc02a3eba2
```

### Regression checkpoint

```text
model_sha256
5fe9a0c0e2d3e84ce23a9d8fa49d2a81c37eae1541b1dad6231bb1e988eed274

vocab_sha256
07e9366911261d2ad0606767fab4cf7f0b0d66a497cf63c545a3751857e93765

logical_trits_sha256
e8ec0419a2c6b87565a98dadfdf8ae5369fd5920bdc6785e2a7f079f9bbdf575

weights_hex_sha256
3be1db7d52365fae1750eaeb7681d3b1c64eb455ff19a41e3d528c3c44af591c
```

### Independent reproduction script

The following standard-library Python decoder is the reference inventory check. Run from the repository root with assertions enabled.

```python
from pathlib import Path
import hashlib
import json
import math
import struct

sha = lambda b: hashlib.sha256(b).hexdigest()

for suffix in ("", "_sparse", "_regression"):
    p = Path("model/checkpoint" + suffix)
    b = (p / "model.safetensors").read_bytes()
    h = 8 + int.from_bytes(b[:8], "little")
    meta = json.loads(b[8:h])

    L, M = bytearray(), bytearray()

    for ell in range(4):
        for s in ("q", "k", "v", "o", "gate", "up", "down"):
            a = "self_attn" if len(s) == 1 else "mlp"
            I = 256 if s == "down" else 128
            J = 256 if s in ("gate", "up") else 128

            t = meta[f"model.layers.{ell}.{a}.{s}_proj.weight"]
            lo, hi = t["data_offsets"]

            assert t["dtype"] == "F32"
            assert t["shape"] == [J, I]
            assert 0 <= lo < hi <= len(b) - h
            assert hi - lo == 4 * I * J

            x = struct.unpack_from(f"<{I * J}f", b, h + lo)
            u = max(x)

            assert math.isfinite(u)
            assert u > 0
            assert set(x) == {-u, 0.0, u}

            c = bytes(
                {0.0: 0, u: 1, -u: 2}[x[j * I + i]]
                for i in range(I)
                for j in range(J)
            )
            L.extend(c)

            for r in range(0, I, 64):
                for k in range(0, J, 32):
                    for i in range(r, r + 64):
                        M.extend(c[i * J + k:i * J + k + 32])

    assert len(M) == len(L) == 655360
    H = b"".join(bytes((48 + v, 10)) for v in M)

    print(
        p,
        sha(b),
        sha((p / "vocab.json").read_bytes()),
        sha(L),
        sha(H),
        len(L) - L.count(0),
    )
```

The official artifact shall package this decoder independently of the DUT emitter and compare all returned values against the anchors.

The existing regression golden manifest records the primary `weights_hex_sha256` despite naming the regression checkpoint. That mismatch must be repaired before its use in publication verification.

These anchors establish software coefficient identity only.

## 2.7 Auxiliary model state

| Payload | Required shape or size |
|---|---|
| Embedding and tied vocabulary head | \(32\times128\) Q16 words |
| Normalization | Four groups of \(128+128+128+256\), followed by 128 words |
| Cosine | \(160\times16\) words |
| Sine | \(160\times16\) words |
| Exponential | 257 words |
| Projection scales | 28 words |
| Mutable KV | Two memories of \(4\times160\times128\) signed 32-bit words |
| Vocabulary | Exact ordered 32-symbol `itos` |
| Architecture constants | Rotary parameters, attention scale, epsilon and execution limit |

All model-dependent auxiliary values receive independent payload digests.

Q16 hex files contain eight lowercase hex digits per two's-complement word. An already-quantized embedding must not be quantized a second time.

Bind KV geometry, initialization policy, address mapping and request-level invalidation semantics.

## 2.8 Golden generation

Generate goldens independently for each checkpoint using explicit input paths and attempt-local outputs.

Each golden must bind:

- Model, configuration, vocabulary and training metadata.
- Logical and controller-image coefficient digests.
- Auxiliary payload hashes.
- Exact fixed-point reference revision.
- Prompt IDs and generation length.
- Expected generated IDs.
- Every signed logit word in processing order.
- SHA-256 of the little-endian encoded logit stream.

Missing fields or inconsistent identity refuse validation.

The publication path must eliminate permissive missing-hash acceptance and shared-weight-digest generation across checkpoints.

---

# 3. S0.3 — Access and streaming contracts

## 3.1 Common transaction interface

The architectural interface is logically equivalent to:

```systemverilog
input  logic                  clk;
input  logic                  rst_n;

input  logic                  req_valid;
output logic                  req_ready;
input  logic [ADDR_W-1:0]     req_addr;
input  logic [TAG_W-1:0]      req_tag;

output logic                  rsp_valid;
input  logic                  rsp_ready;
output logic [2*P-1:0]        rsp_trits;
output logic [TAG_W-1:0]      rsp_tag;
output logic                  rsp_error;
output logic [ERR_W-1:0]      rsp_error_code;

output logic                  diagnostic_error;
output logic                  fatal_error;
```

Compute transactions additionally carry activation data, segment identity, projection identity, group identity, first and last flags.

Unsupported or out-of-range addresses must remain detectable before truncation at the external interface.

Use

\[
\operatorname{aw}(x)=\max(1,\lceil\log_2x\rceil).
\]

No negative-width signal may elaborate at P1 or depth one.

## 3.2 Aligned access family A

A request address represents a packed word index.

Legal full-word requests satisfy

\[
0\le w<\lfloor N/P\rfloor.
\]

\[
\operatorname{rsp}[2k+1:2k]=C[wP+k],
\quad 0\le k<P.
\]

Here \(C\) is the schedule-specific coefficient stream.

\[
W=2P,\qquad
D_w=\lceil N/P\rceil.
\]

The native storage address width is \(\operatorname{aw}(D_w)\).

All primary aligned workloads satisfy \(N\bmod P=0\).

The aligned storage response has \(L_r=1\) and II=1.

The primary aligned family excludes arbitrary-base rotation, independent replicated per-lane reads and unnecessary extra padding words.

### Tail diagnostics

For non-divisible images:

- Allocate the final physical word.
- Zero-pad unused lanes.
- Reject full-word access to a partial final word.
- Permit a separately identified masked-tail interface with explicit valid-lane accounting.

Masked-tail observations are excluded from ordinary full-word comparisons.

## 3.3 Unaligned access family U

A request address denotes the first logical trit.

\[
0\le a\le N-P,\qquad
w=\lfloor a/P\rfloor,\qquad r=a\bmod P.
\]

Read packed words \(w\) and \(w+1\) when needed.

\[
\operatorname{rsp}=
\left(\{\mathrm{word}[w+1],\mathrm{word}[w]\}\gg2r\right)
\bmod2^{2P}.
\]

All primary U implementations use even/odd word striping.

| Bank | Stored words | Local address for base word \(w\) |
|---|---|---|
| Even | \(0,2,4,\ldots\) | \(\lceil w/2\rceil\) |
| Odd | \(1,3,5,\ldots\) | \(\lfloor w/2\rfloor\) |

Implement the even-bank address using widened arithmetic,

\[
a_{\mathrm{even}}=(w\gg1)+(w\bmod2).
\]

The odd-bank address is \(w\gg1\).

For \(r=0\), disable the unnecessary high-word read. A nonexistent high-word read must never index outside the allocated bank.

Register the base-word parity and shift offset alongside memory outputs.

1. Stage 1 registers both bank outputs and required alignment metadata.
2. Stage 2 restores low/high word order and registers the aligned result.

\(L_r=2\), II=1.

No implicit modulo wrap is permitted.

Account for incrementers, bank enables, ordering, shifters and registers in every arm.

At P1, retain this pipeline for equivalence tests and exclude it from unaligned-overhead claims.

## 3.4 Transfer and latency semantics

A request transfers when

```text
rst_n && req_valid && req_ready
```

A response transfers when

```text
rst_n && rsp_valid && rsp_ready
```

A one-stage storage read accepted at a rising edge produces its registered response after that edge, available for sampling at the next edge.

Latency counts advancing register stages, including the accepting edge.

| Path | Minimum advancing stages |
|---|---:|
| Aligned storage | 1 |
| Unaligned storage | 2 |
| Aligned OP MAC update | 2 |
| Unaligned OP MAC update | 3 |
| Aligned IP registered reduction | \(1+\max(1,\log_2P)\) |
| Unaligned IP registered reduction | \(2+\max(1,\log_2P)\) |

Additional accumulator, selector, writeback and serialization stages must appear explicitly in the transaction manifest.

## 3.5 Backpressure and bubbles

The reference implementation uses a globally stalled pipeline.

```systemverilog
advance   = !out_valid || out_ready;
req_ready = rst_n && advance && !fatal_error;
```

A recoverable diagnostic must never gate `req_ready`.

When `advance` is false:

- Valid stages hold.
- Data, tags and all control metadata hold.
- Memory output stages hold through legal enables or equivalent registers.
- Accumulator and writeback state hold.
- No transaction is counted twice.

When `advance` is true:

- Advance matching metadata and coefficients together.
- Inject a bubble when no request transfers.
- Update computation only for the corresponding valid, non-error transaction.

Sources hold valid payloads stable until acceptance. Sinks observe stable valid responses until transfer.

An elastic alternative requires a separate equivalence-qualified series.

## 3.6 Reset

The computation interface uses active-low reset.

Reset clears:

- Every valid bit.
- Diagnostic and fatal state.
- Outstanding transaction ownership.
- Accumulator ownership.
- Transaction counters.

Reset suppresses transfers and discards in-flight transactions. No pre-reset response may survive reset release.

Immutable memory need not be rewritten. KV contents must be invalidated so that a new request cannot read stale positions.

Board reset deassertion must be synchronized independently into every active clock domain.

## 3.7 Request errors and fatal stored-data errors

### Recoverable request errors

Examples include invalid addresses, unsupported masks, malformed projection metadata and illegal full-word tails.

For each accepted invalid request:

1. Preserve the request tag.
2. Inject an ordered error response into the ordinary response pipeline.
3. Assert `rsp_valid` and `rsp_error`.
4. Set a precise `rsp_error_code`.
5. Return a deterministic zero data payload without declaring a numerical result.
6. Suppress every accumulator and writeback effect of that transaction.
7. Set the sticky `diagnostic_error`.
8. Continue accepting later valid transactions subject to ordinary backpressure.

The error response has the same advancing latency as an ordinary response in that implementation.

Diagnostic state may be cleared by reset or an explicit diagnostic-clear transaction. Its persistence has no effect on request readiness.

### Fatal stored-data errors

An observed illegal stored coefficient invokes fatal recovery.

- Suppress the affected computation.
- Provide an identifiable fatal error response when the prior response sequence permits it.
- Cancel younger outstanding transactions under the documented fatal flush protocol.
- Latch `fatal_error`.
- Refuse new requests until reset.
- Invalidate the affected projection or model request.

The scoreboard must distinguish fatal cancellations from ordinary lost responses.

An illegal coefficient cannot silently produce a valid zero contribution.

### Acceptance

Demonstrate a valid-invalid-valid sequence without reset, including output backpressure during the error response.

Demonstrate fatal-code detection, suppression of affected numerical output and successful reset recovery.

---

# 4. S0.4 — Computation contract

## 4.1 Primary schedule OP

For

\[
y_j=\sum_{i=0}^{I-1}W_{i,j}x_i,
\]

one OP transaction supplies

\[
\{W_{i,gP+k}\mid0\le k<P\}.
\]

One signed activation \(x_i\) is broadcast to \(P\) independent accumulators.

```text
for each projection segment in manifest order:
    for each output group g in increasing order:
        establish accumulator ownership
        for each input i in increasing order:
            issue W[i, g*P : g*P+P]
            associate activation, segment, group, i, first and last
        drain outstanding contributions
        commit the complete group
    dequantize and write outputs in increasing output order
```

Overlapping group drain and issue is permitted if the prior final result cannot be overwritten and the next group's first contribution explicitly initializes the corresponding accumulator.

The OOC reference supports \(P=1,2,4,8,16,32,64,128\) for legal shapes.

The integrated implementation requires simulation at P1, P8, P16 and P32.

For \(P\mid J\),

\[
w_{\mathrm{OP}}(g,i)=gI+i,
\]

\[
C_{\mathrm{OP}}[P(gI+i)+k]
=\operatorname{code}(W_{i,gP+k}).
\]

Concatenate projections using their declared word bases.

At \(P>32\), gather adjacent output-column macros at the same logical input row.

\[
m_k=
80\ell+m_p+
\lfloor i/64\rfloor(J/32)+
\lfloor(gP+k)/32\rfloor.
\]

The within-macro row remains \(i\bmod64\).

A raw linear increment through the legacy macro image cannot implement a general P64 or P128 OP transaction.

## 4.2 Secondary schedule IP

For \(P\mid I\), fetch

\[
\{W_{gP+k,j}\mid0\le k<P\}.
\]

Supply independently indexed activations and compute

\[
d_{g,j}=\sum_{k=0}^{P-1}W_{gP+k,j}x_{gP+k},
\]

\[
y_j=\sum_{g=0}^{I/P-1}d_{g,j}.
\]

The physical word order is

\[
w_{\mathrm{IP}}(j,g)=j(I/P)+g.
\]

The packed coefficient stream is

\[
C_{\mathrm{IP}}[P(jI/P+g)+k]
=\operatorname{code}(W_{gP+k,j}).
\]

Use a balanced pipelined binary reduction tree with one registered level per reduction level. Retain one registered contribution stage at P1.

Charge activation banking, delivery, routing and registers to IP.

Compare OP and IP using complete-projection throughput and their respective realized activation costs.

## 4.3 Numerical widths

### Integrated contract

The model quantizer emits

\[
-127\le q_i\le127.
\]

The largest fan-in has the bound

\[
|\mathrm{acc}|\le256\cdot127=32512.
\]

The direct FPGA accumulation width is 32 signed bits.

The common integer dot product must agree with the bounded two-pass integer reference.

### OOC stress contract

The A-bit interface accepts the entire two's-complement range,

\[
-2^{A-1}\le x_i\le2^{A-1}-1,
\qquad A\in\{2,4,8\}.
\]

Sign-extend before negation. In particular, a negative trit applied to \(-128\) produces \(+128\).

The minimum safe general accumulator width is

\[
B_{\min}=1+\left\lceil\log_2(F2^{A-1}+1)\right\rceil.
\]

A conservative width is

\[
B_{\mathrm{safe}}=A+1+\lceil\log_2F\rceil.
\]

For \(A=8,F=256\), the full-range stress bound requires 17 signed bits.

All primary arms use 32-bit final accumulation.

The IP contribution width may be \(A+1\), with reduction level \(h\) using \(A+1+h\) bits before extension into the final accumulator.

Narrow-accumulator optimization is a separate treatment.

## 4.4 Streaming MAC correction

The historical `weight_unit_p.sv`, `ternary_mac_p.sv` and generated `p_storage` wrapper require correction.

The implementation must:

- Capture activation and metadata on request transfer.
- Register storage output and propagate matching validity.
- Delay activation, tag, group, first and last through the identical advancing stages.
- Compute using matching weight and activation data.
- Update state exclusively on valid non-error computation.

The mandatory regression issues distinct A, B and C transactions on consecutive edges with different addresses, signs and activations.

The historical defective behavior must fail through activation misalignment or invalid output. The corrected implementation must pass without artificially holding inputs for an extra edge.

Include an intermediate stall and reset with outstanding requests.

## 4.5 Q16.16 arithmetic and overflow audit

The mathematical reference follows `fpga/fixed.py`.

For signed Q16.16 inputs,

\[
a_{\max}=\max_i|h_i|.
\]

If \(a_{\max}=0\), set all quantized activations to zero.

Otherwise,

\[
q_i=\operatorname{clip}_{[-127,127]}
\left(
\operatorname{div\_round}(127h_i,a_{\max})
\right).
\]

After accumulation,

\[
y_j^{Q16}=
\operatorname{shr}_{16}
\left(
\operatorname{div\_round}
(\mathrm{acc}_j s_w a_{\max},127)
\right).
\]

Here \(s_w\) is the stored Q16.16 scale.

`div_round` and `shr` round to nearest, ties away from zero.

Preserve:

- Intermediate multiplication order.
- Division before final right shift.
- Existing signed 64-bit intermediate semantics.
- Signed 32-bit Q16 output representation.
- Reachable zero-denominator behavior.
- Exact embedding, normalization and output-head behavior.

The floating-point training/export path's NumPy `rint` convention remains a separate numerical path.

### Independent width-limited oracle

The testbench must run both a widened mathematical oracle and an explicitly width-limited oracle.

For width \(b\),

\[
\operatorname{wrap}_b(x)=
((x+2^{b-1})\bmod2^b)-2^{b-1}.
\]

Implement reference helpers equivalent to:

```python
def wrap(x, bits):
    return ((x + (1 << (bits - 1))) % (1 << bits)) - (1 << (bits - 1))

def wrap64(x):
    return wrap(x, 64)

def wrap32(x):
    return wrap(x, 32)

def trunc_div(n, d):
    if d == 0:
        return 0
    q = abs(n) // abs(d)
    return -q if (n < 0) != (d < 0) else q

def div_r64(n, d):
    n, d = wrap64(n), wrap64(d)
    if d == 0:
        return 0
    if d < 0:
        n, d = wrap64(-n), wrap64(-d)
    half = d >> 1
    if n >= 0:
        return wrap64(trunc_div(wrap64(n + half), d))
    mag = wrap64(wrap64(-n) + half)
    return wrap64(-trunc_div(mag, d))

def shr16_rtl(n):
    n = wrap64(n)
    mag = (abs(n) + 32768) & ((1 << 64) - 1)
    q = wrap32(mag >> 16)
    return wrap32(-q if n < 0 else q)

def dequant_rtl(acc, scale, amax):
    p = wrap64(wrap32(acc) * wrap32(scale))
    p = wrap64(p * wrap32(amax))
    return shr16_rtl(div_r64(p, 127))
```

Apply the actual RTL's signed/unsigned semantics at every intermediate assignment, including absolute-value and square-root operations. Implement separate unsigned division for the square-root caller.

Compare:

1. Widened mathematical results.
2. Width-limited oracle results.
3. Exact RTL results.

Record intermediate overflow, minimum-signed-value handling, narrowing and rounding differences separately.

Reachable overflow that changes mathematical behavior blocks an unqualified mathematical-equivalence claim. A repaired arithmetic contract requires fresh reference, golden and implementation identities.

## 4.6 Complete projection behavior

Projection execution begins with the first accepted operation of activation preparation and ends when every dequantized result is visible to its destination.

Require:

- Correct layer, projection, dimensions, scale and destination.
- Maximum-magnitude reduction.
- Activation quantization.
- Activation storage and delivery.
- Correct weight transactions.
- Accumulator initialization and final contribution.
- Drain of outstanding requests.
- Ordered writeback.
- Completion after the last visible write.

Ideal OP weight issues are \(I(J/P)\).

Ideal IP weight issues are \(J(I/P)\).

| \(P\) | Projected ideal projection-weight issues per processed position |
|---:|---:|
| 1 | 655,360 |
| 8 | 81,920 |
| 16 | 40,960 |
| 32 | 20,480 |
| 64 | 10,240 |
| 128 | 5,120 |

These counts exclude quantization, dequantization, attention, normalization, head execution, drains and communication.

The corrected P1 engine must support one useful projection-weight issue per advancing cycle. The historical alternating-cycle schedule remains a regression reference.

## 4.7 Full-model preservation

The primary integrated implementation preserves:

- All four layers and all 28 projections.
- RMS normalization.
- Rotary embeddings.
- Causal attention and mutable per-layer KV state.
- Squared-ReLU gated MLP.
- Tied vocabulary output head.
- Greedy lowest-index tie breaking.
- Q16.16 behavior.

The authenticated design cannot use a reduced layer count.

DSPs, multipliers and RAMs in surrounding computation remain permitted and must be counted by actual function.

## 4.8 Parallelism and divider decision

The primary integrated series retains the same bit-exact sequential general divider and square-root division organization at P1 and every P>1 width.

Quantization and dequantization remain serial in this series.

This isolates output-parallel coefficient consumption and exposes the actual serial bottleneck.

Before Gate C, report P1/P8/P16/P32 simulated cycles for every exclusive category in §11.7, including:

- Division calls and active division cycles by operation.
- Quantization and dequantization.
- Projection issues and drains.
- Attention and normalization.
- Vocabulary head.
- Communication and output stalls.

Also provide a projected sensitivity analysis for 2, 4, 8 and \(P\) bit-exact divider lanes with corresponding arithmetic and routing costs.

A physically parallel divider design requires a separate matched series. A changed reciprocal, approximate divider or rounding rule requires a new numerical series and renewed model-quality evaluation.

---

# 5. S0.5 — Storage and computation implementations

## 5.1 Common implementation requirements

The five ordinary realization identifiers are:

```text
lut_init
lut_init_single
logic_inferred
lutram
bram
```

They represent four principal storage families. INIT has two organizations.

Additional identifiers are:

```text
storage_free
constant_compute
bram_compressed
hybrid
```

Historical labels remain in the historical namespace.

All matched ordinary implementations use identical:

- Logical coefficients and legal address domain.
- Schedule and useful width.
- Response latency and II.
- Stall, reset and error behavior.
- Arithmetic and accumulation widths.
- Activation stimulus and observable result boundary.
- Clock, device, package and implementation treatment.

Record requested and realized storage separately.

Every implementation records useful coefficients, allocated bits, logical and physical ports, widths, depths, replicas, selection topology, register boundaries and technology-specific inference directives.

## 5.2 Explicit INIT-P

Generate one actual `LUT6_2` for each lane and 32-word depth group.

\[
G_P=\lceil D_w/32\rceil,
\qquad
L_P=P\lceil D_w/32\rceil.
\]

For lane \(k\), group \(b\) and local address \(t\),

\[
\begin{aligned}
\mathrm{INIT}[t]&=C[(32b+t)P+k]_0,\\
\mathrm{INIT}[32+t]&=C[(32b+t)P+k]_1.
\end{aligned}
\]

Unused entries are zero.

```systemverilog
.I0(word_addr[0]),
.I1(word_addr[1]),
.I2(word_addr[2]),
.I3(word_addr[3]),
.I4(word_addr[4]),
.I5(vcc),
.O5(bit0),
.O6(bit1)
```

Absent low address pins are tied to zero.

Use a kept VCC source in the primary paired treatment. Literal-high I5 is an E20 factor.

The result is `{O6,O5}`.

Use a balanced depth selector. No selector is charged for a direct connection.

Count independent bank padding explicitly.

## 5.3 Explicit INIT-S

Generate two single-output `LUT6` coefficient planes per lane and 64-word group.

\[
G_S=\lceil D_w/64\rceil,
\qquad
L_S=2P\lceil D_w/64\rceil.
\]

For each plane \(p\in\{0,1\}\),

\[
\mathrm{INIT}_{b,k,p}[t]
=C[(64b+t)P+k]_p.
\]

Connect address bits 0–5 to the corresponding LUT inputs, zero-extending absent pins.

Both planes use the LUT's ordinary six-input output.

Permit dedicated MUXF7/MUXF8 selection where physically legal. Report the actual mapped selector structure and dedicated-mux occupancy.

INIT-S is a required implementation treatment throughout E01, E02, E03, E05a and E06.

For depths divisible by 64, the two explicit organizations have equal theoretical coefficient-leaf counts. Their depth-group counts and selector opportunities differ.

### Structural expectations for \(N=2048\)

| \(P\) | \(D_w\) | INIT-P leaves | INIT-S leaves | INIT-P groups | INIT-S groups |
|---:|---:|---:|---:|---:|---:|
| 1 | 2,048 | 64 | 64 | 64 | 32 |
| 2 | 1,024 | 64 | 64 | 32 | 16 |
| 4 | 512 | 64 | 64 | 16 | 8 |
| 8 | 256 | 64 | 64 | 8 | 4 |
| 16 | 128 | 64 | 64 | 4 | 2 |
| 32 | 64 | 64 | 64 | 2 | 1 |
| 64 | 32 | 64 | 128 | 1 | 1 |
| 128 | 16 | 128 | 256 | 1 | 1 |

These are projected structural expectations before independent bank padding and technology mapping.

### Required INIT audit for both organizations

1. Walk the unique reachable hierarchy from the selected top.
2. Identify every coefficient leaf by bank, lane, group and plane.
3. Check the exact expected source count.
4. Verify all address pins and unused ties.
5. Verify I5 treatment where applicable.
6. Verify output-to-lane connectivity.
7. Decode all useful coefficients and padding.
8. Check selector reachability.
9. Confirm the prescribed primitives survive synthesis.
10. Follow split and duplicated descendants.
11. Establish physical bindings and source-pair status where applicable.
12. Establish implemented logical equivalence.

A behavioral expression that reproduces INIT behavior cannot qualify as an explicit primitive realization.

For ordinary nondegenerate images, unexpected disappearance of prescribed coefficient leaves is a realization mismatch. Degenerate optimization diagnostics retain their own status.

## 5.4 LOGIC

Generate a behavioral ROM with one common packed word address and an identical \(D_w\times2P\) payload.

Use a packed case table or a combinational read-only array constrained to ordinary logic.

Register the read result at the common storage boundary.

Permit compiler simplification, sharing, constant output removal and technology-selected dual-output logic.

Require:

- No explicit coefficient LUT6_2 source instances.
- No coefficient BRAM or LUTRAM inference.
- Ordinary-logic implementation evidence.
- Exact coefficient behavior.

Record LUT types, logic sharing, mux levels and constant outputs.

For every arm, report post-synthesis and placed consumer-cone size, including add/subtract logic, sign decode, carry resources and removed paths.

A constant-propagated consumer is a legitimate realized consequence of the family. It must be exposed in the mechanism analysis.

## 5.5 LUTRAM

Use one logical packed read per aligned transaction.

Asynchronous distributed-memory outputs feed the common response register.

Accept verified RAM32M, RAM64M, RAM32X1S/D, RAM64X1S/D or an equivalently verified distributed-memory realization.

Record:

- Primitive mode and initialization.
- Required SLICEM positions.
- Width/depth decomposition.
- Read and write ports.
- Address-sharing restrictions.
- Replicated, blocked and unused capacity.

If immutable distributed memory is optimized into ordinary logic, prefer explicit initialized primitives or a separately identified inference-preservation treatment.

Any write-capable physical realization must have permanently disabled architectural writes and independently verified immutability.

Artificial feedback reads and useful extra bandwidth are prohibited.

A LOGIC implementation cannot qualify as LUTRAM.

## 5.6 BRAM

### Aligned realization

Use initialized synchronous packed-word memory.

```systemverilog
(* ram_style = "block", rom_style = "block" *)
logic [2*P-1:0] mem [0:WORDS-1];

initial $readmemh(WORD_HEX, mem);

always_ff @(posedge clk)
    if (advance && read_enable)
        trit_pack <= mem[word_addr];
```

Require:

- Exactly sized ordinary packed words.
- One useful synchronous read interface.
- No feedback write.
- No variable shifter before the memory-output register.
- No independent per-trit read ports.
- No extra aligned padding word for divisible \(N\).
- No unmatched extra BRAM output stage.

Actual RAMB realization is mandatory.

### Geometry

| Primitive | Candidate depth × physical width modes |
|---|---|
| RAMB18E1 | \(16384\times1,\ 8192\times2,\ 4096\times4,\ 2048\times9,\ 1024\times18,\ 512\times36\) |
| RAMB36E1 | \(32768\times1,\ 16384\times2,\ 8192\times4,\ 4096\times9,\ 2048\times18,\ 1024\times36,\ 512\times72\) |

The widest modes require simple-dual-port operation.

Enumerate legal simultaneous-port, parity and output-register configurations. Report useful payload width separately from physical mode width.

Validate data initialization and `INITP` parity mapping when parity bits carry coefficients.

A 72-bit simple-dual-port read cannot be counted as two independent 72-bit reads.

### First synthesis gate

The first deferred BRAM implementation must be PILOT7 with \(N=2048,P=8\), giving a 256-word × 16-bit memory.

Inspect actual memory ports after `memory_dff` and before technology mapping. Audit final RAMB ports and contents.

Require:

- One useful synchronous read.
- No unintended third read.
- No useful write.
- At least one realized RAMB primitive.
- Exact decoded image.
- Correct response latency and stalls.

Only following this pass may P32, P64 and P128 BRAM expansion proceed.

If inference fails, preserve the failure and introduce explicit RAMB initialization under a new realization identity. Apply a consistent realization across matched seed treatments.

## 5.7 FREE control

FREE replaces coefficient storage with an independent dynamic trit producer.

Retain:

- Request and valid/ready schedule.
- Activation delivery.
- Weight-response registers.
- Sign decode and arithmetic.
- Accumulator and result ownership.
- Observation and backpressure.
- Comparable address/control activity.

The producer occupies a separate preserved hierarchy with independent source attribution.

It must provide a complete legal \(P\)-trit word on every accepted advancing stream cycle. Its state advances on accepted requests. It must support independently controlled coefficients and a deterministic seeded stream containing all legal values with continuing lane transitions.

A serial configuration path may initialize the producer. Serial loading of every operating-cycle word is prohibited.

The verification stream must demonstrate consecutive distinct coefficient words, activity on every lane and both nonzero signs.

Report the producer's physical vector \(p\) separately.

Define the corrected surrounding-control vector

\[
b=r(\mathrm{FREE})-p.
\]

Every subtraction involving FREE must use this correction and the same physical stage.

### Shared FREE envelope

For the ordinary aligned OOC sweep, use one runtime-configurable FREE implementation per \(P,A,\) schedule, clock, reservation and wrapper treatment.

The primary OP harness uses an address and segment-control envelope supporting the largest assigned OOC image, T164.

All matching complete implementations use the same external control envelope. Native storage index widths and bounds remain technology-specific and are charged to storage/address generation.

Program the active shape and segment lengths at runtime. Verify that the same FREE implementation reproduces the required transaction schedule for every reused workload.

Reuse requires identical synthesized control and consumer identity, implementation seed, wrapper and constraint treatment. Otherwise instantiate a separate matched control and record the resulting budget change.

## 5.8 Storage-only observation

The storage-only boundary excludes MAC arithmetic.

Capture every \(2P\)-bit response into a preserved register bank.

Required modes:

- Continuous stream.
- Snapshot at a selected completed transaction.
- Deterministic serial scan of every captured bit.

Every useful output bit must be individually recoverable through the observation path.

Parity-only, checksum-only and truncated observation paths are insufficient.

Check connectivity from each useful response bit to preserved state and scan output after synthesis.

## 5.9 Compute-output observation and IO

For OP, capture all \(P\) final signed 32-bit accumulator values into a preserved result bank at a legal group-completion boundary.

For IP, capture the complete corresponding signed 32-bit result and associated group identity.

Provide:

- Stream mode with no compulsory serial drain during the measured continuous-issue interval.
- Snapshot mode at a selected completed group.
- Scan mode reading captured result words in ascending lane and bit order.
- Verification of every result bit and tag.
- Explicitly registered external inputs and outputs.
- Identical observation control for matched computation arms.

The scan chain must not become the normal consumer bottleneck. Stream and scan modes are mutually exclusive.

Charge all capture registers, scan multiplexers and control state to the total implementation.

Report observation resources separately, including:

- LUT and FF counts.
- Fanout.
- Critical paths associated with stimulus or observation.
- Proportion of total physical demand.

The constrained primary OOC wrapper uses clock R4, stimulus V18 and the eight approved LED probe pins in §11.1.

Classify IO-limited, wrapper-limited and internal datapath timing separately. An IO-limited failure cannot establish a weight-storage or arithmetic bottleneck.

## 5.10 Constant-coefficient arithmetic

For each output,

\[
y_j=\sum_{i:W_{i,j}=+1}x_i-
\sum_{i:W_{i,j}=-1}x_i.
\]

Zero coefficients generate no arithmetic contribution.

The reference implementation uses sign-specialized balanced adder trees, registered outputs and the common activation-loading/output-draining interface.

Permitted secondary extensions include shared subexpressions and adder graphs.

The coefficient values must be embodied in the arithmetic graph.

A table returning coefficient codes is classified as LOGIC. A lookup indexed by activation bits that returns partial sums is a separately named distributed-arithmetic treatment.

Charge activation storage, graph registers, control, output storage and serialization.

## 5.11 Compressed BRAM

Use a reversible five-trits-per-byte base-3 representation.

\[
v=\sum_{k=0}^{4}d_k3^k,\qquad d_k\in\{0,1,2\}.
\]

Valid bytes are 0–242. Reject 243–255.

Pack each \(P\)-trit transaction independently.

For \(P=5q+r\),

\[
W_c=8q+
\begin{cases}
0,&r=0\\
\lceil\log_2(3^r)\rceil,&r>0.
\end{cases}
\]

Residual digits occupy the high portion. Reject out-of-range residual codes.

| \(P\) | Ordinary bits | Compressed bits | Projected encoded bits/trit |
|---:|---:|---:|---:|
| 8 | 16 | 13 | 1.625 |
| 32 | 64 | 52 | 1.625 |
| 128 | 256 | 205 | 1.6015625 |

Read synchronously and register a deterministic base-3 decoder.

The matched two-bit BRAM comparator adds an identical response-delay stage.

Both treatments have \(L_r=2\), II=1.

Count decoder logic, checking, registers, padding and RAMB geometry.

## 5.12 Hybrid storage

A hybrid design binds each projection group to one ordinary storage family with a frozen machine-readable assignment.

Record:

```text
layer
projection
logical_trits_sha256
logical_dimensions
P
schedule
storage_family
realization_id
bank_ids
word_bases
word_depths
memory_mode
selection_topology
response_latency
replication
physical_image_sha256
```

Use common consumer logic, width and response latency.

Allow compatible mutually exclusive projections to share storage banks. Account explicitly for selector and equalization registers.

Every claimed technology must have physical realization evidence.

Interleaving families within a coefficient's bit planes is outside the primary hybrid domain.

## 5.13 Fairness and replication

| Property | Main comparison |
|---|---|
| Logical coefficients | Identical |
| Schedule | Identical within the contrast |
| Useful read width | Identical |
| Legal addresses | Identical |
| Latency and II | Identical |
| Activation and accumulation widths | Identical |
| Consumer RTL and numerical contract | Identical before technology optimization |
| Realized consumer | Measured and separately attributed |
| Stimulus and observation | Identical |
| Clock, package and seed label | Matched |
| Width and depth banking | Permitted and recorded |
| Independent full-image replication | Prohibited in ordinary comparisons |
| Tool-created duplication | Counted as realized implementation cost |
| Multipumping | Excluded |
| Technology-specific hints | Permitted, enumerated and verified |

Preserve the common consumer boundary and compare surviving cones after mapping.

A change caused by legal constant propagation is a measured implementation interaction. Report both complete-design cost and attributed storage/consumer effects.

The historical replicated narrow LUT reader remains eligible only as an explicitly labelled ablation.

---

# 6. Experiment register

## 6.0 Common defaults

| Setting | Value |
|---|---|
| Part | `xc7a200tsbg484-1` |
| Package | SBG484 |
| Open tools | Yosys 0.71, nextpnr-xilinx 1.0.0, exact binary and database identities required |
| Synthesis | Common reviewed lean recipe, §13.4 |
| OOC top | `p_storage_ooc` |
| OOC constraints | Manifest-generated `p_storage_ooc.xdc` |
| Primary OOC clock | 100 MHz, 10 ns |
| Secondary OOC clocks | 50 MHz and 200 MHz, only where registered |
| Board clock | 100 MHz reference, qualified integrated ladder |
| Placement | `static` |
| Routing | `router2` |
| Implementation seeds | 1, 2, 3, subject to §8.2 |
| Schedule | OP |
| Activation | Signed 8 bits |
| Result | Signed 32 bits |
| Main resource outcome | Complete physical vector and \(DF_{\max}\) |
| Functional gate | E04 |
| Receipt gate | §10 |
| Box execution | Serialized, 9 GiB process-tree RSS plus swap |

Define the following treatment sets:

| Symbol | Members |
|---|---|
| O5 | INIT-P, INIT-S, LOGIC, LUTRAM, BRAM |
| O4 | INIT-P, LOGIC, LUTRAM, BRAM |
| C6 | O5 plus FREE |
| C5 | O4 plus FREE |

O5 is the comparative design-space set. O4 preserves the paired-LUT architectural reference in specified mechanism and integrated studies.

All counts in §6 describe **projected implementation slots** before censoring, exact reuse and the seed-response rule.

## 6.1 E01 — Matched aligned storage comparison

**Priority:** E  
**Hypotheses:** H1, H4  
**Owners:** C, D, E, F, H, W17, W18  
**Dependencies:** G0, Gate A, corrected pilot and Gate B.

**Question.** Which ordinary realization minimizes physical demand for matched aligned useful computation?

### Matrix

- Images T2, T16 and T32.
- \(N=2048,16384,32768\).
- \(P=1,2,4,8,16,32,64,128\).
- O5.
- Three nominal implementation seeds.
- OP, A8, \(L_r=1\), II=1.
- 100 MHz primary.

The 2,048-trit image is a real \(16\times128\) logical strip. The independent \(64\times32\) macro anchor is retained in verification.

### Controls

Use the common address envelope, dynamic activation source, arithmetic, observation, reset and stall schedule.

Reuse one qualified FREE implementation per width and seed under §5.7.

### Metrics

- Measured-EDA synthesis and pack inventory.
- Physical vector, pairing and attribution.
- Total and incremental device fraction.
- Nextpnr-timed post-route frequency and closure.
- Critical-path composition.
- Simulated latency, II, numerical correctness and useful consumption.
- Projected operating rate from qualified clocks.

### Acceptance

Every planned treatment receives matrix accounting and every attempted realization receives the applicable audit.

The clock source, constraint conversion and comparator boundaries must be identical across matched treatments.

A losing or failed architecture remains visible.

**Projected attempts:** \(3\times8\times5\times3=360\) storage implementations plus \(8\times3=24\) shared FREE implementations, totaling **384**.

## 6.2 E02 — Storage-only and FREE controls

**Priority:** E  
**Hypotheses:** H2, H4  
**Owners:** C, D, E, H, W18, W20  
**Dependencies:** E04 and verified observation wrappers.

### Matrix

1. Reuse E01 FREE implementations.
2. T16 OP storage-only O5 at all eight principal widths.
3. T16 extended storage-only O5 at P256, P512 and P1024.
4. T16 IP-layout storage-only O5 at P8, P32, P64 and P128.
5. Secondary 200 MHz treatments through E06.

The extended widths use an explicitly flat stream. They do not represent legal transformer OP output groups.

### Metrics

\[
\Delta r_k=r_k(\mathrm{complete})
-\left[r_k(\mathrm{FREE})-p_k\right].
\]

Report the signed vector, corrected incremental fraction, complete-design fraction and wrapper cost.

Negative increments are permitted and must be investigated as optimization interactions.

### Acceptance

Every storage-only output bit is recoverable. FREE remains dynamically active, with surviving computation, sign decode and accumulator resources.

Check applied producer correction and same-stage joins.

**Projected additional attempts at 100 MHz:** \(11\times5\times3+4\times5\times3=\mathbf{225}\).

## 6.3 E03 — Matched unaligned reads

**Priority:** E  
**Hypotheses:** H1, H2, H4  
**Owners:** C, D, E, F, W20  
**Dependencies:** Corrected aligned implementations and E04.

### Matrix

- T16.
- P8, P32 and P128.
- O5.
- Three seeds.
- A8, \(L_r=2\), II=1.
- 100 MHz.
- Common even/odd striping and registered alignment.

Use E01 aligned results as the ordinary functionality comparator. Add a matched extra aligned register in simulation when isolating latency effects.

An unaligned transaction may cross a logical row. Such a request is a generic coefficient-access microbenchmark.

### Metrics

- Allocation and simultaneous ports.
- Incrementer, ordering, shifter and selector costs.
- Device-fraction change.
- Nextpnr-timed frequency and closure.
- Simulated alignment behavior.

### Acceptance

Exhaust all legal bases for T16. Cover every shift offset, both bank orders, the first base, the final legal read and the first illegal read.

No wraparound, overrun or hidden third read is permitted.

**Projected attempts:** \(3\times5\times3=\mathbf{45}\).

## 6.4 E04 — Independent streaming and numerical verification

**Priority:** E  
**Hypotheses:** Prerequisite for H1–H7  
**Owners:** C, D, E, K, L, N  
**Dependencies:** Frozen interface and exact source manifests.

### Independent oracle

The reference must:

- Read checkpoint tensors directly.
- Reconstruct signs and scales independently.
- Derive coordinate permutations independently.
- Compute widened and width-limited arithmetic.
- Generate expected transaction timing from §3.

A second DUT storage arm cannot serve as the expected-value source.

### Coverage

| Level | Mandatory coverage |
|---|---|
| Encoding | All codes, INIT planes, pin permutations, relevant padding and illegal inputs |
| Storage RTL | Exact generated source, includes, parameters and defines submitted to synthesis |
| Streaming consumer | Consecutive transactions, bubbles, stalls, reset, errors and signed extrema |
| Projection | Every output of all three shapes and all 28 primary projections |
| Integrated | Exact Q16 words, generation, valid/ready and consecutive requests |
| Mapped design | Appropriate primitive simulation models and independent numerical checks |
| Delivered image | Parent-chain and implemented-design audit, with E23 as the stronger extension |

### Stimulus

For ordinary and FREE computation:

- P1, P2, P4, P8, P16, P32, P64 and P128.
- A2, A4 and A8.
- Exhaust every legal RTL address through 32,768 coefficients.
- For larger images, exhaust the independent payload decoder and test at least 10,000 legal RTL requests per verification seed.
- Exercise every bank and projection boundary.
- At least 4,096 consecutive accepted transactions without bubbles.
- At least 10,000 randomized cycles per verification seed.
- Verification seeds 101, 103 and 107.
- Independent source bubbles and sink stalls.
- Reset while empty, partly filled, output-stalled, first-contribution active and last-contribution active.
- All-zero, isolated nonzero, alternating, all-positive and all-negative diagnostic images.
- Minimum, maximum, zero and alternating-extrema activations.
- Repeated addresses with changing activations.
- Recoverable invalid transactions and fatal stored-data faults.

For complete projections:

- All-zero input.
- Maximum positive input.
- Alternating-extrema input.
- Every unit-basis vector.
- At least 32 deterministic random vectors per required shape and width.

Model-domain tests use \([-127,127]\). OOC stress tests include the complete signed domain.

### Scoreboard

Track accepted request identity, expected coefficient word, activation payload, projection metadata, result, error behavior and earliest valid response stage.

Assert:

- In-order completion.
- Exact tags and payloads.
- No duplication.
- Stable output during stalls.
- No unexpected post-reset response.
- Correct fatal cancellation.
- Empty queue after final drain.

Sample registered outputs after nonblocking assignments settle.

### Mutation tests

The suite must reject:

- Undelayed activations.
- Permanently asserted validity.
- Swapped INIT planes.
- Exchanged or inverted address pins.
- Wrong macro, lane or group.
- Removed or duplicated coefficient leaf.
- Wrong checkpoint or payload.
- Missing final accumulation.
- Inverted unaligned bank order.
- Illegal coefficient.
- Request-gating sticky diagnostic.
- Stale response after reset.
- State advance under backpressure.
- Incorrect width wrapping or rounding.

### Mapped coverage

At minimum:

- O5 at P1, P8, P32 and P128 on a 2,048-trit image.
- OP and IP at P32/T16.
- One complete integrated processed position for every prospective board-image family.
- Every fallback realization.
- Every specialized-arithmetic and compressed-decoder implementation.

### Acceptance

Zero unexpected numerical, identity, ordering, error-protocol and handshake mismatches.

Report exact coverage and hashes as simulated evidence.

Finite simulation does not constitute a universal proof.

## 6.5 E05 — Width, depth, image and sparsity sensitivity

**Priority:** E  
**Hypotheses:** H1, H2, H4  
**Owners:** D, E, H, O, W18, W20  
**Dependencies:** E01, E04, frozen image registry and prediction seal.

### E05a — Larger-depth validation

| Image | Useful trits | Widths | Realizations | Seeds |
|---|---:|---|---|---:|
| T131 | 131,072 | 1, 32, 128 | O5 | 3 |
| T164 | 163,840 | 1, 32, 128 | O5 | 3 |

These images have explicit projection-segment boundaries under §7.2.

All E05a observations remain outside fitting.

**Projected attempts:** **90**.

### E05b — Trained-image sensitivity

Use seven designated projections from both primary and sparse checkpoints.

- P8 and P64.
- O4.
- Three seeds.

Report zero fraction, sign balance, nonzero count, row/column distribution, repeated-word rate, consumer specialization and physical demand.

**Projected attempts:** \(7\times2\times2\times4\times3=\mathbf{336}\).

The INIT contrast in this secondary study is specifically INIT-P.

### E05c — Synthetic sparsity

Use shape \(16\times128\), \(N=2048\).

Zero fractions:

\[
0,\ 0.33,\ 0.66,\ 0.90,\ 1.
\]

Patterns:

- Independent.
- Row-clustered.
- Column-clustered.
- \(4\times8\) block-clustered.

Generation seeds are 11, 23 and 47.

Screen unique images at P8 and P64 using O4.

Route:

- Independent pattern at 0%, 33%, 66% and 90% zeros, all generation seeds.
- Row-, column- and block-clustered patterns at 66% zeros, all generation seeds.

This gives 21 routed synthetic images.

The all-zero image is a diagnostic excluded from useful-selection claims.

**Projected routed attempts:** \(21\times2\times4\times3=\mathbf{504}\).

**Additional synthesis-only screens:** **152**, assuming the expected endpoint deduplication.

#### Generation method

Use a pinned NumPy `Generator(PCG64)` implementation.

For generation seed \(s\), derive independent sign and permutation streams using `SeedSequence` with documented integer domain identifiers.

Use one sign field indexed by canonical coordinate per generation seed and share it across sparsity patterns.

For zero fraction \(z\), set

\[
n_0=\lfloor Nz+0.5\rfloor.
\]

Generate a deterministic coordinate ordering:

- Independent uses a uniform permutation.
- Row-clustered permutes rows and then coordinates within each row.
- Column-clustered permutes columns and then coordinates within each column.
- Block-clustered permutes disjoint \(4\times8\) blocks and then coordinates within each block.

Zero the first \(n_0\) coordinates.

Generate remaining signs with equal probability from the shared sign field.

Deduplicate byte-identical logical images by digest. Retain every planned generation identity as an alias.

### E05d — Geometry boundaries

| \(P\) | Word-depth centers |
|---:|---|
| 32 | 32, 64, 512 |
| 8 | 1,024, 2,048 |
| 4 | 2,048, 4,096 |
| 2 | 4,096, 8,192 |
| 1 | 8,192, 16,384 |

For each center use \(D_w=d-1,d,d+1\) and \(N=PD_w\).

Generate an independent 33%-zero master stream with seed 59. Take deterministic prefixes.

GEO images are storage-only. They have no projection first/last flags and cannot contribute complete-projection throughput.

Screen all O4 realizations.

Route:

- P32 at depths 31, 32 and 33.
- P8 at depths 1023, 1024 and 1025.

Add masked-tail diagnostics at P8 and P32, \(N=33P-3\), across O4.

**Projected routed attempts:** **72**.  
**Additional synthesis-only screens:** **108** geometry and **8** tail cases.

### E05 acceptance

Retain every scheduled observation, failure and missingness reason.

Report absolute resource demand, normalized resource demand per useful trit and interactions among shape, pattern, technology and implementation variability.

Independent synthetic density effects alone cannot establish trained-model behavior.

## 6.6 E06 — Consumer-bound operation

**Priority:** E  
**Hypotheses:** H2, H4  
**Owners:** C, H, N, O, W20  
**Dependencies:** E02, E04 and the activation-delivery contract.

### Primary 100 MHz matrix

| Axis | Settings |
|---|---|
| Image | T16, \(128\times128\) |
| \(P\) | 8, 32, 64, 128 |
| \(A\) | 2, 4, 8 |
| Schedule | OP, IP |
| Arms | C6 |
| Seeds | 1, 2, 3 |
| Accumulation | Signed 32 bits |

Full matrix:

\[
4\times3\times2\times6\times3=432.
\]

Reuse 72 exact OP A8 observations from E01.

**Projected additional attempts:** **360**.

### Secondary 200 MHz matrix

Use T16, OP, P32/P64/P128.

- Storage-only O5.
- Complete and FREE C6 at A2/A4/A8.
- Three seeds.

\[
3\times(5+3\times6)\times3=\mathbf{207}.
\]

The 200 MHz cohort tests consumer sensitivity under a higher physical clock requirement. It must remain separate from the primary 100 MHz cohort.

### Controlled resource pressure

Use T16, P32, A8, OP, 100 MHz, C6 and three seeds.

| Reservation | Projected added workload |
|---|---|
| R0 | None |
| RB | 160 RAMB36 equivalents |
| RM | 11,552 memory-mode LUT positions |
| RBM | RB and RM together |

RB approximates a substantial integrated-memory reservation motivated by surrounding transformer state.

RM represents approximately one quarter of the device's memory-mode LUT positions, rounded to 2,888 complete four-position SLICEMs. The value is a count of LUT positions. It is unrelated to the device's 11,550 SLICEM-site count.

Generate independently active, preserved, observable filler circuits.

For RB, instantiate actual synchronous RAMB storage.

For RM, use verified legal memory or SRL modes.

Include filler-associated logic, registers, clock loading, routing and timing in total resource demand.

Require equivalent realized background occupancy across the matched comparison. Report actual rather than nominal filler utilization.

R0 reuses E01.

**Projected additional pressure attempts:** \(3\times6\times3=\mathbf{54}\).

The pressure holdout has only three additional workload groups. Its statistical generality is correspondingly limited.

### Metrics and acceptance

Report:

- Storage-only, FREE and complete device fraction.
- Sign decode, carry, activation, accumulator and writeback vectors.
- Activation fanout.
- Useful consumption per cycle.
- Throughput under every budget in §7.5.
- Attributed critical paths.
- Storage-limited, consumer-limited, mixed, wrapper-limited and unresolved classifications.

OP and IP must compute identical legal projections.

Lower activation precision is a hardware sensitivity treatment. Equivalent language-model quality requires separate evidence.

## 6.7 E07 — Physical BEL census

**Priority:** E  
**Hypotheses:** H1–H5, H7  
**Owners:** H, F, K  
**Dependencies:** Valid stage-specific implementation artifacts.

Apply §9 to every applicable implementation in E01–E12 and E18–E24.

Report:

- Synthesized coefficient primitives and logic.
- Packed logical cells.
- Physical LUT positions.
- Memory-mode-required positions and slices.
- Same-source pairing and separation.
- FF, CARRY4, DSP and RAMB use.
- Category attribution and unresolved populations.
- Total and residual physical fraction.

Use synthetic fixtures and actual accepted pilot artifacts.

The historical `rom4` fixture may validate split and pairing detection. Its synthetic coefficients cannot establish trained-image identity.

### Acceptance

- Complete binding and mode coverage for published physical totals.
- At least 95% known source attribution for category comparisons.
- Complete classification for claimed pairing populations.
- Exact reconciliation with stage inventories.

E07 reuses implementation attempts and adds no research routing grid.

## 6.8 E08 — Analytical physical model and blind validation

**Priority:** E  
**Hypotheses:** H1, H2, H4  
**Owners:** O, H, W18, W20, W22  
**Dependencies:** Frozen partition, accepted census and Gate B.

### Structural model

Predict

\[
\widehat{\mathbf r}=
\mathbf r_{\mathrm{payload}}+
\mathbf r_{\mathrm{selector}}+
\mathbf r_{\mathrm{alignment}}+
\mathbf r_{\mathrm{activation}}+
\mathbf r_{\mathrm{consumer}}+
\mathbf r_{\mathrm{register}}+
\mathbf r_{\mathrm{wrapper}}+
\widehat{\boldsymbol\epsilon}.
\]

Avoid double counting shared resources.

Publish raw structural predictions and calibrated residuals independently.

#### LUT geometry

Use

\[
L_P=P\lceil D_w/32\rceil,
\qquad
L_S=2P\lceil D_w/64\rceil.
\]

Apply the formulas independently to each physical bank.

Enumerate selector depth groups, mux nodes by level, legal dedicated-mux opportunities, register boundaries and estimated fanout.

Direct wiring carries no inherent LUT cost.

Distinguish the selector opportunities of O5, O6 and ordinary LUT6 outputs.

#### LUTRAM geometry

Enumerate primitive-specific storage capacity, actual LUT positions, read-port requirements, shared addressing restrictions, SLICEM allocation, depth decomposition and unused constrained positions.

Predict general LUT and memory-mode demand independently.

#### BRAM geometry

For useful width \(w_b\) and depth \(d_b\),

\[
n_b=
\left\lceil\frac{W}{w_b}\right\rceil
\left\lceil\frac{D_w}{d_b}\right\rceil.
\]

Enumerate all legal modes, parity choices, width/depth banking, depth selection, ports and output registers.

Mixed-mode solutions require a reproducible allocation algorithm.

For the full two-bit coefficient image,

\[
\left\lceil\frac{1310720}{36864}\right\rceil=36
\]

is a projected raw-capacity lower bound in RAMB36 equivalents.

It cannot establish the actual integrated BRAM requirement.

#### Consumer geometry

Include:

- Sign decode and negate paths.
- OP accumulator count and width.
- IP reduction nodes and widths.
- Activation read ports and broadcast registers.
- Carry resources.
- Output capture and write ports.
- Quantization and dequantization.
- Inter-bank selectors and equalization.

The structural node count for a binary IP reduction tree is \(P-1\) before simplification.

### Calibration

Fit a separate resource-coordinate residual estimator using calibration workloads only.

The primary estimator is ridge regression on standardized structural features with an unpenalized intercept.

\[
\lambda\in\{0,0.01,0.1,1,10,100\}.
\]

Select the minimum grouped cross-validation mean squared error in normalized resource coordinates. Break ties by larger \(\lambda\).

Use leave-one-complete-\((N,P)\)-workload-group-out cross-validation.

Keep all realizations and seeds of an ordinary workload together. Shared FREE observations must appear only once in a fitting dataset. Use FREE-derived features for a held-out group only when their permitted availability is explicit and identical for all predictors.

Permitted features:

- Generated geometry.
- Family and organization indicators.
- Mode counts.
- Selector nodes by level.
- Estimated fanout.
- Register and arithmetic widths.
- Measured-software image statistics.

Prohibit held-out synthesis, placement, routing and timing observations as fitting features.

Use a separate regularized logistic feasibility classifier with the same grouped discipline.

Select its regularization through grouped log loss. Use a 0.5 qualification threshold.

If calibration contains insufficient class diversity, use an explicitly conservative structural eligibility rule and report probability prediction as unavailable.

Fit no hidden calibration coefficients after prediction sealing.

### Prediction intervals

Use leave-group-out residuals for empirical prediction intervals when the calibration population supports them.

State the calibration group count and construction method.

Avoid nominal coverage guarantees where groups are dependent or insufficient.

### Decision rule

For a declared useful-rate requirement and reservation vector:

1. Enumerate legal candidates.
2. Exclude analytically unsupported organizations.
3. Apply predicted capacity, timing and throughput constraints.
4. Select minimum predicted total \(DF_{\max}\).
5. Break exact ties by lower BRAM demand, lower general LUT demand and lexicographic candidate identifier.
6. Return `abstain` when no candidate qualifies.

Retain the complete candidate ranking and all exclusions.

### Prespecified baselines

**Selection baselines**

- Always BRAM.
- Always INIT-P.
- Always INIT-S.
- Always LUTRAM.
- Always LOGIC.
- Raw-bit-capacity choice.
- Minimum predicted unused allocated bits.
- Uncalibrated structural model.

Raw-bit and unused-bit baselines enumerate legal organizations and use the same deterministic tie-breaker. They do not receive held-out implementation information.

**Binding-class baselines**

- Native-resource heuristic, predicting B for BRAM, M for LUTRAM and L for both explicit INIT organizations and LOGIC.
- Most frequent calibration binding coordinate.
- Uncalibrated structural binding prediction.

**Feasibility baselines**

- Always feasible.
- Calibration-majority feasibility.
- Uncalibrated physical-capacity rule.

**Resource-error baseline**

- Uncalibrated structural resource prediction, coordinate by coordinate.

**Additional references**

- Minimum mapped synthesis LUT count, explicitly synthesis-assisted.
- Retrospective best uniform implementation, explicitly an oracle.
- Retrospective best explicit INIT organization.

Post-synthesis and oracle comparisons remain outside the pre-synthesis selector ranking.

### Validation and acceptance

Report:

- Median and worst coordinate-wise errors.
- Absolute errors for zero and small populations.
- Device-fraction percentage-point error.
- Binding accuracy and native-resource disagreement cases.
- Feasibility precision, recall, balanced accuracy and abstention.
- Prediction-interval coverage.
- Total and incremental regret.
- Infeasible recommendations.
- Bounded decision loss and missingness sensitivity.

Apply H1 exactly as preregistered.

A poor model must retain its original blind result. A revised estimator requires an untouched validation population.

## 6.9 E09 — Selector hierarchy and locality

**Priority:** E  
**Hypothesis:** H3  
**Owners:** D, H, N, O, W20  
**Dependencies:** E04, E07 and the complete primary image.

Use FULL, INIT-P, P32, OP, A8, 100 MHz and three seeds.

Every treatment uses the same 320 pages, each with 64 word addresses and 64 output bits.

| Topology | Exact structure |
|---|---|
| Global | One balanced selection network over all 320 registered page outputs |
| Layer-local | Four preserved 80-page networks followed by a balanced four-way layer selector |
| Projection-local | Twenty-eight preserved 8-page or 16-page networks, followed by seven-way selection within each layer and a four-way layer selector |

All treatments have identical two-stage storage/selection latency.

Stage 1 registers page data and transaction metadata.

Stage 2 registers the final selected coefficient word.

All combinational selector levels are between these common boundaries. An extra pipeline stage requires a new matched series.

The layer-local implementation must explicitly select the true layer or use quotient/remainder by 80. A split at 128 that reconstructs the original address does not implement the intervention.

### Physical measurement

Before collection, a W17 selector fixture must establish:

- Extraction of source and sink BEL coordinates.
- Identification of selector-cone edges.
- Availability and accuracy of attributable path-delay reports.
- Availability of routed-wire accounting.

For each selector edge, use the tile coordinates of the driving cell and receiving pin's cell.

Report median and 95th-percentile Manhattan distance over edges, separately for:

- Page-to-first-selector connections.
- Internal selector edges.
- Final selector-to-consumer edges.

Report group bounding boxes, inter-group distance, fanout, logical levels, MUXF7/F8 use and critical-path composition.

Physical-distance proxies remain distinct from routed wire length.

If nextpnr cannot extract complete individual selector-path delays, mark those measurements unavailable. Worst-design-path reports may describe observed critical paths without supporting a complete selector-delay distribution.

No physical-region intervention is assumed. Any placement-region experiment must independently qualify tool support and receive a new treatment identity.

### Acceptance

Require identical coefficient transactions and verified preservation of intended logical organizations.

Renamed identical netlists constitute treatment collapse.

Apply the H3 thresholds to the prespecified physical observations.

**Projected attempts:** **9**.

## 6.10 E10 — Full-model P1 comparison

**Priority:** E  
**Hypotheses:** H1, H4, H6  
**Owners:** K, L, N, W23  
**Dependencies:** E04, integrated preflight and Gate C.

### Treatments

- `chip_top_nexys_video`.
- Full primary checkpoint.
- Four layers and 655,360 projection coefficients.
- OP, P1, A8.
- O4.
- Common four-layer bank interface.
- Registered local storage followed by registered layer selection.
- Common sequential arithmetic, KV, Q16 tables, UART and counters.
- Common integrated clock cohort.
- Seed 1 for all four families.

The integrated P1 INIT treatment is INIT-P. Its result supports a specifically paired-INIT system claim. The general explicit-INIT comparison is determined by E01 and E05a.

The old combinational serial implementation remains a regression reference.

### Controls

One integrated FREE control is synthesized and placed at P1 for each activated integrated clock cohort.

Its coefficient producer must remain live. Its numerical output is excluded from language-model evaluation.

For every integrated arm, capture the physical census at post-placement, before routing. This stage is the primary source for complete-versus-FREE subtraction.

Routed physical resource observations are additionally reported when available.

### Metrics

- Complete placement vector by function.
- Producer-corrected incremental storage demand.
- Route and per-clock timing.
- Complete simulated cycle breakdown.
- Board evidence following E13 qualification.

### Acceptance

INIT-P and BRAM must receive matched full implementation attempts and satisfy the Gate C structural prerequisites.

All four backends require complete RTL and numerical validation plus recorded synthesis outcomes.

LOGIC or LUTRAM censorship prevents the corresponding implementation claim. It does not invalidate qualified INIT-P and BRAM comparisons.

**Projected primary route slots:** **4**.  
**Additional placement control:** **1**.

## 6.11 E11 — Full-model parallel implementation

**Priority:** E  
**Hypotheses:** H2–H6  
**Owners:** N, L, K, W23  
**Dependencies:** E04, E09 design review and Gate C.

### Width selection

At G0, freeze the rule and candidates \(P\in\{8,16,32\}\).

At Gate C, choose \(P^*\) using the following ordered procedure.

1. Simulate all four widths including P1 on the full model.
2. Validate all 28 projections and the complete golden workload.
3. Exclude a width with a correctness defect or independently demonstrated hard physical-capacity violation.
4. Compute simulated complete-core request cycles for the frozen 17+32 benchmark.
5. Find the highest projected throughput among remaining parallel candidates at a common clock.
6. Choose the smallest \(P\) achieving at least 95% of that highest projected throughput.
7. Break any remaining tie by smaller structural projected total device fraction, then smaller \(P\).

P32 is the architectural reference because one complete macro row supplies 32 trits. It receives no automatic exemption from the cycle-based selection rule.

The selection cannot use held-out route outcomes.

If a selected width subsequently proves structurally invalid before bulk integrated implementation, record the failure and apply the same rule to remaining smaller legal candidates. Any activated fallback is a separate cohort.

A route failure of one storage organization cannot justify a family-specific width change.

### Treatments

Use the E10 integrated architecture at the selected \(P^*\).

- O4, seed 1.
- Additional INIT-P and BRAM attempts at seeds 2 and 3.
- One integrated FREE placement control.
- Identical quantization, dequantization, attention, normalization, head and UART semantics.

### Metrics

For each component, report active cycles, stall cycles, useful lanes, occupancy and fraction of complete execution.

At common operating frequency,

\[
S_{\mathrm{core}}=\frac{C_{\mathrm{P1}}}{C_{\mathrm{P^*}}}.
\]

If qualified clock cohorts differ, use elapsed-time comparisons and declare them secondary.

Report the projected Amdahl bound and the H6 gain capture.

### Acceptance

Require exact projection accumulators, dequantized outputs and complete Q16.16 logits.

Report unchanged serial work and actual pipeline overhead.

**Projected route slots:** **8**, comprising four uniform seed-1 implementations and four additional matched INIT-P/BRAM replications.

**Additional placement control:** **1**.

The E10/E11 primary queue therefore retains the plan's four additional replication routes.

## 6.12 E12 — Independent Vivado cross-check

**Priority:** E  
**Hypotheses:** H1–H6  
**Owners:** M, W21 and approved external-host owner  
**Dependencies:** Gate B, exact filesets, host qualification and the seal rules in §8.9.

### Host qualification

Use an approved external host. Vivado must not consume the primary box's reservation.

Record:

- Release, full build and device support.
- Applicable license entitlement.
- Part availability.
- Processor, RAM, free disk and thread count.
- Synthesis and implementation strategies.
- Maximum concurrent jobs on that host.
- Measured pilot runtimes by workload class.

The principal operational unknown is usable implementation capacity. Confirm the actual installed edition and entitlement before scheduling.

### Leakage prevention

Before the open-flow prediction seal:

- Vivado may implement development fixtures and calibration-partition configurations only.
- The external host must not begin any held-out configuration.
- Calibration results remain unavailable to the open-flow fitting process except for explicitly registered compatibility checks.
- No resource-count or timing information from a held-out Vivado implementation may inform architecture or estimator selection.

After the open-flow prediction seal, the custodian releases the held-out implementation manifests.

Tool-transfer predictions and comparison rules must be cryptographically sealed before the corresponding Vivado outcomes are released.

### Native implementation matrix

| Population | Configurations |
|---|---:|
| E01 aligned O5 | 120 |
| Shared E01 FREE | 8 |
| E05a larger depth O5 | 30 |
| E03 unaligned O5 | 15 |
| P1 and \(P^*\) integrated O4 | 8 |
| Distinct selected integrated candidate | Up to 1 |
| **Non-smoke configurations** | **Up to 182** |

Implement three strategy treatments:

1. Default placement and default routing.
2. Explore placement and default routing.
3. Explore placement and Explore routing.

If unsupported, freeze documented version-compatible equivalents before collection.

Strategies are distinct treatments. They are not independent random placement seeds.

Add up to three smoke implementations, one per integrated clock rung.

### Common mapped-netlist experiment

Where a legal common-netlist import exists, compare:

- O4 at T16, P1/P8/P32/P128.
- Integrated INIT-P and BRAM at P1 and \(P^*\).

This gives 20 additional common-netlist cases.

Confirm primitive mappings and equivalent constraints. Unsupported handoff is unavailable.

**Projected primary external attempts:** up to

\[
182\times3+3+20=\mathbf{569}.
\]

Additional activated integrated clock cohorts, optional transfers and retries are separately budgeted.

### Capacity reservation

Before W21 bulk collection, measure pilot duration, peak memory and output size for:

- One small OOC implementation.
- One large-depth case after the seal.
- One integrated implementation after Gate C.
- One strategy sensitivity case.

For workload class \(c\),

\[
T_{\mathrm{external}}=
\sum_c n_c\,t_{c,\mathrm{planning}}/k_c+
T_{\mathrm{review}}+T_{\mathrm{recovery}},
\]

where \(k_c\) is verified safe concurrency.

Use the observed upper-quartile runtime when available and report uncertainty when samples are sparse.

For planning, 569 implementations over 28 days require an average of approximately 20.3 completions per calendar day. This is a projected capacity requirement.

Prioritize the complete default-strategy grid, common integrated comparisons and required timing audits before alternative-strategy extensions.

### Fileset requirements

Repair the Vivado OOC and Nexys scripts.

- Use the exact target part.
- Eliminate broad RTL globs.
- Include exactly one storage realization.
- Include all required generated sources explicitly.
- Exclude incompatible fallback weight memories.
- Pin defines, paths, parameters, top and XDC.
- Check synthesis and implementation independently.
- Open the completed implemented checkpoint before extracting timing or physical reports.
- Keep model-bitstream generation behind D1/D2.

### Metrics and acceptance

Report implemented utilization, BEL census, setup, hold, pulse width, DRC, unconstrained paths, primitive modes, physical family rankings and strategy sensitivity.

Cross-tool agreement is an outcome.

Investigate disagreement through mapped logic, physical allocation, constraints or routing. Do not average incompatible measurements.

## 6.13 E13 — Physical-board numerical execution

**Priority:** E  
**Hypotheses:** H6 and hardware qualification of H4/H5  
**Owners:** B, K, L, W24–W26, owner and laboratory team  
**Dependencies:** Gate D, model-image qualification and §11.

### Image priority

1. P1 INIT-P.
2. P1 BRAM.
3. \(P^*\) INIT-P.
4. \(P^*\) BRAM.
5. Distinct qualified model-selected implementation.

Use the same identified board, qualified clock and implementation flow for primary comparisons.

A second verified flow may supply an image when necessary. Cross-flow comparisons must explicitly identify that confound.

### Workloads

Use the complete 32-prompt corpus in §11.5, additional regressions, consecutive requests without reset, invalid frames and endurance.

Use three independently programmed blocks per image.

### Measured-board metrics

- Successful and failed requests.
- Exact signed logit word comparisons.
- Maximum absolute integer error.
- Top-1 and generated-character agreement.
- Hardware phase counters.
- Prefill, first generated ID, decode and completed-request latency.
- Generated characters per second.
- Host-observed latency.
- Observed clock and programming repeatability.

### Acceptance

Zero unexpected logit or generated-ID mismatches, silent malformed-frame acceptance or unexplained counter discrepancies.

Missing images remain unavailable.

## 6.14 E14 — Whole-board DC power and energy

**Priority:** E  
**Hypotheses:** Efficiency consequences of H4–H6  
**Owners:** L, W24–W26, owner and instrumentation reviewer  
**Dependencies:** E13 exactness, approved instrument and §11.8.

### Workload

Primary sustained benchmark:

- Prompt `once upon a time `.
- 17 prompt characters.
- 32 generated characters.
- Repeated benchmark requests.
- Identical validation and host pacing.

Context sensitivity:

- Prompt lengths 1, 64 and 128.
- Generation counts 8 and 32 where legal.
- Complete requests including UART communication.

Use three independently programmed blocks and at least two active windows per image per block.

### Metrics

- Configured idle power.
- Gross active whole-board input power.
- Gross joules per verified generated character.
- Idle-subtracted joules per verified generated character.
- Complete-request energy.
- Instrument uncertainty and between-block variability.

### Acceptance

Require a calibrated 12 V DC measurement boundary, raw synchronized voltage/current samples and corresponding verified request evidence.

Between-family claims require the resolution test in §11.8.

Unresolved differences remain unresolved.

## 6.15 E15 — Held-out model quality and numerical fidelity

**Priority:** E  
**Owners:** J, K  
**Dependencies:** Checkpoint inventory and dataset provenance.

### Historical recovery

Review the dataset generator, historical window manifests, training implementation and stored model-quality results.

The historical four windows retain numerical-regression value. Their held-out interpretation is withdrawn unless exact training/evaluation disjointness is reconstructed.

### Dataset contract

Pin an immutable revision of `roneneldan/TinyStories` before collecting evaluation results.

For every used story record:

- Dataset revision.
- Original split and row identity.
- Raw, normalized and vocabulary-folded text hashes.
- Final split assignment and reason.
- Window start and end offsets.
- Duplicate and near-duplicate decisions.

Normalize using the repository's primary rules:

- Lowercase.
- Preserve newline.
- Remove carriage return.
- Convert tabs and unsupported characters to spaces.
- Preserve other printable ASCII.
- Fold characters absent from the fixed primary vocabulary to space.

Split at story boundaries before concatenation.

Use the official validation split subject to verified disjointness from all known training stories.

Remove exact story overlap after normalization and vocabulary folding.

Flag near-duplicates using folded character five-gram Jaccard similarity of at least 0.8. Use deterministic candidate retrieval and exact confirmation.

Reject any complete evaluation window duplicated in training.

### Frozen evaluation population

Use evaluation seed 701.

Order eligible stories by the SHA-256 of their revision, split, row identity and evaluation seed encoded in canonical JSON.

Choose one 128-character non-crossing window per story. Determine its offset by a separate deterministic hash modulo the number of legal starts.

Target 800 distinct eligible stories.

\[
800\times127=101600
\]

projected next-character predictions.

If fewer than 800 eligible stories exist, allocate additional nonoverlapping windows in deterministic round-robin story order until at least 100,000 next-character predictions are available.

If this minimum cannot be achieved, mark the registered held-out evaluation incomplete.

Freeze and timestamp the evaluation manifest before computing its metrics.

### Numerical paths

Evaluate identical inputs through:

1. Full-precision model.
2. Actual live latent QAT state.
3. Frozen exported ternary projection model.
4. Integer projection reference with floating-point surrounding operations.
5. Complete Q16.16 twin.
6. Re-quantized export as an optional diagnostic.

A reloaded exported ternary tensor passed through the trainable quantizer again is `requantized_export`.

It cannot qualify as the original live QAT model.

Where historical latent or full-precision checkpoints are unavailable, publish the unavailable comparison explicitly.

### Intermediate comparisons

Use hooks on the actual forward path.

Capture:

- Before/after activation quantization.
- Integer projection sums.
- Pre- and post-RoPE q/k.
- Attention scores and probabilities.
- Gate and up projections.
- MLP activation.
- Residual outputs.
- Final logits.

The scale diagnostic is the effective reloaded scale divided by the original stored nonzero magnitude.

### Metrics

\[
\mathrm{BPC}=
-\frac{1}{T\ln2}
\sum_{t=1}^T
\ln p(x_{t+1}\mid x_{\le t}).
\]

Use stable log-sum-exp.

Convert Q16 logits to real units by division by 65,536 for ordinary logit comparisons and BPC.

Report integer-word comparison separately.

Required metrics:

- BPC and next-character accuracy.
- Paired BPC differences.
- Top-1 agreement.
- Mean absolute, RMS and maximum absolute logit error.
- Story-grouped uncertainty.
- Projection zero fractions.
- Context- and stage-dependent error distributions.

Exclude the final unscored prediction from next-character statistics.

### Reproducible recovery training

If original latent QAT state or training-order provenance cannot be recovered, create a separate software series with:

| Setting | Value |
|---|---|
| Architecture | Same four-layer primary model |
| Vocabulary | Fixed primary vocabulary |
| Training characters | 6,000,000 |
| Optimization steps | 2,500 |
| Batch | 32 |
| Sequence input length | 127 |
| Initial learning rate | 0.003 |
| Optimizer | AdamW |
| Weight decay | 0.01 |
| Schedule | Cosine, 5% floor |
| Gradient clipping | 1.0 |
| Primary training seed | 42 |
| Sparse alternate L1 coefficient | \(2\times10^{-4}\) |

Maintain separately recorded initialization, minibatch and evaluation RNG streams.

Save latent weights, optimizer state, frozen exports, training logs and disjoint story manifests.

Recovery training cannot retrospectively establish historical checkpoint disjointness. The hardware checkpoint remains the identified primary checkpoint unless a new physical series is approved.

### Acceptance

The held-out claim requires verified disjointness and a frozen eligible population.

No minimum language-quality score is imposed. Poor quality and numerical disagreement must remain visible.

## 6.16 E16 — Prior work and direct baselines

**Priority:** E  
**Owners:** I, A, W27, with implementation support from D, E and N  
**Dependencies:** Primary-source bibliography and clear comparison boundaries.

Audit the following research families.

| Research family | Required comparators |
|---|---|
| BitNet numerical contracts | BitNet, BitNet b1.58 and relevant export paths |
| Immutable ternary arithmetic | Tridgell et al., unrolled ternary networks and adder graphs |
| Classical lookup arithmetic | Distributed arithmetic and KCM |
| Weight-dependent FPGA tables | Table-Lookup MAC and related work |
| Heterogeneous memory mapping | Hybrid bit-level storage, packing and BRAM/LUT assignment |
| Streaming neural hardware | FINN, FINN-R, hls4ml |
| Learned LUT networks | LUTNet, LogicNets, PolyLUT, NullaNet, NeuraLUT |
| Ternary generators | Geens et al., TENET and related work |
| Transformer accelerators | TeLLMe v2, TerEffic v2, PENSA and comparable FPGA systems |
| Character transformers | gateGPT and ZyboGPT |
| Immutable silicon | Ankhdjet, DCiROM, BitROM, TOM and FixyNN |
| Commercial motivation | Taalas HC1, with vendor-reported claims identified |
| Implementation infrastructure | Yosys, nextpnr, openXC7 and Project X-Ray |

For every relevant work record:

- Stored quantity and table index.
- Whether the table returns coefficients, Boolean functions, products or partial sums.
- Immutability.
- Arithmetic location.
- Folding and reuse.
- Off-chip and on-chip state.
- Precision, model, context and batch.
- Host and output-head boundaries.
- Technology and measurement method.
- Primary-source identity and revision.

Correct the six identified bibliography problems involving TreeLUT, Differentiable Weightless Neural Networks, LUT-LLM, LEAF, LL-ViT and BitLogic.

Direct implementation baselines are E01 LOGIC, E10/E11 BRAM, E19 constant arithmetic and E21 compressed BRAM.

These implementations test architectural ideas. Reproduction of another project's system performance requires separate reproduction evidence.

Refresh the audit in January, February and immediately before submission.

## 6.17 E17 — Reproducible artifact

**Priority:** E  
**Owners:** F, K, P, W27, W28  
**Dependencies:** Versioned schema, accepted receipts and independent reproducer.

The artifact must include:

- Reviewed source revision.
- Dependency and license inventory.
- Pinned open toolchain and chip database identity.
- Checkpoint and coefficient manifests.
- Independent digest decoder.
- Deterministic geometry and layout tests.
- Streaming and numerical testbenches.
- Receipt schemas, validators and negative fixtures.
- Planned matrix, partitions and prediction seals.
- Fit, selection and uncertainty scripts.
- Accepted observations and complete failure/censoring accounting.
- Figure and table generation.
- Authorized sanitized hardware captures and power traces.
- Separate Vivado instructions.
- External artifact inventory, sizes and hashes.

Extend the repository's artifact documentation, quick/full reproduction scripts, receipt verification, paper-number linting and CI.

### Clean-machine quick path

1. Verify checkpoint and image hashes.
2. Regenerate representative image payloads.
3. Run encoding and independent streaming tests.
4. Run projection regressions.
5. Verify physical evidence and timestamped seals.
6. Regenerate principal tables and figures.

Missing optional implementation tools may be reported as `not_reproduced` in the quick path.

Missing evidence required for a claim must fail that claim's verification.

### Independent full checks

Reproduce:

- One aligned INIT-P and BRAM pair at P8.
- One aligned INIT-P and INIT-S pair at P32.
- One aligned INIT-P and LUTRAM pair at P32.
- One unaligned treatment.
- One prediction from each activated validation partition.
- One integrated implementation or complete independently verified parent chain when rerouting exceeds the reproduction allocation.
- One board numerical comparison and energy calculation.

Require exact hashes for deterministic generated payloads and analysis products.

For fresh implementation reproductions, compare exact configuration identity, realized technology, resource vectors and timing with preregistered tolerances defined before reproduction. Explain nondeterministic discrepancies.

### Acceptance

Publish an independent report of reproduced, discrepant and unavailable items.

Audit anonymous bundles for author identity, hostnames, private paths, embedded metadata, credentials and redistribution restrictions.

## 6.18 E18 — Automated heterogeneous assignment

**Priority:** S  
**Hypotheses:** H1, H5  
**Owners:** O, N, W22, W23  
**Dependencies:** E08 seal, integrated generator and selected \(P^*\).

Use:

- All 28 primary projections.
- OP, \(P=P^*\), A8.
- O4 candidate families.
- Layer-local interface.
- Common response latency.
- Common sequential divider and surrounding model architecture.

Every projection receives exactly one family.

Compatible projections may share a bank within a layer where scheduling and geometry permit.

For assignment variables \(x_{g,a}\),

\[
\begin{aligned}
\min\quad &z\\
\text{subject to}\quad
&\sum_a x_{g,a}=1,\\
&b_k+R_k(\mathbf x)\le zC_k,\\
&T_{\mathrm{request}}(\mathbf x)\le T_{\mathrm{target}},\\
&x_{g,a}\in\{0,1\}.
\end{aligned}
\]

The function \(R_k\) must include shared banks, actual geometry rounding, selectors, latency equalization and conditional setup.

Use deterministic integer programming or exact within-layer enumeration followed by a constrained frontier search.

For seven projections and four families, the projected enumeration contains \(4^7=16,384\) assignments per layer before pruning.

The request target is the complete projected \(P^*\) engine cycle count for the 17+32 workload without extra coefficient-access stalls.

Freeze the estimator, solver, resource assumptions, tie-breaking and candidate manifest before implementing the selected assignment.

Controls:

- Four uniform assignments.
- Minimum raw storage per projection.
- Minimum predicted coordinate per projection ignoring sharing.
- Layer-uniform assignment.

Report sharing, fragmentation, predicted versus observed resource vector, timing, full-request cycles and verified hardware behavior when available.

If the optimizer chooses a uniform implementation, reuse the exact matching result.

**Projected distinct full-model route slots:** up to **1**.

## 6.19 E19 — Genuine constant-coefficient arithmetic

**Priority:** S  
**Hypotheses:** H2, H4  
**Owners:** N, O, W20  
**Dependencies:** E04 and independent arithmetic generator.

Use:

- C2048, primary `b0_q`, \(64\times32\).
- T16, primary `b0_q`, \(128\times128\).
- Signed int8 activations.
- Signed 32-bit outputs.
- Three seeds.

For each matrix implement:

- O4 addressed OP at \(P=J\).
- One full constant-coefficient arithmetic graph.

Common transaction:

1. Load one activation per cycle in input order.
2. Execute the complete projection.
3. Capture the complete output vector.
4. Drain one signed output per cycle in output order.

The specialized graph may exploit simultaneous access to loaded activations.

No inter-request overlap is allowed in the primary comparison.

Separate loading, arithmetic, drain, readout and total projection latency.

Compare completed projections per second at matched resource budgets.

### Acceptance

The specialized implementation must show coefficient-dependent arithmetic wiring and eliminated zero contributions.

Require every unit-basis vector and the complete E04 numerical suite.

**Projected attempts:** \(2\times5\times3=\mathbf{30}\).

## 6.20 E20 — Divider × I5 packing factorial

**Priority:** S  
**Hypothesis:** H7  
**Owners:** G, H, F, W19  
**Dependencies:** Gate B, controlled source diff and repaired factorial analysis.

### Frozen design

Use one current `chip_top_fpga_io` source base, four layers, primary complete image and original serial macro-address organization.

Use:

- SBG484-qualified chip database.
- `chip_sbg484.xdc` for chip treatments.
- Package-qualified standalone ROM pins.
- Identical IO handling and lean synthesis policy.
- Matched hierarchy preservation and limits.
- Pack-only nextpnr operation.

Historical Git object `12ff2f3` is an arithmetic and scheduling reference for the combinational-divider patch.

Whole-file historical replacement is excluded.

### Treatments

| ID | Scope | Divider | Coefficients |
|---|---|---|---|
| `rom_vcc` | Complete standalone ROM | None | Kept VCC |
| `rom_literal` | Complete standalone ROM | None | Literal high |
| `weightless_seq` | Full IO wrapper | Sequential | Constant `00` |
| `weightless_combo` | Full IO wrapper | Combinational | Constant `00` |
| `seq_vcc` / SV | Full chip | Sequential | Kept VCC |
| `seq_literal` / SL | Full chip | Sequential | Literal high |
| `combo_vcc` / CV | Full chip | Combinational | Kept VCC |
| `combo_literal` / CL | Full chip | Combinational | Literal high |

The sequential reference uses one shared general divider and one square-root divider. A normal restoring operation performs eight iterations of eight quotient bits following start.

The combinational treatment preserves quantization, dequantization, softmax and both square-root divisions, including reachable signedness, rounding and zero-denominator behavior.

The treatment includes necessary sharing and schedule changes.

The I5 change is restricted to the kept VCC versus literal-high source and consequent removal of the unused VCC wiring.

The full original ROM has a projected 20,480 coefficient leaves and 320 kept VCC instances in the VCC treatment.

Verify normalized synthesis connectivity. Record collapse if the tie treatments normalize identically.

### Execution

- Seed label 1 for all eight cells.
- Repeat both ROM controls at seed 1 using the verified original synthesis artifacts.
- No seed-2 or seed-3 pack-only repetitions in the primary series.

The control repeats test determinism. They do not supply independent placement variation.

**Projected primary pack attempts:** **10**.

### Responses

Primary response is the final logged `SLICE_LUTX` population reconciled to the actual packed census.

Secondary responses include:

- ROM, selector, divider, datapath and other attribution.
- Carry duplicates and feed-through LUTs.
- CARRY4, MUXF7/F8, FF, DSP and BRAM.
- Synthesized and split coefficient leaves.
- Physical pairing only where valid placement exists.
- Wall time and peak RSS.

### Contrasts

For each complete matched response \(Y\),

\[
\Delta_{\mathrm{divider}}
=\frac{(CV-SV)+(CL-SL)}2,
\]

\[
\Delta_{\mathrm{I5}}
=\frac{(SV-SL)+(CV-CL)}2,
\]

\[
\Delta_{\mathrm{interaction}}
=(CV-CL)-(SV-SL).
\]

Report all four simple effects and the archive-direction difference \(CL-SV\).

Require all necessary response cells to be present, valid, matched and reconciled.

Prohibit:

- Truth-value substitution for numeric zero.
- Filling missing treatment values from another cell.
- Substituting an archive observation.
- Combining different recipes.
- Treating filenames as validity evidence.
- Treating aggregate analysis documents as treatment receipts.

### Control interpretation

ROM-only controls must preserve exact payload, expected coefficient structure, selector behavior and absence of divider logic.

Weightless controls must contain no trained storage. To corroborate a divider mechanism, require a surviving divider cone at both levels and a consistent contrast direction.

Downstream constant propagation in the weightless design is a confound and must be reported.

### Caps and recovery

Primary synthesis cap is 60 minutes per treatment. Packing cap is 20 minutes.

One additional complete hierarchy-preserving series using separately mapped immutable ROM submodules may be authorized within the W19 reservation.

Apply the changed recipe to the entire matched set.

An incomplete quartet leaves the required contrast unidentifiable.

The archived 281,221 versus 100,787 packed-cell observations remain historical measured-EDA pack counts with confounded treatments.

The existing historical factorial analysis remains incomplete with zero validated full-chip treatment cells.

## 6.21 E21 — Dense ternary BRAM

**Priority:** S  
**Hypotheses:** H1, H4  
**Owners:** E, O, W20  
**Dependencies:** Verified BRAM and independent decoder tests.

Use:

- T16, T32 and T131.
- P8, P32 and P128.
- Delayed two-bit BRAM and compressed BRAM.
- OP, A8.
- \(L_r=2\), II=1.
- Three seeds.

T131 supplies a deep case where capacity changes are less likely to be hidden by primitive granularity.

Report:

- Encoded bits per useful trit.
- Allocated block bits per useful trit.
- Actual RAMB36-equivalent savings.
- Decoder logic and registers.
- Timing and throughput.
- Total and incremental physical fraction.

Exhaust legal and illegal byte and residual codes. Verify payload inversion and mapped memory behavior.

The complete FULL image also receives a projected capacity calculation. Its two-bit raw lower bound is 36 RAMB36 equivalents. A FULL P32 independently word-packed dense representation has a raw lower bound of 29 RAMB36 equivalents.

These calculations do not establish the mapped allocation.

**Projected implementation attempts:** \(3\times3\times2\times3=\mathbf{54}\).

## 6.22 E22 — Device transfer

**Priority:** S  
**Hypotheses:** H1, H4  
**Owners:** M, O, W21  
**Dependencies:** E08 seal and qualified external host.

Target `xc7a100tcsg324-1`, subject to verified device support and a separately constrained OOC wrapper.

The proposed wrapper uses the Nexys A7-100T master constraint mapping, clock E3, stimulus J15 and the first eight user LED outputs, subject to source and board-constraint verification.

| Resource | XC7A100T capacity |
|---|---:|
| General LUT positions | 63,400 |
| Memory-mode LUT positions | 19,000 |
| FF positions | 126,800 |
| RAMB36 equivalents | 135 |
| DSP48E1 | 240 |
| CARRY4 | 15,850 |

Matrix:

- T2, T16 and T32.
- P1, P8, P32 and P128.
- O4.
- Native Vivado default strategy.
- 100 MHz.

**Projected external attempts:** **48**.

Use the frozen 200T model with only explicit device-capacity and device-geometry substitutions.

Seal predictions before device-transfer collection.

The primary transfer contrast is XC7A100T Vivado versus its corresponding XC7A200T Vivado cohort. Open-flow-to-Vivado disagreement is reported separately.

No complete-model fit conclusion may be derived from historical packed-cell counts alone.

## 6.23 E23 — Independent bitstream round-trip

**Priority:** S  
**Owners:** K, M, W25  
**Dependencies:** Mandatory implementation-level audit and authorized final image generation.

For qualified open-flow images:

1. Validate the routed design and FASM.
2. Generate frames and bitstream through the approved path.
3. Independently recover frames or features from the exact delivered bitstream.
4. Compare relevant configuration features.
5. Resolve LUT pin permutations, split outputs, RAM initialization, parity and modes.
6. Recover and validate coefficients and supported auxiliary payloads.

Use an independently implemented reverse path.

For Vivado, retain the implemented checkpoint and use supported independent configuration or equivalence checks.

### Acceptance

No unexplained coefficient-bearing configuration difference.

Unsupported features remain explicit.

An image with sufficient mandatory parent and implemented-design evidence may be described at that assurance level if E23 is unavailable. It cannot claim independent delivered-bitstream decoding.

## 6.24 E24 — Dimensions and training-seed transfer

**Priority:** S  
**Hypotheses:** H1, H2, H4  
**Owners:** J, O, W21 or separately reserved host  
**Dependencies:** E15 disjoint training and evaluation pipeline.

| Dimension | Layers | Heads | Head dimension | Intermediate | Projected projection trits |
|---:|---:|---:|---:|---:|---:|
| 64 | 4 | 2 | 32 | 128 | 163,840 |
| 128 | 4 | 4 | 32 | 256 | 655,360 |
| 192 | 4 | 6 | 32 | 384 | 1,474,560 |

The count follows

\[
N_{\mathrm{proj}}=4(4d^2+6d^2)=40d^2.
\]

Use training seeds 42, 43 and 44 with the fixed vocabulary and E15 disjointness rules.

Save independent latent and frozen exports.

For each training configuration:

- Layer 0 q and layer 3 down.
- P8 and P32.
- O4.
- Default Vivado strategy on XC7A200T.

**Projected external attempts:** \(3\times3\times2\times2\times4=\mathbf{144}\).

Use the dimension-128 Vivado cohort as the within-tool reference. Compare seed variability separately from dimensional variability, and distinguish the original primary checkpoint from independently retrained dimension-128 models.

Keep all E24 observations outside E08 fitting and seal predictions before collection.

The larger models are OOC transfer workloads. They do not establish integrated implementation feasibility.

## 6.25 E25 — ASIC portability extension

**Priority:** O  
**Owners:** Separate authorized architecture and physical implementation package  
**Dependencies:** Independent ASIC reservation and qualified macro views.

The first extension is one real \(64\times32\) primary coefficient macro and controller with a controller-only comparator on SKY130.

Use:

- Pinned Ankhdjet revision.
- LibreLane 3.0.3 and qualified SKY130 environment.
- Initial 50 ns single-clock constraint.
- Signed activation semantics verified against the two-pass integer reference.
- Actual macro LEF, GDS, Liberty and power connectivity.
- Established repair-margin and repair-corner restrictions.

Require evidence of macro placement, routed connectivity, timing, DRC, LVS, antenna and residual electrical violations.

Report physical geometry as measured-EDA, static timing with actual stage, cycle simulations as simulated and estimated power as projected.

No complete projection or full-chip ASIC implementation is authorized under S0's primary box allocation.

Historical controller and abutment evidence cannot establish an integrated array.

## 6.26 E26 — Larger-than-device extrapolation

**Priority:** O  
**Owners:** O, W27  
**Dependencies:** Accepted E08 validation and documented applicability limits.

Evaluate projected coefficient counts

\[
N\in\{655360,2^{20},2^{21},2^{22},2^{23},2^{24}\}
\]

and widths

\[
P\in\{1,8,32,128,512,1024\}.
\]

Distinguish:

- Raw information capacity.
- Simultaneous-read requirements.
- Consumer-resource requirements.
- Residual integrated-core capacity.
- Replication and device-count lower bounds.
- Unsupported multi-device communication assumptions.

Every E26 estimate is projected.

Do not assign measured frequency, routed area, board energy or achievable model throughput outside the evaluated domain.

---

# 7. S0.6 — Frozen matrix, clocks and partitions

## 7.1 Matrix overview

| Study | Image or \(N\) | \(P\) | Treatments |
|---|---|---|---|
| Engineering pilot | PILOT7 | 1, 8, 32, 64, 128 | C6 |
| Primary aligned | T2, T16, T32 | 1–128 powers of two | O5 plus shared FREE |
| Lower-clock sensitivity | T2, T16 calibration widths | 1, 8, 32, 64, 128 | O5 plus shared FREE |
| Larger-depth validation | T131, T164 | 1, 32, 128 | O5 |
| Storage-only OP | T16 | 1–128 powers of two | O5 |
| Extended storage-only | T16 | 256, 512, 1024 | O5 |
| Storage-only IP | T16 | 8, 32, 64, 128 | O5 |
| Unaligned | T16 | 8, 32, 128 | O5 |
| Consumer | T16 | 8, 32, 64, 128 | C6, OP/IP, A2/A4/A8 |
| High-clock consumer | T16 | 32, 64, 128 | O5 storage-only and C6 OP |
| Trained sensitivity | Seven primary/sparse projection pairs | 8, 64 | O4 |
| Synthetic sensitivity | 2,048 | 8, 64 | O4 |
| Geometry | Variable | 1, 2, 4, 8, 32 | O4 |
| Locality | FULL | 32 | INIT-P, three topologies |
| Integrated | FULL | 1 and \(P^*\) | O4 and placement FREE |
| Parallel simulation | FULL | 1, 8, 16, 32 | Full numerical engine |
| Compressed memory | T16, T32, T131 | 8, 32, 128 | Two BRAM encodings |
| Factorial | FULL | Legacy P1 | Eight cells and two determinism checks |

## 7.2 Image registry and boundaries

| ID | Content | Shape or count | Role |
|---|---|---:|---|
| PILOT7 | Independent 33%-zero seed-7 image | \(16\times128\) | Development |
| M0 | Primary `b0_q`, inputs 0–63, outputs 0–31 | \(64\times32\) | Macro reference |
| T2 | Primary `b0_k`, inputs 0–15, all outputs | \(16\times128\) | Shallow sweep |
| T16 | Primary `b0_q` | \(128\times128\) | Attention sweep |
| T32 | Primary `b1_gate` | \(128\times256\) | Depth holdout |
| T131 | Primary layer 2 q, k, v, o, gate, up | 131,072 | Larger-depth holdout |
| T164 | Primary layer 3, all seven projections | 163,840 | Complete-layer holdout |
| FULL | Complete primary checkpoint | 655,360 | Integrated and locality |
| SPARSE | Complete sparse checkpoint | 655,360 | Alternate weights |
| REG | Complete regression checkpoint | 655,360 | Regression identity |
| C2048 | M0 declared as a complete submatrix | \(64\times32\) | Specialized arithmetic |
| SYN-* | Deterministic generated images | \(16\times128\) | Sparsity |
| GEO-* | Seed-59 prefixes | Variable | Storage-only geometry |

T131 has six segments with \((I,J)\) equal to:

```text
(128,128)
(128,128)
(128,128)
(128,128)
(128,256)
(128,256)
```

T164 has those six segment shapes followed by `(256,128)`.

For concatenated images, the segment manifest provides logical base, physical word base, \(I,J\), group count and projection identity.

`first` is asserted at input index zero for each OP output group. `last` is asserted at input index \(I-1\). The IP equivalents use input-group index zero and \(I/P-1\).

No accumulator ownership crosses a segment boundary.

The designated trained sensitivity projections are:

```text
b1_q
b2_k
b3_v
b1_o
b2_gate
b3_up
b0_down
```

Use each from both primary and sparse checkpoints.

Record independent subset digests and all coordinate ranges.

T131, T164, FULL and some trained-image subsets overlap in coefficient identity. They are related workloads and cannot be counted as independent trained models.

## 7.3 Seed hierarchy

| Variation | Frozen values |
|---|---|
| Pilot image | 7 |
| Synthetic weight images | 11, 23, 47 |
| Geometry stream | 59 |
| Functional verification | 101, 103, 107 |
| Principal implementation | 1, 2, 3 |
| Boundary replication | 4–10 inclusive |
| Historical primary training metadata | 42 |
| Independent training | 42, 43, 44 |
| Quality-window selection | 701 |
| Board measurement order | 811 |
| Bootstrap | 9001 |

Record seed dimensions separately.

Image-generation seeds do not establish independent implementation variation. Placement seeds do not establish independent trained models.

## 7.4 Single partition vocabulary

Every attempt uses exactly one `partition` value from the following enum.

```text
development
calibration
holdout_width
holdout_depth
holdout_large_depth
holdout_image
holdout_schedule
holdout_pressure
holdout_system
holdout_tool
holdout_device
holdout_model
mechanism
board
historical
exploratory
```

Additional dimensions such as source partition, measurement platform, toolchain and cohort are separate fields.

| Partition | Population | Permitted use |
|---|---|---|
| `development` | PILOT7, test fixtures, engineering smoke and engineering FREE probes | Debugging and qualification |
| `calibration` | T2 and T16 at P1, P8, P32, P64, P128, O5 and applicable shared FREE | Primary model fitting |
| `holdout_width` | T2 and T16 at P2, P4, P16 | Blind width prediction |
| `holdout_depth` | T32 at all eight widths | Blind depth/MLP prediction |
| `holdout_large_depth` | T131 and T164 | Blind larger-depth prediction |
| `holdout_image` | E05b and E05c images | Weight-distribution transfer |
| `holdout_schedule` | E03, E06 IP and secondary precision/clock transfer | Schedule sensitivity |
| `holdout_pressure` | RB, RM and RBM | Resource scarcity |
| `holdout_system` | E10, E11 and E18 | Full-model feasibility and cost |
| `holdout_tool` | Vivado E12 | Tool transfer |
| `holdout_device` | E22 | Device transfer |
| `holdout_model` | E24 | Dimension and training transfer |
| `mechanism` | Geometry, topology, E19–E21 and boundary replications | Prespecified mechanism analysis |
| `board` | E13/E14 board captures | Physical measurement |
| `historical` | Pre-S0 data | Historical evidence |
| `exploratory` | New post-exposure questions | Exploratory analysis |

The 50 MHz calibration-width sensitivity cohort has `partition=calibration`, `fit_eligible=false` and its own clock-cohort identity.

All ordinary seeds of an implementation configuration stay in one partition.

A shared FREE observation retains its source partition and receives immutable reuse links. It cannot be counted as a second observation in another partition.

### Principal prediction population

- Six width-holdout groups.
- Eight depth-holdout groups.
- Six larger-depth groups.

Total **20 projected blind workload groups**, comprising 100 ordinary implementation configurations before seeds.

The primary 100 MHz calibration contains ten ordinary workload groups, 50 ordinary configurations and five shared FREE configurations.

Projected calibration attempts are 165.

The remaining primary E01 attempts are 219.

All E20 results are excluded from predictive recalibration.

## 7.5 Clock, rate and resource requirements

### Primary OOC requirement

100 MHz, 10 ns.

\[
R_0=P\times100\ \mathrm{Mtrits/s}
\]

under II=1 and continuous readiness.

### Lower-clock sensitivity

Implement T2 and T16 at calibration widths P1, P8, P32, P64 and P128 using O5 and the corresponding shared FREE controls.

Target 50 MHz, 20 ns.

Projected additional attempts:

\[
(2\times5\times5+5)\times3=\mathbf{165}.
\]

This is a separate physical clock treatment. A 100 MHz routing miss cannot simply be reclassified as a 50 MHz implementation.

### Higher-clock sensitivity

E06's secondary treatment uses 200 MHz, 5 ns.

Report both required-rate qualification and actual closure, including IO-limited cases.

### Cross-width useful-rate requirements

\[
R_0\in\{0.1,0.2,0.4,0.8,1.6,3.2,6.4,12.8\}
\ \mathrm{Gtrits/s}.
\]

Compare only widths and implementations meeting the same useful-rate requirement.

### Resource budgets

\[
\mathcal B=
\{0.01,0.025,0.05,0.10,0.25,0.50,0.75,0.90\}.
\]

For each budget, publish maximum qualified useful rate and the contributing implementation.

Leave empty feasible sets empty.

### Integrated clock ladder

The reference oscillator stays at 100 MHz.

| Cohort | Core clock | Core period |
|---|---:|---:|
| B25 | 25 MHz | 40 ns |
| B20 | 20 MHz | 50 ns |
| B12P5 | 12.5 MHz | 80 ns |

Use the objective activation rule in §11.2.

For every cohort, report:

- Useful projection trits per active projection cycle.
- Processed positions per second.
- Generated characters per second.
- Complete requests per second.
- Host-observed latency.

Do not merge cohorts into a single matched fixed-frequency comparison.

## 7.6 Projected attempt accounting

The following baseline assumes three responsive implementation seeds, the primary clock cohort, full execution of registered extensions, and no retries.

| Phase | Population | Projected work units |
|---|---|---:|
| W17 | Development pilot and engineering qualification | 51 |
| W18 | E01 primary aligned and shared FREE | 384 |
| W18 | 50 MHz secondary treatment | 165 |
| W19 | E20 pack-only factorial and controls | 10 |
| W20 | E05a larger depths | 90 |
| W20 | E03 unaligned | 45 |
| W20 | E02 storage-only OP/IP | 225 |
| W20 | E06 additional 100 MHz consumer | 360 |
| W20 | E06 200 MHz consumer and storage-only | 207 |
| W20 | E06 pressure treatments | 54 |
| W20 | E09 locality | 9 |
| W20 | E05b trained images | 336 |
| W20 | E05c synthetic routes | 504 |
| W20 | E05d geometry routes | 72 |
| W20 | E19 constant arithmetic | 30 |
| W20 | E21 dense BRAM | 54 |
| W20 | Additional boundary replication | Up to 84 |
| W23 | Integrated FREE placement controls | 2 |
| W23 | Uniform integrated routes including replication | 12 |
| W23 | Distinct E18 candidate route | Up to 1 |
| W25 | Final model image generation | Up to 5 |
| | **Subtotal** | **2,700** |

Additional synthesis-only or preflight work:

| Population | Projected work units |
|---|---:|
| E05c synthetic screening | 152 |
| E05d geometry screening | 108 |
| Tail diagnostics | 8 |
| Integrated synthesis preflight | 8 |
| **Subtotal** | **276** |

**Baseline projected box work units: up to 2,976.**

The count explicitly mixes different kinds of work units. The artifact must distinguish synthesis screens, pack-only jobs, placements, routes and image conversions.

Integrated synthesis preflight may supply the immutable synthesis parent of a later route. It must not be charged twice in actual elapsed-time accounting.

The E01/E03/E05a core portfolio contains 519 projected slots including shared FREE controls.

The independent Vivado baseline adds up to 569 external work units. E22 and E24 add 48 and 144 when activated.

Retries, additional integrated clock rungs, altered recipes and independently reproduced implementations require separate identities and budgets.

## 7.7 Boundary replication

Use calibration observations only.

1. Compute the predicted resource difference between the best two ordinary families at each eligible calibration workload.
2. Prefer adjacent-width intervals with a predicted winning-family change.
3. Rank by the smallest predicted total-cost difference.
4. Break ties by ascending \(N\), then \(P\).
5. Choose two distinct workloads, preferring distinct widths to permit separate FREE controls.
6. Freeze the selection before releasing held-out observations.
7. Repeat O5 and the matching FREE control at seeds 4–10.

The upper bound is

\[
2\times6\times7=\mathbf{84}
\]

additional attempts.

Reuse identical controls according to §5.7.

A replication prompted by a surprising held-out observation is exploratory and requires its own registration.

## 7.8 Projected runtime and capacity

These are planning scenarios. They are not observed implementation runtimes.

### W17–W20

| Block | Planning assumption | Projected time |
|---|---|---:|
| W17 | Structural pilot, seed qualification, smoke and engineering memory probes | 24–48 h, subject to probe availability |
| W18 | 549 implementation slots at 150 s | 22.9 h |
| W19 | Eight synthesis/pack cells and two reused pack checks | 11.3 h cap before review |
| W20 small/medium | 1,917 attempts at 150 s | 79.9 h |
| W20 pressure | 54 attempts at 30 minutes | 27 h |
| W20 larger depth | 90 attempts at 45 minutes | 67.5 h |
| W20 locality | Nine attempts at four hours | 36 h |
| W20 synthesis-only | 268 screens at two minutes | 8.9 h |

W20 nominal projection is approximately **219.3 hours**.

A stress scenario using ten minutes per small/medium implementation, one hour per pressure job, two hours per large-depth job, eight hours per locality job and five minutes per screen requires approximately **647.8 hours**.

The publication plan's 12–18 January window contains 168 hours.

The complete nominal W20 program therefore exceeds the allocated window even before recovery. The queue policy in §13.8 is mandatory.

The P1 deep LOGIC and full-model LOGIC implementations receive separate runtime-class forecasts. Their unverified runtime cannot be inferred from small OOC examples.

### Integrated reservation

The planned 19 January–12 February reservation contains 600 calendar hours.

| Allocation | Projected maximum |
|---|---:|
| Eight uniform seed-1 routes | 304 h |
| Four additional INIT-P/BRAM routes | 152 h |
| One selected candidate route | 38 h |
| Two FREE placement controls | 16 h |
| Separate synthesis-screen allowance | 8 h |
| **Conservative primary allocation** | **518 h** |
| **Remaining nominal allowance** | **82 h** |

This upper-bound accounting conservatively includes the preflight synthesis allowance even where synthesis is reused within a 38-hour route allocation.

One additional clock rung can require up to four decisive route attempts and two placement controls, or another 168 hours before separate preflights and review.

The primary reservation does not guarantee completion of a clock fallback cohort.

No integrated fit or route outcome is predicted from the reservation.

---

# 8. Statistical protocol, replication and sealing

## 8.1 Experimental units

A workload group is fixed by:

- Logical image and segment layout.
- \(N,P,A\).
- Schedule and access contract.
- Consumer and observation boundary.
- Clock.
- Resource reservation.

Storage family and organization are treatments.

Implementation seeds create nominally matched implementation observations. They are not independent images, stories or trained models.

Different netlists at the same seed do not necessarily share random decisions. Nominal matching does not imply variance reduction.

## 8.2 Seed responsiveness and effective replication

Reuse byte-identical synthesis output across implementation seeds for each configuration.

Freeze placer, router, thread count and nondeterminism-sensitive settings.

### Mandatory W17 test

Implement seeds 1, 2 and 3 for:

- PILOT7 P8 BRAM.
- PILOT7 P8 INIT-P.
- PILOT7 P128 INIT-P.

Use the original pilot's seed-1 attempts and six additional attempts.

Compare:

- Normalized sorted cell-to-BEL bindings.
- Routed resource signatures.
- Critical-path timing reports.
- Exact accumulated seed settings.

Ignore timestamps and irrelevant serialization order.

### Decision rule

If corresponding seeds produce different placements, retain the three-seed schedule and report per-configuration effective distinct counts.

If all three pilot configurations collapse to the same seed-independent placement:

1. Stop before W18 collection.
2. Record the deterministic behavior.
3. Qualify supported implementation-strategy perturbations using development fixtures.
4. Freeze one baseline and up to two distinct validated placement strategies.
5. Replace the nominal three-seed treatment in the matrix and reseal before collection.

Changes to placement algorithms or directives are strategy sensitivity treatments.

If no distinct supported placement strategies are available, run one effective realization and remove uninformative repeats from the execution budget.

Report robust two-of-three endpoints as unavailable in the collapsed population. Do not reinterpret one deterministic result as replicated evidence.

Partial seed collapse in subsequent workloads must be recorded individually.

Boundary seed expansion is canceled for a globally seed-insensitive flow unless a new strategy experiment is approved and sealed before exposure.

## 8.3 Required summaries

For each treatment report:

- Planned.
- Attempted.
- Functionally verified.
- Realization verified.
- Synthesis completed.
- Pack completed.
- Placement completed.
- Routing completed.
- Legally routed.
- Timing-qualified.
- Censored and reason.
- Blocked.
- Unattempted.
- Effective distinct implementations.

Publish all per-seed values, median and range of eligible physical counts and final timing.

Report closure over both planned and attempted populations.

For a lower-is-better response,

\[
\delta_s=Y_{A,s}-Y_{B,s},
\]

\[
g_s=\frac{Y_{B,s}-Y_{A,s}}{Y_{B,s}},
\quad Y_{B,s}>0.
\]

Compute nominally matched differences before summarizing.

Report undefined ratios explicitly.

Show unpaired sensitivity where nominal seed matching could materially influence interpretation.

## 8.4 Uncertainty

Use deterministic bootstrap seed 9001 and 10,000 resamples where an appropriate sampling unit exists.

| Analysis | Resampling unit |
|---|---|
| Model selection | Complete held-out workload group |
| Synthetic sensitivity | Independently generated image |
| Trained sensitivity | Projection identity with checkpoint pairing retained |
| Quality | Story, retaining all its windows |
| Training variation | Independent training seed |
| Board performance | Independently programmed block |
| Energy | Programming block, then repeated windows within block |

Report 95% percentile intervals.

For correlated projection subsets, disclose overlap and include grouped sensitivity by source layer or checkpoint where informative.

Three implementation seeds support raw observations, median and range. They do not justify precise sampling-distribution claims.

Board logits within a request are correlated. Their count measures coverage.

Use Wilson intervals only for defensibly independent binary trials.

Report the limitations of three programming blocks and three training seeds.

## 8.5 Timing eligibility

A legal completed route that misses the target:

- Counts as route completion.
- Contributes final static timing evidence.
- Contributes valid physical resource measurements.
- Fails timing-constrained feasibility at that target.

It cannot enter a lower-clock physical frontier without an activated lower-clock implementation treatment.

Any secondary estimate inferred from existing STA retains the projected label.

For the robust OOC frontier, require at least two of three distinct effective implementation realizations to meet the target.

Report the stricter three-of-three result separately.

A single-seed integrated uniform result supports a seed-specific feasibility observation. It cannot establish robust seed-independent closure.

## 8.6 Missingness and censoring

Distinguish:

1. Functional failure.
2. Realization mismatch.
3. Tool or infrastructure failure.
4. Demonstrated architectural capacity violation.
5. Timing miss.
6. Timeout.
7. Memory-cap termination.
8. Host reset or interruption.
9. Blocked dependency.
10. Unattempted treatment.
11. Incomplete binding evidence.
12. Treatment collapse.

Only a documented architectural lower bound or verified design-capacity violation establishes architectural infeasibility.

**A stage terminated at the authorized 9 GiB cap is censored-by-cap.**

Record:

```text
status = censored
failure_class = memory_cap
censor_reason = censored_by_cap
cap_kib = 9437184
```

Preserve every valid completed predecessor stage.

Neither a 9 GiB cap termination nor an unavailable timing result establishes that an integrated design will or will not fit or route.

Report:

- Observed feasible frontier.
- Missing-candidate sensitivity.
- Number of unresolved configurations that could change a winner.
- Execution-budget dependence.

Do not impute missing physical occupancy, slack, frequency, board throughput or energy.

## 8.7 Selection loss

For each evaluable workload:

- A feasible recommendation receives uncapped normalized regret in the ordinary-regret analysis.
- Its bounded decision loss is \(\min(1,r_{\mathrm{total}})\).
- A verified infeasible recommendation receives bounded loss 1.
- An abstention when a feasible alternative exists receives loss 1.
- A censored recommendation receives an unresolved loss interval \([0,1]\).
- A workload with no observed feasible implementation is reported separately.

Compare the selector and each heuristic on the same workload set.

Report identification bounds for model-minus-baseline loss under unresolved recommendations.

Report recommendation failures and abstentions before median finite regret.

The principal ranking uses the median bounded decision loss. Report mean bounded loss and worst finite regret as supporting diagnostics.

## 8.8 Multiple comparisons

Identify primary endpoints before observation.

The study emphasizes effect sizes, complete observations, resource mechanisms and applicability boundaries.

Do not select headline claims through uncorrected significance searches.

If formal confirmatory hypothesis tests are added, preregister the test family and use Holm adjustment.

An exploratory analysis retains its exploratory designation.

## 8.9 Prediction sealing and access control

### Registration seal

Before W18:

1. Generate the complete configuration matrix.
2. Assign the single partition enum.
3. Produce all available logical and physical-image manifests.
4. Freeze geometry equations, features, estimator, thresholds, decision rules and fallback conditions.
5. Freeze seed-response decisions.
6. Hash the matrix, source revision, inventory, analysis code, wrappers, toolchain and constraints.
7. Create a canonical registration manifest.

### Prediction seal

After calibration:

1. Fit the frozen estimators.
2. Save model coefficients, standardization transforms and cross-validation results.
3. Save all held-out candidate predictions, exclusions and rankings.
4. Record the two boundary-replication choices.
5. Record expected uncertainty and evaluation settings.
6. Seal the complete prediction bundle.
7. Obtain independent verification.
8. Release held-out configurations for collection.

### Cryptographic mechanism

Each seal must contain:

- Canonical manifest SHA-256.
- Complete content digest inventory.
- Source and analysis commits.
- UTC creation time.
- Named custodian identity.
- A signed Git tag on an approved remote, or equivalent detached signature.
- An independently verifiable external timestamp over the bundle digest, using an approved RFC 3161 timestamp authority or immutable registration service.
- Independent archival copy.

A local file modification time or mutable branch alone does not satisfy the seal.

A private external timestamp may cover only the digest to protect unpublished source.

### Separation of duties

The fitting agent cannot access withheld implementation outcomes before the prediction seal.

The execution custodian may inspect the minimum diagnostics required for safety and infrastructure recovery.

The restriction applies to:

- Box implementation.
- External Vivado implementation.
- Transfer-device implementation.
- External synthesis services.
- Shared result dashboards and machine-readable summaries.

No external host may begin a held-out implementation before the relevant seal.

### Additional seals

- Freeze E18 unconditional predictions before integrated outcomes.
- Freeze any preregistered FREE-conditioned prediction update before the corresponding ordinary implementation.
- Seal device and model transfer predictions before their implementation.
- Freeze the quality evaluation manifest before evaluating its outputs.

A material change to RTL, image mapping, constraints, estimator or numerical contract after exposure opens a new series. Preserve the first result.

---

# 9. S0.7 — Physical measurement and normalized cost

## 9.1 Device capacities

Use the following XC7A200T published physical denominators, subject to confirmation against the qualified device database and AMD 7-series documentation.

| Resource | Symbol | Capacity |
|---|---|---:|
| General LUT positions | \(L\) | 134,600 |
| Memory-mode-capable LUT positions | \(M\) | 46,200 |
| FF positions | \(F\) | 269,200 |
| RAMB36 equivalents | \(B\) | 365 |
| DSP48E1 sites | \(D\) | 740 |
| CARRY4 sites | \(C\) | 33,650 |
| Slices | \(S\) | 33,650 |
| SLICEM slices | \(S_M\) | 11,550 |
| SLICEL slices | \(S_L\) | 22,100 |
| RAMB18 halves | \(B_{18}\) | 730 |

\[
M_{\mathrm{capacity}}=4\times11550=46200.
\]

The package and speed grade must match the intended target.

## 9.2 Primary resource vector

For a completely placed design,

\[
\mathbf u(d)=
\left(
\frac{L}{134600},
\frac{M}{46200},
\frac{F}{269200},
\frac{B}{365},
\frac{D}{740},
\frac{C}{33650}
\right).
\]

\[
\boxed{DF_{\max}(d)=\max_k u_k(d)}
\]

Report fractions, percentages and all tied binding coordinates.

\[
B=N_{\mathrm{RAMB36}}+\tfrac12N_{\mathrm{RAMB18}}.
\]

Do not count both a RAMB36 and its constituent halves.

Additional diagnostics:

\[
DF_{\mathrm{slice}}=S/33650,
\]

\[
DF_{\mathrm{memslice}}=S_M^{\mathrm{required}}/11550,
\]

\[
DF_{\mathrm{extended}}=
\max(DF_{\max},DF_{\mathrm{slice}},DF_{\mathrm{memslice}}).
\]

Retain the primary six-coordinate definition in every matched analysis.

For exact binding-coordinate ties, report the complete set. Score a predicted single binding coordinate as correct if it is in that set. Resolve predicted ties by the fixed order L, M, F, B, D, C.

## 9.3 Physical BEL census

Extend the repository's BEL, attribution and Xilinx-stat parsers.

Required inputs:

- Unique synthesis top and complete netlist.
- Source-origin map.
- Packed design and reconciled pack log.
- Matching placement or routed artifact.
- Tool and chip database identity.
- FASM when supported for cross-checks.

Construct source origins before hierarchy information is lost.

### LUT position identity

Normalize validated bindings to

```text
(tile, slice_name, A/B/C/D, 5-or-6-half)
```

The physical LUT-position key is

```text
(slice_name, A/B/C/D)
```

| Occupants | Packed cells | Physical LUT positions |
|---|---:|---:|
| Same-source A5LUT and A6LUT | 2 | 1 |
| Same-source A5LUT and B6LUT | 2 | 2 |
| Unrelated A5LUT and A6LUT | 2 | 1 |
| Verified unsplit dual-output primitive | 1 | 1 |

A packer's `SLICE_LUTX` count is a logical packed population.

Synthesis `BEL` and `LOC` properties can represent constraints. Physical measurement requires verified implemented bindings.

Recognize version-specific binding aliases only after fixture validation.

### Source pairing

Classify each expected INIT-P source leaf as:

```text
paired
separated
unsplit_dual
single_output_proven
unknown
```

Report the complete expected population and each class count.

`single_output_proven` requires proof that the unused output was legitimately eliminated.

Unknown state cannot be counted as paired or separated.

Report pack-pair intent separately from placed pairing.

### Distributed memories and SRLs

Recognize relevant RAM32M, RAM64M, RAM32X*, RAM64X*, RAM128X*, RAM256X*, SRL16*, SRLC32* and verified aliases.

Expand multi-position primitives into actual occupied positions.

Count memory-mode LUT positions in both L and M.

Ordinary LUT logic placed in a SLICEM contributes to L alone.

Report memory-mode conflicts, blocked positions and whole-slice requirements.

### Other physical resources

Count actual occupied FF, carry, DSP and RAMB sites.

Report MUXF7/F8, clock buffers, MMCMs, package IO and recoverable routing resources separately.

## 9.4 Attribution

Primary categories:

1. Coefficient storage.
2. Selector and address generation.
3. Alignment and access adapters.
4. Consumer arithmetic.
5. Activation and output delivery.
6. Divider and square root.
7. KV.
8. Auxiliary immutable tables.
9. UART, clock, reset and control.
10. Observation wrapper.
11. FREE trit producer.
12. Resource-pressure filler.
13. Other and unresolved.

For E20, publish the prescribed ROM, selector, divider, datapath and other aggregation.

Use exact source paths, verified origin attributes, primitive identity and driver/sink connections.

Attribute packer-generated carry feed-through LUTs to their consuming carry cone. Attribute duplicates using their consuming pin and record original driver identity.

Weight-macro selectors belong to selector logic even when their source module also contains coefficient leaves.

Do not infer that every integrated BRAM belongs to KV.

### Shared-position accounting

For unrelated logical cells sharing a LUT position, divide the position equally among occupants.

For a slice containing several occupied LUT positions, divide each category's position shares by the number of occupied LUT positions in that slice.

Fractional category shares must sum to the physical total.

Report nonadditive whole-slice presence separately.

Unresolved occupants remain in the unresolved population.

## 9.5 Coverage and same-stage joins

Required census fields include:

```text
binding_coverage
origin_coverage
source_pair_coverage
memory_mode_coverage
reconciled_packed_lutx
unresolved_cell_ids
contradictions
physical_stage
```

Rules:

- Require complete valid binding and mode coverage for every published physical coordinate.
- Require all six coordinates for \(DF_{\max}\).
- Require at least 95% known origin by packed LUT count for category contrasts.
- Require complete pairing status for the population claimed.
- Preserve numeric zero for observed empty populations.
- Use null for unavailable totals.
- Use null coverage percentages when their denominator is zero.
- Separate partial observations from complete totals.
- Reject duplicate half bindings, incompatible occupants, ambiguous aliases, mixed seeds, mismatched tops and stale parents.

Complete-versus-FREE resource subtraction requires identical physical stages.

For integrated comparisons, **post-placement census is mandatory for every ordinary arm and FREE control**.

Post-route occupancy is an additional observation and must not be subtracted from a placement-only control.

For category \(c\),

\[
r_c^{\mathrm{known}}
\le r_c\le
r_c^{\mathrm{known}}+r_{\mathrm{unresolved}}.
\]

Apply equivalent uncertainty bounds to producer and observation attribution when they affect incremental claims.

## 9.6 Parser fixtures

The automated parser suite must include:

- Same-position source pairs.
- Separated source halves.
- Unsplit dual outputs.
- Unrelated shared occupants.
- Ordinary and memory-mode LUTs in a SLICEM.
- Multi-position distributed-memory modes.
- RAMB36 and independently used RAMB18 halves.
- Pack-only constraints without placement.
- Partial attribution and binding.
- Empty valid top.
- Missing top.
- Malformed or truncated JSON.
- Reordered JSON serialization.
- Mixed seed or stale-parent input.
- Duplicate physical bindings.
- Carry feed-through and duplicate provenance.
- Observed zero and unavailable counter.
- Distinct selector graphs with equivalent numerical outputs.
- FREE producer subtraction and mixed-stage rejection.

Require deterministic sorted output for identical inputs.

Runtime and timestamp fields remain outside the deterministic census payload.

The attribution parser shall return distinguishable success, invalid-input and insufficient-coverage outcomes.

## 9.7 Useful throughput

\[
R_w=f_{\mathrm{op}}
\frac{N_{\mathrm{useful\ consumed}}}{C_{\mathrm{elapsed}}}.
\]

Count each useful logical coefficient consumed by correct computation once.

Exclude:

- Padding.
- Invalid lanes.
- Physical replicas.
- Speculative and discarded requests.
- Retransmitted stalled responses.

A dense zero coefficient remains useful work if consumed by the specified operation.

Report actual nonzero arithmetic and zero-skipping separately.

Under ideal continuous issue,

\[
R_w=Pf_{\mathrm{op}}/II.
\]

Complete-projection rate is

\[
R_{\mathrm{projection}}=
f_{\mathrm{op}}/C_{\mathrm{complete\ projection}}.
\]

For constant arithmetic, report completed dense-equivalent workload and actual specialized arithmetic separately.

Use projected evidence for rates derived from simulation and assumed clocks. Use measured-board evidence only for qualified physical timing observations.

## 9.8 Throughput-constrained cost

For storage family \(s\),

\[
DF^*(s,R_0)=
\min_{\substack{d\in s\\
\mathrm{functional}\\
\mathrm{realization\ valid}\\
\mathrm{legally\ routed}\\
\mathrm{timing\ met}\\
R_w(d)\ge R_0}}
DF_{\max}(d).
\]

The principal OOC design estimate uses median physical demand across qualifying nominally matched implementations.

Apply the effective-replication requirements in §8.2.

Report:

- Per-implementation frontier.
- Robust two-of-three frontier where supported.
- Three-of-three sensitivity.
- Closure count.
- Failure and censoring populations.

Additional efficiency metrics:

\[
\eta_w=R_w/DF_{\max},
\]

\[
\eta_{\mathrm{char}}=
R_{\mathrm{verified\ generated\ characters}}/DF_{\max}.
\]

The second requires qualified board evidence.

## 9.9 Incremental and residual capacity

Let \(r\) be a complete implementation vector, \(r_F\) the matched FREE vector and \(p\) the attributed FREE producer vector.

\[
b=r_F-p,
\]

\[
\Delta r=r-b.
\]

Report signed increments individually.

Define

\[
DF_{\mathrm{inc}}^+
=\max_k\frac{\max(0,\Delta r_k)}{C_k}.
\]

This is the mandatory incremental H1/H4 selection metric.

Also report

\[
\Delta DF_{\max}
=DF_{\max}(r)-DF_{\max}(b).
\]

The difference of maxima and maximum coordinate increment measure different effects. They must retain separate names.

Residual-capacity diagnostics are

\[
DF_{\mathrm{residual}}
=\max_{k:C_k-b_k>0}
\frac{\Delta r_k}{C_k-b_k},
\]

\[
DF_{\mathrm{residual}}^+
=\max_{k:C_k-b_k>0}
\frac{\max(0,\Delta r_k)}{C_k-b_k}.
\]

Report exhausted coordinates separately.

A negative increment can reflect optimization interaction. Do not clamp the underlying signed vector.

The primary physical result remains total \(DF_{\max}\).

### Observation sensitivity

Publish the attributed wrapper vector \(o\) and a diagnostic wrapper-adjusted fraction

\[
DF_{\mathrm{without\ observation}}
=\max_k\frac{r_k-o_k}{C_k}
\]

when attribution supports it.

This diagnostic does not replace the complete implementation measurement.

## 9.10 Structural rate bound

\[
R_{\mathrm{system}}\le
\min(R_{\mathrm{storage}},
R_{\mathrm{activation}},
R_{\mathrm{consumer}},
R_{\mathrm{writeback}}).
\]

Express all components in common useful-trit units using the actual schedule.

Report memory enables, useful lanes, pipeline utilization, stalls, activation delivery and writeback limits.

The physical-resource metric does not independently establish routability, timing or congestion behavior.

---

# 10. S0.8 — Receipt schema and provenance

## 10.1 Schema identity

Use `taalas-experiment-v2`.

Legacy receipts remain accessible through a separate migration adapter.

Durable organization:

```text
<archive>/
  <series>/
    <experiment>/
      <configuration>/
        <image>/
          impl-<seed-or-strategy>/
            attempt-<immutable-id>/
              manifest.json
              configuration.json
              stages/
              census.json
              receipt.json
```

Small approved receipts and indices may reside in Git.

Generated ROMs, implementation netlists, complete run directories and bitstreams remain outside Git.

The owner must approve archival access, retention, redundancy and redistribution.

## 10.2 Attempt identity

Required fields:

| Field | Contract |
|---|---|
| `schema_version` | `taalas-experiment-v2` |
| `series_id` | Frozen methodology and design series |
| `experiment_id` | E01–E26 |
| `configuration_id` | Stable human-readable treatment identity |
| `configuration_sha256` | Canonical complete treatment digest |
| `image_id` | Image-registry ID or explicit FREE/control ID |
| `image_sha256` | Physical-image manifest digest where applicable |
| `logical_trits_sha256` | Logical coefficient identity where applicable |
| `seed` | Structured seed dimensions |
| `strategy_id` | Tool-specific implementation strategy |
| `attempt_id` | Globally unique immutable attempt identity |
| `parent_attempt_id` | Retry or reuse parent, otherwise null |
| `git_sha` | Full source commit |
| `source_tree_clean` | Must be true for publication execution |
| `partition` | Exact §7.4 enum |
| `source_partition` | Original partition for transferred or reused evidence |
| `fit_eligible` | Explicit boolean |
| `clock_cohort` | Frozen timing treatment |
| `created_at_utc` | UTC timestamp |
| `supervisor_version` | Exact supervisor identity |

No attempt identity may be reused across worktrees or machine replacements.

## 10.3 Configuration identity

Hash the complete configuration, including:

```text
device, package, speed grade, top
P, A, accumulator width, I, J, N and segments
schedule and address units
pipeline stages and II
storage family and realization
selector graph and bank layout
wrapper, stimulus and observable boundary
resource reservation
clock and generated-clock constraints
reset and handshake versions
ordered source dependency closure
generated files and payloads
defines, parameters and include paths
toolchain and chip database
synthesis, pack, placement and route recipe hashes
```

Synthesis reuse must match every synthesis-affecting input.

A sampled subset of source or macro files is insufficient.

## 10.4 Toolchain and host identity

Record:

- Exact versions and SHA-256 of executables.
- ABC, frontend and plugin identities.
- Technology-map and primitive-library digests.
- Architecture, part, package, speed grade and timing database identity.
- Project X-Ray database identity.
- Immutable tool environment or derivation identity.
- Vivado release/build and strategy when used.
- OS, CPU architecture, allocated cores, thread count, RAM and host class.
- Exact sanitized argv.
- Generated execution scripts.
- Constraint source and resolved constraint digests.

Exclude credentials, private identifiers and raw environment dumps.

A version string or existing database path alone cannot establish device identity.

## 10.5 Canonical stage list

Use this single stage vocabulary throughout collection, validation and analysis.

```text
preflight
generation
functional_rtl
synthesis
mapped_functional
storage_audit
pack
placement
routing
timing
physical_census
fasm_audit
frames
bitstream
program
board_capture
power_capture
analysis
```

`physical_census` may have separate placement and routed observations keyed by `physical_stage`.

Required stage fields:

| Field | Meaning |
|---|---|
| `status` | `planned`, `running`, `pass`, `fail`, `censored`, `blocked`, `not_applicable` |
| `completed` | Requested execution completed |
| `valid` | Stage-specific evidence validated |
| `exit_code` | Raw process exit or null |
| `signal` | Terminating signal or null |
| `start_utc`, `finish_utc` | Supervisor timestamps |
| `wall_s` | Observed elapsed time, preserving decimals |
| `peak_rss_kib` | GNU time or identified equivalent |
| `peak_tree_rss_swap_kib` | Observed process-tree aggregate |
| `cap_kib` | Enforced execution limit |
| `timeout_s` | Stage timeout |
| `command_sha256` | Command identity |
| `inputs` | Ordered validated parent hashes |
| `outputs` | Relative paths, hashes, sizes and stage identities |
| `log_sha256` | Stage log digest |
| `time_sha256` | Resource-report digest |
| `validator_sha256` | Validator identity |
| `failure_class` | Controlled enum or null |
| `censor_reason` | Controlled censoring reason or null |

Record combined invocations explicitly.

When separate packing and placement memory measurements cannot be extracted, preserve one combined observation and leave unavailable substage peak values null.

Do not duplicate a process peak across stages.

## 10.6 Independent stage validation

| Stage | Minimum evidence |
|---|---|
| Generation | Full expected inventory, decoded content and image digest |
| Functional RTL | Exact source manifest and passing applicable numerical suite |
| Synthesis | Successful exit, complete parseable netlist and unique top |
| Mapped functional | Exact mapped input, simulation libraries and required checks |
| Storage audit | Requested-versus-realized technology, geometry and payload correctness |
| Pack | Completion, actual packed population and reconciled log |
| Placement | Completed placement, current artifact and physical bindings |
| Routing | Actual router completion, current output and independently validated legality |
| Timing | Final reports and constraints for every required clock |
| Physical census | Complete applicable binding, mode and attribution evidence |
| FASM audit | Implemented image identity and supported feature reconciliation |
| Bitstream | Complete parents, accepted implementation and successful nonempty conversion |
| Program | Exact approved file, detected device, permission and successful programmer |
| Board capture | Identified physical target, unique capture and retained observed data |
| Power capture | Calibrated instrument metadata, raw trace and synchronized workload |

A filename, shell-wrapper success, generic completion text or isolated binding string is insufficient.

## 10.7 Routing and per-clock timing

Correct frequency conversion:

```text
target_mhz = 1000.0 / clock_period_ns
```

Require finite positive periods.

Generate constraints and command-line frequency settings from the same manifest.

Use explicit seed, timing-allow-fail, placer and router settings in the applicable flow.

```text
--seed <implementation-seed>
--timing-allow-fail
--placer static
--router router2
```

For staged routing:

- Apply package pin constraints at placement.
- Read the exact validated placement parent.
- Use `--no-pack --no-place`.
- Do not reapply embedded package pin properties.
- If required by the pinned flow, remove only the saved router setting using a hashed, independently validated transformation.
- Refuse absent predecessors.
- Never regenerate or resynthesize route inputs.

### Router2 parsing

Recognize actual progress fields such as:

```text
iter=9 wires=62845 overused=0 overuse=0 archfail=0
```

Require:

- Evidence routing ran.
- Complete router termination.
- Final legality counters.
- No unresolved overuse or architecture failure.
- Parseable matching routed output.
- Exact parent and attempt identity.

Retain raw exits independently.

### Per-clock schema

Every required clock has a separate record.

```json
{
  "clock_id": "core",
  "source_clock_id": "board_ref",
  "target_mhz": 25.0,
  "period_ns": 40.0,
  "constraint_origin": "generated_clock",
  "constraint_verified": null,
  "report_stage": "routing",
  "reported_fmax_mhz": null,
  "setup_slack_ns": null,
  "hold_slack_ns": null,
  "pulse_width_pass": null,
  "unconstrained_endpoints": null,
  "timing_met": null,
  "evidence": "unverified",
  "report_sha256": null
}
```

Retain the board reference and generated processing clock separately.

For clocks with no synchronous endpoints, require explicit endpoint accounting and verified clock-generation/propagation evidence. Do not invent a frequency observation for an empty clock domain.

Use the final route-stage report for each required clock.

### Outcome classification

| Condition | Completed route | Legal route | Timing met | Classification |
|---|---|---|---|---|
| Synthesis failed | false | null | null | `synthesis_failure` or `mapping_failure` |
| Pack failed | false | null | null | `pack_failure` |
| Placement only | false | null | null | `placement_only` |
| Route interrupted | false | null | null | Applicable censoring class |
| Router terminated with conflicts | true | false | null | `illegal_route` |
| Legal route, incomplete timing | true | true | null | `timing_unverified` |
| Legal route, missed clock | true | true | false | `timing_miss` |
| Legal route, all required checks passed | true | true | true | null |
| Wrong realization | Retain independent facts | Retain independent facts | Retain independent facts | `realization_mismatch` |
| Provenance failure | Exclude untrusted facts | null where untrusted | null where untrusted | `provenance_failure` |

For new implementations, exit zero under timing-allow-fail does not establish closure.

A historical nonzero exit can be recovered as a legal routed timing miss only when retained evidence establishes timing as the sole final failure.

## 10.8 Failure taxonomy

```text
preflight_refusal
missing_prerequisite
missing_tool
wrong_device
wrong_package
wrong_speed_grade
source_mismatch
image_mismatch
functional_mismatch
illegal_coefficient
realization_mismatch
treatment_collapse
synthesis_failure
mapping_failure
pack_failure
capacity_exceeded
placement_failure
placement_only
routing_failure
illegal_route
timing_miss
timing_unverified
insufficient_binding_coverage
provenance_failure
artifact_corruption
timeout
memory_cap
host_reset
external_interruption
programming_failure
board_identity_failure
uart_protocol_failure
numerical_mismatch
instrumentation_failure
blocked_dependency
not_attempted
unknown_failure
```

Record one primary classification and additional independent diagnostics.

Exit 124 can indicate timeout. Exit 152 is associated with the historical memory wrapper. Exit 137 can indicate a terminating signal or memory event.

Corroborate every classification with supervisor evidence.

A raw exit number alone cannot establish cause.

## 10.9 Mandatory provenance chain

Every qualified model image must establish:

```text
checkpoint + architecture + vocabulary + training metadata
    → logical coefficients + scales + auxiliary tables
    → physical layout + generated implementation source
    → ordered source manifest + tools + constraints
    → synthesis netlist + storage audit
    → packed design + source origins
    → placed design
    → exact route input
    → routed design + per-clock timing
    → FASM or opened implemented checkpoint
    → validated configuration image
    → frames or equivalent conversion evidence
    → exact bitstream
    → successful programmer and device identification
    → board capture
    → numerical comparison and power trace
```

Every transition records actual input/output hashes and parent receipt hashes.

Recompute parent hashes before consuming artifacts.

### Implemented coefficient verification

For INIT-P and INIT-S:

- Verify exact reachable primitive identities and payload.
- Track split and duplicated descendants.
- Resolve physical LUT input permutations.
- Reconstruct expected output planes.
- Reconcile ties, selectors, lane ordering and all recoverable coefficient entries.

For open-flow FASM, validate the feature naming and bit order using pinned-tool fixtures.

For LUTRAM and BRAM, verify physical modes, addresses, data initialization, parity initialization and bank selection.

For LOGIC, use mapped functional equivalence or independently verified Boolean reconstruction.

For Vivado, verify the exact opened implemented checkpoint supplying the generated bitstream.

An unsupported implemented-design verification path cannot be replaced by a fresh decode of the original source ROM.

## 10.10 Stale-data protection

- Exclusively create each new attempt directory.
- Reject preexisting output directories.
- Resolve canonical paths and reject escapes through symbolic links.
- Keep generated material inside the approved attempt workspace.
- Do not create scratch links in repository source directories.
- Reject stale exits, logs, memory reports and netlists.
- Write receipts atomically through an independent supervisor.
- Require current-attempt output hashes and validated parent references.
- Permit synthesis reuse only through explicit immutable identity.
- Record interrupted attempts even if the tool cannot finalize its own receipt.
- Archive a verified small evidence package outside transient machine storage.
- Maintain an append-only matrix index linking one planned configuration to all attempt IDs.

## 10.11 Receipt fixture

The following is a synthetic planned-attempt fixture. It contains no EDA measurement.

```json
{
  "schema_version": "taalas-experiment-v2",
  "receipt_kind": "schema_fixture",
  "series_id": "s0-open-200t-aligned-r1",
  "experiment_id": "E01",
  "configuration_id": "T2-A-OP-P8-A8-bram",
  "configuration_sha256": null,
  "partition": "calibration",
  "source_partition": null,
  "fit_eligible": true,
  "clock_cohort": "OOC100",
  "image_id": "T2",
  "image_sha256": null,
  "logical_trits_sha256": null,
  "attempt_id": "fixture-0001",
  "parent_attempt_id": null,
  "git_sha": "cd94f511f383b601f0076c30e3ce833921d4c4d5",
  "source_tree_clean": null,
  "created_at_utc": null,
  "supervisor_version": null,
  "seed": {
    "training": 42,
    "image_generation": null,
    "implementation": 1,
    "verification": [101, 103, 107],
    "bootstrap": 9001
  },
  "strategy_id": "static-router2",
  "configuration": {
    "device": "xc7a200tsbg484-1",
    "package": "sbg484",
    "speed_grade": "-1",
    "top": "p_storage_ooc",
    "storage_requested": "bram",
    "storage_realized": null,
    "access": "aligned_word",
    "schedule": "output_parallel",
    "n_trits": 2048,
    "inputs": 16,
    "outputs": 128,
    "p": 8,
    "activation_bits": 8,
    "accumulator_bits": 32,
    "word_bits": 16,
    "word_depth": 256,
    "read_latency": 1,
    "initiation_interval": 1,
    "reservation": "R0"
  },
  "limits": {
    "tree_rss_swap_kib": 9437184
  },
  "toolchain": {
    "yosys_required": "0.71",
    "nextpnr_xilinx_required": "1.0.0",
    "yosys_binary_sha256": null,
    "abc_binary_sha256": null,
    "nextpnr_binary_sha256": null,
    "chipdb_sha256": null,
    "source_manifest_sha256": null,
    "constraints_sha256": null
  },
  "stages": {
    "synthesis": {
      "status": "planned",
      "completed": false,
      "valid": false,
      "exit_code": null,
      "wall_s": null,
      "peak_rss_kib": null,
      "peak_tree_rss_swap_kib": null,
      "cap_kib": 9437184,
      "inputs": [],
      "outputs": []
    },
    "pack": {
      "status": "planned",
      "completed": false,
      "valid": false
    },
    "placement": {
      "status": "planned",
      "completed": false,
      "valid": false
    },
    "routing": {
      "status": "planned",
      "completed": false,
      "valid": false
    },
    "timing": {
      "status": "planned",
      "completed": false,
      "valid": false,
      "clocks": [
        {
          "clock_id": "ooc",
          "source_clock_id": null,
          "target_mhz": 100.0,
          "period_ns": 10.0,
          "constraint_verified": null,
          "reported_fmax_mhz": null,
          "setup_slack_ns": null,
          "hold_slack_ns": null,
          "timing_met": null,
          "evidence": "unverified"
        }
      ]
    }
  },
  "verification": {
    "functional_pass": null,
    "storage_realization_pass": null,
    "parent_chain_pass": null
  },
  "outcome": {
    "status": "planned",
    "route_completed": false,
    "route_legal": null,
    "timing_met": null,
    "failure_class": null,
    "censor_reason": null,
    "board_verified": false,
    "eligible_for_comparison": false
  },
  "metrics": {
    "physical_lut_positions": {
      "value": null,
      "unit": "positions",
      "evidence": "unverified",
      "derived": false
    },
    "df_max": {
      "value": null,
      "unit": "fraction",
      "evidence": "unverified",
      "derived": true,
      "input_metric_ids": [],
      "formula_id": "physical_df_v1"
    }
  },
  "provenance": {
    "parent_receipt_sha256": [],
    "synthesis_netlist_sha256": null,
    "placed_netlist_sha256": null,
    "route_input_sha256": null,
    "routed_netlist_sha256": null,
    "fasm_sha256": null,
    "frames_sha256": null,
    "bitstream_sha256": null,
    "board_capture_id": null
  }
}
```

Production receipts conditionally require all applicable stage fields and parent hashes.

A fixture, planned attempt or incomplete stage cannot pass accepted-result validation.

## 10.12 Historical migration

Create a distinct historical recovery series using `partition=historical`.

The documented migration inventory contains:

- 20 historical planned OOC corners.
- 16 documented completed routes.
- Five documented timing passes.
- Eleven documented routed timing misses.
- Four BRAM mapping failures.

These are historical documented counts. Per-attempt timing evidence receives `nextpnr_timed` only where independently established.

Preserve configuration differences, legacy architecture names, package and source identities.

Recover observations only from authorized, independently validated artifacts.

Missing evidence remains unverified.

---

# 11. S0.9 — Board qualification and measurement

## 11.1 Board identity and constraints

Target Digilent Nexys Video, XC7A200T-1SBG484C.

The repository's proposed Rev. A mapping is:

| Signal | Pin | IO standard |
|---|---|---|
| Reference clock | R4 | LVCMOS33 |
| CPU_RESETN | G4 | LVCMOS15 |
| FPGA UART RX | V18 | LVCMOS33 |
| FPGA UART TX | AA19 | LVCMOS33 |
| User LEDs | T14, T15, T16, U16, V15, W16, W15, Y13 | LVCMOS25 |

Before physical programming, record:

- Actual board model and PCB revision.
- FPGA marking.
- Approved supply and board configuration.
- USB interface identity.
- Laboratory permission and operating procedure.

The physical board identity is currently unverified.

A different revision, part or package requires a reviewed constraint manifest.

## 11.2 Clock generation, ladder and reset

Use a 100 MHz board reference and a supported global-clock generation path.

The proposed common implementation uses `MMCME2_BASE` with:

```text
CLKIN1_PERIOD    = 10.000 ns
DIVCLK_DIVIDE    = 1
CLKFBOUT_MULT_F  = 10.0
```

| Cohort | `CLKOUT0_DIVIDE_F` | Projected VCO | Projected core clock | UART clocks/bit |
|---|---:|---:|---:|---:|
| B25 | 40.0 | 1,000 MHz | 25 MHz | 217 |
| B20 | 50.0 | 1,000 MHz | 20 MHz | 174 |
| B12P5 | 80.0 | 1,000 MHz | 12.5 MHz | 109 |

UART settings use nearest-integer division at 115,200 baud. Record realized baud and relative error.

Before freezing the implementation, verify the legal primitive operating range, speed grade, buffer topology, feedback configuration and tool support.

A separately qualified supported clock architecture may replace the proposed MMCM implementation if necessary.

Any clock-enable alternative must close timing at its actual parent clock and report effective enabled cycles.

### Objective clock-ladder rule

Begin with B25.

The decisive set comprises seed-1 P1 INIT-P, P1 BRAM, \(P^*\) INIT-P and \(P^*\) BRAM.

After the decisive set is accounted for:

1. If all four satisfy timing, retain the current cohort.
2. If at least one otherwise valid legal route has a processing-clock timing miss, activate the next lower common cohort.
3. Reimplement the complete decisive set at that cohort, subject to independent feasibility and budget accounting.
4. Retain every earlier result.
5. Stop after B12P5 or when the current decisive set qualifies without a processing-clock timing miss.

A proven reference-clock constraint failure, broken clock generator or missing timing report requires engineering correction. It does not by itself trigger frequency relaxation.

A memory-cap termination, software failure or interrupted route cannot be reclassified as evidence that lowering frequency is necessary.

The comparison cohort is the highest rung with a complete qualifying decisive set. If no such rung exists, report the highest rung with each available matched pair separately.

The remaining uniform designs and replications use the selected common cohort. No family-specific clock relaxation is permitted.

Each activated rung requires:

- New constraint and timing identities.
- Appropriate UART configuration.
- Qualified clock/reset design.
- Matching FREE control when used for incremental claims.
- Applicable physical smoke evidence.
- Fresh route and timing evidence.

### Timing acceptance

Require:

- Explicit 10 ns board reference.
- Correct generated-clock relationship.
- Actual required processing period.
- Verified clock buffers and clock routing.
- Endpoint coverage for all synchronous clocks.
- No unexplained unconstrained synchronous paths.
- Setup closure on all populated required domains.
- Hold, recovery/removal and pulse-width evidence where supported.
- Explicit CDC analysis and justified exceptions.
- Final report verification following route resume.

A fallback frequency option for an otherwise unrecognized nextpnr processing clock is acceptable only when the resulting constraints and final reports independently demonstrate the correct reference and processing-clock requirements.

An implementation unable to establish the intended clock constraints is ineligible for board qualification.

### Reset and UART CDC

- Asynchronously assert reset where necessary.
- Synchronize release through at least two registers per active domain.
- Keep application logic reset until clock lock is stable.
- Synchronize UART RX through at least two CDC-marked FFs.
- Validate the center of the start bit and the stop-bit level.
- Detect framing errors.
- Recover from lost lock and reset during traffic.

## 11.3 Host programming contract

All ordinary programming entry points must use one identity and permission gate.

The approved openFPGALoader volatile-programming invocation is:

```bash
openFPGALoader -b nexysVideo -m <validated-absolute-bitstream-path>
```

`-m` selects SRAM programming. Persistent flash programming is excluded.

Requirements:

- No persistent programming option in ordinary entry points.
- No unchecked arbitrary programmer arguments.
- Resolve and verify the approved file and hash immediately before invocation.
- Detect the authorized device and matching board.
- Verify programmer, UART and appropriate permissions.
- Reject missing or wrong target, unavailable image and unsuccessful program exit.
- Apply the same checks to alternative host backends.
- Distinguish mock, dry-run and physical operation in the receipt.
- Require a nonempty unique physical capture ID.
- A skipped program operation cannot produce successful physical evidence.

Repair all host scripts, wrappers and queue instructions consistently.

Mock tests must assert the exact subprocess argument sequence and every refusal path.

## 11.4 Gate D1 and Gate D2

### Gate D1 — Physical smoke

Obtain an early physical session, preferably before 19 January 2027.

The approved smoke image alone may bypass trained-model coefficient verification.

Bind:

- Approved bring-up top.
- Source and XDC digests.
- Intended board and package.
- Exact clock cohort.
- Implemented clock/reset design.
- Bitstream digest.
- Nonzero build signature.
- Permission for SRAM programming.

The design must demonstrate:

1. The `NEXY\n` bootstrap signature.
2. A nonzero manifest-bound build ID.
3. Visible heartbeat.
4. UART echo of multiple distinct payloads.
5. Reset and deterministic rearm.
6. Independent clock observation or an approved frequency measurement.

If retaining `0xE0`/`0xE1` echo delimiters, define escaping or exclude the delimiter values from ordinary echo patterns and test them separately.

Smoke receipt requirements:

- Exact smoke bitstream digest.
- Board identity.
- Clock cohort.
- Nonempty capture ID.
- Actual expected/observed signatures.
- Raw echo evidence.
- Clock observation.
- Programmer outcome.

The smoke validator must reject missing capture IDs and mismatched selected-image hashes.

Qualify all intended clock rungs in the same early visit where feasible.

### Gate D2 — Model images

Before generating or programming a model bitstream require:

- Applicable physical D1 smoke.
- Authorized target.
- Timing-qualified legal route.
- Implemented coefficient and auxiliary-image audit.
- Valid complete parent chain.
- Approved host and numerical corpus.
- Independent image-generation receipt.

A P&R-only authorization grants no model-bitstream generation or programming permission.

No unrestricted initialization-check bypass is permitted.

### Clock-shell fault handling

Maintain the board clock/reset/UART shell as a separately identifiable compiled hierarchy with stable core ports and its own manifest.

A shell correction requires a new integrated implementation identity and renewed timing, mapping and board qualification.

The prior core's validated functional evidence may be reused only where the unchanged identity is demonstrated. Physical results from the affected top cannot be silently retained.

## 11.5 Golden workload corpus

Freeze 32 distinct prompts using the exact primary vocabulary.

Prompt lengths:

\[
L\in\{1,4,17,32,64,128,159,160\}.
\]

For each \(L\), create four prompts indexed \(r=0,1,2,3\).

For \(r=0\), use the first \(L\) characters of repeated `once upon a time `.

For \(r=1,2,3\),

\[
\mathrm{id}_{r,t}=(7r+5t+3t^2)\bmod32,
\qquad0\le t<L.
\]

Check uniqueness after encoding. Resolve any collision by deterministically incrementing the initial offset until unique and record the final IDs.

| Prompt length | \(r=0\) generated | \(r=1\) | \(r=2\) | \(r=3\) |
|---|---:|---:|---:|---:|
| 1, 4, 17, 32, 64, 128 | 32 | 16 | 8 | 1 |
| 159 | 1 | 1 | 1 | 1 |
| 160 | 0 | 0 | 0 | 0 |

The prescribed corpus contains 2,606 processed positions and 83,392 signed logit comparisons per complete pass.

These are planned coverage counts.

Add:

- Existing primary 17+0 regression.
- Repeated identical prompts with changed generation lengths.
- Long-to-short and short-to-long sequences.
- A different prompt immediately following generation.
- Back-to-back 159+1 and 160+0 requests.

Verify every signed Q16.16 word at every processing position.

Integer-reference and floating-point argmax agreement are separate diagnostics.

## 11.6 UART protocol

The legacy compatibility request is:

```text
A5 n_new n_prompt token[0] ... token[n_prompt-1]
```

The publication protocol is version 2 and supports VERIFY, BENCHMARK and STATUS.

All multibyte fields use little-endian order.

### Request

```text
A6
version_u8 = 2
mode_u8
request_id_u32
n_prompt_u8
n_new_u8
prompt_ids[n_prompt]
crc32_u32
```

Modes:

```text
0 = VERIFY
1 = BENCHMARK
2 = STATUS
```

STATUS has zero prompt and generation lengths and invokes no model computation.

Use CRC-32/ISO-HDLC, reflected polynomial `0xEDB88320`, initial value `0xFFFFFFFF`, final XOR `0xFFFFFFFF`.

Cover bytes from the version field through the final payload byte.

### Response

```text
5A
version_u8 = 2
record_type_u8
request_id_u32
payload_length_u16
payload[payload_length]
crc32_u32
```

Response CRC covers version through payload.

| Record | Payload |
|---|---|
| `01` | Accepted mode and request identity |
| `02` | Processed-position index and 32 signed Q16.16 words |
| `03` | Generated-character index and ID |
| `04` | Completion, counter-schema version, numerical CRC and coherent counters |
| `05` | Error code and offending field or position |
| `06` | Build ID, protocol version and clock configuration |

The protocol implementation shall freeze exact payload schemas, integer widths and ordering before Gate C.

VERIFY returns every type-02 vector and all generated IDs.

BENCHMARK executes identical numerical work, consumes all logits, returns generated IDs and computes a numerical CRC-32 over the entire little-endian logit stream in position/lane order.

The host compares this CRC and generated IDs against the independent golden.

Benchmark CRC cannot replace complete-logit verification.

### Input validation

For inference:

\[
1\le n_{\mathrm{prompt}}\le160,
\]

\[
0\le n_{\mathrm{new}}\le160-n_{\mathrm{prompt}},
\]

\[
0\le\mathrm{token\_id}<32.
\]

Use widened arithmetic for the length sum.

Test:

```text
0 + 0 in inference mode
0 + 1
160 + 1
161 + 0
255 + 255
token ID 32
token ID 255
bad CRC
bad stop bit
truncated payload
unsupported version
unsupported mode
```

Validate the complete request before presenting model input.

Use a 20 ms inter-byte timeout at the intended UART operating point.

Buffer complete prompts. Recover deterministically from malformed and truncated packets.

Support one active inference request. A new inference request arriving while busy receives a documented error response.

### Stream handshakes

Consume input exclusively on `s_axis_tvalid && s_axis_tready`.

Hold payload and `tlast` stable under stalls.

An output `tlast` marks the last logit of one vector. Model-request completion requires the entire specified vector count and completed request state.

Correct the historical input consumption while externally visible ready is low.

## 11.7 Hardware counters and timing definitions

Use unsigned saturating counters of at least 64 bits, with overflow status.

Each model response includes request identity, counter-schema identity and a coherent snapshot.

### Exclusive categories

`total_core_cycles` begins with the first accepted validated prompt ID and ends on the completed-request transition.

Assign every counted cycle to exactly one category.

| Category | Meaning |
|---|---|
| `input_cycles` | Loading validated prompt data |
| `embedding_cycles` | Embedding fetch and setup |
| `norm_cycles` | Normalization and RMS work excluding exclusive division |
| `quant_cycles` | Maximum reduction, activation conversion and setup excluding exclusive division |
| `projection_issue_cycles` | Accepted useful coefficient requests |
| `projection_other_cycles` | Projection setup, bubbles, drains and non-issue work |
| `writeback_cycles` | Output commit and dequantization setup excluding division |
| `attention_kv_cycles` | Rotary, KV, scoring and mixing excluding division |
| `division_cycles` | Division execution/wait, including attributable square-root division |
| `mlp_residual_cycles` | MLP activation and residual work |
| `head_cycles` | Tied vocabulary-head computation |
| `output_service_cycles` | Output service and successful serialization handshakes |
| `output_stall_cycles` | Pending output blocked by downstream readiness |
| `other_cycles` | Explicitly identified remaining control transitions |

Freeze an FSM-state-to-category table.

For coincident events apply a documented priority, beginning with output stalls, active division, accepted projection issues and then the owning state category.

The exclusive sum must equal total core cycles.

### Overlapping counters

Also record:

- Accepted prompt positions.
- Processed positions.
- Generated characters.
- Weight transactions and useful trits.
- Projection-active cycles.
- Per-projection issue, drain and writeback.
- Divider starts, completions and operation type.
- Prefill and generation cycles.
- First generated-ID timestamp.
- Subsequent generated-position timestamps.
- UART RX/TX bytes.
- Framing errors.
- Digested logit count.
- Illegal coefficient, overflow and protocol errors.

These counters do not enter the exclusive sum.

### Timing semantics

For prompt length \(L\) and generation length \(G\):

- Verify exactly \(L+G\) logit vectors.
- Select generated character 1 from the final prompt's logits.
- Process every generated character, including the last.
- Retain its final logit vector.

Report:

1. **Core prefill**, first accepted input through the last prompt-position vocabulary result.
2. **Core TTFT**, first accepted input through first generated-ID selection.
3. **Steady-state decode**, intervals between generated-ID selections after the first.
4. **Final generated-position processing**, from final ID selection through final logit completion.
5. **Complete core request**, the full counter interval.
6. **Compute-only time**, explicitly declared computation categories.
7. **Host TTFT**, first transmitted request byte through received first generated ID.
8. **Host request time**, first transmitted byte through validated completion.

For \(G<2\), inter-generation latency is unavailable.

For \(G=0\), generated-character throughput and energy per generated character are unavailable.

Use the actual number of verified generated characters in denominators.

At 115,200 baud, 8N1, the ordinary vector serialization lower bound is

\[
\frac{32\times4\times10}{115200}
=11.11\ \mathrm{ms/vector}.
\]

This is projected communication time before protocol overhead.

## 11.8 Calibrated 12 V DC measurement

The primary power boundary is the Nexys Video external 12 V input.

Use a laboratory-approved inline voltage/current analyzer or instrumented supply at the board supply boundary.

A USB programming-cable measurement cannot establish this boundary.

### Instrument qualification

Record:

- Manufacturer and model.
- Calibration date and status.
- Voltage/current ranges.
- Accuracy and resolution.
- Sample rate and instrument averaging.
- Timestamp source and integration interval.
- Board-side measurement point.
- Supply, cable and connector configuration.
- Ambient and thermal conditions.
- Peripherals and USB configuration.
- Synchronization procedure and uncertainty.
- Machine-readable instrument setup.

Target at least 100 samples/s for sustained windows.

A slower instrument requires an integration-resolution analysis and longer validated windows.

Use approved reference loads covering the expected range before and after the session.

Use only laboratory-approved power connections.

### Mandatory pre-lab resolution analysis

Before committing to between-family energy claims:

1. Obtain actual instrument accuracy, voltage and current resolution, sample averaging and synchronization uncertainty.
2. Estimate the expected power and energy range using engineering measurements or explicitly projected bounds.
3. Compute propagated absolute energy uncertainty.
4. Compute the uncertainty of a paired image difference, accounting for common-mode calibration effects where justified.
5. Freeze the minimum resolvable effect and window duration before comparing images.

Use a proposed practical contrast of 5% of the reference image's gross energy per generated character for planning.

If the combined expanded uncertainty of the paired difference is at least the intended practical contrast, the instrument cannot support a 5% between-family claim under that setup.

Increase validated window length where sampling variability dominates.

If systematic uncertainty still prevents the comparison, publish gross whole-board energy with uncertainty and mark the between-family difference unresolved.

### Measurement sequence

For every image and programming block:

1. Program the qualified bitstream.
2. Verify build identity and exact numerical anchor.
3. Warm up with sustained inference for at least 30 seconds.
4. Record configured idle for at least 30 seconds.
5. Record two or more active windows of at least 60 seconds each.
6. Record a second idle window of at least 30 seconds.
7. Verify the numerical anchor again.
8. Record thermal and supply conditions.

Active windows must contain complete verified requests.

Extend windows where synchronization, sample count or resolution is inadequate.

Use three independently programmed blocks.

Randomize first-block image order using seed 811 within available qualified image pairs. Rotate order across blocks and reverse matched-pair order where possible.

Keep frequency, host pacing, UART mode, peripherals and supply fixed.

Failed requests remain in the trace and invalidate the affected primary performance/energy window until independently resolved.

### Energy integration

For time-stamped samples,

\[
P_i=V_iI_i,
\]

\[
E=\sum_i\frac{P_i+P_{i+1}}2(t_{i+1}-t_i).
\]

Use timestamps covering synchronized complete requests.

\[
E_{\mathrm{gross/char}}=\frac{E}{G_{\mathrm{verified}}},
\]

\[
E_{\mathrm{incremental/char}}=
\frac{E-P_{\mathrm{idle}}\Delta t}
{G_{\mathrm{verified}}}.
\]

Use the mean of bracketing idle estimates as the primary idle correction.

Report linear drift correction separately if preregistered.

Do not clamp negative idle-subtracted estimates to zero.

Report aggregate complete-request energy when individual requests are shorter than the instrument's justified resolution.

The measurement represents the whole powered board.

## 11.9 Endurance and recovery

For every qualified model image:

- Complete the full numerical corpus.
- Execute at least 100 additional consecutive validated benchmark requests without reset.
- Include long-to-short requests.
- Include repeated prompts with changed generation lengths.
- Repeat complete-logit verification after endurance.
- Repeat the numerical anchor and applicable corpus checks following independent SRAM reload.

The primary three-block protocol includes full corpus verification in every block, the endurance sequence in each block and post-endurance complete-logit verification of the frozen anchor and boundary cases. The full corpus must additionally be repeated after a new SRAM load.

Record timeouts, framing faults, CRC mismatches, overflows, resets, stalls and reprogramming outcomes.

An unexplained failure stops performance and energy qualification for the affected image.

Preserve preceding valid captures and all failure evidence.

## 11.10 Laboratory time budget and priorities

### W24 smoke session

Reserve approximately 45–60 minutes after a complete off-board rehearsal.

Allow separate time for actual board identification, programmer setup, qualified clock-rung smoke images, reset tests, UART capture and clock measurement.

### W26 measurement session

Request a 4–6 hour primary session or an equivalent board loan, with an additional recovery opportunity.

For five images and three programming blocks, the minimum fixed power-window time alone is

\[
15\times(30+30+60+60+30)\ \mathrm{s}
=52.5\ \mathrm{minutes}.
\]

This excludes programming, numerical verification, endurance, context sensitivity, reference-load checks and recovery.

Before the session, benchmark the complete host protocol against cycle-accurate simulation and the qualified smoke design.

Construct a time forecast:

\[
T_{\mathrm{lab}}=
T_{\mathrm{setup}}+
\sum_{\mathrm{images,blocks}}
(T_{\mathrm{program}}+
T_{\mathrm{corpus}}+
T_{\mathrm{endurance}}+
T_{\mathrm{windows}}+
T_{\mathrm{context}}+
T_{\mathrm{reload}})+
T_{\mathrm{recovery}}.
\]

Account for verified overlap between endurance and sustained active windows without double-counting requests.

Reserve at least 20% projected recovery margin.

### Time-shortage policy

Prioritize:

1. Board identity, safe programming and exactness.
2. P1 INIT-P and P1 BRAM.
3. \(P^*\) INIT-P and \(P^*\) BRAM.
4. Distinct selected implementation.

Complete blocks 1 and 2 of the highest-priority matched comparisons before block 3.

Complete three blocks before claiming the registered repeatability endpoint.

Postpone lower-priority images and context sensitivity before removing exactness, clock verification, instrument validation or trace retention.

A two-block capture is partial evidence. Report the missing third block and arrange a recovery session when needed.

---

# 12. S0.10 — Reporting, claims and publication decisions

## 12.1 Historical separation

Use the partition enum in §7.4 exclusively.

Represent historical and corrected populations with a separate `population_id` field, including:

```text
historical_asic
historical_ecp5
historical_artix_fbg676
historical_artix_sbg484
historical_p_sweep_v1
historical_factorial_incomplete
s0_open_primary
s0_open_secondary
s0_integrated
s0_vivado
s0_board
s0_quality
s0_exploratory
```

Historical receipts must preserve their original checkpoint, compiler, package, constraints, resource definition, implementation boundary and stage validity.

Never overwrite a historical result's identity with a corrected architecture.

## 12.2 Mandatory honesty corrections

| Claim type | Required treatment |
|---|---|
| Board-checked exact logits | Withdraw until authenticated physical captures exist |
| Completed matched LUT6_2 sweep | Require E01 realization and E04 functional evidence |
| Isolated divider or I5 effect | Require E20 complete cells and controls |
| Held-out quality from historical windows | Withdraw unless E15 establishes disjointness |
| Live QAT agreement | Distinguish actual latent QAT, export and re-quantized export |
| RTL bit exactness and cycle counts | Simulated, with stated coverage |
| Historical toy-text matching | Remove stale or self-confirming comparisons |
| Synthesis LUT counts | Identify synthesis-cell scope |
| Packed `SLICE_LUTX` | Identify packed logical-cell scope |
| Interrupted FBG676 route | Retain historical interrupted status |
| SBG484 placement frequency | Pre-route estimate with actual historical constraint |
| ECP5 post-route frequencies | Nextpnr-timed with target misses disclosed |
| ASIC slack-implied frequency | Stage-specific STA-derived measured-EDA evidence |
| FPGA/ASIC tool power | Projected |
| Simulated cycles times estimated power | Projected energy |
| Completely clean ASIC signoff | Disclose remaining electrical and power-grid violations |
| Controller area plus separate macro area | Keep implementation boundaries separate |
| Macro abutment extrapolation | Projected geometry |
| Large-model compiler emission | Measured-software inventory |
| Integrated BRAM all assigned to KV | Require per-memory provenance |
| FPGA storage at 1.58 physical bits/trit | Report actual encoding and allocated hardware |
| First complete immutable FPGA transformer | Require a current independently verified novelty review |

## 12.3 Required figures and tables

1. Architecture, OP/IP and complete-model boundaries.
2. Observed feasible-family phase diagram across width and depth.
3. Physical resource composition, including LUT positions, SLICEM, FF, BRAM, DSP, carry and slices.
4. INIT-P versus INIT-S geometry and realized selector effects.
5. Blind prediction accuracy, binding classification, feasibility and selection loss.
6. Storage-only, FREE, live consumer and locality mechanisms.
7. Integrated throughput, resource and timing frontier.
8. Exact physical-logit coverage and hardware counter breakdown.
9. Calibrated gross and idle-subtracted board energy.
10. Held-out quality and numerical-fidelity comparison.
11. Failure, censoring and unresolved-candidate accounting.

The packing factorial is a supporting mechanism figure if valid.

## 12.4 Figure and table rules

- Use consistent numerator and denominator boundaries.
- Identify workload, device, clock, schedule, seed population, stage and evidence.
- Do not overlay raw storage-only theoretical counts as like-for-like predictions of complete-wrapper physical occupancy.
- Show failed, censored and unverified populations.
- Retain per-seed evidence.
- Distinguish prediction intervals from implementation variation.
- Use separate symbols for capacity violations, timing misses, unsupported mappings and censoring.
- Preserve disconnected feasible regions.
- A crossover requires a sign change in an ordered, comparable metric with feasibility and uncertainty context.
- Present INIT-P and INIT-S results explicitly before aggregation to the INIT family.
- Distinguish total and storage-incremental advantages.

## 12.5 Claim registry

Every principal claim must have:

```text
claim_id
claim_text
evidence_class
derived
experiment_ids
required_stage
eligible_receipt_ids
metric_paths
units
comparison_boundary
aggregation_rule
failure_population
figure_or_table_id
last_verified_revision
```

Extend the manuscript-number linter to validate this registry.

Examples of required evidence:

- Board verification requires matching program and capture receipts plus numerical validation.
- Timing qualification requires the intended per-clock reports from a legal route.
- A factorial interaction requires all four eligible cells.
- Held-out quality requires verified disjointness.
- Predictive validation requires a timestamped prediction seal predating outcome release.
- Between-family energy claims require the instrument-resolution gate and matched verified captures.

## 12.6 Threats to validity

Discuss at minimum:

- Small model and vocabulary.
- Limited trained checkpoints.
- Correlated projection subsets.
- Technology-dependent inference.
- Device-specific fragmentation and scarcity.
- Seed collapse and implementation nondeterminism.
- Partial attribution.
- Time and memory censoring.
- Timing-model completeness.
- Logical hierarchy versus actual placement.
- Common wrapper and consumer dilution.
- Constant-propagation interactions.
- Board revision and clock qualification.
- Limited hardware endurance.
- UART and host overhead.
- Whole-board power boundary and instrument resolution.
- Training/export/integer/fixed-point differences.
- Cross-tool, cross-device and cross-model confounds.
- External workload, precision, context, batch and memory-boundary differences.

## 12.7 Publication gates

Dates are internal projected targets.

| Gate | Target | Required outcome |
|---|---|---|
| G0 | 16 Dec 2026 | Accepted contract, review dispositions and owner/orchestrator sign-off |
| G1 | 28 Dec 2026 | Streaming correction, actual primitives, P8 BRAM, reliable receipts and safe programmer |
| G2 | 12 Jan 2027 | Accepted pilot, prediction seal, P-wide projection correctness and qualified Vivado host |
| G3 | 31 Jan 2027 | Integrated implementation underway, capacity forecast and secured laboratory access |
| G4 | 12 Feb 2027 | Timing-qualified full-model candidate, matched parallel evidence, physical smoke and rehearsal |
| G5 | 26 Feb 2027 | Board, power, quality, blind validation, cross-tool analysis and evidence freeze |
| G6 | 8 Mar 2027 | Independent review, clean-machine reproduction and no open correctness blockers |
| Submission | 19 Mar 2027 | Owner authorization, official venue compliance and final evidence audit |

Verify official venue dates independently when available.

Maintain at least fourteen days from evidence freeze to the actual deadline, preferably three weeks.

## 12.8 Reduced claim sets

The final paper's evidence scope depends on completed gates.

| Evidence established | Permitted claim set |
|---|---|
| Verified OOC and held-out prediction only | Physical storage selection, mapping geometry, consumer controls and predictive validity within tested OOC conditions |
| Integrated synthesis/placement without qualified routing | Stage-qualified integrated resource demand and implementation limitations |
| Integrated legal routing with timing misses | Route completion and final STA observations, including explicit missed targets |
| Integrated qualified routing without board capture | Timing-qualified implementation, numerical simulation and projected throughput |
| Exact board execution without adequate power instrumentation | Physical numerical execution and measured-board performance |
| Fully instrumented matched board execution | Exactness, observed throughput, whole-board DC energy and eligible matched comparisons |

### If no integrated image meets timing

Publish the complete verified lower-level evidence and all integrated outcomes.

The allowed scientific narrative comprises:

- Matched immutable-storage geometry.
- Physical-resource and packing behavior.
- Blind selector performance.
- Consumer and topology mechanisms.
- Integrated implementation challenges supported by actual stage evidence.
- Simulated full-model cycle analysis.
- Explicitly projected architectural bounds.

Do not claim:

- Working physical transformer inference.
- Achieved integrated operating frequency.
- Generated characters per second on hardware.
- Measured hardware speedup.
- Board power or energy.
- Architectural impossibility from capped or interrupted implementation.

The intended complete-paper G4/G5 gates remain unmet.

Seek a later appropriate FPT or TRETS opportunity, subject to owner decision, before weakening those gates.

---

# 13. Serialized box EDA queue

## 13.1 Absolute operating constraints

Every S0 box job must obey:

1. The protected Nexys reservation remains exclusive until its designated executor explicitly releases the box.
2. S0 workers must not inspect or intervene in the protected process, relaunch or protected run directories.
3. Preserve the `fpga/` source freeze until the authorized release.
4. Use one machine-wide exclusive heavyweight lock across worktrees and runners.
5. Execute exactly one EDA job at a time on the box.
6. Enforce **9 GiB = 9,437,184 KiB aggregate process-tree RSS plus swap** for every S0 box job.
7. No 12 GiB exception is authorized by S0.2-reconciled.
8. Check available memory and disk before every heavyweight invocation.
9. Run long jobs detached, timed and at low priority using a real executable.
10. Record supervisor PID, process group, wall time, RSS, aggregate memory and limit events.
11. Preserve immutable attempts and archive evidence before releasing the slot.
12. Confirm all descendants have terminated before the next job.
13. No unrelated ASIC, ECP5, Vivado or exploratory FPGA work may consume the primary box reservation.

The owner/orchestrator may separately decide whether to authorize a narrowly constrained 12 GiB exception for integrated placement and routing on an otherwise idle, locked box.

Any such decision requires an explicit signed policy amendment, stage-specific authorization and updated receipt limits before execution.

It applies to no other S0 job by implication.

## 13.2 Supervisor requirements

Repair the memory guard and watchdog before W17.

The supervisor must:

- Establish execution limits before launching the tool.
- Monitor aggregate RSS plus swap for descendants of every thread.
- Use a dedicated job process group.
- Use cgroup v2 containment where supported and qualified.
- Distinguish sampled process-tree memory from cgroup accounting.
- Keep the independent evidence writer outside the termination group.
- Enforce separate wall-clock deadlines.
- Terminate the entire job group on cap or timeout.
- Reap descendants surviving their original leader.
- Confirm the group is empty before releasing the lock.
- Finalize the receipt even after tool termination.

Any virtual-address-space backstop must be separately documented and installed before execution.

Test with harmless synthetic fixtures including a child that outlives its parent, timeout, cap termination and interrupted receipt creation.

A source-path process search cannot substitute for a machine-wide lock.

If the available containment mechanism cannot enforce the authorized limit, block the heavyweight job pending repair.

## 13.3 Deferred launch contract

The future runner shall implement the equivalent of:

```bash
setsid nohup /usr/bin/time -v -o logs/NAME.time \
  nice -n 19 \
  fpga/box_queue/s0_supervisor.sh \
  --manifest MANIFEST.json \
  --memcap-kib 9437184 \
  > logs/NAME.log 2>&1 &
```

The supervisor invokes the qualified memory guard for each heavyweight stage.

Every stage receives an independent time report and timeout record.

Only the outer job creates the detached session.

A supervised child cannot escape its tracked process group or containment boundary.

This is a future runner contract. It is not an instruction to start a job during G0.

## 13.4 Lean synthesis contract

Use one reviewed recipe for matched ordinary open-flow treatments.

1. Load pinned Xilinx technology definitions.
2. Read the exact selected source and generated input closure.
3. Validate the unique top.
4. Execute Xilinx synthesis through the stage preceding `map_luts`.
5. Export the technology-primitive and remaining generic-cell inventory.
6. Select eligible generic combinational logic positively or through one documented protected-cell union.
7. Run plain `abc -lut 6`, without `-dff` retiming.
8. Restore the full selection.
9. Apply Xilinx LUT and cell maps.
10. Run `xilinx_dffopt`, `opt_lut_ins` and finalization where applicable to the pinned version.
11. Check cell legality, remaining generic logic and coefficient primitive preservation.
12. Write and fully parse the netlist.
13. Perform mapped-functional and storage-realization audits.

Do not copy an ambiguous Yosys `%n` selection expression.

Verify the exported protected and selected populations before ABC.

Protect existing coefficient LUT6_2/LUT6, ordinary technology primitives, RAMB, distributed memory, SRLs, IO, FFs, DSP, carry and clocking resources as appropriate.

A different synthesis policy opens a new matched series.

## 13.5 Gate A — Before new experimental EDA collection

Require:

- Approved S0.
- Explicit protected-reservation release.
- Independent image decoder and functional oracle.
- Corrected streaming RTL.
- Passing E04 source-level prerequisites.
- OOC observation wrappers.
- INIT-P, INIT-S, BRAM and LUTRAM generators.
- Receipt validation and stale-data tests.
- Memory-cap and supervisor kill-path tests.
- Physical-census fixtures.
- Qualified SBG484 toolchain identity.
- Historical namespace separation.
- Approved durable archive.
- Frozen planned matrix and partition manifest.

The pilot is development evidence and may resolve implementation details without accessing held-out research configurations.

## 13.6 Strict execution order

All times are projected allocations or caps.

For multi-family O5 groups, the default order is:

```text
bram
lut_init
lut_init_single
lutram
logic_inferred
storage_free, where applicable
```

For O4 groups omit INIT-S.

Complete all matched families at a given seed before progressing to the next seed.

Within image/width blocks process the specified image order and ascending widths unless a mandatory preflight overrides it.

### W17 — Engineering pilot

**Projected reservation:** 24–48 hours, subject to engineering probe readiness and cap outcomes.

| Order | Job | Exit criterion |
|---:|---|---|
| 1 | PILOT7 P8 BRAM synthesis | One synchronous useful interface, actual RAMB, exact image |
| 2 | P8 BRAM placement and route | Legal route or independently classified failure |
| 3 | P8 INIT-P | Primitive count, ties, planes, payload and selector audit |
| 4 | P8 INIT-S | LUT6 geometry, selector and payload audit |
| 5 | P8 LUTRAM, LOGIC and FREE | Realized family and live control |
| 6 | P32, P64 and P128 BRAM | Correct ports and RAMB geometry, in this order |
| 7 | Remaining five-width aligned pilot | Complete 30-point C6 pilot at seed 1 |
| 8 | P8 U O5 | Two-stage alignment and legal bank accesses |
| 9 | P8 storage-only O5 | Full-bit scan observability |
| 10 | Seed-response study | Six additional attempts under §8.2 |
| 11 | Selector extraction fixture | Verified spread, path and wire-report capabilities |
| 12 | B25 smoke implementation | Qualified clock, reset, UART and bring-up image |
| 13 | B20 and B12P5 smoke implementations | Separate qualified clock and UART identities |
| 14 | Engineering P1 FREE placement | Memory observation under the authorized cap |
| 15 | Memory forecast, result audit and Gate B | Reviewed pilot and updated capacity forecast |

The engineering P1 FREE probe uses a development identity. Its implementation observations cannot enter the blind system validation or substitute for the frozen W23 control.

Projected implementation work units:

\[
30+5+5+6+1+3+1=\mathbf{51}.
\]

### W17 integrated memory measurement and forecast

Under the unchanged 9 GiB limit:

1. Record synthesis, pack, placement and routing memory for the small pilot jobs.
2. Record memory separately for each available bring-up implementation.
3. Attempt a deployment-representative P1 FREE placement when its engineering RTL and safety prerequisites are ready.
4. Retain post-placement resource populations and measured peak RSS.
5. If a development FREE routing probe can be safely scheduled under the same limit and containment, record its separate routing memory. Treat it as an additional engineering work unit.
6. If a stage is terminated by the cap, record its censoring time and highest corroborated process-tree observation.
7. Do not extrapolate a completed peak from a truncated trace.
8. Forecast integrated placement and routing separately.

The forecast must include:

- Workload size and placed population.
- Stage-specific GNU time peak RSS.
- Maximum observed process-tree RSS plus swap.
- Clock and architecture.
- Relevant runtime evolution.
- Whether the observation completed or was censored.
- Explicit assumptions and uncertainty.
- Distinct estimates for P1 FREE, P1 INIT-P, P1 BRAM and the planned parallel architecture when the evidence permits.

Use comparative engineering observations and documented historical evidence only within their stated boundaries.

A small bring-up design cannot establish full-model routing memory. A placement-only result cannot determine a route-stage peak.

When the available evidence cannot support a numerical forecast, record the forecast as unverified and identify the missing observation.

The pilot must make no categorical claim that an integrated route will fit or fail within 9 GiB.

### Gate B — Pilot review

Independent reviewers verify:

- P8 BRAM and actual memory-port behavior.
- INIT-P and INIT-S primitive identity.
- LUTRAM mode realization.
- Equivalent useful information bandwidth.
- OP computation and valid-aware streaming.
- Error recovery.
- Live FREE producer and correct subtraction.
- Full observation coverage.
- Physical census and timing parser.
- Seed responsiveness.
- Archive and receipt recovery.
- W17 memory forecast.

Codex reviews implementation and measurement validity.

Claude challenges asymmetries and counterexamples.

Do not release W18 until the reviewers accept the corrected comparison or the orchestrator records an explicit resolution of disputed items.

### W18 — Primary aligned implementation and prediction seal

**Projected reservation:** 5–10 days including analysis and review.

| Order | Job | Projected slots | Exit criterion |
|---:|---|---:|---|
| 16 | Freeze series and registration seal | — | Complete immutable identities |
| 17 | Calibration FREE, P1/P8/P32/P64/P128 | 15 | Active controls and producer attribution |
| 18 | T2 calibration O5 | 75 | Complete stage accounting |
| 19 | T16 calibration O5 | 75 | Complete stage accounting |
| 20 | Fit model and seal predictions | — | Independent timestamp and custodian acceptance |
| 21 | Remaining FREE, P2/P4/P16 | 9 | Blind-width control identities |
| 22 | T2/T16 withheld O5 widths | 90 | Blind width outcomes |
| 23 | T32 all O5 widths | 120 | Blind depth outcomes |
| 24 | 50 MHz secondary calibration-width cohort | 165 | Separate physical clock cohort |

The W18 total is 549 projected implementation slots.

Primary prediction fitting excludes job 24.

The external Vivado queue remains subject to the same holdout release boundary at job 20.

### W19 — Packing mechanism

**Projected reservation:** 2–4 days including audit and possible bounded recovery.

| Order | Job | Cap |
|---:|---|---|
| 25 | `rom_vcc`, `rom_literal` | 80 minutes each |
| 26 | `weightless_seq`, `weightless_combo` | 80 minutes each |
| 27 | `seq_vcc`, `seq_literal` | 80 minutes each |
| 28 | `combo_vcc`, `combo_literal` | 80 minutes each |
| 29 | Repeat both ROM controls using exact synthesis parents | 20 minutes each |
| 30 | Reconcile E20 contrasts, controls and censoring | Separate analysis allocation |

The maximum primary EDA cap total is approximately 11.3 hours with valid synthesis reuse.

Do not execute the retired pack-only seed repetitions.

One complete controlled recovery series may proceed only within the bounded allocation and §13.8 priorities.

### W20 — Independent validation and mechanisms

**Original projected window:** 12–18 January 2027.

Apply the conditional scope policy before starting this block and update the forecast after each major workload class.

| Order | Job | Projected slots | Nominal projected time |
|---:|---|---:|---:|
| 31 | T131 then T164 O5 | 90 | 67.5 h |
| 32 | E03 matched unaligned | 45 | 1.9 h |
| 33 | E02 storage-only OP/IP | 225 | 9.4 h |
| 34 | E06 additional 100 MHz consumer | 360 | 15 h |
| 35 | E06 200 MHz consumer and storage-only | 207 | 8.6 h |
| 36 | E06 pressure reservations | 54 | 27 h |
| 37 | E09 selector topologies | 9 | 36 h |
| 38 | E05b trained alternatives | 336 | 14 h |
| 39 | E05c synthetic screens | 152 | 5.1 h |
| 40 | E05c prescribed routes | 504 | 21 h |
| 41 | E05d geometry and tail screens | 116 | 3.9 h |
| 42 | E05d geometry routes | 72 | 3 h |
| 43 | E19 constant arithmetic | 30 | 1.25 h |
| 44 | E21 compressed BRAM | 54 | 2.25 h |
| 45 | Boundary replication | Up to 84 | 3.5 h |

Nominal projected total is approximately 219.3 hours.

Freeze scope changes according to §13.8 before exposing the affected outcomes.

Cloud development and verified external-host execution may continue independently. The box retains its single-job rule.

### W24 — Early physical smoke

W24 is a laboratory operation outside the box implementation slot.

Schedule the first physical smoke before bulk W23 implementation, preferably in mid-January.

Require approved bring-up images, detected target, validated volatile-only programming, tested host interfaces and planned captures.

If an early session cannot be obtained, the owner may explicitly authorize an at-risk contingency limited to the first P1 INIT-P/BRAM P&R pair after all other Gate C conditions pass.

Under that contingency:

- Preserve separate clock/reset/UART shell hierarchy.
- Record the missing physical prerequisite and affected risk.
- No model bitstream generation or programming is permitted.
- No further bulk integrated routes begin until D1 passes.
- A discovered shell defect invalidates affected top-level physical results.

A delayed smoke session can move the integrated schedule and publication target.

### Integrated preflight before Gate C

Perform source-level validation and the P1/P8/P16/P32 cycle study.

Freeze the selected width using §6.11.

Freeze unconditional system predictions and optimizer assumptions before looking at integrated synthesis observations.

Run synthesis-only feasibility screens for P1 and \(P^*\), each in the order:

1. INIT-P.
2. BRAM.
3. LUTRAM.
4. LOGIC.

Each uses a 60-minute cap and 9 GiB memory cap.

Record all eight outcomes.

Verify exact mapped memory technology and numerical behavior where synthesis succeeds.

A LOGIC or LUTRAM mapping failure or cap termination removes the corresponding route reservation until a separately approved matched recovery exists.

Do not reserve an ordinary full 38-hour route slot for a backend lacking a valid synthesis parent.

### Gate C — Before bulk integrated implementation

Require:

- P1/P8/P16/P32 cycle breakdown.
- Exact projection verification across all 28 projections.
- Full-model fixed-point simulations.
- Correct no-reset and malformed-frame handling.
- Versioned UART and coherent counter protocol.
- D1 physical smoke for the proposed clock treatment, subject only to the limited preceding contingency.
- Qualified clock and reset design.
- Complete coefficient and auxiliary-table identities.
- RTL and simulation realization of all four integrated backends.
- Recorded synthesis preflight outcomes for all four backends at both widths.
- Successful, correctly realized INIT-P and BRAM synthesis prerequisites.
- Frozen \(P^*\), integrated architecture and clock-fallback rule.
- Vendor-flow preflight.
- Complete source manifests.
- Updated runtime and memory forecast.
- Sealed integrated predictions and optimizer method.

Censored secondary backends do not prevent the remaining qualified comparisons from entering the queue.

### W23 — Integrated implementation

**Projected reservation:** 19 January–12 February, 600 calendar hours.

Default end-to-end cap per integrated route slot is 38 hours:

- Synthesis and audit up to one hour.
- Pack and placement up to seven hours.
- Routing up to 30 hours.

All stages remain subject to the authorized 9 GiB cap.

| Order | Job | Purpose | Projected cap |
|---:|---|---|---:|
| 46 | P1 FREE, placement only | Surrounding-resource control | 8 h |
| 47 | \(P^*\) FREE, placement only | Parallel surrounding-resource control | 8 h |
| 48 | P1 INIT-P, seed 1 | Full reference | 38 h |
| 49 | P1 BRAM, seed 1 | Conventional baseline | 38 h |
| 50 | \(P^*\) INIT-P, seed 1 | Parallel explicit storage | 38 h |
| 51 | \(P^*\) BRAM, seed 1 | Parallel conventional baseline | 38 h |
| 52 | Evaluate common clock ladder | Activate only under §11.2 | Conditional |
| 53 | P1 LUTRAM, seed 1 | Distributed-memory comparison | 38 h |
| 54 | P1 LOGIC, seed 1 | Inferred-logic comparison | 38 h |
| 55 | \(P^*\) LUTRAM, seed 1 | Parallel distributed memory | 38 h |
| 56 | \(P^*\) LOGIC, seed 1 | Parallel inferred logic | 38 h |
| 57 | Frozen E18 candidate, if distinct | Assignment validation | 38 h |
| 58 | \(P^*\) INIT-P then BRAM, seed 2 | Decisive replication | 76 h |
| 59 | \(P^*\) INIT-P then BRAM, seed 3 | Decisive replication | 76 h |
| 60 | Integrated evidence and timing review | Select eligible W25 images | Analysis |

When job 52 activates a lower clock rung, repeat the appropriate preflight and control work at the new clock, followed by the entire decisive quartet. Apply the ladder again before continuing secondary families.

The conditional optimizer may use the actual surrounding-control vector after jobs 46–47 only when its update method was preregistered. Seal those predictions before job 48 and preserve unconditional system predictions.

Reforecast after each decisive pair, clock decision and secondary family.

No selective technology-specific timing relaxation is permitted.

### W25 — Final image production

**Projected reservation:** 1–3 days after all applicable D1/D2 gates.

| Order | Qualified model image |
|---:|---|
| 61 | P1 INIT-P |
| 62 | P1 BRAM |
| 63 | \(P^*\) INIT-P |
| 64 | \(P^*\) BRAM |
| 65 | Distinct model-selected implementation |

For each:

1. Verify the complete source-to-route parent chain.
2. Verify the implemented coefficient and auxiliary identities.
3. Generate configuration frames where applicable.
4. Produce the exact bitstream.
5. Hash and archive it with its parent receipts.
6. Perform E23 where supported.
7. Produce the approved programming manifest.
8. Independently rehearse host golden comparison.

A vendor-generated bitstream remains attributed to its actual vendor implementation.

W26 then performs E13 and E14.

## 13.7 Retry, recovery and censoring

### Transient infrastructure failures

Permit one fresh retry after documenting and correcting a transient infrastructure fault.

Use a new attempt identity.

### Timeouts and memory caps

- Record the censored stage.
- Preserve the last complete validated stage.
- Record peak observations and supervisor event evidence.
- Analyze the resource bottleneck.
- Do not rerun an identical capped treatment indefinitely.
- Use a new matched series for implementation-recipe changes.

A separately approved memory-policy amendment may authorize a distinct recovery cohort. It cannot remove or replace the original 9 GiB censored observation.

### Route-only resume

Permit resumption only from the exact validated placement parent, unchanged constraints and routing treatment.

Record cumulative elapsed time and distinguish resumed from fresh executions.

### Timing misses

Preserve correctly completed timing misses.

Do not repeat only the losing family until it meets timing.

Additional implementation attempts must obey matched preregistered replication.

### Functional or identity failures

Stop the affected series, identify dependent results and quarantine defective evidence.

A corrected RTL, numerical or coefficient-mapping implementation requires new treatment identities and affected reruns.

### Host replacement

Reverify executable, plugin, technology-map, chip database, constraints and parent identities.

A matching version name alone is insufficient.

### Queue completion

Every phase produces matrix accounting containing:

```text
planned
attempted
valid
timing_miss
failed
censored
blocked
not_attempted
```

The aggregate runner cannot report unconditional success after required treatment failures.

## 13.8 Prespecified capacity and scope policy

Quality has precedence over the provisional submission date.

The orchestrator must reforecast remaining work after the pilot, after each workload class and after each integrated matched pair.

Use measured stage durations where available, separately by workload class. Until sufficient measurements exist, retain both nominal and stress projections.

Enter scope review if:

- The planning forecast exceeds the remaining reservation.
- Less than 20% contingency remains for unresolved critical work.
- A required hardware gate becomes unreachable within the planned dates.

First seek an approved additional implementation host, an earlier available slot or a schedule extension.

If capacity remains insufficient, defer work in the following order. Record each deferred configuration as `not_attempted` with the reason `capacity_deferral`.

### W19/W20 deferral order

| Rank | Deferred work | Maximum affected slots |
|---:|---|---:|
| 1 | Additional E20 recovery series | Separate recovery budget |
| 2 | Boundary seeds 4–10 | 84 |
| 3 | E19 constant arithmetic | 30 |
| 4 | E21 compressed BRAM | 54 |
| 5 | E05c clustered routed subset, retaining independent patterns | 216 |
| 6 | E05b P64, retaining all paired P8 projections | 168 |
| 7 | E09 projection-local topology, retaining global and layer-local | 3 |
| 8 | E05d designated geometry routes, retaining structural screens | 72 |
| 9 | E06 RB/RM/RBM implementation extension | 54 |
| 10 | Remaining optional W19 factorial implementation if still unstarted | Up to 10 |

The 5% storage threshold, blind validation and primary H2 observation requirements cannot be weakened to compensate for deferrals.

E05c images whose routing is deferred should retain their existing synthesis evidence where available. If a newly required structural-screen pass would be necessary, register its cost before committing the deferral.

Under the nominal scenario, ranks 2–9 release approximately 65 hours of implementation allocation before any replacement screening or recovery costs. Actual savings must be recomputed from executed and outstanding jobs.

If the registered complete program still cannot fit, reschedule the remainder or move the venue target.

### W23 priorities

Protect:

1. Qualified INIT-P/BRAM matched pairs at P1 and \(P^*\).
2. Clock qualification and required common fallback.
3. Correct attribution, full identity and counter evidence.
4. Matched parallel replication.
5. Qualified secondary backend comparisons.
6. Distinct E18 physical mapping.

The ordinary queue order in §13.6 is the default when the forecast supports completion.

When the capacity trigger fires, reserve enough remaining time for protected matched replication before dispatching extended work.

Deferral order:

1. Any optional P1 replication beyond the primary plan.
2. Distinct E18 route.
3. Secondary LOGIC and LUTRAM routes lacking valid synthesis parents, recorded as blocked.
4. Remaining qualified secondary routes as complete matched width/family groups.
5. Seed-3 parallel replication pair.
6. Seed-2 parallel replication pair.

Do not present reduced replication as equivalent to the planned robust evidence.

A failure to preserve the decisive matched implementation, clock or hardware requirements moves the relevant publication gate.

### External-host deferrals

Retain the primary default-strategy E12 grid and integrated cross-check before optional strategy repetitions, E22 and E24.

Any reduced cross-tool or transfer claim must show the resulting coverage.

Scope changes must be driven by forecast and capacity evidence. Outcome-dependent selection of favorable datapoints is prohibited.

---

# 14. Acceptance criteria and ownership

## 14.1 G0 checklist

G0 approves the contract and its implementability. It does not approve future scientific outcomes.

### Scientific validity

- [ ] H1–H7 have explicit endpoints, thresholds and falsification or non-identifiability conditions.
- [ ] Total and incremental selection costs are distinguished.
- [ ] Binding-resource prediction has a native-resource baseline.
- [ ] A negative INIT result is scientifically admissible.
- [ ] Primary, secondary and exploratory populations are distinct.
- [ ] Reduced publication claims are preregistered.

### Representation and computation

- [ ] All 28 projections, shapes and macro offsets are defined.
- [ ] OP and IP permutations and group boundaries are defined.
- [ ] Two-bit coding and fatal illegal-storage behavior are explicit.
- [ ] Logical, controller and physical image identities are distinct.
- [x] Independent software reproduction of primary, sparse and regression coefficient anchors is documented.
- [ ] Independent reviewer accepts the packaged decoder and anchors.
- [ ] Auxiliary payloads and scales have a complete binding contract.
- [ ] Valid/ready behavior, recoverable errors, fatal recovery and reset are unambiguous.
- [ ] Original activation-misalignment regression is required.
- [ ] Signed extrema and width-limited Q16 arithmetic are audited.
- [ ] Complete projection, drain and writeback behavior is specified.
- [ ] The P1 comparator targets II=1.

### Implementations

- [ ] INIT-P and INIT-S source counts and physical proofs are mandatory.
- [ ] LOGIC optimization consequences are reported.
- [ ] LUTRAM and BRAM require actual memory realization.
- [ ] P8 BRAM synthesis and port audit precede expanded jobs.
- [ ] Ordinary independent full-image replication is excluded.
- [ ] FREE liveness and producer correction are required.
- [ ] Every compute or storage output bit is observable.
- [ ] Constant, compressed and hybrid competitors have distinct definitions.

### Design and execution

- [ ] E01–E26 have owners, dependencies, treatments and acceptance criteria.
- [ ] Calibration and 20 primary blind workloads are fixed.
- [ ] Registration, prediction and transfer seals are defined.
- [ ] No external-host holdout leakage is permitted.
- [ ] Seed responsiveness is tested before W18.
- [ ] The Gate C width-selection rule is accepted.
- [ ] Clock cohorts and fallback triggers are accepted.
- [ ] Attempt arithmetic and projected capacity risks are reviewed.
- [ ] Conditional deferral order is accepted.
- [ ] One box job and 9 GiB process-tree memory cap are mandatory.
- [ ] W17 placement and routing memory assessment is assigned.
- [ ] Memory-cap censoring is separate from architectural infeasibility.

### Physical evidence and hardware

- [ ] Device denominators and placement census are specified.
- [ ] Split LUTs, shared positions and memory-mode restrictions are included.
- [ ] Same-stage physical subtraction is required.
- [ ] Stage validity, legality and per-clock timing are distinct.
- [ ] Exact checkpoint-to-capture provenance is mandatory.
- [ ] Only authorized volatile programming is available.
- [ ] Physical smoke timing and contingency are accepted.
- [ ] Exact board-logit and hardware-counter contracts are complete.
- [ ] DC boundary, resolution and laboratory-time requirements are accepted.
- [ ] No simulation or failure is eligible as physical inference evidence.

### Review and approval

- [x] Independent Claude review completed.
- [x] All B1, M1–M13, 21 minor and 14 missing-item findings have recorded dispositions.
- [ ] Owner/orchestrator accepts S0.2-reconciled.
- [ ] Branch workflow is resolved before integration.
- [ ] Approved specification, ADR and required documentation updates are integrated.

## 14.2 Builder ownership

| Brief | Responsibility | Required contract |
|---|---|---|
| A | Claims and evidence corrections | §§0, 12 |
| B | Volatile programming and host safety | §§11.3–11.4 |
| C | Streaming compute and independent scoreboard | §§3–4, E04 |
| D | Layout, INIT-P, INIT-S and LOGIC generators | §§2, 5.1–5.4 |
| E | BRAM, LUTRAM, unaligned access and compression | §§3, 5.5–5.6, 5.11 |
| F | Runner, timing parser and historical migration | §§8, 10, 13 |
| G | Divider/I5 controlled factorial | E20, §13.4 |
| H | BEL census, controls and attribution | §§5.7–5.9, 9 |
| I | Bibliography and novelty | E16 |
| J | Data provenance and model evaluation | E15, E24 |
| K | Goldens and implemented-image identity | §§2, 10–11, E23 |
| L | Clock/reset, UART, counters and benchmark | §§4.7–4.8, 11 |
| M | Manifest-driven Vivado implementation | E12, E22, E24 |
| N | Complete parallel projection and model engine | §4, E09–E11 |
| O | Physical predictor, validation and optimizer | E08, E18, §§7–9 |
| P | Supervisor resilience and reproducible artifact | E17, §§10, 12–13 |

D owns the common emitter interface.

C and E supply registered consumer and memory implementations through that interface.

N owns integrated projection scheduling.

L owns surrounding board protocol, clocking and counter interfaces.

F owns stage collection and receipt production.

P owns cross-entry-point containment, recovery and evidence verification.

Changes to shared interfaces require coordinated review and explicit series-impact assessment.

## 14.3 Independent review gates

| Gate | Required acceptance |
|---|---|
| A | Independent oracle, streaming correction, planned matrix, reliable runner and evidence separation |
| B | Actual primitives, matched bandwidth and arithmetic, reliable physical census and seed qualification |
| C | Complete numerical integration, selected parallel width, synthesis prerequisites, smoke, resource and runtime forecast |
| D1 | Authorized physical smoke, clock, reset, UART and board identity |
| D2 | Timing-qualified implementation, exact image provenance, approved volatile generation and programming |
| E | Reproduced figures, complete failure population and evidence-supported conclusions |

Gate D1 is a physical prerequisite to bulk Gate C authorization under the revised scheduling rule.

Gate E precedes the final manuscript conclusions.

---

# 15. Decisions, unresolved engineering evidence and change control

## 15.1 Proposed architecture decisions for acceptance

| Decision | Proposed default | Freeze point |
|---|---|---|
| Primary schedule | OP | G0 |
| IP role | Secondary architecture | G0 |
| Parallel width | Select from P8/P16/P32 by §6.11 | Gate C |
| Quantization/dequantization | Identical bit-exact sequential divisions | G0 |
| Shallow real payload | T2 \(16\times128\) strip | G0 |
| Explicit storage | Paired LUT6_2 and single-output LUT6 | G0 |
| Integrated INIT reference | INIT-P | G0 |
| LUTRAM | Verified inference or explicit primitives | Gate B |
| BRAM | Synchronous packed inference with identified explicit fallback | Gate B |
| Unaligned access | Even/odd banks and registered alignment | G0 |
| Integrated read pipeline | Registered local read and registered layer selector | Gate C |
| Clock architecture | Qualified global-clock generation | W17 |
| Integrated clock | Common 25/20/12.5 MHz ladder | G0 |
| Physical primary metric | Complete six-coordinate \(DF_{\max}\) | G0 |
| Storage mechanism metric | Producer-corrected \(DF_{\mathrm{inc}}^+\) | G0 |
| Predictor | Structural model and grouped ridge calibration | G0 |
| Boundary replication | Two groups, additional seeds 4–10 subject to responsiveness | Prediction seal |
| Factorial | Eight cells and two deterministic control checks | G0 |
| Box cap | 9 GiB for every authorized job | Binding default |
| Queue capacity | Prespecified postponement and deadline policy | G0 |
| Hardware protocol | VERIFY/BENCHMARK/STATUS version 2 | Gate C |

Owner-dependent decisions are consolidated in Appendix R.

## 15.2 Engineering unknowns

The following remain unverified until the corresponding experiment or qualification establishes them:

- Exact open-tool speed-grade and timing-model support.
- MMCM implementation and generated-clock recognition.
- Complete physical SLICEM attribution.
- Implemented INIT and memory-content reversal for every technology.
- Placement and routing seed responsiveness.
- Lean synthesis preservation across the full matrix.
- Integrated placement and routing memory requirements.
- Completion of integrated designs within any particular execution budget.
- Survival of logical selection hierarchy through optimization and placement.
- Actual instrument resolution and laboratory throughput.
- Recoverability of historical latent QAT and training provenance.

The specification does not assume favorable answers.

## 15.3 Change control

After registration, a material change requires:

1. Written rationale and affected configuration set.
2. Identification of already exposed outcomes.
3. New source, constraint, methodology or treatment identity.
4. Updated matrix and resource forecast.
5. A new independent seal where predictive validity is affected.
6. Preservation of original observations and failure populations.
7. Independent review before resuming affected work.

A defect fix cannot retrospectively turn an invalid observation into an accepted result.

Specifically authorized contingency paths in this document retain their own cohort identities.

---

# 16. Traceability to the publication plan and joint review

## 16.1 Required S0 sections

| Plan requirement | Normative location |
|---|---|
| S0.1 Scientific hypotheses | §1 |
| S0.2 Canonical representation | §2 |
| S0.3 Access contracts | §3 |
| S0.4 Computation | §4 |
| S0.5 Implementations | §5 |
| S0.6 Experiment matrix | §§6–8 |
| S0.7 Physical metrics | §§8–9 |
| S0.8 Receipt schema | §10 |
| S0.9 Board qualification | §11 |
| S0.10 Reporting and artifacts | §12, E17 |

## 16.2 Joint-review P0 findings

| Finding | Resolution | Owners |
|---|---|---|
| Advertised LUT implementation lacks actual primitive evidence | §§5.2–5.3, E01, E04, E07 | D, H, K |
| Replicated narrow readers versus packed memories | §§3, 5.13, E01–E03 | C, D, E |
| Activation/weight misalignment | §§3.4–3.7, 4.4, E04 | C |
| Sweep computation inconsistent with transformer | §§4.1–4.2, 4.6, E06, E10–E11 | C, N |
| Initialization gate not bound to delivered image | §§2.5–2.8, 10.9, 11.4, E23 | K |
| Persistent flash programming risk | §11.3 and Gate D | B |
| Regression golden uses primary image digest | §§2.6–2.8, E04 | K |
| Evaluation overlap | E15, §8.9 | J |
| Unsupported paper claims | §§0.6–0.7, 12 | A, P |
| Stale queue and false receipt success | §§10, 13 | F, P |

## 16.3 Joint-review P1 findings

| Finding | Resolution |
|---|---|
| End-of-memory semantics | §§3.2–3.3, 3.7 |
| Simulated source differs from synthesis | E04 |
| Unconstrained intended clock | §§10.7, 11.2 |
| Reset and UART CDC | §§3.6, 11.2, 11.6 |
| Invalid frames can hang | §§3.7, 11.6 |
| Input consumed without ready | §§3.4–3.5, 11.6 |
| Insufficient no-reset coverage | E04, E13, §11.9 |
| Communication conflated with core execution | §§11.6–11.8 |
| Divergent board build paths | §§10.3–10.4, 10.9, 13.4 |
| Vivado fallback differs from intended RTL | E12 |
| Bank-local selector is an identity transform | E09 |
| Weak integrated comparator | §§4.6–4.8, E10–E11 |
| Insufficient synthesis reuse binding | §§10.2–10.4, 10.10 |
| Re-quantized export labelled QAT | E15, §12.2 |
| Missing RoPE and incorrect scale diagnostic | E15 |

## 16.4 Joint-review P2 and mechanism findings

| Finding | Resolution |
|---|---|
| Pack-study collection can report false success | §§10.5–10.8, E20 |
| Wrong-package database fallback | §§9.1, 10.4, 11.1 |
| Stale status and duplicated historical interpretations | §§0.4, 12.1–12.2 |
| Keyword lint insufficient for board claims | §12.5, E17 |
| Figures compare incompatible boundaries | §§9, 12.3–12.5 |
| Missing memory-mode LUT counts | §9.3 |
| Unverified INIT pairing | §§5.2–5.3, 9.3–9.6 |
| Incorrect factorial substitutions or signs | E20 |
| Missing activation and arithmetic attribution | §§5.7–5.9, 9.4, E06 |
| Incorrect frequency conversion | §10.7 |
| Watchdog misses descendants | §13.2 |
| Source-tree contamination | §10.10 |
| Single seed and macro | E05, §§7–8 |
| Uncalibrated analytical cost | E08 |
| Unsupported divider causality | H7, E20 |
| Missing physical normalization | §9 |
| Unqualified hardware and scaling statements | §§11–12, E25–E26 |

## 16.5 Reconciled research deliverables

1. Corrected claims and traceable evidence registry.
2. Authorized volatile-only programming.
3. Frozen aligned, unaligned and computation contracts.
4. Actual explicit INIT technologies and valid-aware streaming operation.
5. Synchronous BRAM with the mandatory P8 mapping gate.
6. Correct clock units, per-clock timing and historical recovery.
7. Immutable receipts, durable archive and resilient supervision.
8. Complete model-to-capture identity chain.
9. Qualified board protocol, numerical validation, counters and energy measurement.
10. Controlled divider/I5 factorial with complete-cell rules.
11. Physical BEL census and blind predictive validation.
12. A falsifiable decision rule, credible direct baselines and defensible negative-result reporting.

---

# 17. Final architectural directive

The principal scientific objective is to establish whether a designer can predict where immutable ternary weights should reside under actual computational and physical constraints.

The complete publication program requires four independently supported properties.

| Dimension | Required evidence |
|---|---|
| Correctness | Independent coefficient identity, aligned transactions, complete projections and width-qualified Q16 behavior |
| Scientific validity | Matched implementations, explicit controls, blind prediction, meaningful replication and complete missingness accounting |
| Hardware validity | Qualified routing, authenticated image, exact physical inference, counters and calibrated DC energy |
| Reproducibility | Independently executable artifact, immutable receipts, verified seals and evidence-generated figures |

The preferred outcome is a validated design rule with a demonstrated implementation decision.

If explicit LUT initialization provides no meaningful advantage over the tested alternatives, report that finding within its supported domain.

If the available execution budget or hardware evidence prevents a conclusion, preserve the uncertainty and narrow the supported claim set.

**S0.2-reconciled is a candidate for G0. Independent second review and reconciliation are complete. G0 sign-off, owner/orchestrator acceptance, integration, implementation results and hardware qualification remain pending.**

# Appendix R — Review reconciliation

## R.1 Independent verdict

Claude's independent verdict on S0.1-draft was **Major revision (targeted)**.

The review found complete coverage of S0.1–S0.10 and E01–E26, with substantial agreement on device constants, model geometry, encoding, experiment structure and original attempt arithmetic.

It identified one blocker, thirteen major findings, twenty-one minor findings and fourteen missing items.

The principal concerns were:

- Integrated execution risk under the memory restriction.
- Late physical board qualification.
- Missing clock contingency.
- Potential blind-validation leakage through Vivado.
- An unnecessarily restricted explicit INIT comparison.
- Weak or ambiguous hypothesis endpoints.
- Unverified placement-seed responsiveness.
- Unsustainable peak queue demand.
- Incomplete power-instrument and laboratory planning.
- Conflicting error, stage and evidence semantics.

S0.2-reconciled addresses every registered finding below.

The binding orchestrator directive controls the memory-policy reconciliation. The proposed 12 GiB exception remains an owner/orchestrator decision.

The independent verdict applies to the original draft. No independent reviewer acceptance of this revised text is implied.

## R.2 Disposition definitions

| Disposition | Meaning |
|---|---|
| ACCEPT | Adopted the substantive recommendation |
| ACCEPT-MODIFIED | Adopted the underlying concern with a changed implementation, scope or decision boundary |
| REJECT | Recommendation excluded with an explicit reason |

Finding identifiers use `B1`, `M1–M13`, `m1–m21` and `X1–X14`. The `X` identifiers correspond in order to the review's fourteen missing items.

## R.3 Complete disposition table

| ID | Severity | Finding | Disposition | Reason | Changed in specification |
|---|---|---|---|---|---|
| B1 | Blocker | Integrated execution risk under 9 GiB | ACCEPT-MODIFIED | The binding directive retains 9 GiB, adds W17 memory measurements, requires cap censoring and reserves the exception decision for the owner. | §§8.6, 13.1–13.2, 13.6–13.7, R.5 |
| M1 | Major | Physical smoke occurs after expensive routes | ACCEPT-MODIFIED | Early D1 becomes the bulk implementation prerequisite, with an owner-authorized contingency restricted to the first P1 pair. | §§11.4, 13.6 |
| M2 | Major | Fixed 25 MHz clock lacks fallback | ACCEPT | A common 25/20/12.5 MHz ladder has objective activation conditions and separate implementation cohorts. | §§7.5, 11.2, 13.6 |
| M3 | Major | Vivado can expose held-out outcomes | ACCEPT | No external implementation of a held-out configuration begins before the relevant open-flow prediction seal. | E12, §8.9 |
| M4 | Major | Paired-only INIT comparison handicaps explicit storage | ACCEPT | INIT-S is implemented across the primary, larger-depth, storage-only, unaligned and consumer grids. | §§1.5, 5.2–5.3, E01–E03, E05a, E06 |
| M5 | Major | Trivial binding heuristic and diluted physical margins | ACCEPT-MODIFIED | Total physical fraction remains primary, with producer-corrected incremental analysis, baseline superiority, complete scanning and explicit point-estimate rules. | §§1.1–1.2, 1.5, 5.7–5.9, E08, §§9.8–9.9 |
| M6 | Major | Weak H6 and premature P32 selection | ACCEPT-MODIFIED | Quantitative end-to-end targets and Gate C cycle-based width selection are adopted while sequential exact division remains the primary controlled architecture. | §§1.7, 4.8, E11 |
| M7 | Major | No early seed-responsiveness test | ACCEPT | W17 tests three pilot configurations and requires a frozen replacement strategy or reduced effective replication if seeds collapse. | §8.2, W17 |
| M8 | Major | Oversubscribed queue and enlarged replication reservation | ACCEPT-MODIFIED | The plan's four integrated replication slots are restored, bounded synthesis screens and ordered scope deferrals are added, and all totals are recalculated. | §§7.6–7.8, 13.6, 13.8 |
| M9 | Major | Laboratory time and instrument resolution absent | ACCEPT | A 4–6 hour planning session, pre-lab time model, priority rules and an instrument-resolution gate are specified. | §§11.8–11.10 |
| M10 | Major | H2 resource budget and activation grid are inconsistent | ACCEPT | The fixed budget ladder, P64 precision sweep and secondary 200 MHz treatment provide explicit tests. | §1.3, E06, §7.5 |
| M11 | Major | Logical hierarchy presented as physical locality | ACCEPT-MODIFIED | H3 now measures placement spread from a preserved logical intervention and specifies the exact selector tree and extraction fixture. | §1.4, E09, W17 |
| M12 | Major | Sticky error contradicts forward progress | ACCEPT | Recoverable tagged error responses and nonblocking diagnostics are separated from fatal stored-data errors. | §§2.4, 3.1, 3.5–3.7, E04 |
| M13 | Major | One failed secondary synthesis can block Gate C | ACCEPT | All backends require RTL validation and recorded synthesis outcomes, while INIT-P and BRAM are the hard mapped prerequisites. | E10, §13.6 |
| m1 | Minor | FREE subtraction includes the producer | ACCEPT | The separately preserved dynamic producer is attributed and removed before incremental subtraction. | §5.7, E02, §9.9 |
| m2 | Minor | LOGIC can specialize the consumer | ACCEPT | Common source-level arithmetic is retained and the surviving mapped consumer cone is measured per realization. | §§5.4, 5.13, 9.4 |
| m3 | Minor | Integrated FREE joins use mixed stages | ACCEPT | Post-placement census is mandatory for every integrated arm and FREE control used in subtraction. | E10–E11, §9.5 |
| m4 | Minor | Partition and evidence vocabulary drift | ACCEPT | One partition enum, separate population identifiers and an explicit derived-metric provenance structure remove conflicting vocabularies. | §§0.6, 7.4, 10.2, 12.1 |
| m5 | Minor | Timing absent from stage list and only one clock field | ACCEPT | A canonical timing stage and per-clock report schema cover both board domains and OOC clocks. | §§10.5–10.7 |
| m6 | Minor | Unaligned bank read addresses unspecified | ACCEPT | Explicit even/odd addresses, increment arithmetic, high-word enables and widened bounds are specified. | §3.3 |
| m7 | Minor | GEO and concatenated images lack projection boundaries | ACCEPT | GEO is storage-only and T131/T164 carry exact ordered segment shapes and accumulator reset boundaries. | E05a, E05d, §7.2 |
| m8 | Minor | Pack-only seed repeats provide no implementation variation | ACCEPT | The eight-cell factorial retains two control determinism checks and removes seed-2/3 pack-only repetitions. | E20, W19 |
| m9 | Minor | Dense BRAM cases hide granularity effects | ACCEPT | T131 is added to the physical comparison and FULL receives a labelled raw-capacity calculation. | E21 |
| m10 | Minor | Device/model transfer conflated with tool transfer | ACCEPT | E22 and E24 use within-Vivado reference cohorts and distinguish tool, device and model effects. | E22, E24 |
| m11 | Minor | Independent sealing mechanism undefined | ACCEPT | Signed manifests, approved remote retention, an independent external timestamp and custodian verification are mandatory. | §8.9 |
| m12 | Minor | Checkpoint anchors lack a reproducible decoder | ACCEPT | A standard-library independent decoder reproduced all logical hashes, controller-image hashes and nonzero counts. | §2.6, E17 |
| m13 | Minor | Python reference uses unbounded integers | ACCEPT | A width-limited 64-bit oracle accompanies the widened mathematical reference, with explicit overflow and narrowing checks. | §4.5, E04 |
| m14 | Minor | One OOC clock determines feasibility | ACCEPT | The calibration-width population receives a physical 50 MHz cohort and consumer studies receive a 200 MHz stress cohort. | E06, §7.5 |
| m15 | Minor | FREE is repeated across images unnecessarily | ACCEPT-MODIFIED | A maximum-envelope runtime-configurable FREE control is shared only when exact control, implementation and schedule compatibility are established. | §5.7, E01, §7.4 |
| m16 | Minor | Pressure reservations have unclear rationale | ACCEPT | RB and RM motivations, memory-mode units and the three-group pressure-holdout limitation are explicit. | E06 |
| m17 | Minor | OOC IO paths can dominate timing | ACCEPT | Register all external IO and classify wrapper- and IO-limited paths independently from storage and arithmetic. | §5.9, §1.3 |
| m18 | Minor | Vivado host throughput needs greater attention | ACCEPT-MODIFIED | Host qualification and measured capacity forecasting become primary planning obligations, with actual entitlement still verified. | E12, §13.8 |
| m19 | Minor | Draft is difficult to use as a builder contract | ACCEPT-MODIFIED | A concise normative summary and explicit ownership references improve navigation while retaining the complete single-document contract. | Normative core summary, §14.2 |
| m20 | Minor | Macro-column notation conflicts with input notation | ACCEPT | The macro-column variable is renamed \(c_m\). | §2.3 |
| m21 | Minor | Git integration workflow remains contradictory | ACCEPT-MODIFIED | The permanent branch is preserved and an explicit owner decision is required before integration, without granting authority to override repository instructions. | §§0.4, 14.1, R.5 |
| X1 | Missing | Explicit single-output and MUXF-eligible INIT | ACCEPT | The required INIT-S implementation enables a fair comparison of both realizations. | §5.3, E01, E05a |
| X2 | Missing | Integrated ladder and secondary OOC clock | ACCEPT | Both physical clock sensitivities and common fallback cohorts are preregistered. | §7.5, §11.2 |
| X3 | Missing | Integrated memory policy and RSS forecast | ACCEPT-MODIFIED | The 9 GiB policy remains binding, with stage-specific W17 evidence, cap censoring and an explicit exception decision request. | §§8.6, 13.1, 13.6 |
| X4 | Missing | Ordered scope cuts | ACCEPT | Capacity triggers, complete treatment-group deferrals and protected evidence requirements are specified. | §13.8 |
| X5 | Missing | Vivado timing and escrow rule | ACCEPT | External held-out work is prohibited before the prediction seal, with separate tool-transfer release control. | E12, §8.9 |
| X6 | Missing | Seed-response pilot | ACCEPT | Three developments receive early seed perturbations and normalized placement comparison. | §8.2, W17 |
| X7 | Missing | Amdahl breakdown and divider decision | ACCEPT-MODIFIED | The Gate C selection uses full cycle attribution, and the controlled primary design retains sequential bit-exact division. | §§1.7, 4.8, E11 |
| X8 | Missing | OOC compute-result observation | ACCEPT | Every complete accumulator result is captured and individually recoverable through the matched scan path. | §5.9 |
| X9 | Missing | Laboratory time and resolution analysis | ACCEPT | Session forecasts, ordering, recovery allowance and resolution-dependent claims are included. | §§11.8–11.10 |
| X10 | Missing | Seal mechanism and digest script | ACCEPT | The independent decoder and externally timestamped seal mechanism are both specified. | §§2.6, 8.9 |
| X11 | Missing | Placement or region mechanism for H3 | ACCEPT-MODIFIED | The intervention is explicitly limited to verified hierarchy preservation, with physical spread measured and region constraints separated as an extension. | §1.4, E09 |
| X12 | Missing | Per-transaction error path | ACCEPT | Error transactions remain ordered, tagged and recoverable without resetting the pipeline. | §3.7 |
| X13 | Missing | Per-clock timing fields | ACCEPT | The schema now retains named per-clock targets, timing reports, evidence and qualification. | §10.7 |
| X14 | Missing | Narrative when no integrated image qualifies | ACCEPT | Evidence-dependent reduced claim sets and a specific no-timing-closure narrative are preregistered. | §12.8 |

## R.4 Reconciliation audit

| Finding class | Reviewed | Disposition recorded |
|---|---:|---:|
| Blocker | 1 | 1 |
| Major | 13 | 13 |
| Minor | 21 | 21 |
| Missing items | 14 | 14 |
| **Total** | **49** | **49** |

No finding was rejected outright.

The most consequential modifications to the review's proposed remedies were:

- Retaining the binding 9 GiB limit pending owner authorization.
- Testing physical spread through a verified hierarchy intervention without assuming unsupported placement-region controls.
- Preserving bit-exact sequential division in the primary architectural comparison while quantifying alternative parallelism separately.
- Keeping total physical cost as the principal system outcome and making incremental cost mandatory for mechanism interpretation.
- Requiring actual entitlement verification while prioritizing Vivado host capacity.
- Preserving full normative detail in one navigable specification.

The revised matrix is intentionally broader in explicit INIT organizations and clock sensitivity. Its capacity consequences are reflected in the recalculated budgets and prespecified deferral policy.

## R.5 Remaining open questions for the owner/orchestrator

### Decisions required for execution

| ID | Decision requested | Proposed position | Required by |
|---|---|---|---|
| Q1 | **May integrated placement and routing alone use a 12 GiB RSS-plus-swap cap when the box is otherwise idle and the machine-wide lock is held?** | Keep 9 GiB for every job unless the owner/orchestrator explicitly authorizes and records the narrow exception. | Before any exception-controlled recovery |
| Q2 | Can a physical smoke-only Nexys Video session be arranged before 19 January, ideally covering all three clock rungs? | Secure the early session before bulk integrated implementation. | Gate C |
| Q3 | Is a board loan or a 4–6 hour measurement session with a recovery visit available? | Reserve sufficient time for the full three-block protocol and a backup session. | G3–G4 |
| Q4 | Do you accept the common 25 → 20 → 12.5 MHz ladder and publication of qualified lower-clock hardware results? | Preserve all three registered cohorts and report actual operating frequency prominently. | G0 |
| Q5 | Which external machine and administrator will provide Vivado, and what usable implementation capacity can be reserved? | Qualify the installed edition, target support, RAM, disk, concurrency and measured daily throughput. | G2 |
| Q6 | Which calibrated 12 V DC analyzer or instrumented supply is available, with what resolution, accuracy and sampling behavior? | Permit between-family energy claims only after the resolution gate passes. | Before final lab booking |
| Q7 | Which integration workflow governs the permanent branch and publication work? | Preserve the permanent branch and record whether implementation PRs go through it or directly into `main`. | Before first integration |
| Q8 | Should a separately budgeted bit-exact parallel quantization/dequantization series be added? | Retain sequential division for the primary matched study. Evaluate parallel dividers as an independent extension. | Gate C or extension approval |
| Q9 | Do you accept the ordered deferral policy for the factorial, synthetic and trained sensitivity, locality, arithmetic and compressed-memory extensions? | Use §13.8 and preserve the primary correctness and validation gates. | G0 |
| Q10 | Where will the durable evidence archive live, with what retention, backup and access arrangements? | Use an independently retained immutable archive with small verified recovery bundles and content hashes. | Gate A |
| Q11 | If G4 or G5 materially fails, do you authorize shifting toward FPT 2027 or TRETS? | Preserve the evidence standards and select a later suitable venue. | G4–G5 |

### Laboratory and artifact information

| ID | Information requested | Purpose | Required by |
|---|---|---|---|
| Q12 | Exact Nexys Video model, PCB revision and FPGA marking | Final constraint qualification | Before D1 |
| Q13 | Authorization for volatile programming, repeated SRAM loads and permitted power cycles | Safe and repeatable physical experiments | Before D1 |
| Q14 | Approved connectors, supply arrangements and measurement topology | Whole-board DC measurement | Before W26 |
| Q15 | Availability of a frequency counter, oscilloscope or approved independent clock observation | Processing-clock validation | Before D1 |
| Q16 | Availability of an additional approved implementation host or compute funding | Significant queue overruns and clock-fallback cohorts | W17 forecast |
| Q17 | Access to original latent QAT state, full-precision checkpoints, training manifests or dataset revision metadata outside the repository | Historical quality reconstruction | W11 |
| Q18 | Permission to redistribute checkpoints, generated weights, physical captures and third-party dependencies | Reproducible and anonymous artifact preparation | W27 |
| Q19 | Preferred private timestamp service and authorized evidence custodian | Independent prediction sealing without disclosure of unpublished source | Before W18 |
| Q20 | Author list, mentor involvement, conflicts, institutional requirements and submission authorization | Publication compliance | G6 |

### Final approval

**Q21. Does the owner/orchestrator accept S0.2-reconciled as the G0 research contract, including its explicit conditional gates, scope priorities and evidence thresholds?**

Until that acceptance is recorded, the status remains:

**`S0.2-reconciled — candidate for G0; owner/orchestrator sign-off pending.`**
