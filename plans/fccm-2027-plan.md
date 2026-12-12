# FCCM 2027 plan (13 Dec 2026)

**Planning document, not results.** Written 13 Dec 2026 (IST) after the owner's instruction "be more ambitious can target fccm", with the standing rule that quality is never cut and speed comes only from parallelism.

**Verified FCCM 2027 call** (executor fetched https://www.fccm.org/call-for-papers-2027/ and https://www.fccm.org/ on 13 Dec 2026): abstract 10 Jan 2027 AoE (11 Jan 17:29 IST), full paper 17 Jan 2027 AoE (18 Jan 17:29 IST), no extensions; HotCRP https://fccm27.hotcrp.com/ ; long <=8 pp, short <=4 pp, excluding references, IEEE US-letter 10pt; double-blind; no simultaneous submission; rebuttal 23-27 Feb, notification 14 Mar, camera-ready 4 Apr, conference 9-12 May 2027 (Provo, UT); artifact evaluation optional after acceptance (form deadline TBD); IEEE AI-use disclosure required.

**How it was produced.** GPT-6.3 Astra (Codex CLI 0.177.3, `codex exec -s read-only --ephemeral`, reasoning high) ran 04:36-04:44 IST on 13 Dec at main = 4c14822 (after PR #38). Everything below the line is its output, verbatim. No EDA job ran; the live Nexys route (nextpnr pid 135601) and the box checkout were not touched. A Claude second opinion was not run in this pass (time); schedule it before G0 sign-off.

**Executor notes.** (1) All durations, capacities and probabilities below are Astra's projections or subjective judgement, not measurements. (2) The fpga/ merge rule in §4.1 needs an owner-approved docs-only clarification of AGENTS.md:57 before any fpga/ PR merges while a route runs; until then fpga/ work happens on branches and is not merged. (3) Briefs say `cursor/fccm-<slug>`; PRs go into main with a merge commit once CI is green (ADR-026).

---

# FCCM 2027 — Full-paper execution plan for taalas-sim

**Planning date:** Sunday, 13 December 2026, 04:45 IST  
**Repository baseline:** `main` at `4c14822`, following PR #38  
**Research owner:** Saurabh Gupta  
**Target:** IEEE FCCM 2027, long paper, eight pages excluding references  
**Internal abstract deadline:** 8 January 2027, 18:00 IST  
**Internal manuscript deadline:** 15 January 2027, 18:00 IST  
**Scientific contract:** [S0.2-reconciled](../docs/specs/S0-experiment-spec.md), pending acceptance  
**Predecessor:** [Publication plan, 12 December 2026](publication-plan-2026-12-12.md)

> **Owner directive, 13 December:** “be more ambitious can target fccm”
>
> **Standing quality directive, 12 December:** “don't compromise on the quality. It should be a really, really good paper and really good work.”

All future dates, allocations, durations, capacity requirements and probability estimates in this document are **planning judgments or projections**. Experimental observations are explicitly identified by evidence class.

This document was prepared through read-only repository inspection, architectural review and verification of the conference call. No files were modified, EDA jobs launched, live processes inspected, cloud agents dispatched, hardware programmed or submissions made.

---

# 1. Verdict and research objective

## 1.1 Can we deliver the full-quality FCCM long paper?

**Yes, as a high-risk accelerated research program. No, as a credible commitment using only the currently available resources.**

I recommend targeting FCCM immediately.

The first six days should establish whether the accelerated program is physically achievable. The decisive issue is implementation capacity. The secondary issues are laboratory access, successful parallel-core integration, bitstream qualification and availability of an independent Vivado installation.

The deadline provides approximately 35 days. The previous plan allocated approximately fourteen weeks.

We can substantially shorten software development, verification, manuscript preparation and review through parallel Cursor agents and independent Codex and Claude reviews. The same approach requires additional physical machines for implementation experiments. Twenty cloud development agents do not create a second FPGA routing slot on the box.

### My probability estimates

These are subjective engineering judgments as of 13 December, before the corrected pilot. They are not statistical estimates or predictions of conference acceptance.

| Outcome | Judgment |
|---|---:|
| Complete the full-quality long-paper evidence program with only the currently confirmed resources | **5–10%** |
| Complete it if a suitable Vivado host, substantial additional open-flow capacity and laboratory access are secured by 17 December | **30–45%** |
| Complete it conditional on a successful corrected pilot, qualified external hosts, working parallel RTL and successful physical smoke by 23 December | **55–70%** |
| Produce a scientifically credible but explicitly reduced hardware-evidence long-paper candidate by the deadline | **40–60%** |
| Produce a credible method-focused short-paper candidate by the deadline | **65–80%** |
| Produce an excellent full paper for a later 2027 venue if the complete research program continues | **75–90%** |

These outcomes overlap. They must not be added together.

A successful submission and acceptance are different outcomes. I would not assign an acceptance probability before reviewing the actual comparative results, novelty and manuscript.

## 1.2 The central capacity problem

The earlier publication plan and the subsequently reconciled S0 specification differ materially in their experiment counts.

S0 §7.6 now contains up to **2,976 projected open-flow work units**, including short synthesis screens, packing jobs, placements, routes and image-generation work.

The following is the relevant capacity calculation.

| Work package | Projected serial requirement | Basis |
|---|---:|---|
| W17 engineering pilot | 24–48 h | S0 §13.6 |
| W18 primary and secondary aligned implementation | 22.9 h nominal | 549 slots at 150 seconds |
| W19 factorial | 11.3 h maximum primary EDA allocation | Eight synthesis/pack cells and two pack repeats |
| W20 independent validation and mechanisms | 219.3 h nominal | S0 §7.8 |
| W23 integrated implementation | Up to 518 h | Thirteen possible route slots, controls and preflights |
| W25 image qualification | 24–72 h reservation | Earlier publication plan and S0 |
| **Combined example** | **855.5 h** | 36 + 22.9 + 11.3 + 219.3 + 518 + 48 |

The combined example deliberately mixes nominal OOC durations with conservative integrated allocations. It is a capacity-reservation calculation, not a forecast of actual completion time.

Assume corrected collection starts at **00:00 IST on 17 December**.

| Available interval | Calendar capacity |
|---|---:|
| 17 Dec to 29 Dec, 12:00 IST, proposed image-production handoff | 300 h |
| 17 Dec to 4 Jan, 12:00 IST, proposed evidence freeze | 444 h |
| 17 Dec to 15 Jan, 18:00 IST, internal submission | 714 h |
| 17 Dec to official manuscript deadline | Approximately 785.5 h |

The conservative example exceeds even the available time through the official deadline.

Moreover, implementation must finish before physical measurements, evidence review, reproduction and manuscript completion.

W20 alone has a stress projection of approximately 647.8 hours. Each activated integrated clock fallback can require another 168 hours before additional synthesis preflights and review.

**There is no honest way to guarantee the full program by simply keeping the current box busy.**

### Required acceleration

The accelerated plan therefore seeks all of the following.

1. Approximately 18–24 concurrent cloud development and verification assignments, divided into independent file ownership areas.
2. The existing box operating continuously whenever an approved job is ready.
3. **Six additional qualified open-flow implementation slots**, requested immediately and preferably available by 17 December.
4. A separately qualified Vivado host or host pool.
5. Independent software and artifact reproduction machines.
6. Early physical smoke and an early-January laboratory loan or sufficiently long measurement reservation.
7. Continuous manuscript construction and rolling independent review.

Six additional open-flow slots are a **projected capacity request**, subject to revision using pilot measurements. They are not an assertion that six machines are available or that six are necessarily sufficient.

Ordinary Cursor development VMs are not counted as approved heavy-EDA machines.

If no additional implementation capacity can be obtained, retain the entire experimental program and use the first measured runtime forecast to decide whether FCCM remains feasible.

## 1.3 What paper are we trying to publish?

### Working title

**Where Should Immutable Ternary Weights Live? Predicting Storage, Routing and Compute Trade-offs on FPGAs**

Alternative if the mapping algorithm delivers a sufficiently strong contribution:

**Mapping Immutable Ternary Transformers onto Heterogeneous FPGA Resources**

### Research question

Given an immutable ternary model, a target FPGA, a required useful coefficient-consumption rate and the resources occupied by the surrounding computation, how should a compiler choose the physical representation of the weights?

### Intended contributions

1. **A controlled methodology for immutable FPGA storage.** Explicit paired LUT initialization, single-output LUT initialization, inferred logic, distributed RAM and BRAM are compared with equivalent logical access, latency, useful bandwidth and computation.
2. **A predictive architectural model.** Physical LUT occupancy, memory-capable slice restrictions, BRAM geometry, selectors, arithmetic and surrounding logic determine the cost and feasibility estimates.
3. **An automatic storage mapper.** A constrained optimizer chooses storage organizations for the projections of an entire transformer and is evaluated against uniform and simple heuristic assignments.
4. **Implementation and physical validation.** A complete trained model, matched serial and parallel engines, independent synthesis and routing flows, numerical hardware verification, hardware counters and measured whole-board energy.

The trained character transformer is the integration workload. The reusable FPGA design method is the intended research contribution.

A finding that explicit LUT storage never achieves a qualifying advantage on the evaluated device is scientifically acceptable. It becomes valuable if the experiments establish the reason and the model predicts the outcome.

## 1.4 Starting evidence inventory

The current manuscript was assessed as a strong reject in the [12 December joint review](../reviews/astra-6.3-review-2026-12-12.md). Four subsequent PRs have materially improved the starting position.

| Item | State at `4c14822` | Remaining work |
|---|---|---|
| W01 / Brief A, claims correction | PR #35 merged | Maintain claim audit throughout all later work |
| W14 / Brief I, bibliography repair | PR #36 merged | Complete E16 comparison matrix and repeat novelty audit |
| W03, experimental specification | PR #37 merged | Owner/orchestrator G0 acceptance and accelerated scheduling amendment |
| W11 / Brief J, held-out software evaluation | PR #38 merged | Complete S0 E15 population, uncertainty and numerical-path requirements |
| Model | Four layers, 28 projections, 655,360 ternary weights | Preserve exact primary checkpoint identity |
| Current model-quality result | Approximately 1.486 BPC, measured software on official TinyStories validation | Retain separately from the prospective E15 evaluation |
| Lowest paired-window exported/integer top-1 agreement | Approximately 98.9%, measured software | Preserve window identities and distinguish from mass evaluation |
| Full-model functional regression | Existing simulated evidence | Revalidate corrected streaming, parallel, protocol and board variants |
| Real explicit LUT sweep | Missing | W05, W17 and W18 |
| P8 and wider aligned BRAM | Missing valid realization | W06 and W17 |
| Historical factorial | Zero valid full-chip treatment cells | W09 and W19 |
| Current Nexys route | Running, according to owner-provided live state | Archive and classify when terminated |
| Timing-qualified corrected full model | Unverified | W15, W23 and W21 |
| Board inference | Unverified | W24–W26 |
| Whole-board DC energy | Unverified | W26 |
| Vivado external implementation | Host unavailable | W13 and W21 |
| Blind model prediction and physical mapper | Unverified | W16, W18, W20 and W22 |

The old assertion that distributed RAM beats LUT storage at every width remains withdrawn. The earlier `lut` implementation did not establish the advertised explicit LUT6_2 realization, and the competing memory arms did not share the required access contract.

### Important qualification concerning PR #38

The committed `results/model_accuracy.json` reports 101,600 next-character predictions in its official-validation mass evaluation, with measured-software integer BPC of approximately 1.485853 and exported BPC of approximately 1.485827.

This is useful evidence.

The S0 E15 protocol additionally specifies deterministic story selection, 800 target stories, independent offsets, folding-aware duplicate checks, near-duplicate analysis, a pre-evaluation manifest seal, story-grouped uncertainty and complete paired numerical-path evaluation.

The current mass evaluation uses random windows from the official validation corpus. Implement the prospective S0 evaluation separately. Preserve PR #38 results and their precise provenance.

The historical training-tail evaluation remains excluded from held-out claims.

## 1.5 Risk register

Probabilities below are judgments of a material adverse event occurring before the corresponding accelerated gate. They are correlated, and several are conditional on decisions that have yet to be made.

| Risk | Judgment | Consequence | Immediate measure |
|---|---:|---|---|
| Additional open-flow hosts unavailable in time | 60–80% | Serial queue becomes dominant | Request capacity on 13 Dec, qualify by 17–19 Dec |
| Vivado host unavailable or unusable | 40–60% | Independent-tool evidence blocked | Identify administrator and hardware today |
| Borrowed board unavailable during holiday period | 35–55% | Physical measurements blocked | Request a loan spanning the year-end closure |
| Current pre-fix route fails, times out or resets | 40–60% | Existing implementation evidence remains incomplete | Preserve outcome and proceed with corrected series |
| Existing route completes without trustworthy core-clock qualification | 70–90% | Route cannot qualify a board image | Inspect final clock evidence independently |
| Corrected full-model implementations exceed the memory cap or routing budget | 45–65% | Integrated evidence incomplete | Early FREE probe, improved scheduling, additional hosts |
| Integrated P8/P16/P32 engine requires a substantial design correction | 40–60% | Expensive downstream invalidation | Independent numerical verification from day one |
| P8 BRAM or LUTRAM still maps incorrectly | 20–40% | Comparative collection blocked | Explicit primitive contingency under a fresh identity |
| Open flow cannot correctly qualify generated clocks or required configuration features | 30–50% | Open-flow board-image path blocked | Early clock probes and independent Vivado path |
| BEL attribution, FASM decoding or parent-chain verification remains incomplete | 30–50% | Physical cost or image-identity claims blocked | Separate dedicated verification agents |
| New box replacement or toolchain loss interrupts collection | 25–45% | Lost wall time and incomplete attempts | Off-machine immutable archive and tested restoration |
| Meter resolution or available bench time cannot support energy contrasts | 30–50% | Between-family energy claims unresolved | Pre-lab instrument review and longer windows |
| Blind model fails its predictive targets | 30–50% | Strong predictive claim refuted | Publish full losses and mechanism analysis |
| The optimizer chooses a uniform implementation or offers little improvement | 40–65% | Heterogeneous advantage unsupported | Evaluate against prespecified baselines without changing the objective |
| Closely related research weakens novelty | 20–35% | Contribution requires reframing | Continuous primary-source audit |
| Cloud merge conflicts or integration incompatibility invalidate supposedly completed packages | 30–50% | Delayed pilot | Explicit API ownership, integration order and daily combined tests |
| Eight-page manuscript becomes overly broad | 40–60% | Weak narrative despite substantial work | Allocate pages now and generate compact principal figures |
| Artifact or manuscript leaks identity | 15–30% | Double-blind compliance risk | Independent anonymity audit before submission |
| Owner, author, lab or institutional approvals arrive late | 20–40% | Submission or external release blocked | Complete administrative decisions during December |

The largest uncertainties are actionable now. Waiting for the current route before approaching the laboratory or requesting compute capacity would be a serious scheduling error.

---

# 2. Deadlines and submission requirements

The [official FCCM 2027 CFP](https://www.fccm.org/call-for-papers-2027/), [conference homepage](https://www.fccm.org/) and [HotCRP submission site](https://fccm27.hotcrp.com/) confirm the principal deadlines.

AoE is UTC−12. IST is UTC+05:30. The difference is 17 hours and 30 minutes.

## 2.1 Official calendar

| Milestone | Official date, AoE | IST equivalent | Internal target |
|---|---|---|---|
| Abstract registration | Sun 10 Jan 2027, 23:59 | Mon 11 Jan, 17:29 | **Fri 8 Jan, 18:00** |
| Full manuscript | Sun 17 Jan 2027, 23:59 | Mon 18 Jan, 17:29 | **Fri 15 Jan, 18:00** |
| Rebuttal | 23–27 Feb 2027 | Opens 23 Feb evening, ends 28 Feb at 17:29 if the full AoE date range applies | Draft by 25 Feb, finalize 26 Feb |
| Notification | 14 Mar 2027 | 14–15 Mar, exact release time unverified | Review response when issued |
| Camera-ready | 4 Apr 2027 | 5 Apr, 17:29 for end-of-day AoE | 1 Apr |
| Artifact form | TBD | TBD | Prepare immediately after acceptance |
| Conference | 9–12 May 2027 | Provo, Utah local event dates | Arrange attendance after acceptance |

**The abstract and manuscript deadlines have no extensions.**

The owner should use HotCRP's displayed deadline as the operational authority and complete submission well before the final minute.

## 2.2 Paper and review policy

| Requirement | Execution rule |
|---|---|
| Long paper | Maximum eight pages excluding references |
| Short paper | Maximum four pages excluding references |
| Format | English, IEEE conference format, US Letter, 10 pt |
| Review | Double-blind |
| Affiliations and grants | Remove identifying information and mask grant numbers |
| Prior work | Cite normally in the third person |
| Public repositories | Anonymous review links only |
| arXiv | Permitted but discouraged by FCCM. Defer by default |
| Simultaneous submission | Prohibited for the same or substantially overlapping work |
| Artifact evaluation | Optional for accepted long papers, after acceptance |
| AI disclosure | Required in acknowledgments for applicable AI-generated content |
| Abstract registration | Mandatory by the registration deadline |

The current repository, named laboratory, owner identity, mentor, machine paths and internal review records must remain outside the anonymous submission.

## 2.3 Internal freeze dates

| Date, IST | Freeze |
|---|---|
| 13 Dec | Research objective, scientific contract and execution authority |
| 16 Dec | Candidate corrected OOC interfaces and runner |
| 19 Dec | Registered comparative matrix, after successful pilot |
| 19–20 Dec | Blind prediction seal before held-out execution |
| 22 Dec | Integrated architecture, width, clock rules and system predictions |
| 29 Dec | Target implementation handoff to final image qualification |
| 1 Jan | Target approved hardware package |
| 3 Jan | Last planned laboratory recovery |
| **4 Jan, 12:00** | **Full-quality evidence freeze** |
| 7 Jan | Manuscript and abstract evidence review |
| 8 Jan, 18:00 | Abstract registration |
| 11 Jan | Complete independently reproduced manuscript candidate |
| 13 Jan | Final independent scientific review |
| 15 Jan, 18:00 | Submission |
| 18 Jan, 17:29 | Official hard stop |

The 4 January freeze preserves more than fourteen days before the official full-paper deadline, consistent with S0 §12.7.

---

# 3. Day-by-day critical path

## 3.1 Critical chain

The accelerated scientific program follows this chain.

```text
13 Dec   Owner acceptance, compute requests, laboratory booking
    ↓
16 Dec   Correct implementation and infrastructure ready for review
    ↓
17 Dec   Gate A, begin corrected W17 pilot
    ↓
19 Dec   Gate B, calibration registration and model fitting
    ↓
19–20 Dec   Independent prediction seal
    ↓
20–22 Dec   Physical smoke, parallel-core verification,
            system prediction freeze and synthesis preflight
    ↓
23 Dec   Gate C, matched integrated implementations begin
    ↓
23–29 Dec   Integrated routes, validation and Vivado cross-check
    ↓
29 Dec–1 Jan   Approved final bitstreams and host rehearsal
    ↓
2–3 Jan   Exact physical inference, cycles and DC energy
    ↓
4 Jan    Evidence freeze
    ↓
5–8 Jan  Reproduction, independent scientific review, abstract
    ↓
9–13 Jan   Full manuscript and artifact review
    ↓
15 Jan   Submission
```

Four other chains must progress simultaneously.

- W11 held-out and numerical-path evaluation.
- W13/W21 external Vivado implementation.
- W16/W22 physical prediction and mapping.
- W27–W29 manuscript, artifact and independent review.

The schedule assumes successful acceleration approval. The current single-box schedule cannot safely execute all the overlapping implementation blocks shown below without that approval.

## 3.2 December execution calendar

All dates and times in the following tables are IST. Experimental milestones are targets.

| Date | Critical path and implementation | Parallel cloud, science and publication | Owner and decisions |
|---|---|---|---|
| **Sun 13 Dec** | Protected Nexys route continues. Establish G0 decisions and reserve implementation capacity. | Launch independent cloud assignments. Prepare FPGA changes under §4. Start manuscript skeleton, claims register, E15 review, model equations and artifact framework. | **Accept S0 or return concrete objections. Contact professor and lab. Request board loan, Vivado and additional open-flow hosts.** |
| **Mon 14 Dec** | Current route expected to terminate by approximately 08:01 if uninterrupted. Executor archives outcome, verifies descendants have exited and formally releases reservation. | Complete shared API and schema review. Merge authorized safety and infrastructure changes. Begin integrated streaming tests. | Obtain board identity, preliminary laboratory dates, mentor and provisional authors. |
| **Tue 15 Dec** | Qualify available box environment and restoration procedure after release. Prepare immutable job manifests. | Streaming regression, real INIT arms, BRAM/LUTRAM verification, common wrappers, supervisor fixtures, physical census fixtures, Q16 oracle. | Confirm host administrators, meter candidates, permission for additional machines and evidence archive. |
| **Wed 16 Dec** | Combined Gate A rehearsal. Inspect synthetic timeout/cap cases, exact filesets and independent decoding. | Finish the first corrected implementation PRs. Run Codex and Claude reviews concurrently. Complete first external Vivado preflight scripts. | **G1 readiness decision.** Confirm formal lab reservation and checkpoint-release policy. |
| **Thu 17 Dec** | **Target W17 start at 00:00 after Gate A.** First P8 BRAM synthesis, mapping and route. Continue explicit INIT-P and INIT-S. | P-wide integrated engine development, model implementation, board shell and host work. Verify external-host identities on development fixtures. | **Latest normal Vivado-host qualification date.** Require additional-host commitments. |
| **Fri 18 Dec** | Complete remaining W17 width controls, seed sensitivity, selector extraction, clock smoke builds and engineering FREE memory probe. | Codex reviews actual mapped artifacts. Claude challenges matched interfaces and storage fairness. Prepare registered matrix and predictions. | Confirm physical smoke, meter and loan. Decide whether emergency host procurement is required. |
| **Sat 19 Dec** | **Gate B.** Seal registration. Run W18's 165 calibration attempts. Fit frozen estimators after calibration completion. | Custodian verifies calibration partition, prediction bundle and independent timestamp. Vivado development/calibration only until release. | **First hard capacity decision.** Continue full FCCM target only with a credible updated schedule. |
| **Sun 20 Dec** | After seal, release W18 blind widths and depth, then 50 MHz sensitivity. Start W19 controls as capacity permits. | Execute board-package rehearsal. Evaluate P1/P8/P16/P32 numerical and cycle results. Start eligible Vivado holdout collection. | First physical smoke opportunity if all prerequisites pass. |
| **Mon 21 Dec** | Complete W19 primary factorial. Begin W20 registered workloads on approved machines. | **W24 target smoke session.** Verify all three intended clock cohorts. Finalize integrated mapper inputs and whole-model verification. | Attend or authorize the supervised board session. Obtain physical receipts. |
| **Tue 22 Dec** | W20 progresses. Freeze integrated predictions and selected width. Execute eight synthesis-only preflights. | Independent Gate C review, including board shell, UART, fixed point, counters, backends and clock qualification. | **Last normal D1 smoke date.** Resolve access or authorize only the narrow S0 contingency. |
| **Wed 23 Dec** | **Gate C.** W23 P1 and selected-width FREE placement controls, followed by decisive integrated quartet on qualified workers. | Complete Vivado integrated pilot. Freeze all ordinary and permitted FREE-conditioned predictions. Begin actual mapper assignment checks. | Second hard implementation-capacity decision. |
| **Thu 24 Dec** | Decisive routes continue. W20 consumer and storage-only workloads progress independently. | Audit first matched physical observations. Prepare automatic tables without exposing results to frozen estimators. | Confirm holiday laboratory access, credentials and equipment availability. |
| **Fri 25 Dec** | Review completed decisive quartet where available. Activate common clock fallback only under S0 §11.2. Dispatch matched secondary and replication jobs when eligible. | Review useful throughput, mapping fidelity, physical attribution and numerical-counter consistency. | Ensure remote supervision and equipment access remain available through holiday. |
| **Sat 26 Dec** | Continue W23 secondary arms and matched seeds. Complete W20 paired trained-image and synthetic sensitivities. | Implement selected heterogeneous mapping if distinct. Review Vivado physical census and timing. | Confirm final measurement schedule and recovery plan. |
| **Sun 27 Dec** | Integrated replications and E18 route continue. Review W20 large-depth, locality and pressure populations. | Pre-lab power-resolution analysis and exact simulated runtime forecast. First end-to-end anonymous artifact dry run. | Approve instrument setup and expected laboratory duration. |
| **Mon 28 Dec** | Target completion of ordinary integrated cohort under accelerated capacity. Resolve recovery or missing candidate evidence. | Codex and Claude review proposed board images and implementation eligibility. Complete held-out evaluation and numerical-fidelity audit. | Confirm loan or bench reservation in writing. |
| **Tue 29 Dec** | **Target W23 handoff by 12:00.** Gate D2 reviews begin. Start W25 on qualified images. | Freeze release candidates, generate exact image manifests, compare open and vendor implementations. | Third hard capacity decision. Select intended board-image cohort based on qualification. |
| **Wed 30 Dec** | W25 FASM, frames, bitstream, independent readback where supported, implemented-memory and auxiliary audits. | Full host rehearsal against approved images and simulated responses. Prepare raw capture directory, golden comparison and instrument scripts. | Confirm supervised laboratory access and board custody. |
| **Thu 31 Dec** | Continue final image validation and any already approved matched recovery. | Complete rehearsal of numerical, counter, power and endurance protocol. First complete manuscript containing verified non-board evidence. | Review anonymization, author order and anticipated abstract. |

## 3.3 January execution calendar

| Date | Critical path and implementation | Parallel review and publication | Owner and decisions |
|---|---|---|---|
| **Fri 1 Jan** | **Target W25 completion by 12:00.** Final D2 programming authorization for each image. | Confirm hashes from every downloaded package. Rehearse complete analysis using synthetic captures clearly marked as fixtures. | Verify laboratory equipment, host laptop, board and approved programmer package. |
| **Sat 2 Jan** | **W26 primary hardware session.** Complete numerical corpus, benchmark, counters, endurance and three programming blocks per image. | Independent capture validation as data arrives. Archive raw samples immediately. | Attend laboratory or use authorized board loan. |
| **Sun 3 Jan** | **W26 backup and recovery session.** Repeat invalid or incomplete blocks. Complete any approved outstanding implementation work. | Regenerate performance and power figures. Independent energy calculation and numerical comparison. | **Last normal date for full-quality hardware evidence.** Choose provisional submission track. |
| **Mon 4 Jan** | **Evidence freeze at 12:00.** Reconcile every planned configuration and attempt. | Gate E. Freeze raw evidence index, manuscript tables, uncertainty calculations and figure input hashes. Start independent full reproduction. | **Full-quality long-paper go/no-go.** Explicitly approve any fallback. |
| **Tue 5 Jan** | Only verification and separately identified reproduction jobs. | Codex and Claude independently audit primary claims, causal interpretation and negative results. Complete methods and results narrative. | Review scientific story and author contributions. |
| **Wed 6 Jan** | Investigate discrepancies through retained evidence. | W28 reproduces selected implementation pairs and hardware calculations. W27 prepares anonymous release candidate. | Confirm HotCRP accounts, conflicts, affiliations and submission metadata privately. |
| **Thu 7 Jan** | Reconcile independent reports. | Final abstract review. Check that every abstract claim has a supporting figure or numerical table. Complete long/short decision if deferred. | **Approve final title, abstract, author list and submission category.** |
| **Fri 8 Jan** | No changes to frozen evidence without formal exception. | Final anonymous abstract and completeness audit. | **Register the abstract on HotCRP by 18:00. Save confirmation.** |
| **Sat 9 Jan** | Reproduction corrections and evidence-lint checks. | Independent blind-reader review of novelty and clarity. Prepare reviewer-question list. | Check registration and uploaded metadata. |
| **Sun 10 Jan** | Maintain submission readiness. | Abstract consistency audit against actual frozen evidence. Update related-work search. | Official abstract deadline day in AoE. Avoid last-minute category changes. |
| **Mon 11 Jan** | **Official abstract deadline at 17:29 IST.** | Complete full-paper version with final figures, captions, limitations and references. Finish independent reproduction report. | Verify registration status before hard cutoff. |
| **Tue 12 Jan** | Recheck all derived metrics and source receipts. | Parallel final Codex and Claude reviews. One focuses on scientific validity, the other on novelty and reviewer objections. | Read complete anonymous manuscript. |
| **Wed 13 Jan** | Close all independent evidence objections. | Final artifact, AI-disclosure, anonymity, bibliography and IEEE-format audits. | **Submission authorization gate.** Obtain approval from every author. |
| **Thu 14 Jan** | Preserve final reproducible snapshot. | Upload candidate PDF privately to HotCRP. Verify rendered file and all metadata. Read printed or rendered eight-page body end to end. | Confirm submission category, conflicts and consent. |
| **Fri 15 Jan** | **Internal submission deadline at 18:00.** | Archive exact PDF hash, supporting evidence snapshot and submission confirmation. | **Submit final manuscript.** |
| **Sat 16 Jan** | Reserved contingency only. | Verify HotCRP receipt and actual downloaded submitted PDF. Correct only genuine defects following review. | Remain available for emergency submission issues. |
| **Sun 17 Jan** | Official full-paper deadline day in AoE. | No elective rewriting. Preserve the accepted internal snapshot. | Final submission-state check. |
| **Mon 18 Jan** | **Official hard deadline at 17:29 IST.** | Final confirmation before cutoff. Archive all receipts. | Verify submission is complete and valid. |

## 3.4 Projected float by lane

Float is the time between a target completion and the next hard dependency under the accelerated plan. It does not include the unallocated benefit of faster-than-expected runs.

| Lane | Target | Latest normal handoff | Projected float |
|---|---|---|---:|
| Protected route | 14 Dec, approximately 08:01 | Gate A on 17 Dec | Approximately 64 h, largely consumed by integration |
| OOC RTL and supervisor | 16 Dec afternoon | 17 Dec, 00:00 | Less than 12 h |
| W17 pilot | 18 Dec evening | 19 Dec registration | Approximately 6–12 h |
| W18 model fitting and seal | 19 Dec evening | Before first held-out collection | **Zero** |
| Physical smoke | 21 Dec | 22 Dec | One day |
| Parallel RTL | 21 Dec | 22 Dec preflight | Approximately one day |
| Integrated synthesis preflight | 22 Dec | 23 Dec | Less than one day |
| Accelerated integrated routes | 28 Dec | 29 Dec, 12:00 | Approximately 24–36 h |
| Final image package | 1 Jan, 12:00 | 2 Jan session | Approximately 12–24 h |
| Physical measurements | 2 Jan | 3 Jan | One recovery day |
| Vivado evidence | 2 Jan | 4 Jan, 12:00 | Approximately 36–60 h |
| Held-out evaluation | 28 Dec | 4 Jan | Approximately six days |
| Evidence freeze | 4 Jan, 12:00 | S0 fourteen-day minimum | Approximately 5.5 h |
| Abstract | 8 Jan, 18:00 | 11 Jan, 17:29 | Approximately 71.5 h |
| Manuscript | 15 Jan, 18:00 | 18 Jan, 17:29 | Approximately 71.5 h |

This is an aggressive schedule with little hardware recovery margin. A single clock-fallback cohort can consume substantially more than the integrated implementation float.

## 3.5 Capacity model for six additional workers

A useful planning example assumes six new independent open-flow workers, X1–X6, plus the existing serial box.

| Resource | Proposed accelerated assignment |
|---|---|
| Existing box | W17, W18, W19, then small and medium W20 workloads, followed by eligible remaining work |
| X1–X2 | W20 larger-depth workloads, followed by decisive W23 implementations |
| X3 | W20 pressure workloads, followed by W23 |
| X4 | W20 selector locality workloads, followed by W23 |
| X5–X6 | Qualification, integrated preflight and FREE controls, followed by W23 |
| Separate Vivado host pool | W21, E12 and eligible E22/E24 |
| Separate reproduction host | W28 selected independent implementations |

For W20, the nominal larger-depth workload divides into approximately 33.75 hours per worker across two workers. Pressure and locality require approximately 27 and 36 hours respectively. The remaining nominal W20 population requires approximately 88.8 hours on the primary box.

For W23, a possible conservative schedule on qualified external workers is:

- Two FREE placements in parallel, up to eight hours.
- Four decisive implementations in parallel, up to 38 hours.
- Nine remaining potential routes in two waves on six workers, up to 76 hours.

The resulting projected critical dependency is approximately 122 hours, excluding dispatch, artifact transfer, review and recovery. That is substantially shorter than the serial allocation of 518 hours.

This example requires qualified workers to be available when each wave starts. It also requires an approved scheduling amendment to S0 §13.6.

Use measured pilot durations, workload-specific memory and actual available machines to replace these projections.

---

# 4. Parallel development and source-freeze rule

## 4.1 Can cloud agents edit and merge `fpga/` while the box route runs?

### Architectural answer

**A physically isolated cloud checkout can develop FPGA changes without altering the running route. A merge into remote `main` also does not, by itself, change the running box checkout.**

The currently running router consumes its local executable, local device database and local placed-netlist input. Changing a remote Git branch does not mutate those files.

There are nevertheless two distinct constraints.

1. The current `AGENTS.md:57` wording broadly prohibits edits to `fpga/` while the box P&R is running.
2. S0 §13.1 and the previous publication-plan executor notes preserve the broader source freeze until authorized release.

The present owner instruction clarifies the operational concern as the box checkout. The repository should explicitly record that interpretation before permitting early merges.

### Recommended rule

**Permit isolated cloud development immediately. Permit `fpga/` merges during a running route only after the owner/orchestrator records the following clarification in a documentation-only PR.**

> A protected implementation reservation freezes the running box checkout, its complete input closure, its executable environment, its generated files, its run directories and its shared status paths. Independent cloud worktrees may develop and merge FPGA changes through ordinary reviewed PRs provided they share no writable filesystem, runner, deployment hook or automatic synchronization with the protected checkout. The protected checkout may not pull, switch branches, regenerate inputs or consume merged changes until its executor has archived the attempt and explicitly released the reservation.

Until this clarification is recorded, use the conservative interpretation of the existing repository rule.

- FPGA agents may begin design, independent tests outside `fpga/`, specification work and review immediately.
- Prepare FPGA changes in separate development environments once the explicit isolation clarification is approved.
- Hold FPGA merges if approval is still pending when the route terminates.
- Release the restriction normally after the current route exits and the executor completes the archive.

This resolves the conflict without treating remote Git isolation as permission to ignore a written operating rule.

### Why early merging is useful

A merge freeze lasting until 14 December would have only a modest effect on the initial pilot. A repeated global merge freeze throughout every subsequent 30-hour route would make the accelerated program unnecessarily difficult.

The long-term rule should protect immutable run inputs and active checkouts while permitting independently reviewed cloud development.

## 4.2 Mandatory route isolation and provenance

The executor responsible for the active Nexys route must retain or reconstruct from trustworthy evidence:

- Actual source commit used for synthesis.
- Dirty-tree and generated-file state where available.
- Complete checkpoint, vocabulary and auxiliary digests.
- Generated ROM and `weights.hex` digests.
- Synthesized-netlist SHA-256.
- Placed-netlist SHA-256.
- Route-input SHA-256, including any validated transformation of saved router settings.
- Constraint file and resolved constraint identities.
- Exact Yosys, ABC, slang, nextpnr, chip database and Project X-Ray identities.
- Environment setup, command, PID, process group and resource limits.
- Start time, completion time, stage exits, wall time and peak RSS.
- Final route output and timing-report digests if produced.

Do not equate the current `main` SHA `4c14822` with the running netlist's synthesis SHA.

If any identity is unavailable, mark it `unverified`. A later checkout must never be used to invent the missing historical parent.

The old full-model route belongs to the **historical pre-fix implementation series** even if it completes successfully.

## 4.3 Repository integration

The current owner's PR instructions and the earlier publication-plan executor note establish the following workflow for this program.

1. Start each cloud assignment from a recent `main`.
2. Give each independent assignment its own `cursor/fccm-<slug>` branch.
3. Preserve `cursor/ternary-mask-rom-asic-1e3b` indefinitely.
4. Update from current `main` before final integration.
5. Resolve conflicts through the designated file owner.
6. Run the agent's specific acceptance tests and required CI.
7. Open a PR directly into `main`.
8. Merge with a merge commit after green CI and required scientific review.
9. Record the exact merged commit used for each experimental series.
10. Update the box checkout only between approved experimental reservations.

Record a workflow ADR resolving the older literal branch-push instructions in ADR-026 and `AGENTS.md`. Preserve the historical ADR.

Every change must satisfy the mandatory documentation upkeep in `AGENTS.md`, including dated status and history entries, new lessons, numbered ADRs for decisions and stage-specific flow results.

## 4.4 CI qualification

The existing GitHub workflows use separate GitHub-hosted runners. Verify that no self-hosted box runner, deployment action, synchronization hook or shared writable artifact path has been added before authorizing remote FPGA merges.

The present `ci.yml` also trains short smoke checkpoints during CI.

Consequently, a successful CI run does not by itself establish the correctness of the frozen hardware checkpoint.

Add a separate immutable-checkpoint validation job that:

- Verifies the committed primary checkpoint and vocabulary digests before evaluation.
- Uses the frozen primary export.
- Executes independently generated golden checks.
- Prevents smoke training from overwriting the primary checkpoint used for the scientific test.
- Distinguishes CI-generated regression data from research evidence.

A green build is a necessary integration condition. Scientific acceptance also requires the specific package tests and evidence checks.

## 4.5 Work-package ownership

The complete W00–W30 program is retained.

| Package | Owner lane | Accelerated assignment |
|---|---|---|
| W00 | Orchestrator | Gate control, scheduling, daily dashboard |
| W01 / A | Cloud | Maintain corrected claims from PR #35 |
| W02 / B | Cloud | Volatile programming and laboratory safety |
| W03 | Codex + Claude + owner | Accept S0 and accelerated scheduling amendment |
| W04 / C | Cloud | Streaming MAC and OP/IP datapath |
| W05 / D | Cloud | Explicit INIT-P, INIT-S and inferred logic |
| W06 / E | Cloud | Matched BRAM, LUTRAM, unaligned and compressed memory |
| W07 / F | Cloud | Experiment runner, timing parser and receipts |
| W08 / H | Cloud | Physical census and attribution |
| W09 / G | Cloud | Controlled divider × I5 factorial |
| W10 / K | Cloud | Checkpoint, implemented-image and capture identity |
| W11 / J | Cloud | Complete E15 and E24 software evaluation |
| W12 / L | Cloud | Board shell, protocol and counters |
| W13 / M | Cloud | Vivado implementation scripts |
| W14 / I | Cloud | E16 literature and novelty audit |
| W15 / N | Cloud | Integrated parallel projection engine |
| W16 / O | Cloud | Physical-resource model and blind-validation harness |
| W17 | Box executor | Corrected pilot |
| W18 | Box executor | Registered aligned sweep |
| W19 | Box executor | Factorial implementation |
| W20 | Box and approved external executors | Independent validation and mechanism experiments |
| W21 | External Vivado executor | Independent implementation and transfer |
| W22 | Cloud | Automatic heterogeneous mapper |
| W23 | Box and approved external executors | Matched integrated implementations |
| W24 | Owner + lab | Early physical smoke |
| W25 | Qualified implementation hosts | Final bitstream production |
| W26 | Owner + lab | Physical inference and DC measurements |
| W27 | Cloud + authors | Continuous paper and artifact development |
| W28 | Independent reproducer | Clean-machine reproduction |
| W29 | Codex + Claude | Independent scientific and manuscript review |
| W30 | Owner + authors | Registration and submission |

## 4.6 Launch groups

### Group 1 — Start today

- Orchestration and execution-controls documentation.
- Safe programming.
- Streaming datapath.
- Independent functional oracle.
- Real explicit INIT generator.
- BRAM and LUTRAM.
- Live controls and observable OOC wrappers.
- Runner and timing receipts.
- Supervisor and immutable archive.
- BEL census.
- Controlled factorial.
- Golden and implemented-image verification.
- Board protocol and clock shell.
- Vivado implementation tooling.
- Parallel integration architecture.
- Physical-resource model.
- Held-out evaluation.
- Bibliography and novelty.
- Manuscript skeleton.
- Reproducible artifact.
- Laboratory analysis and instrumentation preparation.

Assignments that require the FPGA source release must follow §4.1.

### Group 2 — Start on interface or evidence triggers

- End-to-end integration and combined regression.
- Cost-model calibration and independent sealing.
- Automatic storage mapper implementation and candidate selection.
- Independent workload and sparsity matrix expansion.
- Secondary-device and training-seed transfer.
- Final paper figures and quantitative claims.
- Clean-machine reproduction.

Do not assign multiple cloud agents uncontrolled ownership of `fpga/rtl/chip_core.sv`, `fpga/p_storage/emit.py`, `eval/receipts.py` or `paper/main.tex`.

---

# 5. Box queue and implementation capacity

## 5.1 Current protected reservation

Owner-provided live state at planning time:

| Field | State |
|---|---|
| Device | Nexys Video XC7A200T-1SBG484C |
| Process | `nextpnr-himbaechel` |
| PID | `135601` |
| Start | 13 Dec, 02:01 IST |
| Input | Existing saved placement |
| Memory cap | 12 GiB |
| Wall cap | 30 h |
| Latest uninterrupted termination | Approximately 14 Dec, 08:01 IST |
| Design identity | Current pre-fix full model |

This information supersedes the stale live-driver descriptions in the checked-in status document for scheduling purposes.

No new worker may inspect, interfere with or modify the protected attempt.

The designated executor remains responsible for supervision and final classification.

## 5.2 Memory and execution policy

The existing protected full-model reservation retains its authorized 12 GiB cap.

S0.2 currently requires a 9 GiB limit for its new experimental series. The proposed accelerated amendment should make the following distinction explicit.

| Work | Aggregate RSS plus swap cap |
|---|---:|
| All OOC synthesis and implementation | 9 GiB |
| Pack factorial | 9 GiB |
| Ordinary development and smoke implementation | 9 GiB |
| Integrated synthesis preflight | 9 GiB |
| Integrated primary placement and routing | 9 GiB by default |
| Explicitly authorized Nexys integrated placement/routing recovery on an otherwise idle machine | Up to 12 GiB |
| Current pre-fix protected route | Existing 12 GiB reservation |

The 12 GiB recovery path requires a signed amendment defining eligible stages, host state, treatment identities and receipt limits.

A 9 GiB censored observation remains in the dataset after any subsequent 12 GiB recovery.

The same memory policy must be applied consistently to matched treatments. Additional hosts with more physical RAM do not receive different experimental limits silently.

### Executor requirements

- One machine-wide heavy-job lock per implementation machine.
- One large Yosys, ABC or nextpnr job at a time on the current box.
- Check available RAM, actual swap state, disk, descendants and archive availability before launch.
- Use detached, low-priority, timed real executables.
- Monitor the complete process tree and dedicated process group.
- Keep the evidence writer outside the supervised termination group.
- Record independent synthesis, packing, placement, routing and conversion outcomes.
- Confirm all descendants are gone before releasing the next slot.
- Archive before starting the next destructive or replacement operation.

The canonical future invocation follows S0 §13.3.

```bash
setsid nohup /usr/bin/time -v -o logs/NAME.time \
  nice -n 19 \
  fpga/box_queue/s0_supervisor.sh \
  --manifest MANIFEST.json \
  --memcap-kib 9437184 \
  > logs/NAME.log 2>&1 &
```

This is a proposed runner contract. The supervisor must be implemented and qualified before use.

Do not run `/usr/bin/time` on a shell function.

## 5.3 Complete projected open-flow queue

The scientific order remains the one specified by S0. The accelerated amendment permits independent hosts to overlap eligible workloads after their actual prerequisite gates have passed.

All caps introduced below beyond S0's explicit caps are **proposed operating caps**. Finalize them before collection using W17 observations. Do not retrospectively select caps based on preferred outcomes.

### W17 — Engineering pilot

**Target:** 17–18 December  
**Projected allocation:** 24–48 hours  
**Population:** 51 engineering work units  
**Default memory:** 9 GiB

| Order | Job | Proposed wall cap | Projected duration | Unblocks |
|---:|---|---:|---:|---|
| 1 | PILOT7 P8 aligned BRAM synthesis and mapping audit | 30 min | 2–15 min | Actual RAMB and port verification |
| 2 | P8 BRAM placement and route | 60 min | 3–20 min | OOC physical and clock validation |
| 3 | P8 INIT-P | 60 min | 3–20 min | Actual LUT6_2 realization |
| 4 | P8 INIT-S | 60 min | 3–20 min | Single-output LUT geometry |
| 5 | P8 LUTRAM, LOGIC and FREE | 60 min each | 10–60 min total | Complete matched-family pilot |
| 6 | P32, P64 and P128 BRAM | 90 min each | 15–90 min total | Wide true-memory realization |
| 7 | Remaining five-width C6 pilot | 60 min each | 1–5 h total | Pilot matrix completeness |
| 8 | P8 unaligned O5 | 60 min each | 20–90 min total | Matched two-stage access |
| 9 | P8 storage-only O5 | 60 min each | 20–90 min total | Full-bit observation |
| 10 | Six additional seed-response implementations | 60 min each | 20–120 min total | Effective replication decision |
| 11 | Selector extraction fixture | 2 h | 15–60 min | Physical locality measurements |
| 12 | B25 smoke implementation | 2 h | 15–60 min | Primary clock qualification |
| 13 | B20 and B12P5 smoke implementations | 2 h each | 30–120 min total | Qualified clock fallback |
| 14 | Engineering P1 FREE placement | 8 h | 2–8 h | Integrated memory and runtime forecast |
| 15 | Review, recovery allowance and Gate B | Separate review allocation | 4–12 h | Comparative collection authorization |

The duration ranges are preliminary estimates. The primary purpose of W17 is to replace them with measurements.

PILOT7 uses the independent seed-7 image. Pilot results cannot enter the blind research population.

The first BRAM gate must establish the specified P8 configuration with 256 words of 16 bits, one useful synchronous read, no useful write, no unintended third read, actual RAMB technology, exact decoded contents and correct response latency.

The planned implementation seeds are 1, 2 and 3.

W17 must compare normalized placement bindings, routing signatures and final timing reports for P8 BRAM, P8 INIT-P and P128 INIT-P. If all collapse to identical placements, apply S0 §8.2 before proceeding. Never describe identical implementations as independent replications.

### W18 — Primary comparative sweep

**Target:** 19–20 December  
**Memory:** 9 GiB  
**Projected nominal total:** 22.9 implementation hours, plus analysis, sealing and review  
**Proposed wall cap:** 60 minutes per ordinary OOC attempt, to be frozen after the pilot

| Order | Population | Projected attempts | Nominal projected duration | Unblocks |
|---:|---|---:|---:|---|
| 16 | Registration manifest and seal | — | 1–3 h review | Calibration collection |
| 17 | Calibration FREE, P1/8/32/64/128 | 15 | 0.625 h | Surrounding-resource baseline |
| 18 | T2 calibration O5 | 75 | 3.125 h | Shallow geometry calibration |
| 19 | T16 calibration O5 | 75 | 3.125 h | Attention projection calibration |
| 20 | Fit estimator, generate all predictions, sign and timestamp | — | 3–8 h review | Blind collection |
| 21 | Remaining FREE, P2/4/16 | 9 | 0.375 h | Blind controls |
| 22 | T2/T16 withheld widths | 90 | 3.75 h | Width validation |
| 23 | T32 all widths | 120 | 5 h | Depth validation |
| 24 | Separate 50 MHz sensitivity cohort | 165 | 6.875 h | Clock sensitivity |

The primary comparison consists of 384 projected implementation attempts. The 50 MHz sensitivity brings W18 to 549.

The 50 MHz cohort is excluded from primary fitting.

The eligibility and reporting requirements in §8 apply even if many implementations miss their target.

### W19 — Divider × I5 factorial

**Target:** 20–21 December  
**Memory:** 9 GiB  
**Maximum primary EDA allocation:** Approximately 11.3 hours  
**Expected duration:** Unverified until corrected lean synthesis is piloted

| Order | Treatment | Cap | Unblocks |
|---:|---|---:|---|
| 25 | `rom_vcc`, `rom_literal` | 60 min synthesis + 20 min pack each | I5 control |
| 26 | `weightless_seq`, `weightless_combo` | Same | Divider control |
| 27 | `seq_vcc`, `seq_literal` | Same | First matched treatment pair |
| 28 | `combo_vcc`, `combo_literal` | Same | Complete quartet |
| 29 | Repeat both ROM packs with identical synthesis parents | 20 min each | Pack determinism |
| 30 | Reconcile contrasts, treatment identity and censoring | Separate analysis | H7 evidence |

Use one common controlled RTL source base. Preserve the same synthesis policy across every cell.

If the primary factorial remains incomplete, authorize a complete separately identified hierarchy-preserving recovery series where capacity permits.

A missing factorial cell leaves its corresponding contrast unavailable.

### W20 — Independent validation and mechanisms

**Target:** 21–29 December on the box and additional qualified workers  
**Memory:** 9 GiB  
**Nominal projection:** Approximately 219.3 implementation hours  
**Stress projection:** Approximately 647.8 hours

The following preserves S0's complete matrix.

| Order | Population | Slots | Nominal projected time | Proposed cap per attempt | Unblocks |
|---:|---|---:|---:|---:|---|
| 31 | T131 and T164 O5 | 90 | 67.5 h | 3 h | Large-depth blind prediction |
| 32 | E03 matched unaligned | 45 | 1.9 h | 60 min | Address flexibility |
| 33 | E02 storage-only OP/IP | 225 | 9.4 h | 60 min | Consumer separation |
| 34 | E06 additional 100 MHz consumer | 360 | 15 h | 60 min | Precision and schedule comparison |
| 35 | E06 200 MHz consumer and storage-only | 207 | 8.6 h | 60 min | High-frequency sensitivity |
| 36 | E06 pressure reservations | 54 | 27 h | 2 h | Resource scarcity |
| 37 | E09 selector topologies | 9 | 36 h | 10 h | Actual locality intervention |
| 38 | E05b trained alternatives | 336 | 14 h | 60 min | Checkpoint and projection sensitivity |
| 39 | E05c synthetic screens | 152 | 5.1 h | 30 min | Sparsity structure |
| 40 | E05c prescribed routes | 504 | 21 h | 60 min | Synthetic physical sensitivity |
| 41 | E05d geometry and tails | 116 | 3.9 h | 30 min | Boundary correctness |
| 42 | E05d designated routes | 72 | 3 h | 60 min | Physical geometry sensitivity |
| 43 | E19 constant arithmetic | 30 | 1.25 h | 2 h | Strong immutable competitor |
| 44 | E21 dense BRAM | 54 | 2.25 h | 2 h | Encoding efficiency |
| 45 | Boundary replication | Up to 84 | 3.5 h | 60 min | Local robustness |

The nominal averaged duration of 150 seconds for small implementations is a planning assumption. It is especially uncertain for highly parallel constant arithmetic, wide storage scans, large LOGIC implementations and compressed deep memories.

Replace each class forecast with measured pilot data when available.

Do not retune the model on these validation outcomes.

### Integrated synthesis preflight

**Target:** 22 December  
**Memory:** 9 GiB  
**Cap:** 60 minutes per treatment  
**Maximum serial allocation:** Eight hours

After system predictions are sealed, synthesize the following for P1 and the selected parallel width.

1. INIT-P.
2. BRAM.
3. LUTRAM.
4. LOGIC.

Require the exact mapped technology and correct numerical behavior. Preserve every synthesis outcome.

A verified synthesis parent can be reused by its later implementation. Actual execution accounting must avoid double charging.

### W23 — Integrated implementation

**Target:** 23–29 December under accelerated capacity  
**Original conservative allocation:** Up to 518 hours  
**Per-route cap:** 38 hours, consisting of one synthesis hour, seven pack/placement hours and 30 routing hours  
**Memory:** 9 GiB by default, with the separately approved 12 GiB integrated recovery policy where applicable

The expected duration of the corrected integrated route is **unverified**. Reserve the full cap until pilot-based observations justify another forecast.

| Order | Job | Count | Projected maximum | Unblocks |
|---:|---|---:|---:|---|
| 46 | P1 FREE placement | 1 | 8 h | Surrounding-control vector |
| 47 | Selected-width FREE placement | 1 | 8 h | Parallel surrounding vector |
| 48 | P1 INIT-P, seed 1 | 1 | 38 h | Full reference |
| 49 | P1 BRAM, seed 1 | 1 | 38 h | Conventional matched baseline |
| 50 | Selected-width INIT-P, seed 1 | 1 | 38 h | Parallel explicit representation |
| 51 | Selected-width BRAM, seed 1 | 1 | 38 h | Parallel conventional representation |
| 52 | Common clock-ladder decision | Conditional | Up to another 168 h per rung before separate preflight | Matched clock eligibility |
| 53 | P1 LUTRAM, seed 1 | 1 | 38 h | Distributed comparison |
| 54 | P1 LOGIC, seed 1 | 1 | 38 h | Inferred comparison |
| 55 | Selected-width LUTRAM, seed 1 | 1 | 38 h | Parallel distributed comparison |
| 56 | Selected-width LOGIC, seed 1 | 1 | 38 h | Parallel inferred comparison |
| 57 | Distinct E18 selected assignment | Up to 1 | 38 h | Automatic-mapping validation |
| 58 | Selected-width INIT-P and BRAM, seed 2 | 2 | 76 h | Decisive replication |
| 59 | Selected-width INIT-P and BRAM, seed 3 | 2 | 76 h | Decisive replication |
| 60 | Integrated evidence review | — | Separate review | W25 eligibility |

The ordinary queue order is retained for a single machine. On additional machines, matched treatments can be dispatched together after prerequisites have been satisfied.

The accelerated schedule must preserve comparable hosts, versions, resource limits, implementation settings and treatment allocation. Prevent confounding storage family with host type.

### W25 — Final image production

**Target:** 29 December–1 January  
**Projected reservation:** 24–72 hours  
**Memory:** 9 GiB for conversion and ordinary checks  
**Proposed cap:** Four hours per conversion attempt and additional separately timed verification stages, revised after smoke conversion

| Order | Image | Required eligibility |
|---:|---|---|
| 61 | P1 INIT-P | Full qualified parent chain |
| 62 | P1 BRAM | Same clock and comparable implementation treatment |
| 63 | Selected-width INIT-P | Qualified parallel implementation |
| 64 | Selected-width BRAM | Qualified parallel baseline |
| 65 | Distinct model-selected assignment | Exact frozen E18 identity |

For every image:

1. Verify the complete parent chain.
2. Verify implemented coefficients, memory modes and auxiliary tables.
3. Generate configuration frames where applicable.
4. Generate the exact approved bitstream.
5. Hash and archive it.
6. Conduct E23 independent reverse decoding where supported.
7. Generate a signed or independently verified programming manifest.
8. Rehearse the corresponding numerical and protocol checks.

A Vivado-generated board experiment remains attributed to Vivado. A Yosys/openXC7 result cannot inherit that hardware qualification.

## 5.4 Keeping the implementation lane continuously productive

The executor maintains a persistent queue of immutable manifests.

Each queue item records its dependencies, earliest eligible time, resource class, memory cap, wall cap, experiment population and evidence destination.

Maintain three queues.

| Queue | Purpose |
|---|---|
| Ready | Fully approved work with all inputs present |
| Blocked | Work waiting for a scientific gate, upstream artifact or physical approval |
| Recovery | Independently approved recovery cohorts with preserved original attempts |

Operational rules:

- Prepare the next eligible manifest while the current job is running.
- Validate the successor's source and tool identities before releasing the lock.
- Use a detached supervisor that archives the current attempt and starts the next eligible approved job.
- Provide an executor alert when fewer than approximately six projected hours of ready work remain.
- Reforecast every six hours during the critical implementation period.
- Maintain a separate authorized recovery bundle outside the box.
- Dispatch matched families together before progressing to the next seed.
- Avoid sharing mutable output directories across hosts or attempts.

The goal is zero avoidable idle time.

When no scientifically authorized job exists, remain idle and escalate the blocked dependency. Running an unapproved holdout, interfering with the protected route or collecting an invalid comparison would be more damaging than an idle machine.

## 5.5 Handling the current route's outcome

### Case A — Legal completed route with verified clocks

Archive the full result as historical pre-fix implementation evidence.

Report the actual realized resources and final nextpnr-timed values at their documented clock constraints.

Use runtime, memory and routing characteristics to improve W23 forecasts.

The corrected registered full-model series remains required.

### Case B — Legal completed route with a timing miss

Preserve the legal route and final static timing report.

Record:

```text
route_completed = true
route_legal = true
timing_met = false
failure_class = timing_miss
```

Do not call it a tool crash. Do not count it as a timing-qualified board implementation.

### Case C — Legal route with incomplete core-clock qualification

Retain valid placement and route evidence. Mark affected timing fields `unverified`.

The previously documented 29.25 MHz core figure is a **pre-route estimate** against nextpnr's default 12 MHz treatment. It cannot establish successful operation at the intended 25 MHz.

### Case D — Timeout, reset or memory termination

Preserve the last independently validated stage, cap event, elapsed time, peak observations and final available router diagnostics.

Classify the attempt correctly as censored or interrupted.

Do not relaunch the unchanged route repeatedly.

An approved route-only recovery may use the exact validated placement parent, unchanged constraints and routing treatment. Record cumulative time and retain the original interrupted attempt.

### Case E — Illegal route or genuine implementation defect

Record actual overuse, architectural failures, invalid constraints or unsupported primitives.

Investigate the specific mechanism. A changed recipe or RTL opens a new series.

Proceed to the corrected pilot after the protected reservation is formally released.

None of these outcomes permits an automatic model bitstream or physical model-inference claim.

## 5.6 Common integrated clock ladder

Use the common ladder defined by S0.

| Cohort | Processing clock | Required period |
|---|---:|---:|
| B25 | 25 MHz | 40 ns |
| B20 | 20 MHz | 50 ns |
| B12P5 | 12.5 MHz | 80 ns |

Keep the board reference at 100 MHz.

Start at B25. Evaluate the complete decisive quartet.

If a legal, otherwise valid implementation misses the processing clock, activate the next lower common cohort and repeat the decisive quartet with appropriate clock, UART, control, timing and smoke identities.

Do not relax the clock selectively for a losing family.

A missing timing report, tool crash, containment event or broken clock generator requires engineering diagnosis. Those conditions do not demonstrate the need for a lower clock.

If a common qualifying quartet cannot be obtained, report the available matched pairs separately and reassess the full-quality gate.

## 5.7 Capacity escalation and preserved scope policy

The executor must open a capacity review when:

- The updated forecast exceeds the remaining reservation.
- Less than 20% contingency remains for unresolved critical work.
- A necessary hardware gate becomes unreachable.

The first response is additional approved capacity and better scheduling.

The complete research program remains registered. The S0 §13.8 deferral order provides the order in which work can move beyond the FCCM submission window if acceleration fails.

### W19/W20 capacity deferral order

| Rank | Work moved later | Maximum affected slots |
|---:|---|---:|
| 1 | Additional E20 recovery series | Separate budget |
| 2 | Boundary seeds 4–10 | 84 |
| 3 | E19 genuine constant arithmetic | 30 |
| 4 | E21 compressed BRAM | 54 |
| 5 | Clustered E05c routed subset | 216 |
| 6 | E05b P64 sensitivity | 168 |
| 7 | E09 projection-local topology | 3 |
| 8 | Designated E05d geometry routes | 72 |
| 9 | E06 controlled pressure extension | 54 |
| 10 | Unstarted optional W19 factorial implementation | Up to 10 |

The nominal savings from ranks 2–9 are approximately 65 hours before replacement screening costs. This is insufficient to solve the complete capacity problem by itself.

### W23 capacity deferral order

1. Additional optional P1 replications beyond the primary registered plan.
2. Distinct E18 physical candidate.
3. Secondary LOGIC and LUTRAM routes lacking valid synthesis parents, recorded as blocked.
4. Remaining qualified secondary routes in complete matched groups.
5. Seed-3 parallel replication pair.
6. Seed-2 parallel replication pair.

These deferrals do not authorize describing a reduced experimental program as the original full-quality target.

Under the owner's standing directive, the accelerated full-quality submission should move to a later venue if the required evidence cannot be preserved. A reduced FCCM submission is a separate explicit decision under §9.

---

# 6. Board access and measurement plan

## 6.1 Required laboratory reservations

**Request the laboratory access today.**

The strongest arrangement is a board loan covering approximately 20 December through 4 January, together with an authorized instrumented bench reservation.

The second-best arrangement is three supervised visits.

| Session | Target | Latest normal date | Reservation |
|---|---|---|---|
| Physical smoke, W24 | 21 Dec | 22 Dec | 60–90 min |
| Main measurement, W26 | 2 Jan | 3 Jan | 4–6 h minimum planning request |
| Recovery | 3 Jan | 3 Jan evening | 2–4 h or continued loan |

The actual measurement reservation must be determined by measured protocol and inference durations.

The 4–6 hour request is a starting reservation. It is not yet verified to cover five images and the complete S0 workload.

**The latest normal measurement date preserving the full-quality fourteen-day evidence-review window is 3 January.**

A later session, for example 5–7 January, remains useful for the research program and might support a separately approved reduced-review FCCM candidate. It cannot satisfy the original S0 timing policy without an explicit amendment. My recommendation is to retain the review window.

## 6.2 What the owner must communicate to the professor

The laboratory request should be precise.

> We are preparing an FPGA architecture paper comparing immutable ternary weight representations on a complete small transformer. We would like to borrow or use a Nexys Video with the XC7A200T device for an early clock/UART smoke test and a subsequent instrumented inference experiment. We will use volatile SRAM programming only, retain the original flash contents and follow the laboratory's power and connection procedures. The second session requires a calibrated measurement of the external 12 V board input. We can bring a tested host, approved image manifests, numerical golden vectors and automated capture scripts. A short supervised smoke visit in December and an early-January measurement session or board loan would be ideal.

Do not claim that a particular IITB professor possesses a suitable board without confirmation.

The first request should go to the owner’s existing laboratory contact and prospective mentor. Use the earlier publication plan's suggested contacts only as unverified leads.

## 6.3 Board identity and permission checklist

Obtain before final XDC and physical approval:

- Exact Digilent board model.
- PCB revision.
- FPGA device marking and package.
- Approved power supply.
- USB programming and UART interface identity.
- Permission for volatile programming and repeated SRAM reloads.
- Permission for any required power-cycle tests.
- Laboratory connection and measurement requirements.
- Availability of calibrated DC measurement equipment.
- Availability of independent clock observation.
- Permission to retain and publish anonymized captures and photographs, where relevant.

The target is `XC7A200T-1SBG484C`. A different board or revision requires a reviewed constraint manifest and potentially a new experimental cohort.

## 6.4 Gate D1 — Physical smoke

The existing open-flow bring-up bitstream is useful development evidence. Its historical generated-clock interpretation and missing board receipt require renewed qualification before reuse.

The D1 package must include:

- Approved smoke-only top.
- Exact source and XDC digests.
- Correct board and package.
- Separately identified B25, B20 and B12P5 treatments where feasible.
- Verified clock generation and reset behavior.
- Exact bitstream SHA-256.
- Nonzero manifest-bound build ID.
- Pretested host and programmer gate.
- Independent expected signature and echo patterns.
- Unique capture identifier.

The field procedure must demonstrate:

1. Correct detected device.
2. Successful approved volatile programming.
3. Expected `NEXY\n` signature.
4. Correct nonzero build identifier.
5. Visible heartbeat.
6. Several distinct UART echoes.
7. Reset and deterministic rearm.
8. Independent physical clock observation.
9. Retained raw capture and matching receipt.

The approved programming invocation is:

```bash
openFPGALoader -b nexysVideo -m <validated-absolute-bitstream-path>
```

Persistent programming is excluded.

Repair all existing ordinary scripts and documentation that currently select persistent programming before any physical session.

No unrestricted INIT-check bypass is permitted. The smoke exception is limited to the exact approved smoke design.

If early physical smoke is unavailable, the owner may authorize only S0's narrow at-risk contingency consisting of the first P1 INIT-P/BRAM P&R pair after every other Gate C condition passes.

No model bitstream generation or programming is permitted under that contingency. No further bulk integrated routing starts until the physical prerequisite is satisfied.

## 6.5 Gate D2 — Model image readiness

Every prospective model image needs:

- Applicable D1 smoke.
- Approved board identity and permission.
- Correct full-model checkpoint and vocabulary.
- Verified generated coefficient and auxiliary payloads.
- Valid complete synthesis, placement, routing and image parent chain.
- Legal routing.
- Verified required processing and reference clock constraints.
- Successful implemented-design memory and numerical audit.
- Approved bitstream-generation procedure and independent verification receipt.
- Verified programming manifest.
- Rehearsed host protocol and golden comparison.

Perform D2 in two steps.

**D2a** authorizes configuration generation for the qualified implementation.

**D2b** verifies the resulting image and authorizes the exact physical programming package.

This prevents circular dependence between permission to generate an image and verification of the generated image.

## 6.6 Golden workload

Use S0 §11.5 without changing its coverage.

- 32 distinct prompts.
- Prompt lengths 1, 4, 17, 32, 64, 128, 159 and 160.
- Four deterministic prompts per length.
- Generation lengths 1, 8, 16 and 32 where permitted.
- Exact 159+1 and 160+0 boundaries.
- Primary 17+0 regression.
- Long-to-short and short-to-long requests.
- Repeated identical prompts with different generation lengths.
- Distinct requests immediately following generation.
- Invalid lengths, token IDs, checksums and framing.

One complete prescribed corpus pass has **2,606 planned processed positions and 83,392 planned signed-logit comparisons**.

These are coverage targets. The paper reports the actual accepted hardware comparison counts.

All 32 signed Q16.16 words must match at every processed position. Compare complete integer words before generating any aggregate accuracy statistic.

Top-1 agreement alone cannot establish bit-exactness.

## 6.7 Hardware timing and counters

The processing engine must provide:

- Total core cycles.
- Input and embedding cycles.
- Normalization and quantization.
- Projection issue, drain and writeback.
- Attention and KV work.
- Division and square-root activity.
- MLP residual computation.
- Vocabulary head.
- Output service and stalls.
- Prefill and generation cycles.
- Processed-position and generated-character counts.
- Useful coefficient transactions.
- Error and overflow status.
- Coherent request and counter-schema identities.

Use saturating counters of at least 64 bits with explicit overflow status.

Exclusive counter categories must sum exactly to the measured total core-cycle counter.

Report separately:

- Core time to first generated character.
- Host time to first generated character.
- Core prefill time.
- Steady-state decode time.
- Final generated-position processing.
- Total complete-request time.
- Host-observed complete-request time.
- Projection-only throughput.
- End-to-end verified generated characters per second.

The primary benchmark is `once upon a time `, with 17 prompt characters and 32 generated characters.

The protocol must process the final generated character and retain its logit vector. Use actual verified generated-character counts as the throughput denominator.

At 115,200 baud with 8N1 framing, serializing 32 four-byte logits has a projected communication lower bound of approximately 11.11 ms per vector before protocol overhead.

For that reason, implement two modes.

- **VERIFY** returns complete logits and generated IDs.
- **BENCHMARK** executes equivalent numerical computation, returns generated IDs, coherent counters and a validated numerical CRC over the complete logit stream.

Benchmark mode cannot replace complete-logit verification.

## 6.8 Whole-board DC power and energy

The primary energy boundary is the external 12 V input of the complete powered Nexys Video.

### Required equipment

- Laboratory-approved inline DC voltage/current analyzer or instrumented supply.
- Appropriate laboratory-approved connectors and supply arrangements.
- Known calibration status and documented accuracy.
- Timestamped sample export.
- Instrument range and resolution suitable for the observed load.
- Independent clock-observation equipment.
- Host laptop with tested UART, programming and capture tools.
- Approved reference loads for pre/post measurement checks.
- Offline copies of all manifests, images and numerical goldens.

A measurement of USB programming-cable consumption cannot establish whole-board input energy.

Target at least 100 samples per second for sustained windows. A slower meter requires a documented integration-resolution analysis and correspondingly extended measurement windows.

Before the session, freeze the expected measurement resolution and the minimum resolvable energy difference.

A 5% gross energy difference is a proposed practical resolution target. If the combined expanded uncertainty cannot distinguish that difference, report the gross energy and its uncertainty and classify the between-family difference as unresolved.

### Three-block protocol

For each eligible image and each independent programming block:

1. Program the qualified image.
2. Verify build identity and numerical anchor.
3. Warm up with sustained inference for at least 30 seconds.
4. Measure configured idle for at least 30 seconds.
5. Measure at least two complete active windows of at least 60 seconds each.
6. Measure a second idle window of at least 30 seconds.
7. Verify the numerical anchor again.
8. Record thermal, supply, peripheral and instrument conditions.
9. Complete the prescribed numerical and endurance checks.

Use three independently programmed blocks.

Randomize the first block's image order with seed 811. Rotate subsequent orders and reverse matched-pair order where possible.

Maintain common frequency, host pacing, peripheral setup, UART mode and supply conditions.

Use at least 100 additional consecutive validated benchmark requests without reset in every block, followed by complete-logit revalidation of the anchor and boundary cases.

For five images and three blocks, the fixed minimum power windows alone occupy a projected 52.5 minutes. Programming, numerical verification, endurance, setup and recovery are additional.

Before 27 December, calculate the full bench-time requirement from actual simulated cycle counts and host measurements.

\[
T_{\mathrm{lab}} =
T_{\mathrm{setup}}+
\sum_{\mathrm{images,blocks}}
(T_{\mathrm{program}}+T_{\mathrm{corpus}}+
T_{\mathrm{endurance}}+T_{\mathrm{windows}}+
T_{\mathrm{context}}+T_{\mathrm{reload}})
+T_{\mathrm{recovery}}.
\]

Include at least 20% projected recovery margin.

If the resulting requirement exceeds the booking, obtain a longer reservation or loan. Preserve the three-block evidence standard.

### Energy calculation

For synchronized physical samples:

\[
P_i=V_iI_i,
\]

\[
E=\sum_i\frac{P_i+P_{i+1}}2(t_{i+1}-t_i).
\]

For a window containing complete validated requests:

\[
E_{\mathrm{gross/char}}=\frac{E}{G_{\mathrm{verified}}},
\]

\[
E_{\mathrm{incremental/char}}
=\frac{E-P_{\mathrm{idle}}\Delta t}
{G_{\mathrm{verified}}}.
\]

Use the mean bracketing idle estimate for the primary correction.

Preserve negative idle-subtracted values when observed. Investigate them and report their uncertainty.

Report configured idle power, gross active power, gross energy, idle-subtracted energy, complete-request energy, between-block variability and instrument uncertainty.

Any unexplained numerical failure invalidates the corresponding primary performance or energy window.

---

# 7. Independent Vivado cross-check

## 7.1 Host deadline

**Request the host on 13 December. Identify the administrator by 15 December. Qualify the installation by 17 December. Begin eligible research implementation immediately after Gate B.**

The existing box remains dedicated to the open implementation flow.

The owner needs an external machine with:

- An installed, functioning Vivado release.
- Valid entitlement for the installed release.
- Verified `xc7a200tsbg484-1` device support.
- Sufficient RAM and disk.
- Permission to run batch implementations.
- Permission to retain implemented checkpoints and reports.
- An authorized method for transferring private experiment inputs.
- Sufficient availability through 3 January.

A practical procurement target is a machine with at least 32 GiB RAM and substantial free SSD space, with 64 GiB or more preferable for tested concurrent workloads. These are planning recommendations. The actual installation and safe concurrency must be measured.

Record a decision explicitly allowing Vivado as an independent comparison alongside the open-source primary flow, resolving the earlier open-tools-only assumptions in ADR-002 and ADR-019.

## 7.2 Exact E12 matrix

The external implementation must use the same logical coefficients, comparable registered boundaries, widths, observation, latency and workload definitions.

| Population | Native configurations |
|---|---:|
| E01, three images × eight widths × O5 | 120 |
| Shared E01 FREE | 8 |
| E05a, two larger depths × three widths × O5 | 30 |
| E03, three unaligned widths × O5 | 15 |
| Integrated P1 and selected width × O4 | 8 |
| Distinct selected E18 assignment | Up to 1 |
| **Total non-smoke configurations** | **Up to 182** |

Implement the following strategies or prequalified version-compatible equivalents.

1. Default placement and routing.
2. Explore placement and default routing.
3. Explore placement and Explore routing.

These are strategy treatments. They do not constitute independent random implementation seeds.

Add up to three smoke implementations, one for each clock cohort.

Where a legal and equivalent mapped-netlist handoff is supported, implement:

- T16 O4 at P1, P8, P32 and P128, giving 16 cases.
- Integrated INIT-P and BRAM at P1 and selected width, giving four cases.

The projected E12 maximum is:

\[
182\times3+3+20=569.
\]

An unsupported common-netlist handoff remains `unverified` or `not_applicable` as appropriate. Never substitute a different native synthesis run and describe it as the common-netlist comparison.

## 7.3 Strong-plus transfer experiments

Retain E22 and E24.

| Experiment | Population | Projected attempts |
|---|---|---:|
| E22 device transfer | XC7A100T, three images, four widths, O4, default strategy | 48 |
| E24 model transfer | Dimensions 64/128/192, three training seeds, two projection identities, two widths, O4 | 144 |
| **Combined external maximum including E12** | | **761** |

Device-transfer and model-transfer predictions require their own seals before corresponding implementations.

E24 uses independent training exports, separate latent weights and disjoint evaluation manifests. It does not replace the primary hardware checkpoint.

## 7.4 Capacity requirement

If 569 E12 attempts must finish over 14 days, the projected requirement is approximately 41 completions per day.

If all 761 external attempts share that interval, the projected requirement rises to approximately 55 per day.

If only ten effective implementation days remain, the corresponding requirements become approximately 57 and 76 attempts per day.

These rates include mixed workloads and are useful only as initial capacity indicators.

Before bulk collection, measure:

- A small OOC implementation.
- A large-depth implementation after its seal.
- An integrated implementation after Gate C.
- A strategy sensitivity implementation.

Record wall time, peak RAM, disk consumption and safe concurrency.

Forecast by workload class using:

\[
T_{\mathrm{external}}=
\sum_c \frac{n_c\,t_{c,\mathrm{planning}}}{k_c}
+T_{\mathrm{review}}+T_{\mathrm{recovery}}.
\]

Here \(k_c\) is verified safe concurrency. Use measured upper-quartile durations when enough samples exist.

Add host capacity if the forecast does not fit.

## 7.5 Correct flow requirements

The Vivado tooling must:

- Target `xc7a200tsbg484-1`.
- Use exact source lists and explicit generated ROM inclusion.
- Exclude incompatible behavioral fallback memories.
- Use pinned defines, include directories, XDC and parameters.
- Check successful synthesis and implementation independently.
- Open the actual completed implemented checkpoint.
- Verify storage primitive technology and physical occupancy.
- Report clock relationships, critical paths, setup, hold, pulse width, DRC and unconstrained paths.
- Preserve implementation strategies and source identities.
- Retain exact parent hashes for every candidate image.
- Keep model bitstream generation behind D1 and D2.

Vivado post-route static timing is recorded as `measured_eda` with measurement kind `vivado_postroute_sta`.

Cross-tool disagreement is a research result. Diagnose primitive transformations, physical packing, clock constraints and selector topology. Do not average incompatible resource or timing observations into a single result.

## 7.6 Leakage boundary

Before the open-flow prediction seal:

- Use development fixtures and permitted calibration configurations only.
- Keep Vivado calibration observations isolated from open-flow estimator fitting.
- Do not implement withheld widths, depth holdouts, larger-depth validation, tool holdouts or system holdouts.

After the appropriate seals, release only the approved manifests.

A fast external implementation must not compromise blind validation.

## 7.7 No-host fallback

| Date | Decision |
|---|---|
| **15 Dec** | If no named Vivado host exists, escalate to mentor, laboratory computing administrator and authorized alternatives |
| **17 Dec** | If unavailable, obtain an approved hosted instance or additional institutional machine immediately |
| **19 Dec** | If still unavailable, mark full-quality FCCM viability as red and calculate the remaining throughput requirement |
| **22 Dec** | Without a functioning host and credible capacity forecast, the full-quality FCCM target fails its independent-tool readiness gate |
| **4 Jan** | A missing central E12 cross-check prevents calling the submission the complete full-quality program |

An open-flow-only paper could still be scientifically interesting. It must be evaluated as a separately scoped fallback submission.

---

# 8. Scientific gates and acceptance criteria

## 8.1 Accelerated gates

The prior Gates A–E are retained. Physical qualification is divided into D1 and D2.

| New gate | Target date | Original gate | Required outcome |
|---|---|---|---|
| **G0** | 13 Dec | Specification | Accepted S0, ownership, scheduling, resource policy and scientific contract |
| **G1** | 16 Dec | A | Correct experimental implementation and trustworthy collection infrastructure |
| **G2** | 19 Dec | B | Corrected physical pilot and realistic capacity forecast |
| **G3** | 19–20 Dec | B / prediction release | Registered calibration and sealed blind predictions |
| **G4** | 21–22 Dec | D1 | Successful physical smoke and clock qualification |
| **G5** | 22–23 Dec | C | Complete parallel correctness, frozen width, preflights and system predictions |
| **G6** | 28–29 Dec | C / implementation | Qualified matched full-model implementations and candidate image selection |
| **G7** | 1 Jan | D2 | Exact qualified model images and laboratory package |
| **G8** | 3 Jan | Hardware evidence | Complete measurement, numerical and energy evidence |
| **G9** | 4 Jan | E | Scientific evidence freeze and reproduced principal tables |
| **G10** | 7–8 Jan | Publication | Honest abstract and submission category approval |
| **G11** | 11–13 Jan | Final review | Independent reproduction, scientific review and author approval |
| **G12** | 15 Jan | Submission | Verified completed HotCRP submission |

Gate dates are targets. Missing a gate changes the forecast immediately. It does not grant permission to bypass its criteria.

## 8.2 G0 — Research contract

Owner and orchestrator accept S0.2-reconciled after recording the accelerated amendments.

Accept or explicitly resolve:

- Quality-first full FCCM long-paper objective.
- E01–E24 program and E25/E26 extension policy.
- Primary OP schedule and secondary IP schedule.
- Matched storage and latency contracts.
- P1/P8/P16/P32 integrated candidate rule.
- Sequential divider for primary comparisons.
- Common 25 → 20 → 12.5 MHz ladder.
- Resource denominators and the complete physical vector.
- Current reservation protection and future isolated cloud-development rule.
- 9 GiB standard cap and explicit integrated recovery exception.
- Additional external implementation workers.
- Revised parallel scheduling of independently eligible workloads.
- Direct cloud branch PRs into `main` and preservation of the permanent branch.
- External Vivado comparison.
- Independent evidence custodian, archive and timestamp service.
- Registered holdouts and access restrictions.
- Board permission and measurement requirements.
- Later-venue fallback if the full evidence cannot be obtained.

S0's methodological thresholds remain unchanged.

Record the approved acceleration as a revision or numbered execution amendment. Retain the original S0 and review history.

## 8.3 G1 — Before comparative EDA collection

Require:

- Explicit release of protected reservation.
- Independently verified coefficient decoder.
- Correct two-bit trit encoding and illegal-code handling.
- Passing streaming valid/ready tests.
- Exact source and define manifests.
- Actual INIT-P and INIT-S generators.
- Synchronous aligned BRAM and correct LUTRAM implementation.
- Matched unaligned implementation.
- Dynamic FREE control.
- Fully observable storage-only and computation wrappers.
- Receipt schema version 2.
- Correct timing conversion and route classification fixtures.
- Machine-wide lock and cap supervision tests.
- Physical census and attribution fixtures.
- Qualified toolchain and device identities.
- Historical evidence separation.
- Durable off-box archive.
- Frozen planned matrix and partition manifest.

Require the independently verified E04 source-level prerequisites before W17.

## 8.4 G2 — After corrected pilot

Require:

- P8 BRAM with actual RAMB realization and expected ports.
- Correct explicit `LUT6_2` and single-output LUT primitive populations.
- Correctly realized LUTRAM.
- Equal useful bandwidth and matched latency.
- Correct OP streaming and recoverable/fatal error behavior.
- Live FREE producer.
- Individually observable useful outputs.
- Complete physical binding and memory-mode evidence for published coordinates.
- Clock and route classification from real final reports.
- Seed responsiveness decision.
- Successful evidence recovery test.
- Stage-specific runtime and memory forecast.
- Independent Codex and Claude review.

If the revised forecast cannot support complete collection, secure additional resources before presenting the target as green.

## 8.5 G3 — Prediction seal

The comparative families are:

| Identifier | Realization |
|---|---|
| INIT-P | Explicit paired `LUT6_2` |
| INIT-S | Explicit two-plane single-output `LUT6` |
| LOGIC | Inferred combinational implementation |
| LUTRAM | Verified distributed memory |
| BRAM | Verified synchronous block RAM |
| FREE | Live coefficient producer and preserved consumer |

O5 contains the five ordinary storage families.

O4 omits INIT-S.

C6 adds FREE to O5.

### Primary comparison

- T2, T16 and T32.
- P1, P2, P4, P8, P16, P32, P64 and P128.
- Signed eight-bit activation.
- Signed 32-bit accumulation.
- OP schedule.
- One advancing registered storage stage.
- Initiation interval one.
- 100 MHz physical clock requirement.
- Nominal implementation seeds 1, 2 and 3, subject to verified responsiveness.

The unaligned treatment uses two advancing storage stages, common adjacent-word access and an equivalent registered alignment stage.

### Calibration and holdout partitions

| Partition | Workloads |
|---|---|
| Calibration | T2 and T16 at P1, P8, P32, P64 and P128 |
| Blind width | T2 and T16 at P2, P4 and P16 |
| Blind depth | T32 at all eight widths |
| Blind larger depth | T131 and T164 at P1, P32 and P128 |

This gives ten calibration workload groups and twenty principal blind workload groups.

All seeds of a configuration remain within the same partition.

Freeze the matrix, logical identities, geometry, predictor features, selection thresholds, exclusions, ranking, boundary-replication choices and uncertainty method.

Seal the prediction bundle with:

- Canonical SHA-256.
- Source and analysis commits.
- UTC creation time.
- Complete content digest inventory.
- Independent custodian.
- Signed Git tag or detached signature.
- Independently verifiable external timestamp over the digest.
- Independent archive copy.

A local timestamp or mutable branch is insufficient.

The fitting agent may not access withheld implementation outcomes from any host before the seal.

## 8.6 G4 — Physical smoke

Require all D1 conditions from §6.4.

A generated bring-up bitstream with a successful implementation report remains implementation evidence until the corresponding physical capture exists.

## 8.7 G5 — Parallel core and integrated architecture

Require the following simulations:

- All three projection dimensions.
- All 28 primary projections.
- P1, P8, P16 and P32.
- Exact accumulator and dequantized output equality.
- Exact full-model Q16.16 logits and generated IDs.
- Real no-reset consecutive requests.
- Backpressure and malformed-frame recovery.
- Correct context limits.
- Saturating coherent counters.
- Full implementation of O4 backends.
- Mapped checks appropriate to every proposed board family.

The primary schedule broadcasts one activation to adjacent output-column accumulators.

For a projection with \(I\) inputs and \(J\) outputs, OP fetches:

\[
W_{i,gP},W_{i,gP+1},\ldots,W_{i,gP+P-1}.
\]

The implementation must account for macro boundaries and the true 80-macro organization per layer.

The primary integrated comparison preserves sequential quantization and division, attention, RMS normalization, rotary embeddings, KV state, the MLP, vocabulary head and fixed-point behavior.

### Selected-width decision

Use the rule in S0 §6.11.

1. Simulate the complete fixed benchmark at P1, P8, P16 and P32.
2. Exclude widths with correctness defects or demonstrated hard capacity violations.
3. Calculate simulated complete-core cycles.
4. Find the highest projected common-clock throughput among remaining parallel widths.
5. Select the smallest width attaining at least 95% of that best projected throughput.
6. Apply the frozen structural tie-breaker.

Do not use withheld routing outcomes to choose the width.

Freeze the unconditional integrated prediction and optimizer method before any integrated synthesis observations.

Require eight synthesis preflight outcomes, successful actual INIT-P and BRAM realization at both selected widths, physical smoke or its narrow authorized contingency, qualified clocks, exact parent identities and Vivado preflight.

## 8.8 G6 — Integrated implementation

The full-quality implementation target includes:

- Timing-qualified, legal, complete P1 INIT-P and BRAM.
- Timing-qualified, legal, complete selected-width INIT-P and BRAM.
- Common clock cohort.
- Correct deployed numerical semantics.
- Matched physical resource vectors.
- Actual FREE control comparisons.
- Secondary LOGIC and LUTRAM implementation attempts.
- Matched parallel replication.
- Automatic mapper candidate where distinct.
- Independent Vivado comparison.
- Complete accounting of failed, blocked and censored cases.

The primary long-paper target requires actual `nextpnr_timed` full-model evidence, supported by final routed data.

A qualified Vivado implementation can supply a board image while the open-flow result is separately analyzed. Do not imply that the vendor image was generated from an open-flow implementation unless that exact relationship has been demonstrated.

## 8.9 G7 and G8 — Physical evidence

G7 requires all D2a/D2b checks.

G8 requires:

- Exact full signed-logit comparisons.
- Verified generated IDs.
- Successful programming identity and repeated SRAM reloads.
- Complete hardware counters.
- No unexplained numerical, framing or counter discrepancy.
- Complete registered endurance.
- Three independently programmed measurement blocks.
- Calibrated whole-board DC traces.
- Synchronized complete-request boundaries.
- Gross and incremental energy with propagated uncertainty.
- Required matched comparison populations.
- Preserved invalid and failed requests.

A failure to establish a statistically or practically significant energy difference is an acceptable scientific outcome when characterization is valid and uncertainty is reported.

## 8.10 G9 — Scientific evidence freeze

### Physical resource metric

Use the S0 XC7A200T capacities, independently confirmed against the qualified device documentation and database.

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

Here:

- \(L\) is occupied general physical LUT positions.
- \(M\) is memory-mode-required LUT positions.
- \(F\) is occupied FF positions.
- \(B\) is RAMB36 equivalents.
- \(D\) is occupied DSP48E1 sites.
- \(C\) is occupied CARRY4 sites.

The primary cost is:

\[
DF_{\max}(d)=\max_k u_k(d).
\]

Require complete binding and mode coverage for every published physical coordinate. Require at least 95% known origin by packed LUT count for category contrasts.

Count co-located LUT halves as one physical position. Distinguish same-source pairing from unrelated sharing.

Use a producer-corrected surrounding-control vector:

\[
b=r(\mathrm{FREE})-p.
\]

Compare complete and FREE physical vectors at the same implementation stage.

### Predictive model

Use legal structural geometry.

For aligned word depth \(D_w\):

\[
L_{\mathrm{INIT-P}}=P\left\lceil\frac{D_w}{32}\right\rceil,
\]

\[
L_{\mathrm{INIT-S}}=2P\left\lceil\frac{D_w}{64}\right\rceil.
\]

These are projected leaf populations before independent bank padding, primitive transformation and actual physical packing.

Model legal RAMB geometry, parity, ports, rounding, LUTRAM restrictions, selector levels, arithmetic, registers and active control cost.

Fit the prespecified grouped residual estimators and feasibility classifier. Preserve complete workload groups during cross-validation. Keep the actual blind result even if the model performs poorly.

### Scientific thresholds

| Hypothesis | Prespecified success requirement |
|---|---|
| H1, predictive selection | Median finite total regret below 10%, feasible recommendation rate at least 90%, binding accuracy at least 80%, improvement over the designated binding and decision baselines |
| H2, consumer limitation | Matched storage-only qualification, complete-design limitation and independently attributable consumer mechanism, with effective replication |
| H3, selector locality | At least 10% lower primary distance proxy, unchanged closure count or better, no more than 5% extra total device fraction |
| H4, explicit INIT advantage | At least 5% lower median total device fraction at matched useful throughput, qualifying competitor, incremental support and effective matched replication |
| H5, automatic heterogeneous mapping | At least 5% lower physical fraction at equivalent complete-request throughput, or qualified throughput unavailable to evaluated uniform implementations |
| H6, integrated acceleration | At least 1.5× verified core throughput, at least 80% of projected ideal gain captured, at least 1.25× verified host benchmark improvement |
| H7, factorial mechanism | Correct matched contrasts from complete, valid and reconciled treatment cells |

These are targets for establishing strong scientific claims. They are not publication quotas requiring favorable results.

A failed hypothesis remains a finding. A missing experiment does not.

### Statistical reporting

- Report every seed, median and range.
- Distinguish nominal from effective implementation replication.
- Require at least two of three distinct effective implementations for the robust OOC timing frontier.
- Report the three-of-three sensitivity.
- Preserve both attempted and planned denominators.
- Use deterministic bootstrap seed 9001 and 10,000 resamples where appropriate.
- Resample whole workload groups, stories, generated image identities or programming blocks as appropriate.
- Report 95% percentile intervals and the limitations of small replication counts.
- Preserve censored recommendations as unresolved bounds.
- Retain model abstentions and infeasible recommendations in the bounded loss analysis.
- Report potentially winner-changing unresolved configurations.
- Never infer architectural impossibility from a tool, time or memory limit.

## 8.11 Evidence vocabulary

Every numerical claim in the paper, figures, drafts and machine-readable evidence must use the following classification.

| Label | Meaning |
|---|---|
| `measured_software` | Observed model, evaluation or software-analysis result |
| `measured_eda` | Observed valid implementation-stage quantities and runtime |
| `simulated` | RTL, gate-level, numerical or cycle simulation |
| `projected` | Analytical model, estimated capacity, assumed-clock rate or planning forecast |
| `preroute_estimate` | Timing estimate before a completed route |
| `nextpnr_timed` | Verified final static timing from a completed nextpnr route |
| `measured_board` | Actual identified board operation with accepted image and capture |
| `unverified` | Evidence unavailable or insufficient |
| `not_applicable` | Metric has no defined meaning |

Failures, cap terminations, blocked treatments and unattempted configurations are outcome classes. They are not numerical evidence categories.

The receipt must preserve:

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

Derived values inherit their input evidence and explicitly identify their formula.

## 8.12 G10–G12 — Submission

Require:

- Valid abstract registration.
- Complete scientific scope declaration.
- Accurate contribution statements.
- Eight-page compliant body.
- Independently regenerated principal figures.
- Complete references and primary-source audit.
- No unresolved correctness blockers.
- Signed author approval.
- Honest AI-use acknowledgment.
- Anonymity review.
- No concurrent submission.
- Successful HotCRP submission and retained confirmation.

---

# 9. Fallback ladder and dated decisions

## 9.1 Submission tracks

The full scientific program continues regardless of submission track.

### Track A — FCCM long, full-quality target

Submit an eight-page paper with:

- All essential corrected comparative evidence.
- Real INIT-P and INIT-S storage.
- Matched seeded implementation.
- Physical cost model and sealed blind validation.
- Automatic mapper and corresponding physical evaluation.
- Complete qualified integrated implementations.
- Successful independent Vivado cross-check.
- Exact board inference.
- Hardware cycles, throughput and calibrated DC energy.
- Held-out accuracy.
- Reproducible anonymous artifact.

This is the primary target.

### Track B — FCCM long, reduced physical demonstration

Consider only if:

- The architecture and predictive method constitute a strong standalone contribution.
- Corrected comparative experiments are complete and scientifically convincing.
- Full-model routed evidence exists.
- Vivado independently corroborates the central implementation findings.
- Board evidence is limited to smoke, a restricted numerical demonstration or exact execution without adequate energy measurements.
- Both independent reviewers consider the remaining empirical body suitable for a full FCCM paper.

If only physical smoke exists, the paper may describe shell, clock and UART smoke qualification. It cannot claim verified physical transformer inference.

If exact hardware inference exists without valid DC power measurements, report the numerical and timing observations and omit the corresponding energy claims.

This track requires explicit owner approval because it departs from the full-quality evidence objective.

### Track C — FCCM short, method and routed results

Consider a four-page paper only if a concise, independently publishable result exists.

Possible focus:

**Predicting Physical Storage Cost for Immutable Ternary FPGA Datapaths**

Require:

- Real primitive realization.
- Correct matched storage comparisons.
- Meaningful routed measurements.
- A genuine method or architectural insight.
- Appropriate blind validation for any predictive claim.
- Honest scope and limitations.
- Clean artifact and independently reviewed figures.

Do not compress an incomplete eight-page submission into four pages without redesigning the scientific argument.

Before choosing this track, assess the effect of publication on the later long paper. Publication of the short paper establishes prior work that must be cited, and the later submission must contain substantial additional contributions.

### Track D — Skip FCCM and retain the full program

Choose this track if essential scientific evidence, independent tool qualification, architecture, novelty or review quality is incomplete.

Continue toward:

1. FPL 2027 regular long paper, historical mid/late-March submission pattern, **official deadline unverified**.
2. FPT 2027 full paper, historical mid-year pattern, **official deadline unverified**.
3. ACM TRETS, where the expanded algorithm, model, generalization and laboratory evidence can receive greater space.

Perform weekly checks of official future CFPs.

The earlier FPL plan's internal March targets remain useful planning dates if FCCM is skipped and the actual eventual CFP permits them.

## 9.2 Decision calendar

| Date | Decision | Consequence |
|---|---|---|
| **13 Dec** | Approve accelerated full-quality effort | Begin parallel development and request critical resources |
| **17 Dec** | Laboratory and host readiness | Escalate any missing external machines, board or meter |
| **19 Dec** | W17 measured capacity forecast | Continue accelerated Track A only if additional capacity or measured runtimes justify it |
| **22 Dec** | Vivado, smoke and integration readiness | Assign red status to Track A for missing critical prerequisites |
| **23 Dec** | Gate C and physical implementation commitment | Establish whether the matched full-model program can finish in time |
| **29 Dec** | Image readiness forecast | Decide whether Track A remains physically achievable and prepare Track B/C alternatives |
| **3 Jan** | Physical evidence assessment | Select provisional track from actual accepted evidence |
| **4 Jan** | Evidence freeze | **Final full-quality Track A go/no-go** |
| **7 Jan** | Independent review and contribution assessment | **Final choice of Track A, B, C or D before abstract registration** |
| **8 Jan** | Abstract registration | Enter only the approved submission scope |
| **13 Jan** | Final authorization | Withdraw or skip if critical scientific or compliance objections remain |
| **15 Jan** | Submit | Preserve confirmation and exact submitted version |

Do not assume HotCRP permits a category change after abstract registration. Verify the actual interface and conference instructions before relying on that possibility.

## 9.3 Preserving the quality directive

My default policy is:

- Pursue Track A aggressively.
- Use Track B only if the independent empirical contribution is genuinely strong despite the narrower hardware claim.
- Use Track C only if it constitutes an excellent and independently valuable short paper.
- Prefer Track D over a weak submission driven by the deadline.

A scientifically rigorous negative result can remain on Track A. Unfinished principal evidence cannot.

## 9.4 Simultaneous-submission restriction

The same or substantially overlapping paper cannot be under review at FCCM and another venue simultaneously.

If the paper is submitted to FCCM:

- Prepare future research and drafts privately.
- Do not submit the overlapping work to FPL while FCCM review is active.
- Following FCCM rejection on 14 March, consider FPL only if its actual deadlines and policies still allow submission.
- If the owner elects to withdraw before FCCM review, confirm the withdrawal before pursuing another submission.
- If FCCM accepts the work, any later conference or journal paper requires a substantially differentiated contribution and appropriate disclosure.

An FCCM short submission creates the same simultaneous-review concern.

---

# 10. Saurabh Gupta's personal action list

The following actions require the owner's authority, external access or real-world arrangements.

## 10.1 Immediate actions

| Deadline, IST | Owner action | Consequence if missing |
|---|---|---|
| **13 Dec, morning** | Approach the professor, laboratory contact and prospective mentor | Early board reservation becomes less likely |
| **13 Dec, noon** | Request exact board identity, PCB revision and FPGA marking | Final physical constraints cannot be approved |
| **13 Dec, afternoon** | Request external open-flow machines or compute funding | W20 and W23 remain serial |
| **13 Dec, afternoon** | Request qualified Vivado host and named administrator | E12 time window contracts |
| **13 Dec, evening** | Accept S0, accelerated execution amendment and branch isolation policy | Experimental collection cannot be frozen |
| **14 Dec** | Request approved 12 V DC analyzer or instrumented supply and calibration information | Energy measurement design remains undefined |
| **14 Dec** | Propose author list, mentor role and corresponding author | Conflict and contribution review delayed |
| **15 Dec** | Identify evidence custodian, timestamp service and immutable archive | Blind validation cannot be independently sealed |
| **15 Dec** | Provide any original latent QAT, full-precision or training provenance outside the repository | Historical numerical comparisons may remain unavailable |
| **15 Dec** | Confirm permission to redistribute checkpoint and related artifacts | Anonymous artifact may require restricted content |
| **16 Dec** | Decide arXiv policy | Default remains defer |
| **16 Dec** | Confirm board smoke and January measurement reservations | D1 and W26 feasibility becomes uncertain |
| **17 Dec** | Qualify or provide access to implementation hosts | Full-quality deadline becomes high risk |
| **18 Dec** | Confirm volatile-programming permission and any power-cycle restrictions | Physical operation blocked |
| **19 Dec** | Review measured implementation forecast and authorize required capacity | Inadequate capacity may force later venue |
| **20 Dec** | Confirm actual meter, supply, connectors and clock-observation equipment | Instrument rehearsal blocked |

## 10.2 Laboratory and publication actions

| Date | Owner action |
|---|---|
| **21 Dec** | Attend W24 physical smoke |
| **22 Dec** | Resolve D1 misses and confirm measurement loan |
| **23 Dec** | Approve integrated experimental series and spending if required |
| **24 Dec** | Confirm author list, provisional order, responsibilities and mentor involvement |
| **26 Dec** | Establish HotCRP account and access |
| **27 Dec** | Review measured bench-time estimate and extend booking if necessary |
| **28 Dec** | Review instrument uncertainty and reference-load plan |
| **29 Dec** | Confirm institution/lab approval for publication of captures and supplied material |
| **30 Dec** | Prepare complete conflict-of-interest inventory |
| **31 Dec** | Review submission metadata privately |
| **1 Jan** | Sign off laboratory package and physical program manifests |
| **2 Jan** | Conduct complete measurement session |
| **3 Jan** | Conduct recovery session |
| **4 Jan** | Approve evidence scope and provisional submission track |
| **6 Jan** | Confirm all author HotCRP accounts and conflict information |
| **7 Jan** | Authorize exact abstract and submission type |
| **8 Jan** | Register abstract and retain confirmation |
| **11 Jan** | Verify registration before official cutoff |
| **13 Jan** | Approve final manuscript with all authors |
| **15 Jan** | Complete full-paper submission |
| **16–18 Jan** | Verify submission state and resolve genuine access issues |

## 10.3 Authorship and mentorship

The mentor should be approached immediately for scientific guidance, resources and potential collaboration.

Authorship should follow actual intellectual and research contributions. Board access or administrative support alone does not determine authorship.

Maintain an internal contribution record covering:

- Architecture.
- RTL and verification.
- Compiler and model work.
- Experiment design.
- FPGA implementation.
- Physical measurement.
- Statistical analysis.
- Writing and supervision.

Confirm institutional intellectual-property and release requirements before distributing an anonymous artifact.

## 10.4 arXiv

The [FCCM 2027 CFP](https://www.fccm.org/call-for-papers-2027/) permits preliminary arXiv versions while discouraging them.

My recommendation is to defer public posting until the conference decision.

Prepare the account and named manuscript privately in December. Avoid publishing the identifiable repository, preprint or permanent public artifact DOI during blind review without an explicit owner decision and a policy check.

---

# 11. Review, manuscript and anonymous artifact

## 11.1 Independent review schedule

Codex and Claude should review simultaneously, using the same immutable commit, evidence inventory and prompt. Neither reviewer should see the other's findings until both have completed their independent pass.

| Date | Codex responsibility | Claude responsibility |
|---|---|---|
| 13 Dec | S0 acceleration, scope, capacity and source-isolation review | Independent challenge of scientific and schedule assumptions |
| 15 Dec | Streaming, primitive generator and receipt architecture | Adversarial functional cases and unfair-comparison search |
| 16 Dec | Gate A implementation and evidence audit | Gate A counterexamples and stale-result risks |
| 18–19 Dec | Actual mapped pilot, physical census and clocks | Realization, seed responsiveness and comparative fairness |
| 19–20 Dec | Predictor feature set, registration and seals | Holdout leakage, baseline fairness and statistical design |
| 20 Dec | Programmer, clock shell and D1 image identity | Wrong-image, wrong-device and protocol-failure review |
| 22–23 Dec | Parallel fixed-point equivalence and Gate C | Integration weaknesses, consumer boundaries and selection bias |
| 26 Dec | Integrated route, timing and implementation evidence | Cross-tool discrepancies and potential confounders |
| 28–29 Dec | D2 image and configuration-parent audit | Independent capture, numerical and instrument review |
| 2–3 Jan | Physical evidence reconciliation | Independent energy and counter calculation |
| 4–5 Jan | Gate E, claims and evidence integrity | Scientific contribution, missingness and negative-result interpretation |
| 7 Jan | Abstract validity and scope | Reviewer-facing novelty and empirical adequacy |
| 9 Jan | Artifact and technical consistency | Independent anonymous-reader review |
| 12–13 Jan | Final technical and evidence review | Final reviewer-style paper and originality review |
| 14 Jan | Verify final PDF, tables and compliance corrections | Confirm no unresolved major objection |

Classify findings as:

- **P0:** Invalid evidence, incorrect hardware, numerical failure, identity error, leakage or submission-policy violation.
- **P1:** Material threat to scientific validity, reproducibility or claimed novelty.
- **P2:** Presentation, clarity or maintainability issue.

Every finding receives a disposition, owner, verification test and affected evidence scope.

No unresolved P0 is acceptable at submission. A P1 affecting a central claim must be resolved or the claim withdrawn.

## 11.2 Begin the manuscript now

Do not wait for the board.

Create the entire manuscript structure during 13–16 December. Fill results from accepted evidence as they become available.

### Proposed eight-page body

| Section | Page allocation |
|---|---:|
| Abstract, introduction and contributions | 0.80 |
| Background and closest prior work | 0.75 |
| Storage organizations and controlled architecture | 1.10 |
| Physical model and automatic mapper | 1.30 |
| Experimental methodology | 0.90 |
| Comparative sweep and blind prediction | 1.25 |
| Integrated implementations, board performance and energy | 1.40 |
| Limitations, conclusion and disclosure | 0.50 |
| **Total** | **8.00** |

This is a proposed editorial budget. The final IEEE rendering determines compliance.

### Manuscript milestones

| Date | Deliverable |
|---|---|
| 13 Dec | Anonymous manuscript skeleton, section owners, claim registry |
| 15 Dec | Research question, prior work, architectural boundaries |
| 17 Dec | Storage organizations, canonical representation and methods |
| 19 Dec | Physical model equations, hypotheses and decision rules |
| 22 Dec | Frozen validation protocol and integrated architecture |
| 24 Dec | First accepted comparative figures |
| 27 Dec | Preliminary model, architecture and external-flow discussion |
| 31 Dec | Complete non-board manuscript candidate |
| 3 Jan | Hardware results inserted from validated captures |
| 4 Jan | Frozen principal figure and table population |
| 7 Jan | Final abstract and scientific narrative |
| 11 Jan | Complete submission candidate |
| 13 Jan | Reviewed final revision |
| 15 Jan | Submission |

The abstract must describe completed evidence when it is registered.

Any result that remains pending must be absent from the submission's factual claims.

## 11.3 Principal figures

Organize the required S0 evidence into a small number of readable composite figures.

| Figure | Main panels | Evidence |
|---|---|---|
| **1. Architecture and controlled comparison** | OP/IP access, integrated datapath, storage hierarchy, consumer and control boundaries | Design description and simulated contract |
| **2. Physical storage frontier** | Width/depth phase diagram, resource composition, INIT-P versus INIT-S | Measured EDA and nextpnr-timed |
| **3. Blind prediction** | Predicted versus observed resources, binding class, recommendation feasibility and regret | Projected predictions against measured EDA |
| **4. Mechanisms** | Storage-only versus FREE versus consumer, resource pressure, selector locality | Measured EDA, simulated, nextpnr-timed |
| **5. Integrated implementation** | P1/P*>1 resource, clock and cycle breakdown, open versus Vivado | Measured EDA, nextpnr-timed, simulated |
| **6. Physical execution** | Exact numerical coverage, verified throughput, counter decomposition and whole-board energy | Measured board |

Principal tables should cover:

- Matched implementation boundaries.
- Prior-work comparison.
- Primary and held-out model quality.
- Automatic assignment results.
- Full-model candidate implementation outcomes.
- Failed, censored, blocked and unresolved configurations.

Place complete per-seed tables, validation partitions, secondary matrix details, factorial controls and protocol specifications in the artifact.

The main paper must contain enough information to evaluate the central claims without requiring a reviewer to run the artifact.

## 11.4 Numerical quality lane

Preserve the PR #38 primary result.

Complete S0 E15 with:

- Dataset revision `f54c09fd23315a6f9c86f9dc80f725de7d8f9c64`.
- Official validation stories.
- Verified primary vocabulary.
- Raw, normalized and folded story hashes.
- Training-story overlap checks.
- Exact-window duplicate rejection.
- Folded five-gram near-duplicate detection.
- Deterministic seed 701.
- Target 800 independent eligible stories and 101,600 next-character predictions.
- Frozen manifest before evaluation.
- Paired frozen-export, integer and Q16.16 numerical paths.
- Actual latent QAT and full-precision comparisons where available.
- Independent recovery training series where required.
- Story-grouped uncertainty.

Report BPC, next-character accuracy, paired BPC changes, agreement, logit errors, intermediate divergence and projection sparsity.

Use Q16 conversion by division by 65,536 for real-valued logit comparisons. Preserve exact integer-word checks separately.

A reloaded ternary export that is quantized again must be labelled `requantized_export` unless actual latent state identity has been established.

## 11.5 Reproducible anonymous artifact

Extend the existing artifact infrastructure.

Relevant paths include:

- `docs/ARTIFACT.md`
- `scripts/artifact_quick.py`
- `scripts/artifact_full.py`
- `scripts/verify_receipts.py`
- `scripts/archive_manifest.py`
- `toolchain/pins.json`
- `flake.nix`
- `docker/Dockerfile`
- `.github/workflows/artifact.yml`

The artifact should contain:

1. Immutable source identity.
2. Toolchain and device database identities.
3. Permitted checkpoint and image-generation inputs.
4. Experimental registration and prediction seals.
5. Every experiment manifest and planned population.
6. Accepted and failed-stage receipts.
7. Deterministic tables and figures.
8. Numerical golden generation.
9. Physical measurement analysis.
10. Complete quick-path and full-path instructions.
11. Explicit external dependency and availability list.
12. License and redistribution inventory.

Do not commit or distribute prohibited generated data, credentials, private paths, raw personal communications or proprietary vendor files.

Where checkpoint or configuration redistribution is restricted, provide authorized reconstruction instructions, verified digests and an honest availability statement. Determine whether the resulting artifact still supports each proposed claim.

### Independent reproduction

Before final scientific authorization, independently reproduce:

- P8 INIT-P and BRAM.
- P32 INIT-P and INIT-S.
- P32 INIT-P and LUTRAM.
- One unaligned treatment.
- One prediction from every activated validation partition.
- One integrated implementation or an independently verified complete parent chain when rerouting exceeds the reproduction reservation.
- One physical numerical comparison.
- One independent whole-board energy calculation.
- Every principal figure and table.

Record exact deterministic payload hashes and preregistered tolerances for nondeterministic implementation results.

List every reproduction discrepancy and unavailable component.

### Anonymity

Create an exported review bundle without Git history or identifying metadata, or use an approved anonymous repository service such as [anonymous_github](https://github.com/tdurieux/anonymous_github).

Independently inspect:

- Author names and affiliations.
- Acknowledgments and grant identifiers.
- Git user fields and commit URLs.
- Absolute paths and hostnames.
- File metadata, PDF properties and embedded source paths.
- Notebook outputs and raw logs.
- Checkpoint metadata.
- External storage URLs, account names and identifiers.
- Image EXIF metadata.
- Artifact manifests and signatures that expose owner identity.

Keep original signed seals privately. Provide anonymously verifiable digest commitments and appropriate evidence without exposing the custodian's identity in the review bundle.

The formal FCCM artifact evaluation is optional and occurs after acceptance for accepted long papers. Its form deadline is TBD. The research program should still achieve independent reproducibility before manuscript submission.

## 11.6 AI-use disclosure

Maintain a private AI-use ledger from today, recording:

- Tool and provider.
- Verified model identifier where available.
- Date.
- Affected source files or manuscript sections.
- Nature of generated content.
- Human review and verification.

The anonymous manuscript must include an acknowledgment matching the actual use.

A possible draft, subject to factual verification and final author approval:

> Generative AI tools were used to assist with specified portions of the implementation, verification infrastructure, experimental analysis and manuscript preparation. The authors reviewed and validated the generated material, independently checked reported experimental results and take responsibility for the final work.

Identify the actual systems and affected sections with the specificity required by IEEE policy, while preserving double-blind review.

The disclosure is not a substitute for independent technical verification.

## 11.7 Daily orchestration dashboard

Maintain one dashboard with four dimensions.

| Dimension | Daily required fields |
|---|---|
| Correctness | PRs, interface versions, functional coverage, open P0/P1 failures |
| Scientific evidence | Planned, completed, valid, missed timing, censored, blocked, prediction-seal status |
| Implementation and hardware | Host availability, current job, next eligible jobs, remaining hours, clock qualification, lab readiness |
| Publication | Manuscript completeness, evidence-linked claims, page count, reproduction, anonymity, owner decisions |

Daily reviews should occur at approximately 09:00 and 21:00 IST, with automated executor monitoring between reviews.

Report the forecast date for each gate. Every significant change in the forecast must trigger a decision about capacity, correction or venue.

---

# 12. READY-TO-LAUNCH CLOUD-AGENT BRIEFS

Each block below is intended for a separate Cursor cloud assignment.

The launch instructions preserve the private repository, box isolation, mandatory documentation and direct-PR workflow. FPGA assignments explicitly handle the active source freeze.

## 12.1 Independent assignments that can start today

### Brief Q — W00/W03: Execution controls and accelerated S0 amendment

```text
Work in the private repository saurabh4269/taalas-sim, starting from current main, whose planning baseline is 4c14822. The owner has selected FCCM 2027 long paper as the accelerated target. The abstract deadline is 10 January 2027 AoE and the full-paper deadline is 17 January 2027 AoE. Quality takes priority over speed.

Read AGENTS.md, docs/specs/S0-experiment-spec.md, docs/specs/S0-claude-review.md, docs/decisions.md, docs/status.md, docs/box-run-queue.md and plans/publication-plan-2026-12-12.md. Prepare a proposed numbered execution amendment in docs/specs/S0-fccm-execution.md and a control dashboard in docs/fccm-dashboard.md. Update docs/README.md.

Resolve the discrepancy between the permanent branch wording in ADR-026 and the owner's current direct cloud-branch PR workflow. Preserve cursor/ternary-mask-rom-asic-1e3b. Propose an explicit clarification to AGENTS.md that freezes the running box checkout and its complete inputs while allowing isolated cloud development and reviewed remote merges when authorized. Preserve the strict historical rule until the owner/orchestrator formally accepts the clarification.

Specify approval requirements for parallel implementation on independently qualified hosts, one heavy job per host, identical experimental controls, a 9 GiB normal cap and an explicitly authorized integrated-only 12 GiB recovery cohort on an idle locked machine. Preserve the protected existing Nexys reservation. Record a proposed execution schedule permitting eligible W20 workloads to overlap externally with integrated work after all scientific prerequisites and seals pass.

Provide a checklist for S0 Appendix R Q1–Q21, named owners, gate dependencies, dated decisions, evidence custody, calibration and holdout access control, scientific change control and a capacity forecast. Do not mark approvals as granted without the owner's actual decision. Preserve all preregistered thresholds and evidence coverage.

Do not touch the box, launch EDA, inspect the live router, access runs/fpga/full or edit fpga/. This is a documentation and governance assignment. Use projected for future schedules and unverified for unknown facts. Update docs/history.md with a dated entry, docs/lessons-learned.md for new problems and appropriate numbered ADRs. Verify every Markdown path and consistency with S0, then obtain owner/orchestrator approval for policy changes before merging.

Open a PR from your own branch cursor/fccm-control into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief B — W02: Volatile programming and physical capture safety

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§11.1–11.4, reviews/astra-6.3-review-2026-12-12.md P0-6 and docs/box-run-queue.md.

The borrowed target is a Nexys Video XC7A200T-1SBG484C. Only volatile SRAM programming is permitted. Existing ordinary commands selecting flash are unsafe for this assignment.

Own fpga/host/chip_uart_host.py programming functions, fpga/host/nexys_video_smoke.sh, fpga/host/taalas_board.sh, fpga/box_queue/check_nexys_smoke_gate.sh, eval/test_host_uart_mock.py and laboratory programming instructions in docs/box-run-queue.md. Coordinate with the board protocol builder, who will use a separate host protocol module.

Implement a single permission and identity gate for all ordinary programming entry points. The only approved ordinary invocation is openFPGALoader -b nexysVideo -m followed by a validated absolute approved bitstream path. Reject arbitrary programmer options, wrong boards, missing UART, missing programmer, image substitutions, empty capture identifiers, program failures and unapproved smoke bypasses. Verify the file hash immediately before invocation. Distinguish mock, dry-run and actual physical operation.

Require the approved smoke top, clock cohort, nonzero build identity, matching digest and physical capture evidence. Suppress all false positive outcomes when the programmer or hardware is unavailable.

Acceptance requires mocked exact-subprocess-argument assertions and every negative case described above, plus a repository-wide audit of current ordinary programming instructions. Preserve historical evidence without leaving unsafe commands in active instructions.

Do not touch the box, run heavy EDA, perform physical programming, inspect the active route or access runs/fpga/full. Work only in a separate cloud checkout. Begin the audit and non-fpga tests immediately. Edit or merge fpga/ only after explicit authorization for isolated cloud development and merging, or after the protected reservation is formally released. Never synchronize changes into a running box checkout.

Mock evidence remains simulated or labelled mock. Hardware results require measured_board captures. Missing results are unverified. Follow AGENTS.md documentation upkeep, append docs/history.md, record lessons and include a numbered ADR for new decisions.

Open a PR from your own branch cursor/fccm-volatile-programmer into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief C — W04: Correct streaming MAC and matched OP/IP transaction handling

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§2–4 and E04, and reviews/astra-6.3-review-2026-12-12.md P0-3 and P0-4.

Own fpga/rtl/weight_unit_p.sv, fpga/rtl/ternary_mac_p.sv, fpga/sim/weight_unit_tb.sv and fpga/sim/weight_unit_harness.cpp. Coordinate the common generated-wrapper interface with the explicit INIT builder, who exclusively owns fpga/p_storage/emit.py.

The current datapath can combine a registered weight with a different, undelayed activation, and can assert validity incorrectly. Implement the S0 transaction interface with explicit reset, accepted-request ownership, valid/ready propagation, matching activations and metadata, stalls, bubbles, first/last flags, tags, recoverable errors and fatal illegal stored-data behavior.

Implement signed output-parallel computation as the primary schedule. Retain input-parallel reduction as a secondary comparative schedule. Support P=1,2,4,8,16,32,64,128 and activation widths 2,4,8. Use signed 32-bit accumulation and the S0 advancing-stage definitions. Do not advance any owned state while the pipeline is stalled.

First demonstrate the existing defect with consecutive A/B/C requests containing different activation data, addresses and signs. Then pass the corrected test with intermediate backpressure, reset and error recovery. Use independent expected values supplied by a separate oracle. Exercise at least 4,096 consecutive accepted transactions and 10,000 randomized cycles for each verification seed 101,103,107. Verify stable data while stalled, no duplication, complete draining and no stale responses after reset.

Deliver a documented interface and reproducible Verilator regression commands. Acceptance requires zero unexpected numerical, ordering, activation, error or handshake mismatches.

Do not touch the box, execute heavy EDA, inspect the active route or access runs/fpga/full. Work only inside an isolated cloud checkout. Begin interface and regression planning immediately. Edit or merge fpga/ only after explicit authorization for isolated cloud development and merging, or after the protected reservation is formally released.

Label functional results simulated, future rates projected and missing implementation results unverified. Follow AGENTS.md, append docs/history.md, record new lessons and numbered ADRs, and preserve all existing historical regressions.

Open a PR from your own branch cursor/fccm-streaming-mac into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief C2 — W04/W15: Independent numerical and transaction oracle

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§2–4, E04 and §11.5, model/reference.py, fpga/fixed.py and the 12 December joint review.

Build an independent correctness oracle in new files eval/s0_oracle.py, eval/test_s0_oracle.py, eval/s0_scoreboard.py and eval/test_s0_mutations.py. Add a numerical-semantics note in docs/specs/S0-oracle.md.

Decode checkpoint tensors independently of the DUT emitter and construct the canonical logical and OP/IP coefficient streams. Verify encoding 00 zero, 01 positive, 10 negative, 11 illegal, with the lowest lane using the least significant pair. Verify logical, macro and physical layout boundaries independently.

Implement width-limited Q16.16 reference arithmetic, ties-away-from-zero division and shifting, exact intermediate ordering, signed-width behavior, quantization, accumulation, dequantization, zero denominator handling and the overflow audit required by S0. Produce independent expected transactions and full projection results for all three shapes, all 28 primary projections and the selected board workload corpus.

Implement mutation tests that detect undelayed activations, swapped INIT planes, inverted or exchanged address pins, wrong macro or lane selection, missing or duplicated leaves, wrong checkpoint, omitted final accumulation, reversed unaligned bank order, invalid codes, request-stalling diagnostics, stale reset responses and incorrect rounding or width wrapping.

Support the full E04 verification matrix, including basis vectors, extrema, independent randomized vectors, bubbles, streaming, stalls and fatal cancellation. Make this oracle usable by separate RTL and golden-generation builders without importing their implementation logic.

Do not touch the box, execute heavy EDA, inspect the live route, access runs/fpga/full or edit fpga/. Read-only inspection of committed RTL and fixed-point reference files is permitted. Preserve the existing primary checkpoint. Label numerical reference calculations measured_software or simulated according to their actual origin, and never label these as physical results.

Run independent unit and mutation tests. Follow AGENTS.md, append dated history, record new lessons and numbered decisions and identify any discrepancy with the current fixed-point implementation before proposing a numerical-contract change.

Open a PR from your own branch cursor/fccm-independent-oracle into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief D — W05: Genuine explicit INIT organizations and common generator

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§2–5 and E01/E04, fpga/gen_model.py, and reviews/astra-6.3-review-2026-12-12.md P0-1 and P0-2.

Own fpga/p_storage/emit.py, fpga/rtl/lut6_trit_cell.sv and new files fpga/p_storage/layout.py, fpga/p_storage/explicit_init.py and eval/test_explicit_init.py. Own the common emitter API for all storage builders. Publish the API early so streaming, memory and observation builders can work independently.

Replace the historical replicated behavioral narrow-reader implementation with actual word-packed explicit LUT6_2 leaves for INIT-P, two single-output LUT6 planes for INIT-S and a distinct logic_inferred family. For aligned word depth D, implement P*ceil(D/32) paired leaves or 2P*ceil(D/64) single-output leaves per independently padded bank. For INIT-P, drive the low five address pins correctly, maintain the designated kept VCC I5 treatment, map bit zero to O5 and bit one to O6 and use balanced selectors only when needed.

Generate canonical OP and IP layouts, independently identified bank and logical image digests and exact source/define manifests. Support primary widths P=1,2,4,8,16,32,64,128, the extended storage-only widths and the common matched unaligned interface. Never silently substitute inferred logic for explicit primitives. Do not replicate a complete weight image per output lane.

Deliver precise primitive simulation semantics, exhaustive legal-address regressions through 32,768 coefficients, larger-image randomized tests, expected leaf-count and connectivity checks, source hierarchy checks and mutations for wrong pins, ties, output order, missing leaves and wrong banks. Use the independent oracle for expected payloads. Prepare deferred synthesized-primitive and physical-realization assertions for box execution.

Do not touch the box, perform heavy synthesis, inspect the active route or access runs/fpga/full. Use an isolated cloud checkout. Begin contract and test design immediately. Edit or merge fpga/ only after explicit authorization for isolated cloud development and merging, or after formal protected-route release. Do not commit generated ROMs.

Label simulations simulated, predicted leaf populations projected, successful verified implementation inventories measured_eda and unexecuted physical claims unverified. Follow AGENTS.md documentation upkeep, append history, record new lessons and numbered ADRs.

Open a PR from your own branch cursor/fccm-explicit-init into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief E — W06: Synchronous BRAM, true LUTRAM and matched unaligned access

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§3, 5.5–5.6, E01, E03 and E04, and the 12 December joint review's BRAM analysis.

Own fpga/rtl/weight_storage_mem_p.sv, new fpga/p_storage/memory.py, fpga/rtl/weight_storage_unaligned.sv, fpga/sim/weight_storage_tb.sv, fpga/sim/weight_storage_harness.cpp and eval/test_weight_storage_p.py. Coordinate the emitter interface with the builder owning fpga/p_storage/emit.py.

Implement primary aligned BRAM as packed words with one useful synchronous registered read, equivalent to trit_pack <= mem[word_addr]. Remove dummy feedback writes, unintended read ports and the variable shifter preceding the RAM output register. Implement legal width/depth banking, data and parity placement and independently decoded initialization.

Implement a separate actual distributed-memory arm with verified RAM32M, RAM64M or other legal supported primitives. Preserve logical immutability. Isolate any required inference preservation and never substitute ordinary combinational logic under the LUTRAM label.

Implement the secondary arbitrary-base unaligned treatment using registered adjacent-word reads, even/odd striping where necessary, registered alignment metadata and a second alignment stage. Support identical legal address semantics, complete response data, II=1 and specified stall/error behavior for every participating family.

Prepare P8 PILOT7 synthesis checks for an actual 256-word by 16-bit block memory, a verified RAMB primitive, one useful read, no useful writes, correct image and correct latency. Prepare the subsequent P32/P64/P128 structural checks. Preserve a separately identified explicit primitive fallback if inference fails.

Acceptance requires exhaustive T16 unaligned bases, every offset and bank order, final legal and first illegal addresses, all ordinary widths, stalls and reset handling, independent data comparison and negative tests for hidden third reads and incorrect wraparound.

Do not touch the box, run heavy EDA, inspect the active route or access runs/fpga/full. Work only in an isolated cloud checkout. Begin interface and test planning immediately. Edit or merge fpga/ only after explicit authorization for isolated cloud development and merging, or after formal protected-route release.

Label functional tests simulated. Actual technology realization is unverified until successful implementation receipts exist. Follow AGENTS.md, append docs/history.md and record lessons and numbered ADRs.

Open a PR from your own branch cursor/fccm-matched-memory into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief H2 — W04/W08: Live FREE and observable experiment wrappers

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md and docs/specs/S0-experiment-spec.md §§5.7–5.9, E02, E06 and §9.9.

Own new files fpga/rtl/s0_free_producer.sv, fpga/rtl/s0_observer.sv, fpga/rtl/s0_pressure.sv, fpga/p_storage/observation.py and eval/test_s0_observation.py. Coordinate with fpga/p_storage/emit.py's designated owner without taking ownership of that file.

Implement a storage-free dynamic trit producer that retains the complete registered response, computation, sign decoding, accumulation, valid/ready and observation boundaries. The producer must sustain full useful bandwidth, support independently controlled legal coefficients, exercise all lanes and both signs, and advance only on accepted requests. Preserve a separately identifiable producer hierarchy.

Implement a runtime-configurable shared FREE envelope sufficient for the assigned T164 workload segments. Verify every reuse identity. Implement observable storage-only and computation wrappers with stream, snapshot and deterministic scan modes. All 2P weight bits and all P signed 32-bit OP results must be recoverable. IP results and metadata must also be recoverable. Do not reduce observation to parity or a truncated probe.

Implement active and observable background resource-pressure generators for RB, RM and RBM following S0 E06. Preserve target resource modes and expose their actual realized occupancy for subsequent implementation audit.

Deliver simulated tests for stream continuity, snapshot correctness, every captured bit, stall stability, scan recovery, producer independence, reset and active filler behavior. Prepare deferred post-synthesis connectivity and origin checks. Document same-stage FREE subtraction and producer correction.

Do not touch the box, run heavy EDA, inspect the live route or access runs/fpga/full. Work in a separate cloud checkout. Begin test and interface design now. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release. Do not commit generated ROMs.

Use simulated for functional checks, projected for intended occupancy and unverified for actual physical realization until implementation. Follow AGENTS.md and append dated history, relevant lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-live-controls into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief F — W07: Experiment runner, timing and receipt correction

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§7–10 and §13, docs/box-run-queue.md and the 12 December joint review's receipt and timing findings.

Own fpga/box_queue/run_storage_width.sh, fpga/p_storage/write_receipt.py, fpga/box_queue/route_log.py, fpga/parse_xilinx_stat.py, eval/receipts.py, eval/test_receipts.py and new matrix generation code in eval/s0_matrix.py. Coordinate with the supervisor builder and the physical-census builder.

Implement versioned taalas-experiment-v2 configuration and attempt receipts, explicit series/experiment/seed/attempt identities and complete stage accounting. Correct target MHz conversion to 1000.0/clock_period_ns and generate XDC and invocation from a single validated manifest. Set explicit implementation seeds, placement, routing and --timing-allow-fail where applicable.

Parse final router2 completion, overuse and architecture failure counters, matching routed output, final per-clock timing and independent stage exits. Distinguish route_completed, route_legal, timing_met, realization validity and failure class. Count distributed-memory and SRL primitives appropriately. Never classify a zero exit as timing closure without supporting evidence.

Implement staged-route preparation from exact validated placement parents, preserving constraints and refusing any resynthesis or duplicate pin-constraint application. Coordinate the production runner changes with the image-identity owner.

Generate the full S0 planned matrix and immutable partition vocabulary. Add historical migration tooling for archived timing misses when the retained evidence proves the classification. Preserve original raw outcomes, historical namespace and unavailable evidence. Four historical P>=8 BRAM mapping failures stay outside valid storage results.

Acceptance requires fixtures for successful routes, legal timing misses, placement-only estimates, incomplete timing, illegal routes, stale attempts, malformed outputs, missing prerequisites, wrong seeds, wrong parent identities and cap terminations.

Do not touch the box, run heavy EDA, inspect the active route or access runs/fpga/full. Use isolated cloud development. Begin eval/ work immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Keep measured_eda, simulated, projected, preroute_estimate, nextpnr_timed, measured_board and unverified distinct. Follow AGENTS.md and append history, lessons, numbered decisions and relevant flow documentation.

Open a PR from your own branch cursor/fccm-runner-receipts into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief P1 — W07/W27: Queue containment and external evidence preservation

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§10 and 13, docs/box-run-queue.md, docs/box-toolchain-restore.md and reviews/astra-6.3-review-2026-12-12.md P0-10.

Own fpga/box_queue/s0_supervisor.sh, fpga/box_queue/run_memcap.sh, fpga/box_queue/guard.sh and new supervisor code and fixtures under fpga/box_queue/supervisor/ and eval/test_s0_supervisor.py. Coordinate receipt fields with the runner builder.

Implement one machine-wide exclusive heavy-job lock across worktrees and entry points, immutable attempt directories, canonical path validation, input prerequisites, preinstalled limits and dedicated supervised process groups. Monitor aggregate process-tree RSS plus swap. Use cgroup containment where available and qualified. Keep the evidence writer outside the terminated group. Prevent descendants from escaping or surviving a timeout or cap termination. Record independent stage timing and resource data.

Use the normal 9 GiB cap of 9,437,184 KiB. Permit a distinct 12 GiB integrated recovery policy only through an explicitly authorized manifest and host checks. Do not enable it implicitly. Preserve a separately documented address-space backstop if used.

Implement ready, blocked and recovery manifests, safe successor validation, resumable queue accounting, immutable external archive inventories and verified recovery bundles. Provide a mock executor with harmless subprocesses only. Do not contact an external archive or deploy an actual daemon.

Acceptance requires tests for overlapping launch refusal, timeout, simulated cap kill, orphaned child, interrupted writer, stale success receipt, invalid paths, absent dependencies, archive checksum mismatch and release of the exclusive lock only after all descendants are gone.

Do not touch the box, launch EDA, inspect the protected route, modify its logs or access runs/fpga/full. Work in an independent cloud checkout. Begin isolated supervisor design and non-fpga tests immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Label synthetic supervisor tests as tests. Keep experimental outcomes unverified until actually executed. Treat cap kills as censored outcomes. Follow AGENTS.md, append dates to history, record lessons, decisions and updated runner instructions.

Open a PR from your own branch cursor/fccm-supervisor into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief H — W08: Physical BEL census, attribution and normalized resource cost

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md E07 and §9, and docs/specs/pack-factorial.md R-B3 through R-B7.

Own fpga/box_queue/bel.py, fpga/box_queue/parse_bel.py, fpga/box_queue/attribute.py, fpga/box_queue/hier_buckets.py and new tests eval/test_pack_bel_attribution.py and eval/test_s0_physical.py.

Implement an independently reconciled physical census for placed and routed Xilinx designs. Handle split SLICE_LUTX cells, A/B/C/D LUT positions, co-located LUT halves, arithmetic LUTs, distributed RAM modes, SRLs, FFs, CARRY4, DSP48E1 and RAMB18/36. Count paired halves once per occupied physical LUT position and distinguish same-source pairing from unrelated sharing. Preserve unresolved source attribution explicitly.

Implement the six-coordinate device vector with XC7A200T denominators 134,600 general LUT positions, 46,200 memory-mode-capable positions, 269,200 FF positions, 365 RAMB36 equivalents, 740 DSPs and 33,650 carry sites, subject to independent device confirmation. Report DF_max, all tied binding coordinates and producer-corrected incremental cost using identical physical stages.

Implement selector-cone extraction of physical BEL coordinates, source-to-sink Manhattan-distance proxies, bounding boxes, fanout and available path/wire evidence. Do not infer routed wire length from placement distance.

Require complete valid binding and mode coverage for every published coordinate, all coordinates for DF_max, at least 95% known origin for category contrasts, complete claimed pairing coverage and rejection of mixed-stage or stale-parent comparisons.

Deliver deterministic synthetic fixtures for paired, separated, mixed, empty, partial, contradictory, RAM, SRL, alias and wrong-seed cases. Test numeric zero versus null. Provide deferred validation on independently supplied accepted implementation samples.

Do not touch the box, execute heavy EDA, inspect the active route or access runs/fpga/full. Begin non-fpga tests immediately in an isolated cloud checkout. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Use measured_eda only for verified observed physical quantities, projected for analytical geometry and unverified for absent observations. Follow AGENTS.md and append history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-physical-census into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief G — W09: Controlled divider × I5 factorial

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md E20 and §§13.4–13.7, docs/specs/pack-factorial.md and the 12 December joint review's factorial findings.

Own fpga/box_queue/analyze_pack_factorial.py, fpga/box_queue/run_pack_matrix.sh, fpga/box_queue/pack_receipt.py, eval/test_pack_factorial_analysis.py and controlled experiment-specific RTL under fpga/box_queue/rtl/. Coordinate with the integrated engine owner before any shared arithmetic-interface changes. Do not replace the production chip_core.sv with a historical file.

Implement a controlled sequential-versus-combinational divider and kept-VCC-versus-literal-high I5 experiment on a single current four-layer chip_top_fpga_io source base. Use the historical 12ff2f3 implementation only as an arithmetic reference. Verify exact quantization, dequantization, softmax, square-root divisions, signed rounding and zero behavior. Isolate the intended factors.

Implement one lean synthesis recipe that stops before default map_luts, protects all intended technology primitives and uses plain abc -lut 6 on positively verified eligible generic logic. Audit the selected population before ABC. Validate real SBG484 package constraints, control images and normalized connectivity.

Prepare the eight treatments rom_vcc, rom_literal, weightless_seq, weightless_combo, seq_vcc, seq_literal, combo_vcc and combo_literal, plus two exact-parent ROM pack determinism checks. Use seed 1, a 60-minute synthesis cap and 20-minute packing cap per ordinary cell, with no physical execution in this assignment.

Implement the exact S0 E20 divider, I5 and interaction contrasts, simple effects and CL-SV direction. Require every necessary treatment, preserve valid numeric zeros, reject stale inputs and suppress unidentified effects. Keep the historical analysis explicitly incomplete with zero valid full-chip treatment cells.

Acceptance requires controlled source diffs, independent functional equivalence tests, contrast-sign tests, missing-cell tests, treatment collapse checks, recipe consistency and deferred command manifests.

Do not touch the box, run heavy EDA, inspect the active route or access runs/fpga/full. Begin analysis tests immediately in an isolated cloud checkout. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Label future work projected, functional tests simulated, valid completed synthesis or pack counts measured_eda and unavailable causal effects unverified. Follow AGENTS.md, append history, lessons, numbered ADRs and applicable flow instructions.

Open a PR from your own branch cursor/fccm-pack-factorial into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief K — W10: Checkpoint, implemented-image and bitstream identity

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§2, 10, 11, E23 and the 12 December joint review's P0-5 and P0-7 findings.

Own fpga/init_decode.py, fpga/bitstream_init_gate.sh, scripts/decode_init.py, fpga/stage_receipt.py identity functions, fpga/box_queue/run_nexys_video.sh parent-chain checks and new verification code under fpga/image_audit/. Coordinate with the separate numerical-golden builder, experiment runner and Vivado builder.

Require the frozen primary model SHA-256 ead5edb40f4f704d510655f600e2a80d580ff67998b0cdf757a75bb3a911f900 and primary controller weight-image SHA-256 964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b where that exact controller representation is intended. Maintain separate canonical logical, physical-image, source-file and delivered-byte digests for alternative layouts.

Build mandatory parent bindings from checkpoint, vocabulary and auxiliary tables through generated files, ordered sources, toolchain, constraints, synthesis, placement, routing, FASM, frames, bitstream and physical capture. Reject missing, inconsistent or stale parents. A route-only stage must never resynthesize.

Verify reachable coefficient leaves, every address pin, I5 tie, output plane and lane identity. Follow split and duplicated descendants and physical LUT input permutations. Verify BRAM and LUTRAM modes, addresses, initialization, parity and banking. Verify mapped LOGIC equivalence. Implement pinned-fixture FASM feature decoding and an independent reverse bitstream or frame check where supported. Specify an equivalent implemented-checkpoint verification contract for Vivado.

Deliver negative tests for changed INIT, address permutation, swapped planes, missing macro, different checkpoint, stale placement, modified route parent, substituted bitstream, missing auxiliary data and absent capture identifier. Unsupported verification must fail closed for the affected assurance claim. Distinguish mandatory implemented-design identity from the stronger E23 delivered-bitstream round trip.

Do not touch the box, execute heavy EDA, inspect the active route, access runs/fpga/full or program hardware. Begin independent script and fixture design immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release. Do not commit actual generated ROMs or bitstreams.

Use measured_software for verified digest analysis, measured_eda for implementation evidence and measured_board only for accepted physical captures. Follow AGENTS.md and append history, lessons, decisions and applicable flow documentation.

Open a PR from your own branch cursor/fccm-image-identity into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief K2 — W10/W26: Full golden corpus and immutable-checkpoint CI

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§2.6–2.8 and 11.5–11.7, docs/model-evaluation.md and the primary checkpoint manifests.

Own fpga/gen_test_vectors.py, model/golden_bind.py, model/test_regression_golden.py, new eval/test_s0_goldens.py and a separate .github/workflows/frozen-checkpoint.yml. Coordinate with the independent oracle, image-identity and board-protocol builders.

Create the deterministic 32-prompt corpus specified by S0 §11.5 with four distinct prompts at every required length, exact generation counts, verified vocabulary encoding and explicit collision resolution. Generate signed Q16.16 goldens, expected IDs, numerical CRC values and complete request metadata. Include the additional 17+0 regression, repeated prompts with changed generation length, long-to-short requests, generation followed by a new prompt and exact context boundaries.

Verify the expected planned totals of 2,606 processed positions and 83,392 signed-logit comparisons for the prescribed corpus. Bind each output independently to its own actual model, vocabulary and applicable physical-image identity. Preserve regression_golden.json as software-only for the regression checkpoint. Never reuse the primary ROM digest as a regression image identity.

Add a CI job that tests the immutable committed primary checkpoint and vocabulary without running training that overwrites them. Keep training-smoke evidence separate. Validate expected payload hashes before and after the scientific test. Coordinate any generated golden distribution with artifact size and redistribution restrictions.

Acceptance requires independent exact numerical agreement, reproducible manifest hashes, detection of changed checkpoint, vocabulary, image and prompt substitutions, and a verified complete corpus count. Provide tests using small deterministic fixtures plus a documented full validation command.

Do not touch the box, run heavy EDA, inspect the live route, access runs/fpga/full or program hardware. Begin model/ and eval/ work immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release. Do not commit generated ROM files.

Use measured_software or simulated for the applicable golden and regression evidence. A golden vector does not establish measured_board operation. Follow AGENTS.md and append history, new lessons and numbered ADRs.

Open a PR from your own branch cursor/fccm-golden-corpus into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief L1 — W12: Clock, reset and physical smoke shell

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§11.1–11.4, fpga/constraints/nexys_video.xdc, docs/box-run-queue.md and the 12 December clock and reset review.

Own fpga/rtl/board_clk_div.sv, fpga/rtl/nexys_bringup_board.sv, fpga/rtl/nexys_bringup_top.sv, board clock/reset integration in fpga/rtl/chip_top_nexys_video.sv and board clock constraints in fpga/constraints/. Coordinate the external ports with the separate protocol and integrated-core builders.

Design the separately identifiable clock/reset/UART shell for a Nexys Video XC7A200T-1SBG484C. Preserve a 100 MHz reference and support common B25, B20 and B12P5 processing cohorts with independently verified clock identities. Evaluate the S0 proposed MMCM and global-buffer configuration against the pinned toolchain and device contract. Use alternative supported arrangements only through documented equivalent qualification.

Implement reset synchronization per active clock domain, application reset until clock lock is stable, deterministic lock-loss recovery and explicit CDC boundaries. Preserve correct pin and IO standards for the verified board revision, leaving actual board identity unverified until supplied.

Build a smoke-only design with NEXY newline signature, nonzero image-bound build identity, heartbeat, deterministic UART echo, reset tests and an approved independent clock-observation interface. Provide exact source lists and treatment manifests. Verify UART divisor identity per clock cohort and define accepted clock-report fields.

Acceptance requires simulated reset and lock-loss recovery, nominal and boundary clock behavior, each smoke protocol state and independent static constraint tests. Prepare deferred smoke implementation and timing-report validation instructions. Do not claim that an ignored generated clock is qualified.

Do not touch the box, execute heavy EDA, inspect the active route, access runs/fpga/full or program the board. Begin specification and test design immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release. Do not automatically change the deployed box checkout.

Label simulation simulated, intended clocks projected and all actual implementation and board outcomes unverified until qualified. Follow AGENTS.md and append history, lessons, numbered decisions and board documentation.

Open a PR from your own branch cursor/fccm-clock-smoke into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief L2 — W12: UART protocol, host validation and coherent performance counters

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§11.5–11.9 and reviews/astra-6.3-review-2026-12-12.md.

Own fpga/rtl/uart_axis.sv, fpga/rtl/uart_axis_rearm.sv, new fpga/rtl/taalas_protocol_v2.sv, fpga/rtl/taalas_counters.sv, fpga/host/protocol_v2.py and protocol-specific tests. Coordinate with the volatile-programmer owner for chip_uart_host.py entry points, the clock-shell owner for chip_top_nexys_video.sv and the parallel-core owner for chip_core.sv instrumentation ports.

Implement S0 UART version 2 VERIFY, BENCHMARK and STATUS. Use the complete specified packet fields, little-endian identities, CRC-32/ISO-HDLC and validated payload schemas. Validate complete requests before execution, synchronize UART RX, verify start/stop behavior, enforce a 20 ms inter-byte timeout and recover deterministically from malformed or truncated packets.

Support legal 159+1 and 160+0 requests. Reject zero inference prompts, 160+1, 161+0, 255+255, invalid IDs, unknown modes, bad CRC, bad stop bits and busy overlapping requests. Consume AXI input only on valid && ready and hold outputs stable under stalls. Ensure deterministic consecutive no-reset behavior.

Implement coherent saturating 64-bit counters and overflow status for every S0 exclusive category and overlapping metric. Produce the exact FSM-state ownership contract. Require the exclusive cycle sum to equal total_core_cycles. VERIFY returns every signed logit and generated ID. BENCHMARK performs identical computation and returns the validated complete-logit CRC, generated IDs and counters. Do not allow silent success with unverified output.

Acceptance requires randomized stalls, malformed and truncated packets, long-to-short and short-to-long consecutive requests, repeated generation, saturation, counter-sum and payload-integrity tests. Prepare a reproducible off-board host rehearsal.

Do not touch the box, run heavy EDA, inspect the live route, access runs/fpga/full or program physical hardware. Begin protocol design and independent tests immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Label protocol and RTL tests simulated. Reserve measured_board for actual verified captures. Follow AGENTS.md, append history, lessons and numbered decisions and document the host/counter contract.

Open a PR from your own branch cursor/fccm-board-protocol into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief M — W13: Independent Vivado implementation flow

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md E12, E22, E24, §§10–11, and the 12 December joint implementation review.

Own fpga/vivado/nexys_video.tcl, fpga/vivado/nexys_bringup.tcl, fpga/vivado/p_storage_ooc.tcl and new manifest-generation, report-validation and static-test files under fpga/vivado/ and eval/test_s0_vivado.py.

Replace broad RTL globs and wrong-package assumptions with manifest-driven exact source closure. The primary part is xc7a200tsbg484-1. Explicitly include all generated memory files, headers, defines, parameters and XDC. Exclude simulation fallback ROMs. Support INIT-P, INIT-S, LOGIC, actual LUTRAM, BRAM, FREE, aligned and unaligned OOC treatments, integrated P1/P* and qualified smoke images.

Implement release-aware batch scripts for synthesis, placement, routing, implemented-checkpoint opening, physical census, primitive verification, clock relationships, setup and hold timing, pulse width, DRC, unconstrained paths, runtime, memory and stage receipts. Check actual run success independently from report-file existence. Integrate exact parent hashes and keep model bitstream generation behind D1/D2 gates.

Generate the complete E12 matrix of up to 182 non-smoke native configurations across three implementation strategies, up to three smoke cases and twenty legal common-mapped-netlist cases. Prepare E22 XC7A100T and E24 transfer manifests separately. Do not expose or execute withheld configurations before the corresponding seals.

Provide a host qualification recipe for build, entitlement, target availability, storage, RAM, thread count and safe concurrency. Include explicit commands for development-only fixtures, the first permitted calibration implementation and timing report collection.

Acceptance requires static Tcl and fileset tests, checks preventing accidental FBG676 targets and behavioral memory substitutions, missing-run and wrong-checkpoint fixtures and deterministic workload inventory counts. No vendor implementation result can be claimed from these scripts alone.

Do not touch the box, install or run Vivado there, execute heavy EDA on the cloud development VM, inspect the live route or access runs/fpga/full. Begin manifest and test design immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Use projected for scheduling and design quantities, unverified for unexecuted implementations, and measured_eda with measurement_kind=vivado_postroute_sta only for independently verified completed vendor timing. Follow AGENTS.md and append history, lessons, numbered decisions and host documentation.

Open a PR from your own branch cursor/fccm-vivado-flow into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief N — W15: Integrated output-parallel transformer projection engine

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md and docs/specs/S0-experiment-spec.md §§2–5, E04 and E09–E11. Inspect fpga/rtl/chip_core.sv, fpga/fixed.py and the 12 December joint review.

Own integrated projection scheduling and all changes to fpga/rtl/chip_core.sv. Implement new modules fpga/rtl/proj_op_engine.sv, fpga/rtl/proj_layer_store.sv and associated dedicated simulation files. Coordinate storage ports with the C/D/E builders and clock, reset, protocol and instrumentation ports with the L builders. Publish the interface early.

Implement a registered output-parallel engine that broadcasts activation x_i to P signed accumulators consuming adjacent output-column coefficients. Support P1, P8, P16 and P32 for full integration, with scalable legal width handling including coefficient access across macro-column boundaries. Implement all 28 real projections across shapes 128x128, 128x256 and 256x128. Use correct group ownership, accumulation reset, final-read draining, writeback and bit-exact dequantization.

Preserve the four-layer model, full checkpoint, vocabulary head, RMSNorm, rotary embeddings, attention, KV state, gated MLP, sequential divider, integer widths and greedy tie-breaking. Retain the historical serial engine as a separate regression reference. Implement interchangeable INIT-P, BRAM, LUTRAM and LOGIC backends with common layer-local storage and response latency. Implement a matched FREE control interface.

Expose coherent phase counters and correct valid/ready input handling, with counters owned by the separate board builder. Maintain an independent physical hierarchy for the board shell and a production core identity distinct from E20 factorial experiments.

Acceptance requires independent numerical equality for every output of all 28 projections, all basis vectors, extrema and random tests, followed by full Q16.16 complete-model regression for P1/P8/P16/P32 and representative consecutive no-reset generation. Produce the complete S0 cycle-category breakdown for the 17+32 benchmark, including parallelizable issue work, sequential work, drains, division and stalls. Prepare the fixed width-selection calculation but do not use held-out routing outcomes to choose P.

Do not touch the box, run heavy EDA, inspect the protected route, access runs/fpga/full, change Ankhdjet RTL or commit generated ROMs. Begin interface and test architecture immediately. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Label cycle and functional results simulated, assumed-clock throughput projected and physical outcomes unverified. Follow AGENTS.md, append history, lessons and numbered decisions and supply integration documentation.

Open a PR from your own branch cursor/fccm-parallel-core into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief N2 — W15/W20: Selector locality and genuine immutable arithmetic

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md and docs/specs/S0-experiment-spec.md E09, E19 and §§4–5. Coordinate with the integrated engine owner and physical-census owner.

Own new files fpga/rtl/s0_selector_global.sv, fpga/rtl/s0_selector_layer.sv, fpga/rtl/s0_selector_projection.sv, fpga/p_storage/constant_graph.py and eval/test_s0_selectors.py. Do not take ownership of chip_core.sv or fpga/p_storage/emit.py.

Implement three separately identifiable selector architectures for the primary full image at P32, OP, A8 and INIT-P. Use a global network over 320 registered pages, four groups of 80 pages followed by layer selection, and 28 groups of 8 or 16 pages followed by valid projection and layer selection. Preserve the same two-stage storage/selection latency. Use true layer division by 80, not a cosmetic reconstruction of an unchanged flat index.

Preserve identifiable selector edges, page identities and stage boundaries for later physical attribution. Prepare structural checks proving the implemented topologies differ and classify collapsed treatments explicitly.

Implement the E19 genuine constant-coefficient arithmetic competitor for C2048 and T16. Generate actual coefficient-dependent arithmetic wiring, eliminate zero contributions and retain the matched load, compute, output capture and drain contract. Compare against O4 addressed OP at full output width through a common interface. Count loading and draining explicitly.

Acceptance requires independent functional tests across every legal page, selector transitions and projection boundary, unit-basis arithmetic tests, extrema, randomized signed vectors and preservation of the required transaction contract. Include deferred mapped structural assertions and workload manifests.

Do not touch the box, execute heavy EDA, inspect the active route, access runs/fpga/full or commit generated ROMs. Begin mathematical and fixture design now. Edit or merge fpga/ only after explicit isolated-cloud authorization or formal protected-route release.

Use simulated for functional evidence and projected for intended architecture costs. Leave placement, locality, actual logic utilization and timing unverified until implemented. Follow AGENTS.md and append history, lessons and numbered ADRs.

Open a PR from your own branch cursor/fccm-locality-arithmetic into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief O — W16: Predictive physical-resource model

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md H1–H5, E08, §§7–9, docs/storage-cost-model.md, eval/storage_model.py and the 12 December joint review.

Own eval/storage_model.py, eval/test_storage_model.py, new eval/s0_predict.py, eval/s0_validation.py, eval/test_s0_validation.py and docs/storage-cost-model.md. Coordinate with the physical-census builder through a versioned input contract.

Implement legal word-depth geometry for paired explicit INIT-P and two-plane INIT-S, real memory width/depth allocation, RAMB18/36 modes, data and parity, LUTRAM restrictions, selectors, banking, replication, capture logic, arithmetic and surrounding resources. Eliminate arbitrary wiring charges and unsupported technology multipliers.

Predict all six physical resource coordinates, DF_max, incremental resource fraction, binding class, timing feasibility and qualified storage-family choice at the S0 useful-rate and budget ladder. Preserve raw structural predictions independently from fitted predictions.

Implement prespecified standardized ridge residual estimators and grouped cross-validation, regularized logistic feasibility classification and the conservative fallback when class diversity is inadequate. Fit only T2/T16 P1,8,32,64,128 calibration groups. Hold out complete widths, depths, larger depths, image families, schedules, tools and systems. Keep shared FREE observations unique and enforce the source partition.

Implement all prespecified heuristic baselines, synthesis-assisted and oracle comparisons as separate references, total and incremental regret, infeasible recommendations, abstentions, bounded decision loss, censored loss intervals and complete-group uncertainty. Implement the H1 acceptance thresholds exactly. Include canonical prediction bundle generation suitable for independent signing and timestamping.

Acceptance requires analytical geometry tests, deterministic synthetic fitting fixtures, grouped leakage tests, zero-cost and missingness handling, truthful negative-model reporting, no hidden fitting on test observations and no assumed crossover direction. Use only artificial fixtures during development. Do not inspect any reserved holdout implementation result.

Do not touch the box, inspect the active route, access runs/fpga/full, edit fpga/ or launch heavy EDA. All analytical outputs are projected until compared with accepted implementation evidence. Preserve measured_eda, nextpnr_timed and other evidence labels on imported observations.

Follow AGENTS.md and append history, lessons and numbered decisions. Document all equations, parameter choices and validation denominators.

Open a PR from your own branch cursor/fccm-physical-model into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief J2 — W11: Complete registered held-out evaluation and recover true numerical paths

```text
Work in saurabh4269/taalas-sim on current main at or after PR #38. Read AGENTS.md, docs/model-evaluation.md, docs/specs/S0-experiment-spec.md E15 and E24, model/dataset_tinystories.py, model/val_windows.py, model/metrics.py, model/export_infer.py, model/export_diagnostic.py and results/model_accuracy.json.

Preserve PR #38's measured-software official-validation results. The primary checkpoint currently has approximately 1.486 integer BPC and a lowest paired-window exported/integer top-1 agreement of approximately 98.9%. Keep those observations separately identified. Complete the additional prospective S0 E15 evaluation in new files model/s0_evaluation.py, model/s0_story_manifest.py, model/test_s0_evaluation.py and results/model_accuracy_s0.json, with supporting documentation in docs/model-evaluation.md.

Pin TinyStories revision f54c09fd23315a6f9c86f9dc80f725de7d8f9c64. Record story split/row identities, raw, normalized and folded hashes, training-prefix overlap, complete-window duplicates and folded five-gram Jaccard near-duplicate checks. Use deterministic seed 701 and one non-crossing 128-character window per eligible story, targeting 800 stories and 101,600 predictions. Implement the deterministic non-overlapping fallback if required. Freeze and independently timestamp the eligible manifest before computing its metrics.

Evaluate identical inputs through frozen export, integer projection reference and complete Q16.16 twin. Establish whether actual latent QAT and full-precision checkpoints exist. Label a re-quantized frozen export as requantized_export. Preserve unresolved historical comparisons as unavailable. Implement S0 recovery training as a distinct checkpoint series where required, saving actual latent, export and training state independently.

Report BPC, next-character accuracy, paired differences, top-1 agreement, real-valued logit errors using Q16 scaling, integer-word comparisons, context and intermediate stage divergence, projection sparsity and story-grouped bootstrap uncertainty. Include hooks for actual RoPE and attention computations. Prepare the E24 independent dimension/seed training configurations without replacing the primary hardware image.

Acceptance requires reproducible frozen manifests, disjointness tests, deterministic selection, at least 100,000 eligible predictions for the registered claim, numerical-path identity tests and reproducible analysis. Coordinate the timestamp with the evidence custodian before fresh evaluation.

Do not touch the box, execute EDA, edit fpga/, access runs/fpga/full or inspect the live route. Do not overwrite the primary checkpoint or report new hardware results. Use measured_software for completed evaluation, simulated where applicable and unverified for unavailable historical paths. Follow AGENTS.md, append history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-quality-evaluation into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief I2 — W14: Reviewer-grade prior-work and novelty matrix

```text
Work in saurabh4269/taalas-sim on current main at or after PR #36. Read AGENTS.md, docs/bib-audit.md, paper/refs.bib, paper/related_work_notes.md, paper/citation_audit_fccm.md, docs/specs/S0-experiment-spec.md E16 and the 12 December joint review.

Own paper/refs.bib, docs/bib-audit.md and new docs/prior-work-matrix.md and paper/sections/fccm_related_work.tex. Coordinate the LaTeX include interface with the separate manuscript owner. Do not independently rewrite paper/main.tex.

Verify every cited primary source, title, author order, publication year, venue, identifier and quantitative statement. Preserve and recheck the six repaired citations for TreeLUT, Differentiable Weightless Neural Networks, LUT-LLM, LEAF, LL-ViT and BitLogic.

Build a primary-source comparison matrix covering immutable ternary arithmetic, Tridgell, classical distributed arithmetic and KCM, Table-Lookup MAC, hybrid memory assignment and packing, FINN and FINN-R, hls4ml, LUTNet, LogicNets, PolyLUT, NullaNet, NeuraLUT, Geens and TENET, TeLLMe, TerEffic, PENSA, gateGPT, ZyboGPT, Ankhdjet, DCiROM, BitROM, TOM, FixyNN, Taalas HC1 and relevant current open implementation infrastructure.

Record the stored quantity, table index, coefficient versus product/partial-sum behavior, mutability, precision, compute boundary, scheduling, folding, model, context, batch, communication, physical architecture and evidence type. Identify the most threatening precedents to predictive storage selection and heterogeneous immutable-weight mapping. Search for additional directly competing papers and recent preprints. Retain source URLs and version dates.

Deliver a concise anonymous related-work section, a claim-to-source inventory, a reviewer objection list and specific supported novelty sentences. Avoid unsupported first claims, cross-workload performance rankings and vendor-reported figures presented as reproduced measurements.

Acceptance requires a clean bibliography compile, traceable primary references, explicit unavailable information and a defensible differentiation from the closest work. Schedule a January refresh.

Do not touch the box, edit fpga/, inspect the active route, access runs/fpga/full or execute EDA. Label previous authors' reported results separately from project evidence. Follow AGENTS.md, append dated history and record lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-prior-work into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief A2 — W01/W27: Anonymous eight-page manuscript and claim registry

```text
Work in saurabh4269/taalas-sim on current main at or after PR #38. Read AGENTS.md, plans/publication-plan-2026-12-12.md, docs/specs/S0-experiment-spec.md §§1 and 12, reviews/astra-6.3-review-2026-12-12.md, docs/model-evaluation.md, docs/status.md and paper/main.tex.

Own paper/main.tex, paper/Makefile, paper/evidence.sty, paper/sections/fccm_intro.tex, paper/sections/fccm_architecture.tex, paper/sections/fccm_method.tex, paper/sections/fccm_evaluation.tex, paper/sections/fccm_limitations.tex and new paper/claims.json. Coordinate related work and generated figures through separate include files owned by their respective builders.

Create a complete IEEE US-Letter 10pt anonymous long-paper structure with an eight-page body budget excluding references. Working title: Where Should Immutable Ternary Weights Live? Predicting Storage, Routing and Compute Trade-offs on FPGAs. Organize the argument around a reusable decision method, physical resource constraints and complete-model validation.

Write the research question, architecture, controlled comparison, hypothesis definitions, statistical design, model equations and methodological limitations now. Leave explicit development placeholders for unavailable results. Do not write fictitious findings. Use measured_software for the PR #38 held-out values and preserve their exact scope. Maintain the withdrawal of the historical dist-beats-lut claim and absence of verified board inference.

Create a structured claim registry containing each claim's identifier, evidence category, source path, metric path, stage, derivation, eligibility, uncertainty, supporting figure and current verification state. Make final submission builds reject placeholders, unsupported claims and unapproved numerical sources.

Implement a robust anonymous build removing author, lab and institutional identity, grants, private machine paths and PDF metadata. Add an anonymous acknowledgment location for truthful IEEE AI-use disclosure, and a private checklist for the final authors. Preserve an independent named build for later use.

Acceptance requires successful make -C paper anon, make paper-figs and make lint-paper or documented specific build limitations, a usable section skeleton and no unsupported empirical, efficiency, timing or novelty claim. Verify the official FCCM 2027 CFP before final formatting.

Do not edit fpga/, touch the box, inspect the live route, access runs/fpga/full or execute EDA. Follow AGENTS.md and append history, lessons and numbered decisions. Never commit a named manuscript to the anonymous artifact.

Open a PR from your own branch cursor/fccm-manuscript into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief P2 — W27: Anonymous artifact, evidence lint and reproducibility pipeline

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/ARTIFACT.md, docs/specs/S0-experiment-spec.md E17 and §§10–12, scripts/artifact_quick.py, scripts/artifact_full.py, scripts/verify_receipts.py, scripts/archive_manifest.py, toolchain/pins.json, flake.nix and .github/workflows/artifact.yml.

Own scripts/artifact_quick.py, scripts/artifact_full.py, scripts/verify_receipts.py, scripts/archive_manifest.py, scripts/receipt_lib.py, eval/lint_paper_numbers.py, docs/ARTIFACT.md and new artifact validation tests. Coordinate the v2 receipt interface with the runner builder and paper/claims.json with the manuscript owner.

Build a deterministic artifact pipeline that verifies checkpoint, image, source, toolchain and stage identities, registered matrix, partition boundaries, prediction seal digests, accepted physical evidence and board-claim eligibility. Reject stale, incomplete or mixed-parent evidence. Preserve historical, calibration, validation and exploratory populations separately.

Provide a clean-machine quick path for encoding, independent streaming, representative projection checks, receipt verification and principal table/figure reproduction. Provide full-path instructions for selected aligned/unaligned implementations, each validation partition, an integrated implementation or verified chain, numerical board comparison and independent energy calculation.

Build an anonymous export with no Git history, owner identity, identifying absolute paths, hostnames, credentials, raw private transcripts, identifying signatures, personal metadata, generated ROMs, restricted checkpoints or proprietary binaries. Produce a redistribution and availability inventory. Keep original complete evidence private and preserve cryptographic links to any sanitized derivatives.

Acceptance requires deterministic fixture regeneration, negative tests for corrupted digests, incomplete routes, false board claims, missing parents and wrong partition reuse, and a standalone anonymity scan. Include a report separating reproduced, discrepant and unavailable items. No upload to a public service is authorized in this assignment.

Do not edit fpga/, access live box files, touch the box, inspect the protected route, access runs/fpga/full or run heavy EDA. Preserve measured_software, measured_eda, simulated, projected, preroute_estimate, nextpnr_timed, measured_board and unverified classes. Follow AGENTS.md, append history and record new lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-anonymous-artifact into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief R — W26: Laboratory protocol, power analysis and uncertainty

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md E13/E14 and §11, docs/model-evaluation.md and the board measurement sections of plans/publication-plan-2026-12-12.md.

Own new files eval/board_capture.py, eval/board_energy.py, eval/test_board_energy.py, docs/board-protocol.md, docs/board-instrument-checklist.md and machine-readable laboratory manifest templates under docs/specs/board/. Coordinate expected input schemas with the golden corpus, board protocol and image-identity builders.

Implement offline capture validation and whole-board external 12 V DC energy analysis. Require an approved instrument description with calibration, voltage/current ranges, accuracy, resolution, sampling, averaging, timestamps, synchronization, supply boundary, environment and reference-load checks. Implement pre-lab expanded-uncertainty and minimum-resolvable-effect analysis.

Implement trapezoidal integration of timestamped voltage times current over complete verified request windows. Report gross energy, bracketing-idle-corrected energy, energy per actual verified generated character, configured idle power, active power, drift, between-block variation and propagated uncertainty. Preserve negative idle-subtracted values. Reject invalid alignment, missing samples, unverified requests, unapproved image hashes, missing capture identifiers and inconsistent counters.

Generate randomized block order using seed 811 and the required three independently programmed blocks per image, with warm-up, idle, active windows, revalidation, 100 consecutive requests, context sensitivity and complete-logit checks. Create a laboratory-duration estimator accepting simulated cycle counts and observed host overhead. Include 20% recovery margin.

Write an actionable bench checklist and recovery checklist covering physical identity, authorization, approved volatile programming, capture retention and instrument readiness. Do not provide or authorize improvisation of physical power connections.

Acceptance requires synthetic traces with known integrals, uneven timestamps, gaps, uncertainty-bound cases, incorrect denominators, zero-generation requests, image substitution and corrupted capture tests. Synthetic fixtures must never be mistaken for real measurements.

Do not touch the box, edit fpga/, inspect the live route, access runs/fpga/full, operate hardware or contact the laboratory. All schedules and synthetic values are projected or fixtures. Real energy requires validated measured_board inputs. Follow AGENTS.md and append dated history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-board-analysis into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief S — W00/W17–W25: Deterministic capacity planner and queue dashboard

```text
Work in saurabh4269/taalas-sim on current main. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§7, 8, 10 and 13, docs/box-run-queue.md, docs/status.md and plans/publication-plan-2026-12-12.md.

Own new files eval/queue_forecast.py, eval/test_queue_forecast.py, eval/queue_dashboard.py and docs/fccm-capacity.md. Coordinate input manifests with the runner and supervisor builders. This assignment builds offline planning software and must not dispatch jobs.

Implement a deterministic dependency-aware forecast for W17, W18 calibration and sealing, W18 validation, W19, W20, integrated preflight, W23, W25 and W26. Support a single serial box and separately authorized independent worker hosts. Enforce one heavy job per machine in the model, explicit memory and wall caps, complete matched pairs, immutable input reuse and the D1/D2, prediction and hardware gate dependencies.

Reconcile the S0 projected 2,976 open-flow work units and external E12 maximum of 569, with E22/E24 tracked separately. Preserve different units for synthesis screens, packing, placements, routes, conversions and reviews. Use class-specific nominal and stress forecasts, then replace estimates with independently supplied observed durations, measured peak RSS and censored data bounds. Do not treat a censored attempt as a completed runtime.

Provide sensitivity calculations for zero to six additional open-flow workers, host delay, one or two clock fallbacks and Vivado concurrency. Calculate gate slack against 29 December image handoff, 4 January 2027 evidence freeze and 15 January submission. Raise capacity review when forecast exceeds a reservation or contingency falls below 20%.

Acceptance requires deterministic fixture schedules, no overlapping jobs per worker, exact blocked-gate behavior, exclusion of unapproved holdouts, correct accounting for reused synthesis and complete reporting of failed/censored/not-attempted configurations. Produce a machine-readable dashboard and clear documentation.

Do not edit fpga/, contact the box, inspect the protected route, access runs/fpga/full or execute EDA. Use synthetic fixtures and committed historical evidence only. Label forecasts projected and missing runtimes unverified. Follow AGENTS.md, append dated history and record new lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-capacity-planner into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

---

## 12.2 Assignments activated by named triggers

### Brief T — Trigger: C, D, E, H2 and independent oracle interfaces available

#### W04–W06: Combined OOC integration and adversarial regression

```text
Work in saurabh4269/taalas-sim on current main. Start when the corrected streaming, explicit INIT, synchronous memory, dynamic FREE, observation and independent oracle interfaces are available. Read AGENTS.md and docs/specs/S0-experiment-spec.md §§2–5, E01–E06 and §13.5.

Own new integration tests eval/test_s0_ooc_integration.py, eval/test_s0_streaming_matrix.py, scripts/verify_s0_ooc.py and a generated-source manifest verification fixture. Coordinate changes to shared RTL exclusively with its designated owner.

Construct the complete common OOC verification harness for INIT-P, INIT-S, LOGIC, LUTRAM, BRAM and FREE. Exercise aligned and matched unaligned access, OP and IP computation, P=1,2,4,8,16,32,64,128 and activation widths 2,4,8. Simulate precisely the selected source paths, defines, includes and parameters intended for synthesis.

Implement complete S0 E04 coverage. Exhaust every legal address through 32,768 coefficients, exercise at least 10,000 legal larger-image requests per verification seed, 4,096 consecutive accepted transactions, 10,000 randomized cycles at each of seeds 101,103,107, both extreme signs, alternating extrema, resets, stalls, invalid-valid recovery and fatal stored-code handling. Verify every useful response bit through the observation interface.

Use the independent oracle and implement mutation tests for identity, layout, scheduling, activation alignment and backpressure. Produce a machine-readable coverage matrix, build identity and zero-mismatch acceptance summary. Prepare deferred mapped simulation checks for O5 at P1/P8/P32/P128 and the required secondary treatments.

Do not touch the box, run heavy EDA, inspect the active route or access runs/fpga/full. Work only in an isolated cloud checkout. Edit or merge fpga/ only after explicit authorization for isolated cloud work or formal protected-route release. Never modify a running box checkout.

Label functional results simulated. Keep mapping and routing unverified until implemented. Follow AGENTS.md, append dated history, lessons and numbered decisions. Block Gate A if any required exact-source or mutation regression fails.

Open a PR from your own branch cursor/fccm-ooc-integration into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief U — Trigger: Corrected synchronous BRAM and common layout API accepted

#### W06/W20: Dense ternary memory implementation

```text
Work in saurabh4269/taalas-sim on current main. Start after the corrected synchronous BRAM and common layout API are accepted. Read AGENTS.md and docs/specs/S0-experiment-spec.md §§5.6 and 5.11 and E21.

Own new files fpga/p_storage/dense_ternary.py, fpga/rtl/dense_ternary_decoder.sv and eval/test_s0_dense_ternary.py. Coordinate with the ordinary BRAM builder and explicit generator owner.

Implement exact five-trits-per-byte base-3 packing for each independent coefficient transaction. Encode complete groups as values 0–242 and reject unused values 243–255. Encode residual groups with ceil(log2(3^r)) useful bits and reject illegal residual codes. Preserve canonical two-bit logical identities.

Implement synchronous memory followed by a deterministic registered decoder. Add the equivalent extra response register to the ordinary two-bit BRAM comparator. Both treatments must use Lr=2, II=1 and common arithmetic and observation. Count padding, width/depth allocation, actual RAMB geometry, decoder cost, registers and error detection.

Prepare E21 T16/T32/T131 comparisons at P8/P32/P128 with the two representations and seeds 1,2,3, giving 54 projected implementation slots.

Acceptance requires exhaustive legal and illegal byte/residual decoding, exact payload inversion, boundaries, stars of different signs, stalls, resets, matched registered response and independent numerical agreement. Prepare deferred mapped-memory and decoded-function checks. Distinguish raw capacity bounds from mapped allocation.

Do not touch the box, execute heavy EDA, inspect the live route, access runs/fpga/full or commit generated ROMs. Work exclusively in an isolated cloud checkout and edit or merge fpga/ only after explicit source-isolation authorization or formal protected-route release.

Use simulated for functional verification, projected for raw geometry and unverified for implementation outcomes. Follow AGENTS.md, append dated history and record lessons and numbered ADRs.

Open a PR from your own branch cursor/fccm-dense-bram into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief V — Trigger: Layout API and matrix schema frozen

#### W18/W20: Complete workload, geometry and sensitivity registry

```text
Work in saurabh4269/taalas-sim on current main. Start when the canonical layout API and experiment matrix schema are frozen. Read AGENTS.md and docs/specs/S0-experiment-spec.md E01–E06, E09 and §§7–8.

Own new files eval/s0_workloads.py, eval/s0_geometry.py, eval/test_s0_workloads.py and machine-readable configuration specifications under docs/specs/workloads/. Coordinate the final matrix through the runner builder. Do not generate research implementation results.

Construct the exact PILOT7, M0, T2, T16, T32, T131, T164, FULL, SPARSE and REG logical identities. Verify all selected tensor ranges and projection segment boundaries independently of the storage emitter. Implement the seven paired trained-image identities b1_q, b2_k, b3_v, b1_o, b2_gate, b3_up and b0_down.

Implement the synthetic sparsity matrix at zero fractions 0,0.33,0.66,0.90,1, patterns independent, row, column and 4x8 block clustering, image seeds 11,23,47 and the precise S0 planned routing subset. Implement deterministic deduplication, geometry seed 59, power-of-two boundaries, tail cases and all S0 E05d screens. Preserve shared control identities and independent seed dimensions.

Generate the planned E05b/E05c/E05d inventories, E06 consumer and pressure manifests, E09 topologies and deterministic boundary replication eligibility. Verify which controls can be reused and ensure no duplicate observation enters fitting. Assign the single S0 partition enum correctly.

Acceptance requires exact configuration counts or a documented deterministic deduplication explanation, canonical SHA-256 identities, legal segment ownership, no accumulator crossing, stable ordering and negative tests for overlap, stale parents, changed layouts and mixed partitions.

Do not touch the box, edit fpga/, inspect the protected route, access runs/fpga/full or execute EDA. Do not access withheld implementation outcomes. Label registration counts projected and verified input inventory measured_software. Follow AGENTS.md and append history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-workload-registry into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief W — Trigger: W17 accepted and W18 calibration complete

#### W16/W18: Blind prediction production and sealing

```text
Work in saurabh4269/taalas-sim on current main. Begin after independent acceptance of W17 and release of the signed W18 calibration dataset. Read AGENTS.md and docs/specs/S0-experiment-spec.md H1/H4, E08, §§7.4–7.7 and §8.9.

Own the prospective prediction-production command under scripts/seal_s0_predictions.py, validation tests and a non-identifying release inventory in docs/specs/prediction-seal.md. Use the frozen eval/storage_model.py and eval/s0_predict.py implementation. Do not change estimator features or thresholds after seeing calibration outcomes unless a reviewed pre-holdout amendment is recorded.

Receive only the authorized 100 MHz calibration population T2 and T16 P1/P8/P32/P64/P128 and permitted shared FREE controls. Validate complete workload groups, distinct implementation labels, successful realization and censoring. Exclude the secondary 50 MHz cohort from fitting.

Fit the prespecified grouped estimators and produce complete resource vectors, binding predictions, timing and feasibility, rankings, selected families, exclusions, uncertainty and baseline predictions for the 20 principal blind workload groups and all registered transfer and mechanism populations where their inputs are available. Select two boundary-replication workloads based only on calibration information and the S0 deterministic rule.

Create a canonical manifest with full content digest inventory, source commits, analysis commit and UTC time. Deliver it privately to the independent authorized custodian for signed-tag or detached-signature creation, external timestamp over the digest, independent archival copy and verification. Do not personally fabricate approval or a timestamp. Do not initiate external release of private inputs.

Acceptance requires deterministic reproduction of coefficients and predictions, rejection of every holdout-data leak, complete prediction inventory and independent seal verification before any corresponding blind implementation starts.

Do not touch the box, edit fpga/, inspect the protected route, access runs/fpga/full or obtain withheld implementation results from any host, dashboard or other agent. Label all predictions projected and imported calibration observations with their actual evidence classes. Follow AGENTS.md, append history and record lessons and decisions without disclosing sealed withheld data.

Open a PR from your own branch cursor/fccm-prediction-seal into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief X — Trigger: E08 estimator contract and integrated projection interface frozen

#### W22: Automatic heterogeneous storage mapper

```text
Work in saurabh4269/taalas-sim on current main. Start algorithm development once the E08 structural estimator and integrated projection interfaces are frozen. Perform actual candidate selection only after the authorized E08 seal and the S0 integrated width decision. Read AGENTS.md and docs/specs/S0-experiment-spec.md H5, E18, §§5.12, 7–9 and 13.6.

Own eval/storage_mapper.py, eval/test_storage_mapper.py, fpga/p_storage/assignment.py and docs/storage-mapper.md. Coordinate the backend integration with the owner of chip_core.sv and the common emitter owner.

Construct a deterministic constrained storage-assignment optimizer for all 28 primary projections, using INIT-P, LOGIC, LUTRAM and BRAM at common selected width P*, signed A8, common response latency, common sequential divider and the preserved layer-local interface. Every projection must receive exactly one family.

Use exact enumeration within each seven-projection layer, or a deterministic equivalent integer optimization method, followed by a globally constrained frontier search. Account for permitted shared banks, actual physical geometry rounding, fragmentation, selector cost, response equalization, common background resources and request setup. Minimize total predicted DF_max subject to device capacity and the complete 17+32 target request cycles.

Compare against all four uniform assignments, minimum raw storage per projection, minimum predicted coordinate ignoring sharing and layer-uniform assignments. Freeze solver, tie-breaking, resource assumptions, candidate manifest and unconditional system predictions before integrated implementation observations. A preregistered FREE-conditioned update requires a separate seal before ordinary integrated implementation.

Emit a complete machine-readable assignment with projection identities, bank IDs, geometry, word bases, family, latency, logical and physical hashes. Reuse a matching uniform implementation if the chosen assignment is uniform. Do not force heterogeneity.

Acceptance requires exact synthetic optimality checks against brute force, deterministic reorder invariance, no illegal sharing, explicit infeasibility, correct projected resource accounting, independently verified mapping identity and complete frozen candidate instructions. H5 requires at least 5% qualified improvement or the specified unique throughput feasibility. Retain unfavorable outcomes.

Do not touch the box, run heavy EDA, inspect the active route or access runs/fpga/full. Work only on an isolated cloud checkout. Edit or merge fpga/ only after explicit authorization or source-freeze release. Never access prohibited holdout outcomes before sealing.

Label mapper predictions projected, numerical tests simulated and later physical validation through accepted EDA or board evidence only. Follow AGENTS.md, append history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-automatic-mapper into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief Y — Trigger: Integrated P1/P8/P16/P32 engine and board protocol are available

#### W15/W23: Full-model independent integration and cycle qualification

```text
Work in saurabh4269/taalas-sim on current main. Start after the integrated P1/P8/P16/P32 engine and board protocol are available. Read AGENTS.md, docs/specs/S0-experiment-spec.md §§4, 6.10–6.11 and 11, the independent oracle and golden-corpus documentation.

Own new files fpga/sim/s0_full_harness.cpp, eval/test_s0_full_model.py, eval/s0_cycle_report.py and docs/s0-integration-verification.md. Coordinate fixes through the designated production RTL owners. Do not take uncontrolled ownership of chip_core.sv.

Perform independent complete-model verification of every primary projection, every selected width, full Q16.16 logits, token generation, malformed requests, no-reset rearm, stalls, all context boundaries and the complete 32-prompt numerical corpus. Exercise INIT-P, BRAM, LUTRAM and LOGIC implementation interfaces and ensure each backend receives equivalent transaction and computation semantics.

Freeze the P1 FSM classification into genuinely parallelizable coefficient issue/accumulation and unchanged sequential work before examining parallel outcomes. Produce complete exclusive and overlapping counter reports for P1/P8/P16/P32 at the frozen 17+32 benchmark. Verify that all exclusive categories sum exactly to total cycles.

Compute the projected ideal Amdahl bound, detailed modeled setup/drain/writeback overhead and the projected divider-lane sensitivity specified in S0. Apply the exact frozen selected-width rule choosing the smallest width within 95% of the highest eligible projected common-clock throughput. Do not inspect or use reserved routing outcomes.

Acceptance requires zero unexplained numerical, ordering, counter, generation and rearm mismatches. Record every tested width and backend in a machine-readable coverage report. Preserve unresolved failures as gate blockers. Provide commands for later mapped full-position verification of every candidate board family.

Do not touch the box, run heavy EDA, inspect the active route, access runs/fpga/full or alter Ankhdjet RTL. Work in an isolated cloud checkout and edit or merge fpga/ only after explicit source-isolation authorization or formal protected-route release.

Label all functional and cycle evidence simulated and rate estimates projected. No numerical regression establishes measured_board execution. Follow AGENTS.md and append history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-full-verification into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief Z — Trigger: Accepted receipts and appropriate prediction seals released

#### W27: Scientific analysis, paper figures and quantitative evidence audit

```text
Work in saurabh4269/taalas-sim on current main. Start fixture development after the receipt schema is accepted and analyze real outcomes only after authorized release of the corresponding prediction seals and implementation receipts. Read AGENTS.md and docs/specs/S0-experiment-spec.md §§1, 8, 9 and 12.

Own new files eval/fccm_figures.py, eval/fccm_statistics.py, eval/test_fccm_figures.py, paper/sections/fccm_generated_tables.tex and deterministic figure outputs under paper/figs/fccm/. Coordinate scientific data interfaces with the model builder, runner, board-analysis builder and manuscript owner.

Generate the principal architecture comparison data, physical storage frontier across width/depth, resource composition, INIT-P versus INIT-S, blind predicted versus observed values, binding and regret, FREE and storage-only consumer effects, locality, full-model implementation, exact physical performance, energy and held-out numerical quality.

Use actual placed physical coordinates with complete census coverage. Separate pack-only counts, pre-route timing estimates, final nextpnr timing, vendor post-route STA, simulated cycles, analytical predictions and physical measurements. Compare equivalent useful throughput and common clock cohorts. Preserve all failures, censored outcomes, effective seed counts and missingness sensitivities.

Implement the registered hypothesis tests and practical thresholds, including the 5% INIT and heterogeneous-mapping margins, H1 predictive targets and H6 hardware gain thresholds. Use deterministic bootstrap seed 9001 with appropriate complete-group sampling. Report raw implementation seeds, medians and ranges. Do not search retrospectively for a favorable crossover.

Produce compact readable anonymous IEEE figures and tables, underlying CSV/JSON, deterministic figure hashes, derivation inventory and claim IDs compatible with paper/claims.json. Generate an independent numerical audit that rejects unsupported numbers, missing eligible data, inappropriate denominators and accidental extrapolation from failures.

Acceptance requires regeneration from accepted receipts alone, deterministic fixture tests, exact zero/null treatment and complete numerical traceability. A negative or inconclusive result must remain visible.

Do not edit fpga/, touch the box, inspect the live route, access runs/fpga/full or launch EDA. Use independently supplied authorized evidence only. Follow AGENTS.md and append dated history, lessons and numbered decisions.

Open a PR from your own branch cursor/fccm-scientific-figures into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

### Brief AA — Trigger: Anonymous artifact candidate available

#### W28: Independent clean-machine reproduction

```text
Work as an independent reproducer of the anonymous FCCM artifact for saurabh4269/taalas-sim. Start when an artifact candidate and frozen expected-results inventory are available. Read AGENTS.md and docs/specs/S0-experiment-spec.md E17. Use a clean independent machine and the exported artifact as the primary input. Do not rely on the original builder's unrecorded environment.

Own docs/reproduction-fccm.md and new independent reproduction checks under scripts/reproduce_fccm/ and eval/test_reproduction_fccm.py. Report builder defects to the original owners instead of silently correcting the evidence being evaluated.

Perform a clean installation, verify checkpoint/image/tool identities, regenerate representative payloads, run independent streaming and projection tests, verify experiment and prediction seals, regenerate every principal figure and table, and compare deterministic hashes.

On an explicitly approved separate implementation host, reproduce the P8 INIT-P/BRAM pair, P32 INIT-P/INIT-S pair, P32 INIT-P/LUTRAM pair and one unaligned treatment. Reproduce one prediction per activated validation partition, one integrated implementation or an independently verified complete parent chain where rerouting exceeds the registered allocation, one complete numerical hardware comparison and one independent whole-board energy calculation.

Use preregistered tolerances for nondeterministic implementations and exact equality for deterministic generated data. Inspect all submission and artifact files for identity leaks, private paths, credentials, grant identifiers, author metadata, unapproved redistribution and unverifiable claims.

Deliver a finding-by-finding report recording reproduced, discrepant and unavailable items with commands, machine information, evidence categories and affected claim identifiers. A missing required result must fail the corresponding claim's reproduction status.

Do not touch the original box, inspect the active or protected route, access runs/fpga/full, modify the primary checkpoint, program hardware, publish the artifact or execute heavy EDA on an ordinary cloud development VM. Execute approved physical implementation checks only through the separately authorized reproduction executor. Keep fpga/ read-only in the source repository.

Preserve measured_software, measured_eda, simulated, projected, preroute_estimate, nextpnr_timed and measured_board classes. Follow AGENTS.md and append dated history, relevant lessons and numbered decisions. Obtain independent reviewer acknowledgment of unresolved discrepancies.

Open a PR from your own branch cursor/fccm-reproduction into main; merge with a merge commit once CI is green; update docs/status.md and docs/decisions.md as needed.
```

---

# 13. Final orchestration directive

The owner has asked for a more ambitious conference target while maintaining the existing quality requirement.

The research program should therefore operate against FCCM's deadline from today.

The three most important actions on 13 December are:

1. **Launch the independent cloud development assignments and both review lanes.**
2. **Secure additional implementation capacity, including a working Vivado host.**
3. **Approach the laboratory now and obtain an early smoke reservation and early-January instrumented board access.**

The existing box route should finish under its current protected reservation. Its result, successful or otherwise, must be preserved under the correct historical identity.

The first decisive reassessment occurs on **19 December**, after the corrected pilot supplies real implementation durations and memory observations.

The second occurs on **23 December**, when the complete parallel architecture and physical qualification must support the integrated implementation program.

The final full-quality evidence decision occurs on **4 January**.

A compelling FCCM submission will establish a reusable architectural decision method, validate it against genuinely unseen implementation workloads, show how the prediction interacts with an entire transformer and substantiate the hardware behavior through independently verified physical measurements.

That is the paper worth accelerating.

**Target FCCM 2027 long. Preserve the complete research program. Let parallelism determine whether the deadline is achievable, and let the evidence determine what is submitted.**