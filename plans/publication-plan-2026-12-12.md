# Publication plan for the weights-in-chip paper (12 Dec 2026)

**Planning document, not results.** Written on 12 Dec 2026 (IST) in response to the owner's request: "Ask Codex who help us to publish the paper as soon as possible and what, and just act as an orchestrator and tell what all to do." The owner then corrected the goal: **quality comes first**. The aim is a genuinely excellent, top-venue paper, made as fast as possible only through parallelism. The Codex prompt carried that correction.

**How it was produced.**
- The executor gathered the venue deadlines in Part I from official call-for-papers pages.
- GPT-6.3 Astra (Codex CLI 0.177.3, `codex exec -s read-only -c model_reasoning_effort=xhigh --ephemeral`) acted as orchestrator. It ran 22:46–23:15 IST on 12 Dec, about 29 min, at `main` = `ceecf91`. Part II is its output, verbatim.
- No EDA job ran. The live Nexys route (driver pid 978435) and `runs/fpga/full` were not touched.

## Executor notes for dispatch (read before using Part II)

1. **Branch instruction in the briefs is stale.** The briefs say to integrate through `cursor/ternary-mask-rom-asic-1e3b`. That branch is an old one at `3d29e3e`. Replace that instruction with: *open a PR from your own branch directly into `main`, and merge with a merge commit once CI is green* (ADR-026). The `work/paper-X-*` local branch names can stay, or become `cursor/paper-X-*` on the remote.
2. **FPGA source freeze.** `AGENTS.md:57` says "Do not edit `fpga/` while a box place-and-route of the current netlist is running." Until the Nexys route exits, these can start now without touching `fpga/`:
   - Brief A: claims correction in paper, README and pitch.
   - Brief I: bibliography and novelty audit.
   - Brief J: held-out evaluation.
   - The Codex specification S0, then a Claude review of it.

   Briefs that edit `fpga/` (B–H, K–P) start after the route exits. Cloud agents work on their own VMs, so they could prepare branches earlier. Even then, do not merge `fpga/` changes into `main`, and do not pull them into the box checkout, until the route has finished.
3. **FCCM 2027 (17 Jan 2027) is deliberately passed over.** Astra judges that the board, the parallel core and Vivado cannot all be ready at top-venue quality by then. If the owner prefers a shorter FCCM 2027 short paper (≤4 pages), that is a separate decision and is not what this plan optimizes.
4. **FPL 2027 and FPT 2027 dates are projections** from past cycles. Their CFPs are not published yet, so check weekly.
5. The suggested IITB contacts in §6.2 come from public web pages. Astra did not verify that they hold a Nexys Video or are available. Treat them as leads only.

---

# Part I. Venue deadlines (executor web check, 12 Dec 2026)


| Venue | Deadline | Status today (12 Dec 2026) | Source | Verification |
|---|---|---|---|---|
| FCCM 2027 (IEEE, Provo, 9-12 May 2027) | Abstract 10 Jan 2027 AoE; full paper 17 Jan 2027 AoE (no extensions). Rebuttal 23-27 Feb, notification 14 Mar, camera-ready 4 Apr 2027. Long ≤8 pages excl refs; Short ≤4 pages ("new projects, early results, late breaking"). Double-blind. Must not be simultaneously under review elsewhere. IEEE AI-content disclosure in acknowledgments. | OPEN, ~36 days to paper deadline | https://www.fccm.org/call-for-papers-2027/ ; https://www.sigarch.org/call-contributions/fccm-2027-call-for-papers-abstract-jan-10-paper-jan-17/ | verified on official CFP |
| ACM/SIGDA FPGA 2027 (Berkeley, 14-16 Mar 2027) | Abstracts 1 Oct 2026; submissions 8 Oct 2026 | PASSED | https://www.isfpga.org/call-for-papers/ | verified |
| ARC 2027 (Berlin, 31 Mar-2 Apr 2027, Springer LNCS) | Main track final extended deadline 27 Nov 2026 (earlier 25 Oct / 9 Nov). Special sessions deadline 15 Dec 2026. | Main track PASSED; special sessions close in 3 days | https://amor.cms.hu-berlin.de/~hubnermi/index.html | verified on official page |
| FPT 2026 | Conference track full paper 19 Jun 2026; TRETS journal track 1 May 2026 | PASSED | https://fpt2026.uark.edu/call-for-papers/ | verified |
| FPT 2027 | No official CFP found; aggregator estimates "mid June 2027" | not announced | https://whiterabbitai.org/conferences/fpt/ | UNVERIFIED estimate |
| FPL 2026 (Ghent, 7-11 Sep 2026) | Abstract 20 or 27 Mar 2026, full paper 27 Mar or 3 Apr 2026 (EasyChair page lists both) | PASSED | https://easychair.org/cfp/fpl2026 | verified for 2026 |
| FPL 2027 | No CFP found. Pattern 2015-2026: abstract mid-March, full paper late March/early April | not announced | http://www.wikicfp.com/cfp/program?id=1083 | deadline UNVERIFIED (historical pattern only) |
| MLSys 2027 | Paper deadline 30 Oct 2026 | PASSED | https://mlsys.org/Conferences/2027/Dates | verified |
| AccML @ HiPEAC 2027 (workshop, no formal proceedings) | 13 Nov 2026 | PASSED | https://www.sigarch.org/call-contributions/workshop-on-accelerated-machine-learning-accml-hipeac-2027/ | verified |
| FCCM/FPL/DAC 2027 workshops | No 2027 workshop CFPs found | unknown | - | UNVERIFIED |
| IEEE Embedded Systems Letters | Rolling; ≤4 pages including figures and references; first decision targeted within ~1 month; video abstract required at revision | OPEN (rolling) | https://ieee-ceda.org/publication/esl/esl-paper-submission | verified |
| IEEE Computer Architecture Letters | Rolling; ≤4 pages | OPEN (rolling) | https://www.computer.org/digital-library/journals/ca/cfp-ieee-computer-architecture-letters | verified length; review time not checked |
| ACM TRETS (journal) | Rolling; ARC 2027 invites selected papers to a TRETS special issue | OPEN (rolling) | https://dl.acm.org/journal/trets/call-for-papers ; https://amor.cms.hu-berlin.de/~hubnermi/index.html | rolling status inferred from journal practice; UNVERIFIED current turnaround |
| arXiv | Anytime (needs endorsement for first cs.AR submission possibly) | OPEN | https://arxiv.org | general knowledge |

---

# Part II. Codex (GPT-6.3 Astra) orchestrator plan, verbatim

# taalas-sim — Architecture and publication plan

**Planning baseline:** 12 December 2026, IST · `main` at `ceecf91` · PR #33  
**Objective:** A full-length, top-venue FPGA architecture paper supported by reproducible implementation experiments, a predictive design method and real hardware measurements.

The December 12 [joint Codex and Claude review](reviews/astra-6.3-review-2026-12-12.md) is the technical starting point. Its verdict of **strong reject as-is** remains appropriate. The underlying project has considerably more potential than the current manuscript demonstrates.

All future dates, engineering efforts, experiment counts and acceptance thresholds below are **proposed planning parameters**. They are not experimental results. This plan was prepared through read-only source and literature review. No files were modified, EDA jobs executed, live processes inspected or agents dispatched.

---

# 1. Recommended publication path (quality first)

## 1.1 Target FPL 2027, regular long paper

My recommendation is to organize the research around **FPL 2027**, with an internal submission deadline of **19 March 2027**.

The scientific question fits FPL particularly well. It combines FPGA architecture, technology mapping, memory organization, hardware generation, resource allocation and a complete ML application.

An approximately fourteen-week research program gives us time to correct the experiments, develop an actual architectural contribution, test its predictions and conduct two carefully prepared laboratory sessions.

**Do not target FCCM 2027 with the current starting position.** The January deadline would make the availability of a borrowed board, the first successful implementation of the parallel core and the unknown Vivado setup all simultaneous critical-path dependencies.

### Venue decisions

| Priority | Venue | Deadline and verification | Decision |
|---|---|---|---|
| Primary | **FPL 2027 — long paper** | **Unverified.** Internal abstract 10 Mar, paper 19 Mar 2027. The [FPL conference site](https://www.fpl.org/) still identifies the 2026 edition. Its [2026 CFP](https://easychair.org/cfp/fpl2026) lists March/April deadlines and an eight-page long-paper format plus references. | Prepare for this submission while monitoring the official CFP. |
| Backup 1 | **FPT 2027 — full paper** | **Unverified.** Plan for internal submission 28 May 2027. The [2026 conference](https://fpt2026.uark.edu/) had a 19 June full-paper deadline. | Use the additional time for stronger integration, hardware replication and cross-device validation. |
| Backup 2 | **ACM TRETS — regular article** | Regular journal submission. Current turnaround and exact submission terms remain unverified. [Journal scope](https://trets.cse.sc.edu/tretscall.php) · [Author information](https://trets.cse.sc.edu/tretsauthors.php) | Excellent destination if the model, mapping algorithm and experimental evidence deserve substantially more space. |
| Ambitious next cycle | **ACM/SIGDA FPGA 2028** | Deadline unannounced. Plan provisionally around September 2027. [FPGA 2027](https://www.isfpga.org/) closed submissions on 8 Oct 2026. | Particularly attractive for a successful automated mapping method with broad architectural validation. |
| Future alternative | **FCCM 2028** | Unannounced. | Appropriate if the main contribution becomes an innovative parallel architecture with substantial board evidence. |
| Current cycle | FCCM 2027 | Abstract 10 Jan, paper 17 Jan 2027 AoE, no extensions. [Official CFP](https://www.fccm.org/call-for-papers-2027/) | Pass this cycle. |
| Specialist letters | [IEEE ESL](https://ieee-ceda.org/publication/esl/esl-author-instructions), [IEEE CAL](https://www.computer.org/digital-library/journals/ca/cfp-ieee-computer-architecture-letters) | Four-page formats. | Consider only for a genuinely independent technical discovery, such as a general packing transformation. |

The FPL and FPT dates above are internal targets based on historical schedules. Neither 2027 deadline could be independently verified.

## 1.2 Submission decision gates

| Gate | Date, IST | Conditions to retain the FPL target |
|---|---|---|
| G0 — Research specification | **16 Dec** | Codex freezes the experimental contract, metric, hypotheses, statistical protocol and evidence vocabulary. Claude independently reviews them. |
| G1 — Correctness | **28 Dec** | Correct streaming behavior, actual primitive realization, P8 BRAM mapping, trustworthy receipts and safe board programming path. |
| G2 — Scientific viability | **12 Jan** | Corrected pilot grid completed, preliminary model explains observed behavior, genuine P-wide projection simulation passes, external Vivado host operational. |
| G3 — Implementation | **31 Jan** | Full-model P1 and P>1 implementations advancing through both tools, calibrated queue forecast, lab access substantially secured, held-out experiments specified before evaluation. |
| G4 — Hardware readiness | **12 Feb** | At least one timing-qualified full-model image candidate, verified provenance, matched parallel comparison, smoke image, rehearsed host tools and booked lab sessions. |
| G5 — Evidence freeze | **26 Feb** | Board goldens, hardware cycles, power measurements, corrected matched sweeps, held-out model validation, Vivado comparisons and principal figures available. |
| G6 — Submission authorization | **8 Mar** | Independent Codex and Claude reviews find no unresolved correctness blockers. A clean-machine artifact reproduction succeeds. All central claims have supporting evidence. |

**Fall back to FPT 2027 or TRETS if G4 or G5 fails materially.** The same applies if the eventual official FPL deadline leaves insufficient review time. Preserve the research program and move the submission date.

If the FPL CFP appears later than expected, continue executing the program. Require at least fourteen days between the evidence freeze and the real paper deadline, preferably three weeks.

## 1.3 arXiv strategy

There is no scientific benefit in posting the current draft.

1. Prepare the arXiv account and check endorsement eligibility during December. The [arXiv endorsement instructions](https://info.arxiv.org/help/endorsement.html) cover first submissions and new subject categories.
2. Prepare a polished named manuscript and an independently checked anonymous manuscript.
3. Consider an arXiv release only after G6 and after verifying the selected venue's current preprint policy.
4. My preferred release date is **after the conference decision**, preserving anonymity and avoiding an early public version containing experimental errors.
5. If a priority claim becomes time-sensitive, consider a post-submission preprint with the authors' agreement and explicit confirmation that venue rules permit it.

FCCM 2027 explicitly permits preliminary arXiv versions while discouraging them and requires double-blind submission. FPL 2027 rules must be checked independently. [FCCM submission policies](https://www.fccm.org/call-for-papers-2027/)

Never maintain simultaneous substantially overlapping conference or journal submissions. A subsequent journal extension needs substantial additional research and explicit disclosure of the earlier publication.

---

# 2. What makes it a standout paper

## 2.1 The central contribution

### Proposed title

**Where Should Immutable Ternary Weights Live? Predicting FPGA Storage, Routing and Compute Trade-offs**

Alternative, if the automated mapper succeeds:

**Mapping Immutable Ternary Transformers onto Heterogeneous FPGA Resources**

### The research question

> Given a fixed ternary transformer, an FPGA, a required useful weight bandwidth and the resources already consumed by the surrounding computation, which weight representation produces the best implementable design?

The paper should answer this question with an experimentally validated method that another FPGA designer can use.

The strongest outcome would be a **compiler-assisted storage assignment algorithm** that chooses between explicit LUT initialization, distributed memory, block RAM and specialized constant arithmetic for each projection or group of projections.

The TinyStories transformer becomes a demanding integration test of the method.

### Four intended contributions

1. **A controlled experimental methodology** for comparing immutable weight representations at equivalent useful bandwidth, computation and latency.
2. **A predictive physical-resource model** incorporating actual LUT occupancy, memory-capable slice scarcity, BRAM geometry, selector cost and arithmetic consumption.
3. **A mapping algorithm** that predicts useful storage assignments under resource and throughput constraints, including heterogeneous assignments.
4. **An independently verified FPGA implementation** of the complete four-layer transformer, including parallel projection execution, exact numerical validation and measured board efficiency.

A negative result remains valuable. For example, the paper might establish that explicit LUT initialization is attractive for shallow, highly parallel weight banks but loses its advantage once the full consumer and selection network are included.

The experiment must allow that conclusion.

## 2.2 Establish the truthful starting point

| Observation | Evidence status on 12 Dec |
|---|---|
| Four layers, 655,360 ternary projection weights, 320 macros | **Measured — inventory** |
| Primary checkpoint `ead5edb…`, canonical weight image `964fe29f…` | **Measured — source-image verification** |
| 20,480 explicit LUT6_2 leaves in the full-model source | **Measured — source inventory** |
| Full-model exact-logit and generation regressions | **Simulated**, bounded coverage |
| Nexys SBG484 placement, 93,131 packed LUT cells, 164 RAMB36 and 13 RAMB18 | **Measured — documented EDA placement-stage inventory** |
| Nexys core clock estimate 29.25 MHz | **Pre-route estimate**, checked against a default 12 MHz constraint |
| Current Nexys full-model route | Pending according to project status |
| Full-model `chip.bit`, routed frequency and board inference | **Unverified** |
| Existing storage sweep | Historical implementation observations with invalid experimental controls |
| Divider × I5 factorial | Incomplete, zero valid full-chip factorial cells |
| Validation windows | Numerical-regression evidence, held-out status unverified |

Sources: [docs/status.md:64–97](docs/status.md#chain-result-7-dec-2026-and-the-nexys-route-exit-125-updated-12-dec-2026), [joint review](reviews/astra-6.3-review-2026-12-12.md), [paper/main.tex](paper/main.tex).

Even a successful outcome from the existing route will require a new implementation series incorporating the corrected board path, counters and provenance controls.

## 2.3 Experiment portfolio

**E** = essential-for-standout · **S** = strong-plus · **O** = optional research extension.

| ID | Experiment | Priority | Why it matters |
|---|---|---|---|
| E01 | Matched aligned storage sweep with actual LUT6_2, inferred logic, distributed RAM and synchronous BRAM | E | Establishes the validity of the central comparison. |
| E02 | Storage-free live-datapath control and independently observable storage-only benchmark | E | Separates storage cost from the consumer and test wrapper. |
| E03 | Matched unaligned-read experiment | E | Quantifies address flexibility, banking and rotation overhead independently. |
| E04 | Independent streaming verification of generated RTL and representative synthesized netlists | E | Establishes correct operation at initiation interval one. |
| E05 | Width, depth, sparsity and matched-seed sweeps | E | Establishes robustness and exposes regime changes. |
| E06 | Consumer-bound experiment across activation widths | E | Establishes whether available weight bandwidth can actually be consumed. |
| E07 | Placed BEL census and normalized device-fraction metric | E | Enables fair comparisons across heterogeneous FPGA resources. |
| E08 | Analytical model, blind prediction and decision-quality evaluation | E | Converts characterization into reusable research. |
| E09 | Explicit global, layer-local and projection-local selection architectures | E | Isolates the cost of locality and directly addresses routing pressure. |
| E10 | Full-model P1 matched storage implementations | E | Connects the benchmark to system-level resource pressure. |
| E11 | Full-model P>1 implementation and matched alternative storage | E | Demonstrates useful architectural parallelism. |
| E12 | Vivado implementation cross-check | E | Establishes whether findings survive another synthesis and routing stack. |
| E13 | Physical-board exact logits, generation, counters and endurance tests | E | Establishes real execution. |
| E14 | Calibrated 12 V input power and energy measurements | E | Establishes the practical cost of inference. |
| E15 | Held-out model-quality and numerical-fidelity evaluation | E | Establishes that the implemented workload is meaningful and correctly represented. |
| E16 | Prior-work taxonomy and direct implementation baselines | E | Establishes originality relative to the actual literature. |
| E17 | Reproducible, independently exercised artifact | E | Gives reviewers confidence that the results are inspectable. |
| E18 | Automated heterogeneous storage assignment | S | Potentially elevates the work from characterization to a new mapping method. |
| E19 | Genuine constant-coefficient arithmetic specialization | S | Tests a stronger immutable-weight competitor. |
| E20 | Divider × I5 packing factorial | S | Provides a causal explanation of a historically important packing observation. |
| E21 | Base-3 or five-trits-per-byte packed BRAM with decoder | S | Prevents the two-bit encoding convention from handicapping BRAM. |
| E22 | Second FPGA device or family for prediction transfer | S | Materially improves external validity. |
| E23 | Post-bitstream frame round-trip and independent equivalence checking | S | Strengthens the implementation identity argument. |
| E24 | Additional trained model dimensions and independent training seeds | S | Tests generalization beyond a single architecture and checkpoint. |
| E25 | ASIC portability experiment with physically integrated ROM | O | Interesting separate research direction, requiring its own credible physical evidence. |
| E26 | Larger-than-device extrapolation | O | Useful as a clearly projected design-space illustration after validating the model. |

## 2.4 Freeze the correct computation and storage contract

The most consequential architecture decision is the parallel execution schedule.

The current integrated core indexes weights with `waddr = {i[5:0], j[4:0]}`. Adjacent trits represent adjacent output columns for a given input activation. The existing sweep instead reduces P distinct activations and P consecutive weights to one scalar.

See `fpga/rtl/chip_core.sv:141–153,420–432`, `fpga/gen_model.py:37–69` and `fpga/rtl/ternary_mac_p.sv:18–37`.

### Primary schedule — output parallelism

For a matrix \(W\) with input dimension \(I\) and output dimension \(J\):

\[
y_{j+k}\leftarrow y_{j+k}+W_{i,j+k}x_i,\qquad 0\le k<P.
\]

One activation is broadcast to P signed accumulators.

- P ≤ 32 operates naturally within a macro row.
- P > 32 gathers from adjacent output-column macros belonging to the same logical input row.
- The same logical tensor and output order must be preserved through repacking.
- The full projection includes accumulation initialization, final writeback, dequantization and pipeline draining.
- The full system retains Q16.16 operations, attention, KV storage and the tied vocabulary head.

Validate all three shapes, \(128\times128\), \(128\times256\) and \(256\times128\).

### Secondary schedule — input parallelism

Explicitly transpose or repack coefficients so P input activations contribute to one output. Use a balanced, pipelined reduction tree.

This provides a scientifically useful comparison with broadcast accumulation and gives the existing `ternary_mac_p` module a valid interpretation.

### Matched storage interfaces

| Property | Aligned benchmark | Unaligned benchmark |
|---|---|---|
| Request | Word index | First trit address |
| Response | P trits, \(2P\) bits | P consecutive logical trits |
| Legal range | Valid complete word | \(0\le a\le N-P\) |
| Read organization | One logical packed-word request | Two adjacent words with equivalent banking and rotation |
| Latency | One registered read stage | Registered memory outputs followed by registered alignment |
| Consumer | Identical within experiment | Identical within experiment |
| Initiation interval | One accepted request per cycle | One accepted request per cycle |
| Boundary behavior | No implicit wraparound | No implicit wraparound |
| Control | Identical availability and stall semantics | Identical availability and stall semantics |

The existing `fpga/box_queue/lat1.py` transformation takes two clocks per weight. Preserve it as a historical schedule comparison. Implement a genuinely pipelined P1 reference for the new series.

Every style must be verified against an independent decoded weight array. The generated implementation used by synthesis must also be the implementation exercised by the functional tests.

## 2.5 The complete storage experiment

### Storage families

| Family | Implementation | Mandatory structural evidence |
|---|---|---|
| `lut_init` | Explicit dual-output LUT6_2 INIT | Expected reachable leaves, address connectivity, I5, O5/O6 semantics and decoded contents |
| `logic_inferred` | Behavioral ROM or indexed cases mapped into logic | Actual post-synthesis logic inventory |
| `lutram` | Distributed memory in SLICEM | RAM32M/RAM64M or equivalent verified primitives |
| `bram` | Initialized synchronous RAMB18E1/RAMB36E1 | Actual primitive modes, bank count, port mapping and replication |
| `storage_free` | Independent changing trits supplied to the same live datapath | Consumer and registers survive optimization |
| `constant_compute` | Specialized coefficient arithmetic | No ordinary addressed weight-ROM dependency in the claimed compute cone |
| `bram_compressed` | Dense ternary packing plus decoder | Verified effective bits/trit, decoder and banking cost |
| `hybrid` | Projection-dependent storage | Per-bank realization and mapping manifest |

An indexed case table alone does not establish constant-coefficient arithmetic specialization.

The storage-only benchmark should expose every read bit through preserved registers and scan-out logic. A parity-only or narrow XOR sink can allow the optimizer to collapse the supposed ROM into a much smaller function.

### Proposed experimental matrix

| Axis | Proposed settings |
|---|---|
| P | 1, 2, 4, 8, 16, 32, 64, 128 |
| Extended P | 256, 512 and 1,024 for legal storage-only configurations and suitable computation organizations |
| Weight count N | 2,048, 16,384, 32,768, 131,072, 163,840 and 655,360 trits |
| Additional geometry | Word depths immediately below, at and above relevant 32-, 64- and BRAM-depth boundaries, including padded shapes |
| Real images | Multiple Q/K/V/O, gate, up and down projections from different layers, primary and sparse checkpoints |
| Synthetic zero fractions | 0%, 33%, 66%, 90%, plus all-zero diagnostic |
| Synthetic patterns | Independent random, row-clustered, column-clustered and block-sparse |
| Synthetic generation seeds | 11, 23, 47 |
| Placement/routing seeds | 1, 2, 3 for matched primary comparisons, 4–10 around important boundaries |
| Activation widths | 2, 4, 8 bits, with identical numeric definitions within each comparison |
| Selector | Global, layer-local and projection-local |
| Resource pressure | No reservation, real surrounding core, controlled additional BRAM/SLICEM occupancy |
| Tools | Pinned Yosys/openXC7 and pinned Vivado |
| Targets | 100 MHz for the principal OOC series and 25 MHz intended core operation for the initial board series |

Use a designed experiment instead of indiscriminately multiplying every axis together.

**Proposed routing budget:**

| Series | Planned coverage |
|---|---|
| Primary aligned grid | 3 depths × 8 widths × 5 implementations including the control × 3 seeds = **360 attempts** |
| Larger-depth validation | 2 depths × 3 selected widths × 4 storage families × 3 seeds = **72 attempts** |
| Unaligned | 3 widths × 4 storage families × 3 seeds = **36 attempts** at a fixed depth |
| Sparsity | Broad structural screening, followed by a balanced selection of trained and synthetic images at multiple widths |
| Consumer and locality | Separate sweeps of activation width, consumer organization and selector topology |
| Full system | Matched P1 and selected P>1 variants, repeated decisive configurations |
| Vivado | Replicate the primary grid and integrated configurations, then cross-check important boundaries and discrepancies |

The first three series alone comprise **468 proposed attempts**, before the sensitivity studies. This is an experiment count, not a runtime prediction.

For each series, record all requested configurations, including failed, censored and skipped configurations. Never select a winner based only on successful survivors.

### Seed protocol

- Pair corresponding placement and routing seeds across storage styles.
- Reuse the identical synthesis netlist within a seed series.
- Report median, range, per-seed observations and timing-closure count.
- Increase replication around transitions and surprising results.
- Treat weight-generation seeds, training seeds and implementation seeds as separate sources of variation.
- Verify whether a particular tool and placement recipe actually respond to seed changes. Identical deterministic outputs do not constitute independent statistical samples.

## 2.6 Normalized device fraction

Adopt **\(DF_{\max}\)** as the principal resource-pressure metric.

The following XC7A200T capacities are documented in [AMD UG474](https://docs.amd.com/r/en-US/ug474_7Series_CLB/7-Series-FPGA-CLB-Resources) and [DS180](https://docs.amd.com/api/khub/documents/2LByHkO~nSZXcei2D55fTg/content#page=3).

| Resource | Capacity | Occupancy measurement |
|---|---:|---|
| LUT positions | 134,600 | Distinct physical `(slice, A/B/C/D)` positions |
| SLICEM LUT positions | 46,200 | Positions requiring distributed RAM or SRL functionality |
| Flip-flops | 269,200 | Occupied FF positions |
| BRAM36 equivalents | 365 | RAMB36 + 0.5 × RAMB18 |
| DSP48E1 | 740 | Occupied DSP blocks |
| CARRY4 | 33,650 | Occupied carry sites |
| Slices | 33,650 | Additional physical occupancy diagnostic |
| SLICEM slices | 11,550 | Additional memory-mode occupancy diagnostic |

For a placed design \(d\):

\[
\mathbf u(d)=
\left(
\frac{L}{134600},
\frac{M}{46200},
\frac{F}{269200},
\frac{B}{365},
\frac{D}{740},
\frac{C}{33650}
\right)
\]

\[
\boxed{DF_{\max}(d)=\max_k u_k(d)}
\]

Report additional whole-slice constraints where required by the physical memory modes.

### Counting requirements

- A5LUT and A6LUT at the same physical position consume one LUT position.
- A separated LUT6_2 pair consumes two positions.
- LUTRAM and SRLs consume general LUT capacity and the constrained SLICEM subset.
- Ordinary logic placed incidentally in SLICEM must not automatically be classified as requiring SLICEM.
- A packed `SLICE_LUTX` count cannot substitute for a BEL census.
- Incomplete BEL coverage produces an unavailable physical metric.

The historical P1 census in the [joint review, §4.2](reviews/astra-6.3-review-2026-12-12.md) illustrates why this matters. Its distributed-memory implementation used fewer general LUT positions than its behavioral logic counterpart, yet consumed a larger fraction of the scarce memory-capable positions.

That historical observation motivates the metric. It cannot validate the corrected architecture.

### Throughput-constrained comparison

Define sustained useful weight throughput as:

\[
R_w=f_{\mathrm{op}}\frac{\text{useful trits consumed}}{\text{elapsed core cycles}}.
\]

For an ideal, continuously accepted stream, \(R_w=P f_{\mathrm{op}}/II\).

At a specified requirement \(R_0\):

\[
DF^*(s,R_0)=
\min_{\substack{d\in s\\
\text{functionally verified}\\
\text{legally routed}\\
\text{timing met}\\R_w(d)\ge R_0}}
DF_{\max}(d).
\]

Compare styles at equal useful throughput and separately at equal device-fraction budgets.

Also report:

- Useful trits/s per unit of device fraction.
- Verified generated characters/s per unit of device fraction.
- The complete resource vector and Pareto frontier.
- Clock target, achieved post-route static timing and timing pass/fail.
- Remaining capacity under the actual integrated design.

For surrounding circuitry with resource demand \(b_k\), capacity \(C_k\), and measured incremental demand \(\Delta r_k\):

\[
DF_{\mathrm{residual}}=
\max_k\frac{\Delta r_k}{C_k-b_k}.
\]

Use carefully matched controls to estimate increments. Report resource interactions and any optimization that changes the supposedly fixed surrounding logic.

**Important limitation:** \(DF_{\max}\) is a bottleneck capacity metric. Placement fragmentation, routing congestion and clocking constraints can prevent a design with a favorable value from closing timing. Show those outcomes separately.

## 2.7 Replace the existing cost model

The current [storage-cost model](docs/storage-cost-model.md) and `eval/storage_model.py:95–209` require a structural rewrite.

For \(N\) trits and P trits per aligned read:

\[
D=\lceil N/P\rceil,\qquad W=2P.
\]

The two candidate leaf organizations are:

\[
L_{\mathrm{paired}}=
P\left\lceil\frac D{32}\right\rceil
\]

\[
L_{\mathrm{single}}=
2P\left\lceil\frac D{64}\right\rceil.
\]

Account separately for actual depth selection, replication, register stages, pin sharing and physical re-pairing. [AMD LUT6_2 primitive definition](https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/LUT6_2)

### Two immediate analytical corrections

| Configuration | Correct analytical implication |
|---|---|
| N=2,048, P=64 | **Projected:** 64 dual-output leaves can directly implement the aligned \(32\times128\)-bit ROM. The current charge of 768 extra wiring LUTs lacks a structural justification. |
| N=2,048, P=128 | **Projected:** 128 dual-output leaves are required for the parallel output even though the raw contents fit into 64 INIT capacities. |

Enumerate legal BRAM18/36 configurations, simple- and true-dual-port operation, parity utilization, depth/width decomposition, memory waste, ports and glue logic. The 72-bit SDP mode is relevant when parity capacity is available. [AMD UG473](https://docs.amd.com/api/khub/documents/9gZGbqBxtlKXxBfkBt~lAg/content#page=21)

For the full image, 1,310,720 raw encoded bits imply a **projected capacity lower bound of 36 RAMB36 blocks**. Actual implementation cost depends on organization.

### Consumer-bound analysis

Build separate analytical and empirical cost terms for:

- Int8 sign selection, addition and subtraction.
- P independent accumulators versus a P-input reduction tree.
- Accumulator width and overflow protection.
- Activation delivery and broadcast fanout.
- Selector depth and pipeline registers.
- Routing between memory banks and consumers.
- Quantization, dequantization and output writeback.

Use a system-level bound:

\[
R_{\mathrm{achievable}}\le
\min(R_{\mathrm{storage}},
R_{\mathrm{activation}},
R_{\mathrm{consumer}},
R_{\mathrm{writeback}}).
\]

Identify the active bottleneck experimentally through resource attribution and cycle counters.

This could become the most useful finding of the paper. A storage technology providing enormous theoretical bandwidth has little practical value if the FPGA cannot accommodate enough consumers or deliver activations to them.

### Blind prediction protocol

Freeze the experiment partition before fitting model coefficients.

| Partition | Proposed use |
|---|---|
| Calibration | Selected N=2,048 and 16,384 configurations, predetermined widths and primary trained images |
| Internal validation | Withheld P values and N=32,768 configurations |
| External validation within device | Entire unseen projection groups, N=131,072 and 163,840, sparse checkpoint and unseen sparsity patterns |
| System validation | Full 655,360-weight integrated model |
| Tool transfer | Vivado implementations held outside open-tool calibration |
| Device transfer | Another FPGA if available |

Avoid leakage by withholding entire configurations, including every implementation seed associated with them.

Report median and worst resource prediction error, absolute error for small or zero resource classes, bottleneck identification accuracy, feasibility classification, prediction intervals and storage-selection regret.

Define regret against the best observed feasible configuration:

\[
\mathrm{regret}=
\frac{DF_{\mathrm{chosen}}-DF_{\mathrm{best}}}
{DF_{\mathrm{best}}}.
\]

**Proposed model-quality targets:** median selection regret below 10%, correct bottleneck identification on at least 80% of held-out cases, and useful improvement over simple selection heuristics. These are research targets. Report actual errors and unsuccessful predictions without concealing them.

Compare against:

- Always BRAM.
- Always LUT-INIT.
- Always distributed memory.
- Raw-bit-capacity selection.
- Minimum synthesis LUT count.
- Minimum wasted memory bits.
- Best uniform storage assignment available in the measured grid.

## 2.8 Build the genuinely novel architecture

The strongest additional investment is a compiler that accepts a workload description, target throughput, device capacities and reserved resources, then chooses a storage assignment.

### Proposed algorithm

For each projection or compatible bank group \(g\), enumerate feasible implementations \(a\).

Each candidate contains:

- Storage technology.
- Read parallelism.
- Memory geometry.
- Selector topology.
- Consumer schedule.
- Estimated resource vector.
- Expected cycle count and timing feasibility.

Choose one candidate per group while minimizing maximum expected device utilization under the throughput constraint:

\[
\begin{aligned}
\min\quad & z\\
\text{subject to}\quad
&\sum_a x_{g,a}=1,\\
&b_k+\sum_{g,a}r_{g,a,k}x_{g,a}\le zC_k,\\
&T_{\mathrm{token}}(\mathbf x)\le T_{\mathrm{target}},\\
&x_{g,a}\in\{0,1\}.
\end{aligned}
\]

Model shared compute, mutually exclusive activity, shared selectors and memory packing explicitly where the simple additive formulation is inaccurate.

Implement the optimizer using an ordinary integer-programming approach or a reproducible constrained search.

Validate its decisions through actual synthesis and routing. Compare predicted choices with the best uniform implementations.

If a hybrid solution wins, the paper has a concrete architectural improvement. If it consistently selects one storage family, characterize why and document the limits of that decision.

## 2.9 Full-model integration

Build a **matched four-family P1 series** and a **matched P>1 series** on `chip_top_nexys_video`.

| Variant | Purpose |
|---|---|
| P1 explicit INIT | Preserves the central weights-in-chip reference |
| P1 inferred logic | Measures compiler-directed constant logic |
| P1 LUTRAM | Measures distributed storage under real SLICEM pressure |
| P1 BRAM | Establishes the conventional memory baseline |
| P>1 explicit INIT | Tests useful parallel consumption |
| P>1 BRAM | Tests an equally parallel memory architecture |
| P>1 LUTRAM and inferred logic | Tests other realizations under the same schedule |
| Model-selected hybrid | Tests the proposed automatic mapping method |

Start implementation of P=8, 16 and 32 early, with P=32 as the natural candidate because a macro contains 32 output columns. Choose the final integrated P from a selection rule frozen before the held-out results are opened.

Use a real layer-local selector with four groups of 80 macros. `fpga/rtl/macro_index_banked.sv` and `weight_rom_bank_local.sv` currently recombine the original address without establishing locality. Require hierarchy, placement and critical-path evidence of the intervention.

Report complete per-token cycle decomposition. The acceleration of projection operations will expose the cost of attention, normalization, division, head computation and communication.

## 2.10 Packing factorial

Retain the complete experiment described in [docs/specs/pack-factorial.md](docs/specs/pack-factorial.md), with the package conflict corrected to SBG484.

The historical 281,221 → 100,787 packed-cell change is **measured historical EDA evidence with two confounded interventions**.

Run:

| | Kept VCC | Literal high |
|---|---|---|
| Sequential divider | SV | SL |
| Combinational divider | CV | CL |

Also run ROM-only VCC/literal and weightless sequential/combinational controls.

Use a common lean synthesis recipe, one current RTL base, one weight image, the same package, consistent hierarchy preservation and the same 9 GiB memory limit.

For each response:

\[
\Delta_{\mathrm{divider}}=\frac{(CV-SV)+(CL-SL)}2
\]

\[
\Delta_{\mathrm{I5}}=\frac{(SV-SL)+(CV-CL)}2
\]

\[
\Delta_{\mathrm{interaction}}=(CV-CL)-(SV-SL).
\]

Run primary controls first, then the quartet at matched seeds.

If the combinational design remains censored under one common recipe, attempt a complete second series with a controlled hierarchy-preserving implementation. An externally hosted full factorial is justified if it provides sufficient RAM and the complete quartet is rerun under consistent conditions.

If synthesis canonicalizes the two I5 treatments into identical structures, report treatment collapse. If a required corner remains missing, suppress the corresponding factorial effect and publish a separate isolated divider or selector mechanism study. Never infer an interaction from two historical builds.

## 2.11 Vivado cross-check

This is a central experiment.

Use a separate host with sufficient disk, RAM, correct device support and a functioning license. AMD now lists Artix-7 support under Vivado Basic, and releases beginning with 2026.1 require a valid annual Basic license file. [AMD device support](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado/vivado-buy.html) · [Licensing FAQ](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/licensing-faq.html)

The current Tcl files need correction:

- `fpga/vivado/nexys_video.tcl:8–20` includes a broad RTL glob and omits explicit generated ROM selection.
- `fpga/vivado/p_storage_ooc.tcl:12` targets FBG676.
- Implementation reporting must operate on the completed implementation design.

Run two comparisons where the interfaces permit them:

1. **Independent native flows** from equivalent RTL, through Yosys/openXC7 and Vivado.
2. **Common mapped-netlist comparison** to help isolate synthesis differences from placement and routing differences.

For both report achieved storage mapping, utilization vector, physical LUT packing, BRAM configuration, selector topology, timing slack, critical-path composition, runtime and memory.

Use supported implementation strategies for Vivado variability. Distinguish strategy changes from nextpnr seed changes.

Vivado can also provide the board image if openXC7 does not produce a qualified implementation. Identify the actual generating toolchain prominently in every hardware result.

## 2.12 Board measurements

### Before physically approaching the professor

Prepare a tested package containing:

- Exact-board bring-up image and its expected signature.
- Timing-qualified full-design implementation candidates ready for final bitstream generation.
- Validated, volatile-only programmer.
- Host application with mock-device and malformed-frame tests.
- Checkpoint-bound multi-token golden corpus.
- Automatically generated experiment manifests and capture identifiers.
- Bench measurement protocol, expected run duration and recovery procedure.
- Laptop already configured with all necessary software and cables.

The existing smoke gate requires a physical bring-up receipt before full bitstream packing. Preserve that sequence. Prepare all implementation work through the allowed P&R stage in advance.

### Board workload matrix

| Test | Proposed coverage |
|---|---|
| Numerical validation | At least 32 distinct prompts and multiple generation lengths |
| Context dependence | Short, medium and long prompts, including legal 159+1 and 160+0 boundaries |
| Generation | 1, 8, 16 and 32 new characters where the context limit permits |
| Rearm | Distinct consecutive frames without reset, including long followed by short |
| Invalid inputs | Zero prompt, invalid IDs, excessive total length, malformed and truncated frames |
| Cold-start repeatability | Three independent reload/power-cycle blocks, subject to lab permission |
| Endurance | Repeated requests with exact response verification throughout |
| Storage comparison | P1 INIT, P1 BRAM, selected P>1 INIT and P>1 BRAM wherever timing-qualified |
| Optimized design | Model-selected implementation if distinct |

### Bit-exact comparison

Every returned signed Q16.16 logit must match the independent fixed-point reference exactly.

Record:

- Number of prompts.
- Number of returned vectors.
- Number of individual logits compared.
- Maximum absolute integer difference.
- Argmax agreement.
- Generated character agreement.
- Capture duration, board revision, clock and bitstream SHA-256.

The golden reference remains separate from the live floating-point QAT and frozen integer-export quality evaluation.

### Cycle measurement

Add hardware counters for:

- Accepted prompt positions.
- Projection-active cycles.
- Attention and KV operations.
- Normalization and division.
- Vocabulary head.
- Prefill.
- Generation.
- UART backpressure.
- Total elapsed core cycles.
- Generated characters.

Use two UART modes operating on the same numerical datapath:

1. **Verification mode** returning complete logits.
2. **Benchmark mode** returning token IDs, digest and cycle counters, with validation against the same goldens.

At the proposed UART configuration, sending 32 four-byte logits with 8N1 framing at 115,200 baud requires:

\[
\frac{32\times4\times10}{115200}=11.11\text{ ms}
\]

per vector, a **projected serialization lower bound**.

The current host timing fields overlap communication and computation. Separate core-only throughput, host-observed latency, time to first generated character, steady-state decode and complete request time.

Freeze the denominator carefully. The existing protocol returns `n_prompt+n_new` vectors, including the final generated character's processed position. Describe exactly which positions are included in each timing statistic.

### Power and energy

Use an inline DC power analyzer at the board's **12 V input**, or an instrumented laboratory supply. The Nexys Video is externally powered. A USB meter on the programming cable cannot establish whole-board energy. [Digilent reference manual, p. 5](https://digilent.com/reference/_media/nexys-video%3Anexys_video_rm.pdf#page=5)

Measure:

- Configured idle power for each image.
- Active inference power.
- Continuous, verified inference over long measurement windows.
- Gross energy per generated character.
- Idle-subtracted energy per generated character.
- Complete request energy including communication.
- Measurement uncertainty, sampling frequency and instrument accuracy.

\[
E_{\mathrm{gross/char}}=
\frac{\int_{t_0}^{t_1} V(t)I(t)\,dt}{N_{\mathrm{verified\ chars}}}
\]

\[
E_{\mathrm{incremental/char}}=
\frac{\int_{t_0}^{t_1}V(t)I(t)\,dt-P_{\mathrm{idle}}(t_1-t_0)}
{N_{\mathrm{verified\ chars}}}.
\]

Use matched thermal conditions, alternating image order, a warm-up period and repeated workload windows. Synchronize analyzer timestamps with the benchmark interval. If a meter cannot resolve short requests reliably, aggregate many verified requests within each measurement window.

Publish uncertainty and the measurement boundary. Whole-board DC energy includes components beyond the FPGA fabric.

## 2.13 Model quality

The paired held-out claim needs independent reconstruction.

`model/dataset_tinystories.py:89–116` builds its corpus from the training stream. `model/val_windows.py:17–44` requests a smaller prefix, creating a serious overlap risk.

The new evaluation should:

1. Pin the [TinyStories dataset](https://huggingface.co/datasets/roneneldan/TinyStories) revision.
2. Separate stories before concatenation.
3. Preserve normalized story hashes and train/validation membership.
4. Detect exact and near-duplicate overlap after vocabulary folding.
5. Evaluate a substantially larger fixed validation set, targeting at least 100,000 next-character predictions across independent stories.
6. Evaluate identical examples through the full-precision baseline, original latent QAT model, frozen export, integer reference and Q16 twin.
7. Report BPC, top-1 agreement, logit errors in correctly scaled units and uncertainty using story-level resampling.

If the original latent model or exact historical training split cannot be recovered, label those historical comparisons appropriately and perform a new fully reproducible training series. Bind any new physical experiment to the checkpoint it actually uses.

Use the primary and sparse checkpoints to study the relationship among weight distribution, quality and mapper behavior. Synthetic sparsity experiments test physical sensitivity and make no language-quality claims.

## 2.14 Prior-work positioning

Replace the current heterogeneous speed-ranking table in `paper/main.tex:132–156` with an architectural comparison.

| Research family | Essential works | Question the paper must answer |
|---|---|---|
| Immutable ternary computation | [Tridgell et al., Unrolling Ternary Neural Networks, TRETS 2019](https://arxiv.org/abs/1909.04509) | What does a folded, addressed architecture achieve relative to fully specialized computation? |
| FPGA weight-dependent tables | [Table-Lookup MAC](https://arxiv.org/abs/2403.11414) | What is stored in the table, which signals index it, and how are congestion and sharing handled? |
| Heterogeneous storage | [Trading BRAM for LUTs](https://arxiv.org/abs/2611.32288), [Memory-Efficient Dataflow Inference](https://arxiv.org/abs/2011.07317) | How does our predicted allocation differ from hybrid bit assignment and memory packing? |
| Streaming neural hardware | [FINN](https://arxiv.org/abs/1612.07119), FINN-R, hls4ml | How do folding, RAM selection and consumer scheduling affect implementation cost? |
| Learned LUT functions | [LogicNets](https://arxiv.org/abs/2004.03021), [PolyLUT](https://arxiv.org/abs/2309.02334), [NullaNet Tiny](https://arxiv.org/abs/2104.05421), LUTNet | How does addressed weight storage differ from learning the LUT's Boolean function? |
| Ternary accelerator generation | [Geens et al.](https://arxiv.org/abs/2604.25183), [TENET](https://arxiv.org/abs/2509.13765) | What additional information is learned from FPGA physical occupancy and integrated consumers? |
| Transformer FPGA implementations | [TeLLMe v2](https://arxiv.org/abs/2510.15926), [TerEffic v2](https://arxiv.org/abs/2502.16473v2), [PENSA](https://arxiv.org/abs/2611.10648) | Where do weights reside, which operations execute on-chip, and which throughput boundaries are measured? |
| Open character transformers | [gateGPT](https://github.com/fguzman82/gateGPT), [ZyboGPT](https://github.com/mpai17/ZyboGPT) | What additional architecture and mapping evidence do we supply beyond existing board implementations? |
| ROM-based silicon | [Ankhdjet](https://arxiv.org/abs/2608.26206), [BitROM](https://arxiv.org/abs/2509.08542), [TOM](https://arxiv.org/abs/2602.20662), [Baked-Weights](https://github.com/Geometrically/baked-weights) | How do mask programming, compute-in-ROM and configurable FPGA storage differ? |
| Commercial motivation | [Taalas HC1](https://taalas.com/products/) | What motivates immutability, and which vendor-reported details remain outside reproducible comparison? |

Also cover classical distributed arithmetic and constant-coefficient adder graphs. Reviewers familiar with these techniques will expect a direct explanation of the differences.

The bibliography should distinguish peer-reviewed publications, preprints, repository descriptions and vendor claims.

A particularly strong improvement would be an independently implemented, mathematically equivalent constant-coefficient arithmetic baseline and a compressed BRAM baseline inspired by the closest prior approaches.

## 2.15 Paper and artifact structure

### Proposed eight-page body

| Section | Page budget |
|---|---:|
| Motivation, research question and contributions | 0.65 |
| Closest prior work and architectural taxonomy | 0.85 |
| Storage mappings and parallel computation | 1.15 |
| Physical model, device fraction and mapping algorithm | 1.30 |
| Experimental methodology and correctness | 0.85 |
| Storage, consumer and routing experiments | 1.55 |
| Integrated design, Vivado and board evaluation | 1.25 |
| Limitations and conclusion | 0.40 |
| **Total** | **8.00** |

Adjust to the actual venue CFP.

### Principal figures

1. **Architecture diagram** showing storage organizations, selection networks and parallel consumers.
2. **Phase diagram** of observed best feasible storage style versus P and depth.
3. **Resource composition** showing physical occupancy, BRAM and SLICEM scarcity.
4. **Prediction versus observation** on withheld configurations with uncertainty.
5. **Consumer-bound and locality study** identifying the architectural bottleneck.
6. **Integrated implementation frontier** showing throughput, device fraction and energy.
7. **Board validation and timing table** including provenance and exact-logit coverage.

### Artifact requirements

Extend `docs/ARTIFACT.md`, `scripts/artifact_quick.py`, `scripts/verify_receipts.py` and the existing artifact CI.

Provide:

- A pinned source release and third-party license inventory.
- A clean-machine quick reproduction.
- A complete, serialized open-tool implementation recipe.
- Separate Vivado reproduction instructions and release requirements.
- Versioned experiment manifests and schema validators.
- Machine-readable results, censored attempts and failure classifications.
- One-command regeneration of every main-paper figure.
- Sanitized board captures and power traces.
- Checkpoint, generated-image and bitstream hashes.
- Anonymous review bundle and a permanent archival release when permitted.

An independent researcher should reproduce representative results from the artifact before submission.

---

# 3. What reviewers would still attack, and how we pre-empt each attack

| Reviewer attack | Evidence or intervention required |
|---|---|
| **“Fixed weights in FPGA LUTs are old.”** | Establish novelty through the predictive allocation method, controlled physical comparisons, blind validation and integrated architectural intervention. |
| **“This is simply distributed arithmetic.”** | Show precisely what indexes each table, what it outputs, whether coefficients or partial sums are stored, and compare a real specialized arithmetic baseline. |
| **“Your LUT arm never implemented LUT6_2.”** | Reachable-instance census, decoded initialization, connectivity assertions and post-synthesis functional checks. |
| **“You replicated the LUT memory while banking BRAM efficiently.”** | Identical logical organization and useful read contract across technologies. Report every physical replication factor. |
| **“Your MAC uses activations from the wrong cycle.”** | Consecutive independent transactions, valid-aware scoreboard, reset and stall tests, and a regression that reproduces the original defect. |
| **“The microbenchmark has little relevance to the transformer.”** | Complete projection evaluation and matched integrated P1/P>1 variants. |
| **“The small macro happens to waste BRAM.”** | Depth sweeps through realistic complete projections, layers and full-model storage. |
| **“Your BRAM baseline uses an inefficient encoding.”** | Compare two-bit matched storage and a separate dense ternary packing implementation including decoder cost. |
| **“Your headline area metric is invented to favor LUTs.”** | Publish the complete utilization vector, physical counting algorithm, raw resource tables, sensitivity analysis and throughput-constrained Pareto results. |
| **“Your model fits the tested configurations and predicts nothing.”** | Preregister held-out configuration groups, freeze parameters and evaluate decision regret against simple heuristics. |
| **“Routed results depend on placement luck.”** | Matched seeds, more replication near boundaries, raw per-seed results and closure rates. |
| **“The result is an openXC7 artifact.”** | Native Vivado implementations, actual primitive audits and explicit treatment of cross-tool disagreements. |
| **“The proposed locality optimization is only an address rewrite.”** | Demonstrate physically distinct selector structures, placement distance, fanout, critical-path and congestion changes. |
| **“The optimizer ignores interactions among shared hardware.”** | Integrated builds, prediction residuals and empirical verification of the chosen hybrid implementation. |
| **“Your paper describes a tiny, low-quality language model.”** | Correct held-out evaluation, frozen-export fidelity, multiple weight distributions, explicit workload limits and architecture-level generalization tests. |
| **“Evaluation examples overlap training.”** | Revision-pinned story manifests, disjointness checks and independently reproducible evaluation windows. |
| **“The bitstream might contain another checkpoint.”** | Complete parent-hash chain, mapped-ROM validation, FASM or implemented-design validation, and capture tied to the actual programmed file. |
| **“UART dominates the performance measurement.”** | Independent hardware cycle counters, full-logit and benchmark modes, communication-inclusive results and exact output validation. |
| **“Board energy is actually a software estimate.”** | Logged 12 V DC voltage/current measurements, calibrated instrumentation, repeated verified inference and published uncertainty. |
| **“Failed routes have disappeared from the comparison.”** | Publish the full planned matrix and every outcome. Preserve censored points and timing misses. |
| **“The divider conclusion changes two things at once.”** | Complete same-series factorial, treatment-collapse analysis or explicitly bounded conclusions. |
| **“This private repository cannot support reproducibility.”** | Anonymous artifact, independently exercised instructions, reproducible figures and an owner-approved release plan. |
| **“The ASIC, ECP5 and Artix evidence is incomparable.”** | Keep the main quantitative question on Artix-7. Preserve precisely qualified historical ASIC and ECP5 results in the artifact. |

The most important external-validity improvement is a successful transfer test to another device or FPGA family.

The most important novelty improvement is demonstrating that the proposed mapper makes better implementation decisions on previously unseen workloads.

---

# 4. Work breakdown: parallel work packages

## 4.1 Responsibility model

| Role | Responsibility |
|---|---|
| **Saurabh Gupta** | Research owner, scientific decisions, laboratory execution, author coordination and submission |
| **Main assistant / orchestrator** | Dispatch, dependency management, integration sequencing, box reservations and evidence tracking |
| **Codex** | Architecture specification, experimental methodology, PR design review, model review and final technical audit |
| **Claude** | Independent second opinion, adversarial correctness review and simulated conference review |
| **Cursor cloud builders** | RTL, Python, scripts, tests, documentation, analysis and manuscript implementation |
| **Box executor** | Serialized, supervised heavy Yosys/nextpnr work |
| **External Vivado host owner** | Independent implementation series under the vendor toolchain |
| **IITB professor / research mentor** | Novelty assessment, methodology criticism, interpretation and publication guidance |
| **Laboratory engineer or experienced researcher** | Board identification, instrument selection and measurement-quality review |
| **Independent reproducer** | Clean-machine artifact validation without relying on the builders' local environment |

Codex remains the architect and reviewer. Claude should receive the evidence and specification independently before seeing Codex's final review conclusions.

## 4.2 Work-package register

Durations are **projected** engineering estimates. Box durations are scheduling allocations or proposed caps until the corrected pilot establishes actual throughput.

| ID | Goal and owner | Inputs → deliverable | Acceptance criterion | Dependencies | Duration | Box slot |
|---|---|---|---|---|---:|---|
| W00 | Orchestrator — establish control | Review, status → experiment register and ownership | Every deliverable has an owner and gate | — | 3–5 h | No |
| W01 | Cloud — claims correction | Paper, README, pitch, receipts → evidence-consistent draft | No unsupported board or causal claims | — | 6–10 h | No |
| W02 | Cloud — safe programming | Host and board docs → volatile programmer | Mock argv and failure-path tests pass | — | 4–8 h | No |
| W03 | Codex + Claude — specification | Existing specs → approved experiment contract | G0 signed off | W00 | 1–2 days | No |
| W04 | Cloud — streaming datapath | W03 → valid-aligned MAC and scoreboard | Independent transaction testing passes | W03 | 2–4 days | No |
| W05 | Cloud — explicit storage | W03 → real LUT6_2 and inferred logic emitters | Structural and functional tests pass | W03 | 2–4 days | No |
| W06 | Cloud — memory families | W03 → aligned BRAM/LUTRAM and unaligned adapters | Correct word geometry and no unintended ports | W03 | 2–4 days | No |
| W07 | Cloud — experiment infrastructure | Queue and receipts → versioned runner | Fresh attempts, clock parsing, kill-path receipts | W03 | 3–5 days | No |
| W08 | Cloud — BEL census | Placement schema → physical metric implementation | Full reconciliation on fixtures and accepted real samples | W03 | 3–5 days | No |
| W09 | Cloud — pack factorial | Existing runner → repaired analysis and synthesis recipe | All contrast and missing-cell tests pass | W03, W07 | 3–5 days | No |
| W10 | Cloud — checkpoint and INIT binding | Generated model and receipts → end-to-end identity chain | Negative substitution tests fail closed | W03, W07 | 4–7 days | No |
| W11 | Cloud — model evaluation | Dataset and checkpoints → disjoint paired evaluation | Verified split and numerical-fidelity report | W03 | 4–10 days | No |
| W12 | Cloud — board path | UART, clock, reset → qualified interfaces and counters | Exact no-reset simulations and protocol tests | W02, W03 | 5–8 days | No |
| W13 | Cloud — Vivado flow | Existing Tcl → equivalent scripted implementation | Manifest-driven filesets and complete reports | W03, W05–07 | 3–5 days | No |
| W14 | Cloud — bibliography | References and papers → verified evidence matrix | Every citation and quantitative assertion audited | — | 3–5 days | No |
| W15 | Cloud — projection engine | W04–06 → parameterized P-wide integration | All three projection shapes and full-model simulations | W03–06 | 7–12 days | No |
| W16 | Cloud — physical model | W03, W08 → structural model and validation harness | Correct geometry and sealed test partition | W03, W08 | 5–8 days | No |
| W17 | Box — structural pilot | Corrected frozen RTL → pilot receipts | P8 BRAM, LUT6_2 census and legal routes | W04–08, W10 | 1–2 days | **Yes** |
| W18 | Box — aligned sweep | Verified pilot → primary calibration grid | Matched, traceable results with seed coverage | W17 | 5–10 days reserved | **Yes** |
| W19 | Box — mechanism study | W09 → factorial and controls | Correct effects or explicit censoring | W09, W17 | 2–4 days reserved | **Yes** |
| W20 | Box — independent validation | Sealed predictions → depth, sparsity, consumer and locality results | Held-out cases retained intact | W16–18 | 5–10 days reserved | **Yes** |
| W21 | External host — Vivado | W13 → full independent implementation series | Storage realization and implementation-stage results | W13, W17 | 2–4 weeks elapsed | No |
| W22 | Cloud — mapping optimizer | Model and calibration → automatic assignment | Beats or accurately characterizes uniform heuristics | W15, W16, W18 | 1–2 weeks | No |
| W23 | Box — integrated implementations | Frozen full core → P1/P>1 routes | Matched implementations, complete timing and identity records | W10, W12, W15, W17 | 3–4 weeks reserved | **Yes** |
| W24 | User + lab — smoke session | Approved bring-up image → physical capture | Exact signature, echo, clock and programmer evidence | W02, W10, W12 | 45–60 min | No |
| W25 | Box / external host — final images | W24 receipt and qualified routes → bound bitstreams | Exact parent chain, implementation validity, correct file hashes | W21, W23, W24 | 1–3 days reserved | **Yes**, if open flow |
| W26 | User + lab — hardware evaluation | W25 → board, cycle and DC evidence | Exact goldens and repeatable instrumented measurements | W24–25 | 2–3 h + preparation | No |
| W27 | Cloud — paper and artifact | Accepted receipts → manuscript, tables and reproducible release | All figures regenerated from evidence | W01, W07, W14, rolling results | 3–5 weeks elapsed | No |
| W28 | Independent reproducer | Anonymous bundle → reproduction report | Fresh-machine quick path and selected full checks | W27 | 3–5 days | No, separate host |
| W29 | Codex + Claude — final reviews | Complete manuscript, artifact and claims → two reports | No unresolved correctness blockers | W20–28 | 4–7 days | No |
| W30 | User — submit | Approved manuscript → submission confirmation | Authors, conflicts, formatting and policies verified | W29 | 1–2 days | No |

## 4.3 Integration and review gates

### Gate A — Before new experimental data collection

Codex reviews the interface, layout, seed hierarchy, resource accounting and planned matrix. Claude attempts to find architectural asymmetries and invalid counterexamples.

Required deliverables:

- Approved specification.
- Independent reference model.
- Passing streaming regressions.
- Verified receipt parser.
- Negative tests for stale results and missing tokens.
- Explicitly separated historical receipts.

### Gate B — After the first corrected pilot

Codex independently checks the mapped structure and physical census. Claude challenges whether every implementation is delivering equivalent computation and information bandwidth.

Release the broader sweep only after both reviewers accept the corrected comparison.

### Gate C — Before bulk full-model implementation

Review:

- P-wide projection equivalence.
- Numerical boundaries.
- Generated filesets.
- Memory inference.
- Clock/reset semantics.
- Estimated box resource demand.
- Full-model storage assignment.
- Vivado preflight.
- Checkpoint identity.

This prevents an expensive route from becoming invalid because an upstream RTL or test assumption changed.

### Gate D — Before programming anything in the lab

Codex and Claude independently review the programmer, bitstream manifest, board part, XDC, clock qualification, smoke gate, numerical goldens and measurement plan.

Any unresolved wrong-image or persistent-programming risk blocks the session.

### Gate E — Before writing conclusions

Build the central figures from accepted receipts. Include the failed and censored population alongside completed experiments.

Write the results section after the figures and numerical tables have been independently verified.

## 4.4 Box operating discipline

The box remains a scarce serial resource.

- The live Nexys job retains exclusive use until its existing executor confirms completion.
- No additional inspection or intervention is requested for that protected process.
- Freeze `fpga/` changes while the current box P&R is running, consistent with AGENTS.md. Cloud agents can prepare specifications, review notes, independent reference code outside that path and proposed patches in the meantime.
- Use one machine-wide exclusive heavy-job lock spanning all worktrees and runners.
- Default memory budget is 9 GiB RSS plus swap per job. The 12 GiB exception applies only to qualified Nexys jobs when the box is otherwise idle.
- Install resource limits before launching the tool.
- Use detached, timed jobs with a real executable, a recorded process group and an independent supervisor.
- Store per-stage wall time, peak RSS, memory-cap outcome, command line and exit status.
- Create immutable attempt directories and preserve a small, verified evidence package outside ephemeral system storage.
- Keep generated ROMs, netlists and complete run directories outside Git.
- Validate toolchain and chipdb identity after every machine replacement.
- Do not start a new run while the previous job's descendants are unresolved.

A full filesystem is another failure mode. Before bulk sweeps, establish an approved external archive and retention policy for large intermediate artifacts.

## 4.5 Git and dispatch discipline

Follow [ADR-026](docs/decisions.md).

Use isolated **local working branches** named `work/paper-<ID>-<slug>` for parallel development. The orchestrator integrates completed changes sequentially through the permanent remote branch `cursor/ternary-mask-rom-asic-1e3b`, pulling first, opening or reusing a PR into `main`, waiting for green CI and merging with a merge commit.

Do not allow several agents to independently push competing versions of the permanent branch.

Every change includes:

- Updated `docs/status.md`, including its date and next steps.
- Appended `docs/history.md`.
- New `docs/lessons-learned.md` entries for discovered problems.
- A new ADR for new design choices.
- Run records in `docs/fpga-flow.md` when applicable.

Assign shared files to one integrating builder at a time. This particularly affects `fpga/p_storage/emit.py`, `fpga/rtl/chip_core.sv`, the queue runner and manuscript.

---

# 5. Critical-path schedule with calendar dates

All dates are proposed in IST. The schedule assumes the corrected pilot can begin in late December and that a separate Vivado host is secured.

## 5.1 Calendar

| Dates | Cloud and architecture work | Single box EDA slot | Other host, user and laboratory work |
|---|---|---|---|
| **13–16 Dec 2026** | Claims correction, literature audit, experiment specification, independent reference planning | Existing Nexys reservation exclusively. Wait for executor handoff | Identify Vivado host and board custodian. Prepare account and equipment checklist |
| **17–23 Dec** | After route-release clearance, implement storage, streaming, queue, provenance, board interfaces, evaluation and BEL tooling in parallel | Hold for qualified pilot. Archive previous outcome through its designated executor | Host preparation, device and license verification |
| **24–25 Dec** | Pilot review and regression triage | P8 BRAM first, explicit INIT checks, representative P1/P32/P128 routes, bring-up implementation | Vivado pilot from equivalent source manifest |
| **26–28 Dec** | Correct pilot defects, freeze primary experiment revision, G1 | Controlled reruns following fixes | Mock lab walkthrough and instrument requirement check |
| **29 Dec–7 Jan 2027** | Model calibration software, projection integration, baseline development, first manuscript rewrite | Primary aligned calibration sweep, one job at a time | Vivado aligned series and cross-tool discrepancy analysis |
| **8–11 Jan** | Freeze held-out predictions, review factorial controls and integration | Lean factorial controls and quartet, capped and serialized | Independent Vivado factorial checks where useful |
| **12–18 Jan** | G2, consumer-bound model, hybrid mapping algorithm, full-model regression freeze | Held-out depth, unaligned, sparsity, consumer and locality experiments | Vivado larger-depth and integrated pilot builds |
| **19–31 Jan** | Analysis of completed experiments, sealed prediction evaluation, paper figures | Prioritized matched P1 and P>1 full-model attempts | Vivado full implementations. Professor approach once the readiness packet passes review |
| **1–12 Feb** | Optimization decisions, cross-tool analysis, artifact dry runs | Additional matched full-model variants, decisive seeds, model-selected implementation and contingency | Vivado replication, final equipment booking, independent lab rehearsal |
| **13–14 Feb** | G4 hardware-readiness review | Reserved for necessary final qualification | Confirm exact image inventory and logistics |
| **15 Feb** | Review physical smoke capture | Reserved for post-smoke work | **Lab session 1**, approximately one hour |
| **16–19 Feb** | Verify bitstream chain and board candidate manifests | Approved final bitstream generation and validation | Vivado final images and host-side package verification |
| **20–21 Feb** | Independent software rehearsal, capture-schema and power-analysis checks | Qualification contingency | Pack laptop, cables, meter and recovery materials |
| **22 Feb** | Evidence ingestion and automated numerical comparison | No scheduled heavy job | **Lab session 2**, approximately two to three hours |
| **23–26 Feb** | Resolve discrepancies, quantify uncertainty, freeze evidence | Rebuild only if a material verification problem requires it | Reserve 25–26 Feb for a short return visit if necessary |
| **27 Feb–4 Mar** | Full results, figures, manuscript integration and anonymous artifact | Reserved independent reproduction of selected accepted configurations | Human technical review and artifact reproduction |
| **5–8 Mar** | Independent Codex and Claude reviews, G6 | No speculative experiments | Author approval and venue policy review |
| **9–10 Mar** | Abstract and contribution lock | — | Submit abstract if the official window is open |
| **11–15 Mar** | Final manuscript, references, figure legibility, anonymity and artifact repairs | — | Professor/mentor final review, author metadata and funding checks |
| **16–19 Mar** | Final claim audit and submission package verification | — | **Target full-paper submission by 19 March** |
| **20 Mar onward** | Rebuttal preparation, artifact completion and independent extension experiments | Scheduled reproduction or additional research | Follow actual venue notification and artifact deadlines |

### Critical path

```text
Approved experimental contract
          ↓
Correct RTL + trustworthy runner + provenance
          ↓
Structural pilot and matched calibration grid
          ↓
Frozen model and withheld predictions
          ↓
Parallel full-model integration
          ↓
Qualified implementation + Vivado cross-check
          ↓
Physical smoke → approved final bitstreams
          ↓
Board correctness + counters + DC energy
          ↓
Evidence freeze → independent reviews → submission
```

Literature, manuscript structure, dataset evaluation, artifact development and external Vivado work proceed alongside this path.

## 5.2 Box capacity and slack

The schedule must be checked against machine capacity, with the pilot supplying actual runtime distributions.

For perspective, completing 468 attempts at a hypothetical average of 150 seconds per attempt requires **19.5 hours projected**, excluding synthesis reuse, larger designs, failures and retries. At ten minutes each, the same attempts require **78 hours projected**.

The larger-depth and full-model experiments are unlikely to follow the small-macro runtime distribution. Forecast them separately.

### Proposed reservation for integrated implementations

From 19 January through 12 February there are **600 calendar hours**.

| Allocation | Projected reservation |
|---|---:|
| Four P1 implementations, up to 38 h each including placement and routing | 152 h |
| Four P>1 implementations, same planning cap | 152 h |
| Four additional matched-seed attempts on decisive configurations | 152 h |
| One model-selected implementation | 38 h |
| Recovery, verification and scheduling slack | 106 h |
| **Total** | **600 h** |

These are capacity reservations, not predicted successful runtimes. The current cap does not establish that every configuration will complete.

Prioritize the matched INIT/BRAM pairs at P1 and P>1 first, allowing the critical hardware comparison to progress while the remaining implementations are collected.

After each pilot family, calculate the updated forecast using measured stage durations, observed failure rates and remaining queue occupancy. If the forecast exceeds the reservation, arrange an additional authorized implementation host or switch venue at the next gate.

### Explicit slack

- Late December contains a repair window before broad experimentation.
- February contains a dedicated hardware recovery window.
- Evidence freeze precedes the internal submission deadline by three weeks.
- External Vivado work has no dependency on the box's heavy-job slot after the initial implementation freeze.
- A missed FPL evidence gate preserves roughly two additional months before the provisional FPT target.

## 5.3 After submission

The actual FPL 2027 notification, rebuttal and camera-ready dates remain unverified.

Proposed post-submission work:

- **22 Mar–16 Apr:** Independent artifact reproduction, additional seeds and robustness studies.
- **19 Apr–14 May:** Second-device validation, broader workload experiments and reviewer-response preparation.
- **By 28 May:** FPT backup package ready if applicable and no overlapping submission remains active.
- **After acceptance:** Apply reviewer corrections, complete author disclosures, archive validated data, publish approved code and prepare the presentation.

---

# 6. What the user personally must do

Most coding, testing and analysis should be delegated. Your personal contribution is especially important for securing physical resources, obtaining independent scientific criticism and interpreting the results responsibly.

## 6.1 Dated personal checklist

| Date | Your action | Required outcome |
|---|---|---|
| **13–15 Dec** | Identify the IITB laboratory custodian informally and request the exact board model, FPGA marking and PCB revision | Confirm Nexys Video XC7A200T-1SBG484C and obtain a revision photograph if possible |
| **13–18 Dec** | Secure an authorized Vivado host or installation permission | Machine with adequate disk/RAM, applicable device support and license |
| **16–20 Dec** | Identify an FPGA architecture mentor and an independent hardware researcher | Someone able to challenge novelty and experimental fairness |
| **By 22 Dec** | Agree on author responsibilities and research ownership | Provisional contributor list, expected contributions and institutional obligations |
| **By 31 Dec** | Check arXiv account and endorsement eligibility | No last-minute account blocker |
| **By 10 Jan** | Confirm access to DC measurement equipment | Suitable inline analyzer or instrumented power supply |
| **20–25 Jan**, conditional on readiness | Approach the professor with the corrected one-page pitch and experiment plan | Approval for two brief sessions or a controlled loan |
| **By 31 Jan** | Reserve laboratory dates and confirm loan conditions | Primary and contingency dates |
| **By 10 Feb** | Confirm physical cables, programmer connection, laptop readiness and meter specifications | A complete, tested bench kit |
| **15 Feb** | Conduct supervised smoke session | Verified bring-up receipt |
| **22 Feb** | Conduct instrumented model session | Complete hardware evidence package |
| **25–26 Feb** | Attend contingency session if necessary | Resolve evidence discrepancies |
| **By 4 Mar** | Finalize authors, contributions, affiliations, conflicts and acknowledgments | Approved submission metadata |
| **By 8 Mar** | Approve manuscript and AI-use disclosure | All authors accept responsibility for the work |
| **By 10 Mar** | Register the abstract under the actual CFP | Submission identifier and verified deadlines |
| **By 19 Mar** | Submit the reviewed paper | Submission confirmation |
| **Upon acceptance** | Arrange registration, travel, institutional permissions and publication charges | Presentation and publication obligations satisfied |

## 6.2 Who can help at IIT Bombay

Two promising starting points based on public research interests are:

- **Prof. Virendra Singh**, whose listed interests include reconfigurable computing and FPGA-based acceleration. He would be a relevant person to approach for an architecture-level critique. [Faculty profile](https://www.cse.iitb.ac.in/~viren/)
- **Prof. Sachin Patkar**, associated with IIT Bombay projects involving FPGA-based design and high-performance computing. He is a potential contact for FPGA implementation and laboratory guidance. [EE research projects](https://www.ee.iitb.ac.in/research/projects/)

The [EE Integrated Circuits and Systems group](https://www.ee.iitb.ac.in/research/ee6/) and [Wadhwani Electronics Laboratory](https://www.ee.iitb.ac.in/~wel_iitb/about-2/index.html) are also reasonable starting points for identifying appropriate facilities and experienced research students.

I have not verified that any particular professor or laboratory possesses a Nexys Video, has spare capacity or is willing to supervise this project.

Approach the professor whose group has the closest combination of technical interest and practical availability. A research student familiar with FPGA measurement can be exceptionally valuable during the final review.

### The ask to make

> I have implemented a small ternary transformer and am studying when immutable weights should occupy FPGA LUTs, distributed memory or block RAM. I have prepared a controlled architecture comparison, simulation regressions and a board-specific implementation. I would value your criticism of the experimental methodology and, if feasible, access to a Nexys Video for two short, pre-prepared measurement sessions. I will bring the complete host environment and use volatile programming only.

Include:

- A one-page corrected technical pitch.
- One preliminary, honestly labelled comparison figure.
- A simulation regression summary.
- The board-specific timing and implementation status.
- A concise session checklist.
- The measurement and board-preservation plan.

Do not offer authorship in exchange for board access. Establish authorship through substantive research contributions and the selected venue's authorship requirements. Acknowledge other assistance appropriately and with permission.

## 6.3 Equipment to arrange

- Exact Nexys Video board and approved original or equivalent supply.
- Appropriate USB connections for programming and UART.
- Laptop with host software already installed.
- Inline voltage/current logger suitable for the 12 V board input, preferably with timestamped export.
- Compatible connectors and a laboratory-approved measurement arrangement.
- Known-good serial connectivity and programmer detection.
- Optional oscilloscope or frequency counter for independent clock observation.
- Offline copies of the approved manifests, bitstreams and golden vectors.
- A clean capture directory and tested analysis scripts.

Prefer a loan covering both sessions if permitted. That would provide more flexibility for measurement replication while minimizing time spent occupying laboratory facilities.

## 6.4 Publication responsibilities

- Monitor the actual FPL and FPT CFPs weekly.
- Confirm page limits, anonymity, artifact policy, conflicts and author registration deadlines.
- Identify funds for conference registration, possible travel, visa expenses and applicable publication charges. Exact amounts are **unverified**.
- Check IITB requirements for intellectual property, public code release and third-party data.
- Maintain an AI-assistance log covering generated RTL, scripts, manuscript content, analysis and review.
- Disclose AI-generated content according to the selected venue's current policy. FCCM's [2027 CFP](https://www.fccm.org/call-for-papers-2027/) explicitly requires disclosure of generated content beyond ordinary editing.

The present `paper/main.tex:486–488` acknowledgment should be reassessed against the final scope of assistance.

---

# 7. First-wave cloud-agent briefs, ready to paste

## 7.1 Dispatch order

The main assistant should dispatch the briefs in coordinated groups.

| Wave | Dispatch | Timing |
|---|---|---|
| 0 | A, I, J and specification review | Immediately |
| 1 | B, C, D, E, F, H, K, L, M | After specification approval and applicable FPGA source-freeze release |
| 2 | G, N, O, P | After interfaces and ownership boundaries are agreed |
| 3 | Integrated verification, model-guided experiments and artifact release | Following corrected pilot review |

While the existing route retains its reservation, builders must respect the repository's FPGA-source freeze. They may prepare independent analyses, specifications, tests outside the protected source area and reviewable patch proposals.

### Required Codex specification — S0

The architect should first approve a new specification titled `docs/specs/immutable-storage-experiment.md`. A cloud documentation builder records the approved specification. Codex reviews it.

Its contents must include:

1. **S0.1 — Scientific hypotheses.** Predictive resource selection, consumer-bound limits, locality and expected falsification conditions.
2. **S0.2 — Canonical representation.** Tensor order, macro mapping, `00/01/10` coding, illegal code handling, logical weight digest and physical image digest.
3. **S0.3 — Access contracts.** Separate aligned and unaligned families, full-word bounds, address units, latency, II, valid, ready, stalls and reset.
4. **S0.4 — Computation.** Output-parallel primary schedule, transposed input-parallel secondary schedule, accumulation widths and complete projection behavior.
5. **S0.5 — Implementations.** Explicit LUT6_2, behavioral logic, distributed RAM, synchronous BRAM, dynamic control, constant arithmetic, dense packing and hybrid storage.
6. **S0.6 — Experiment matrix.** Widths, depths, image selection, seed hierarchy, clock targets, resource reservations, sweep selection and predeclared holdouts.
7. **S0.7 — Physical metrics.** BEL accounting, \(DF_{\max}\), useful throughput, comparator eligibility, uncertainty and prediction regret.
8. **S0.8 — Receipt schema.** Attempt identity, stage validity, independent timing and failure classifications, provenance and stale-data protection.
9. **S0.9 — Board qualification.** Clock/reset checks, volatile programming, smoke and model gates, goldens, cycle measurement and DC power protocol.
10. **S0.10 — Reporting.** Evidence labels, historical separation, missing observations, publication claims and artifact requirements.

This supersedes conflicting experimental assumptions in `docs/specs/p-sweep-storage.md`, `docs/specs/crossover-hypothesis.md` and the existing cost model. Preserve the older decisions through an appended ADR explaining the revision.

The following briefs are deliberately independent and include their operating constraints so they can be pasted into separate sessions.

---

## Brief A — Correct paper, README, pitch and evidence claims

> Work in private repo `saurabh4269/taalas-sim`, from current `main` after `ceecf91`. Use local branch `work/paper-A-claims`. Follow AGENTS.md and coordinate integration through the permanent `cursor/ternary-mask-rom-asic-1e3b` branch under ADR-026. No heavy EDA, no board programming, no inspection of the live Nexys route or `runs/fpga/full`. Respect the FPGA source freeze. Require green CI, update `docs/status.md` with its date and next steps, append history, lessons and applicable ADRs.
>
> Read `reviews/astra-6.3-review-2026-12-12.md`, especially the reconciled actions and honesty audit. Correct `paper/main.tex`, both model-quality sections, README, current status and relevant figure captions. Remove unsupported board execution, completed matched comparisons, factorial attribution, held-out quality claims and priority claims. Distinguish historical FBG676 results from current SBG484 inventory. Remove stale corpus claims and incorrect measured labels for simulation, STA and projected energy.
>
> Prepare a matching replacement patch for `/workspace/taalas-research/pitch/lab-pitch.tex` if available, otherwise supply the proposed text separately. Correct the 12 V instrumentation requirement, board revision and physical-LUT terminology.
>
> Acceptance requires consistent measured-software, measured-EDA, simulated, projected, pre-route and nextpnr-timed labels. Failed and censored outcomes remain explicit. Build named and anonymous papers, run evidence lint and deliver a concise claim-to-source audit.

## Brief B — Volatile-only programming and laboratory safety

> Work in `saurabh4269/taalas-sim` on local branch `work/paper-B-sram`. Follow AGENTS.md, ADR-026 and integrate through the permanent cursor branch with green CI. Wait for FPGA source-freeze clearance before editing `fpga/`. Run no heavy EDA or hardware operations. Never inspect the live route or `runs/fpga/full`. Update `docs/status.md`, its date, history, lessons and applicable ADRs. Preserve measured, simulated, projected and nextpnr-timed labels.
>
> Correct the persistent-programming hazard in `fpga/host/chip_uart_host.py:363–386`, `fpga/host/nexys_video_smoke.sh`, `fpga/host/taalas_board.sh`, `docs/box-run-queue.md` and all current programming instructions. The approved openFPGALoader invocation for the borrowed board must use `-b nexysVideo -m` with the explicitly validated bitstream. The [programmer reference](https://manpages.debian.org/testing/openfpgaloader/openFPGALoader.1.en.html) distinguishes SRAM from flash programming.
>
> Eliminate silent success when a programmer, bitstream or UART is missing. Route all available backends through common identity and permission checks. Restrict the smoke exception to an identified approved bring-up image. Require a nonempty capture ID and matching smoke bitstream digest.
>
> Deliver mock tests checking exact subprocess arguments, absent equipment, wrong image, incorrect target, failed programmer exit and malformed smoke receipts. Acceptance requires that no ordinary laboratory command can request persistent flash programming or report a successful physical test without physical evidence.

## Brief C — Fix streaming P-wide MAC correctness

> Work in `saurabh4269/taalas-sim` on local branch `work/paper-C-streaming`. Require approved Codex specification S0.2–S0.4 and FPGA source-freeze release first. Follow AGENTS.md and ADR-026, with green CI and updates to `docs/status.md`, history, lessons and relevant ADRs. No box EDA, no live-route inspection and no `runs/fpga/full` access. Label all functional tests simulated and preserve the full honesty vocabulary.
>
> Repair `fpga/rtl/weight_unit_p.sv`, `ternary_mac_p.sv`, the corresponding testbenches and generated OOC integration. The current implementation combines registered weights with an undelayed activation vector and leaves valid high permanently. Register activations and transaction metadata alongside the memory response. Implement explicit reset and validity propagation. Freeze the entire pipeline consistently when backpressure is supported.
>
> Build an independent scoreboard that decodes canonical weights independently of the DUT. Send different addresses and activation vectors on every cycle. Include bubbles, randomized stalls, resets during traffic, signed extrema, alternating signs, all-zero images, first/last legal addresses and long consecutive transactions. Sample after nonblocking assignments settle.
>
> Preserve the scalar reduction path as the input-parallel experiment. Implement or expose the valid-aligned output-parallel interface required by S0. Acceptance requires a regression demonstrating the original defect, followed by passing simulated results for P=1,2,4,8,16,32,64,128. Coordinate generated-wrapper edits with Brief D.

## Brief D — Implement genuine explicit LUT6_2 storage

> Work in `saurabh4269/taalas-sim`, local branch `work/paper-D-explicit-init`. Require Codex S0.2–S0.5 and FPGA source-freeze release. Follow AGENTS.md and integrate under ADR-026 with green CI. Update `docs/status.md`, history, lessons and the relevant ADR. Do not execute heavy EDA on the box, inspect the live route, access `runs/fpga/full` or commit generated ROM images. Keep simulated, projected, measured-EDA and nextpnr-timed evidence distinct.
>
> Repair `fpga/p_storage/emit.py`, `fpga/rtl/lut6_trit_cell.sv` and associated tests. The existing generated LUT implementation selects a behavioral wrapper and replicates the complete narrow reader per lane. Generate a word-packed explicit `LUT6_2` implementation using the verified encoding in `fpga/gen_model.py`. For word depth D, generate P × ceil(D/32) paired leaves for the defined aligned organization, with selectors only where required. Tie I5 high correctly and preserve O5/O6 bit-plane ordering.
>
> Keep a separately named `logic_inferred` behavioral baseline. Do not silently substitute one family for another. Simulate the exact synthesis sources and defines with validated primitive semantics. Add reachable-hierarchy, leaf-count, address-pin, tie and INIT-content assertions for subsequent synthesis.
>
> Acceptance requires exhaustive legal-address checks for small configurations, randomized larger configurations, mutation tests, distinct storage-family identities and a deferred box structural audit. Own the emitter file and coordinate changes from Briefs C and E.

## Brief E — Synchronous BRAM, LUTRAM and matched unaligned reads

> Work in `saurabh4269/taalas-sim` on `work/paper-E-memory`. Require Codex S0.2–S0.5 and clearance of the FPGA source freeze. Follow AGENTS.md, ADR-026 and green-CI integration. Update `docs/status.md`, history, lessons and applicable ADRs. No box synthesis or P&R, no live-route inspection and no `runs/fpga/full` access. Label functional verification simulated. Leave actual mapping unverified until a successful EDA receipt exists.
>
> Replace the BRAM implementation in `fpga/rtl/weight_storage_mem_p.sv` with aligned, exactly sized packed words and a directly registered synchronous output. For the primary experiment use a word address and `trit_pack <= mem[word_addr]`. Remove the feedback dummy write and the pre-register variable shifter from BRAM. Keep any LUTRAM-specific inference mechanism isolated and documented. Add explicit width banking where necessary.
>
> Implement the secondary unaligned experiment with registered adjacent-word reads, registered shift metadata and a matched alignment stage. Support even/odd banking if needed. Ensure identical legal-address semantics across every style. Coordinate packed-image generation with Brief D.
>
> Deliver exact-source simulations, independent expected data, boundary tests, primitive inventory assertions and a staged P8 synthesis preflight for later box execution. Acceptance requires zero functional mismatches, no unintended third read port, no silent LUT fallback and a documented expansion sequence of P8, P32, P64 and P128. The P8 RAMB mapping confirmation remains a box review gate.

## Brief F — Repair sweep timing, receipts and historical recovery

> Work in `saurabh4269/taalas-sim` on `work/paper-F-receipts`, using approved Codex S0.6–S0.8. Respect AGENTS.md and the FPGA source freeze. Integrate under ADR-026 only after green CI. Update `docs/status.md`, history, lessons, the receipt specification and applicable ADRs. Run no heavy EDA, inspect no live process and never access `runs/fpga/full`.
>
> Repair `fpga/box_queue/run_storage_width.sh`, `fpga/p_storage/write_receipt.py`, `fpga/box_queue/route_log.py`, `fpga/parse_xilinx_stat.py` and `eval/receipts.py`. Add `--timing-allow-fail`, explicit seed handling and MHz conversion `1000.0/CLK_NS`, with an equivalent generated XDC constraint. Record stage exits independently. Parse actual router2 completion, zero overuse, architecture failures and final clock reports.
>
> Emit `route_completed`, `route_legal`, `timing_met`, `failure_class`, target and routed frequency, stage-specific wall/RSS and immutable attempt identity. Count distributed RAM and SRL primitives. Distinguish measured EDA, simulated, projected and nextpnr-timed metrics.
>
> Deliver a reproducible historical migration using committed receipts and separately supplied authorized archives. The review identifies eleven timing misses among sixteen completed routes. Recover only independently supported cases, preserve raw exits and keep four BRAM mapping failures censored. Never fabricate unavailable log evidence. Acceptance requires fixtures covering false success, placement-only reports, timing misses, mixed attempts and stale files.

## Brief G — Repair the divider × I5 pack factorial

> Work in `saurabh4269/taalas-sim`, local branch `work/paper-G-factorial`. Require approved Codex S0.8 and read `docs/specs/pack-factorial.md`, especially R-B8 through R-B16. Follow AGENTS.md, ADR-026, FPGA source-freeze restrictions, green CI and mandatory status/history/lessons/ADR updates. No heavy box jobs, protected route inspection or `runs/fpga/full` access.
>
> Repair `fpga/box_queue/analyze_pack_factorial.py`, `run_pack_matrix.sh` and `pack_receipt.py`. Replace filename-based presence with stage-validity checks. Preserve valid zeros. Implement the exact R-B11 contrasts, including correct signs and both I5 levels. Suppress contrasts with missing required cells. Regenerate the historical summary as incomplete with zero valid full-chip cells.
>
> Use one SBG484-qualified series, common source base, controlled divider switch, explicitly verified I5 treatments and frozen weight digests. Replace the wholesale historical RTL swap. Prepare one common lean synthesis recipe stopping before `map_luts`, preserving technology primitives and mapping eligible generic logic with ordinary ABC. Verify [Yosys selection semantics](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/more_scripting/selections.html) so `%n` operates on the intended combined set.
>
> Deliver synthetic fixtures, missing-cell and stale-receipt tests, controlled source diffs, functional equivalence tests and deferred commands for the four controls and matched quartet. Report measured EDA only for valid completed stages. Label other outcomes simulated, projected, nextpnr-timed or censored as appropriate.

## Brief H — Physical BEL census and normalized device fraction

> Work in `saurabh4269/taalas-sim` on `work/paper-H-device-fraction`. Require Codex S0.7–S0.8 and `docs/specs/pack-factorial.md` R-B3 through R-B7. Follow AGENTS.md, the active FPGA source freeze, ADR-026, green CI and mandatory updates to `docs/status.md`, history, lessons and ADRs. No heavy EDA, no live-route inspection and no `runs/fpga/full` access.
>
> Extend `fpga/box_queue/bel.py`, `parse_bel.py` and attribution tooling to recognize placed split `SLICE_LUTX` cells, physical A/B/C/D positions, distributed RAM and SRL modes, FFs, CARRY4, DSP and RAMB18/36 occupancy. Require actual placed/routed bindings. Preserve pack-only counts separately. Count co-located A5/A6 once. Separate same-source pairs from unrelated sharing and retain unresolved attribution.
>
> Implement the six-coordinate device utilization vector and `DF_max`, reporting SLICEM-required positions against 46,200, general LUT positions against 134,600 and BRAM36 equivalents against 365. Include coverage, denominator and device/version metadata.
>
> Deliver deterministic fixtures for paired, separated, mixed, empty, partial and contradictory bindings. Acceptance requires complete binding coverage for physical totals, reconciliation with implementation counts, at least 95% known-source coverage for category contrasts, correct zero/null handling and reproducible output. Physical counts are measured EDA when verified. Metric calculations are derived from those counts.

## Brief I — Bibliography reconstruction and novelty audit

> Work in `saurabh4269/taalas-sim` on `work/paper-I-literature`. Follow AGENTS.md and ADR-026. Require green CI and update `docs/status.md`, history, lessons and relevant ADRs. No EDA, no hardware operations, no live Nexys inspection and no `runs/fpga/full` access. Use the full measured/simulated/projected/nextpnr-timed vocabulary and identify external author-reported results separately.
>
> Audit `paper/refs.bib`, `paper/main.tex:69–156`, `paper/citation_audit_fccm.md` and related-work notes against primary papers and authoritative bibliographic metadata. Repair the six confirmed errors involving [TreeLUT](https://arxiv.org/abs/2501.01511), [DWN](https://arxiv.org/abs/2410.11112), [LUT-LLM](https://arxiv.org/abs/2511.06174), [LEAF](https://arxiv.org/abs/2610.27078), [LL-ViT](https://arxiv.org/abs/2511.00812) and [BitLogic](https://arxiv.org/abs/2602.07400). Verify titles, authors, year, version, venue, DOI and every claim in the text.
>
> Add Tridgell 2019, storage-allocation work, classical distributed arithmetic and memory packing. Compare against Table-Lookup MAC, FINN, learned LUT networks, Geens, TeLLMe, TerEffic, PENSA, gateGPT, ZyboGPT, Ankhdjet, BitROM, TOM and relevant commercial evidence.
>
> Deliver a structured prior-work matrix with storage, indexing, mutability, compute boundary and validation method. Remove unsupported first claims and cross-workload throughput rankings. Acceptance requires clean bibliography builds, claim-to-source traceability and explicit treatment of unverified assertions.

## Brief J — Recover genuinely held-out model evaluation

> Work in `saurabh4269/taalas-sim` on `work/paper-J-data`. Follow AGENTS.md and ADR-026. Require green CI and updates to `docs/status.md`, history, lessons and applicable ADRs. No heavy EDA, no live-route inspection, no `runs/fpga/full` access and no replacement of the current hardware checkpoint. Separate measured software, simulated, projected and nextpnr-timed evidence.
>
> Investigate `model/dataset_tinystories.py:89–116`, `model/val_windows.py:17–44`, the validation manifest, `model/train_real.py`, `model/export_diagnostic.py` and `results/model_accuracy.json`. The current paired windows may fall inside the original six-million-character training prefix. Reconstruct overlap where historical evidence permits. Otherwise label the original split unverified.
>
> Implement a revision-pinned, story-level validation pipeline with normalized text hashes, vocabulary-folded hashes, story identifiers, offsets, disjointness assertions and duplicate detection. Evaluate identical examples through full precision, true latent QAT where available, frozen export, integer reference and Q16.16 twin. Correct re-quantized-export labeling, missing RoPE comparisons and fixed-point scaling.
>
> Target at least 100,000 next-character predictions with story-level uncertainty estimates. Provide a reproducible retraining configuration if historical reconstruction fails. Acceptance requires documented non-overlap, reproducible manifests and paired metrics. Historical tests remain preserved as numerical regressions. Any new checkpoint receives a separate identifier and dependent hardware experiments require fresh provenance.

## Brief K — Bind checkpoint, ROM, route, bitstream and board capture

> Work in `saurabh4269/taalas-sim` on `work/paper-K-provenance`. Require Codex S0.2, S0.8 and S0.9, and wait for FPGA source-freeze release. Follow AGENTS.md, ADR-026 and green CI. Update `docs/status.md`, history, lessons, FPGA flow documentation and applicable ADRs. No box EDA, board programming, live-route inspection or access to `runs/fpga/full`.
>
> Repair `fpga/init_decode.py`, `bitstream_init_gate.sh`, `fpga/gen_test_vectors.py`, `model/golden_bind.py`, `fpga/stage_receipt.py` and the Nexys runner. Generate independent checkpoint-specific weight digests and multi-token goldens. Bind vocabulary, architecture, auxiliary tables, generated RTL, ordered sources, toolchain, constraints, synthesis, placement, routing, FASM, frames, bitstream and capture through mandatory parent SHA-256 fields.
>
> Traverse reachable hierarchy and verify address pins, output-plane ordering, macro identities and I5 ties. The route stage must refuse missing or mismatched parents and must never resynthesize. Develop a BEL-aware FASM INIT validator accounting for split cells and physical input permutations. Specify an equivalent implemented-design check for Vivado.
>
> Deliver negative fixtures for altered INITs, swapped outputs, changed addresses, missing macros, stale placements, different checkpoints, substituted bitstreams and absent capture IDs. Acceptance requires every unsupported substitution to fail closed. Separate verified image identity from actual functional board evidence throughout.

## Brief L — Board-path RTL, counters and benchmark protocol

> Work in `saurabh4269/taalas-sim` on `work/paper-L-board`. Require Codex S0.4 and S0.9 and FPGA source-freeze clearance. Follow AGENTS.md and ADR-026. Require green CI and status/history/lessons/ADR updates. Run no heavy EDA or physical programming. Do not inspect the live Nexys route or `runs/fpga/full`. Distinguish simulated functional results, projected clocks, nextpnr-timed implementation results and board measurements.
>
> Repair `board_clk_div.sv`, `chip_top_nexys_video.sv`, `uart_axis.sv`, the bring-up path, appropriate `chip_core.sv` interface logic, XDC and host validation. Address synchronized reset release, UART RX synchronization, stop-bit checks, legal vocabulary IDs and prompt-plus-generation limits. Consume AXI data only on valid and ready. Ensure the intended 100 MHz board and 25 MHz core clocks are explicitly verified in implementation reports. Use an appropriate global-clock or clock-enable strategy.
>
> Implement hardware counters for projection, other compute, prefill, decode, stalls and total cycles. Add complete-logit verification and low-overhead benchmark modes running equivalent computation. Replace silent host benchmark success with validated output checks.
>
> Acceptance requires simulated long-to-short consecutive frames without reset, multi-token generation, randomized backpressure, malformed frames, 159+1, 160+0 and rejected 160+1 cases. Deliver a precise counter specification and scripted lab rehearsal. Coordinate core ownership with Brief N and programmer ownership with Brief B.

## Brief M — Independent Vivado implementation flow

> Work in `saurabh4269/taalas-sim` on `work/paper-M-vivado`. Require approved Codex S0.3–S0.9 and FPGA source-freeze release. Follow AGENTS.md, ADR-026 and green CI. Update `docs/status.md`, history, lessons, FPGA flow documentation and applicable ADRs. Do not install or run Vivado on the box. Do not inspect the live route or `runs/fpga/full`. Produce scripts for later execution on an authorized separate host.
>
> Replace the existing `fpga/vivado/nexys_video.tcl` and `p_storage_ooc.tcl` assumptions with manifest-driven flows targeting `xc7a200tsbg484-1`. Use explicit generated ROMs, precise RTL file lists, include directories, defines and constraint files. Remove the broad RTL glob that can select the simulation ROM. Support the same aligned and unaligned storage organizations and board top as the open flow.
>
> Add synthesis, implementation and report stages with strict run-success checks. Open the completed implemented design before collecting results. Report primitive realization, physical LUT occupancy, clock definitions, unconstrained paths, setup/hold timing, utilization and implementation strategies. Integrate parent hashes and gated bitstream generation.
>
> Deliver static tests, manifest fixtures and exact host recipes. Acceptance requires no accidental FBG676 target, no unintended behavioral ROM, explicit storage-realization checks and no success classification based solely on generated reports. Planned results remain unverified until the external implementation is executed.

## Brief N — Integrated output-parallel projection engine

> Work in `saurabh4269/taalas-sim` on `work/paper-N-parallel-core`. Begin after Codex S0.2–S0.5 and interface coordination with Briefs C–E and L. Respect the FPGA source freeze, AGENTS.md, ADR-026 and green-CI integration. Update `docs/status.md`, history, lessons and applicable ADRs. Run no heavy box EDA, inspect no live route and never access `runs/fpga/full`.
>
> Implement an output-parallel projection engine consistent with `fpga/rtl/chip_core.sv` and the current tensor organization. Broadcast activation \(x_i\) to P accumulators reading weights for adjacent output columns. Handle macro transitions correctly, including P>32 access across column macros. Implement P=1,8,16,32 and scalable support for additional legal widths. Provide a registered, pipelined P1 reference using the same interface.
>
> Expose interchangeable explicit INIT, inferred logic, LUTRAM and BRAM backends. Include accumulation reset, final read draining, writeback and dequantization. Add global versus genuine layer-local selection using the correct 80-macro layer organization. Preserve the current serial reference for regression.
>
> Acceptance requires independent simulated equality for complete 128×128, 128×256 and 256×128 projections, all 28 model projections and representative full-model no-reset generation cases. Record stage cycles and useful lane utilization. Performance projections remain projected until implementation and board receipts establish the actual result.

## Brief O — Physical cost model and automatic mapping

> Work in `saurabh4269/taalas-sim` on `work/paper-O-model`. Require Codex S0.5–S0.8 and coordinate with the physical census builder. Follow AGENTS.md and ADR-026. Obtain green CI and update `docs/status.md`, history, lessons, decisions, `docs/storage-cost-model.md` and the hypothesis specification. No heavy EDA, no inspection of the protected route and no access to `runs/fpga/full`.
>
> Rewrite `eval/storage_model.py` using legal geometry and structural costs. For aligned reads use P × ceil(D/32) paired leaves or 2P × ceil(D/64) single-output leaves where those modes are valid. Account for actual selector trees and replication. Eliminate arbitrary wiring charges and uncalibrated technology multipliers. Enumerate RAMB18/36 configurations, data/parity conventions, port limits, depth waste, LUTRAM constraints and consumer costs.
>
> Implement a calibration and blind-validation pipeline withholding complete widths, depths, images and seed groups. Predict the full resource vector, bottleneck class and best feasible family at specified throughput. Report prediction error, classification accuracy and choice regret against uniform and simple heuristic baselines.
>
> Develop a reproducible constrained optimizer for heterogeneous projection assignments. Acceptance requires analytical geometry tests, explicit separation of projected and measured-EDA data, no training/test leakage, reproducible splits and generated plots comparing like-for-like metrics. No crossover should be assumed in advance.

## Brief P — Queue resilience, artifact integrity and reproducibility

> Work in `saurabh4269/taalas-sim` on `work/paper-P-artifact`. Require Codex S0.8–S0.10 and coordinate runner ownership with Brief F. Follow AGENTS.md, FPGA source-freeze restrictions and ADR-026. Require green CI and updates to `docs/status.md`, history, lessons, decisions and `docs/ARTIFACT.md`. Do not run heavy EDA, inspect the active route or access `runs/fpga/full`.
>
> Harden the common queue supervisor and reproducibility pipeline. Establish one machine-wide heavy-job lock across entry points and worktrees. Use immutable series/experiment/seed/attempt directories, canonical path checks, preinstalled resource limits and timeout handling that reaps the entire process group. Write stage receipts from outside the supervised job so timeouts and memory kills cannot leave stale nominal successes.
>
> Extend `scripts/verify_receipts.py`, artifact automation and paper-number lint to validate evidence identities, parent hashes, stage completeness and board-claim eligibility. Separate historical, calibration and held-out result populations. Generate anonymous bundles without identifying paths, credentials, raw transcripts or prohibited generated files.
>
> Deliver tests using harmless synthetic child processes and receipt fixtures, including stale outputs, missing prerequisites, interrupted stages and invalid hashes. Acceptance requires deterministic figure regeneration from accepted data, clean-machine quick-path instructions and an auditable list of external artifacts. Preserve measured, simulated, projected, nextpnr-timed and failed/censored classifications throughout.

---

# 8. Open risks and unknowns

## 8.1 Risk register

| Risk | Severity | Mitigation and decision |
|---|---|---|
| Existing full Nexys route does not complete | High | Preserve its documented outcome. Continue with corrected matched architectures and independent Vivado implementation. |
| Existing route succeeds with an unconstrained or inadequately constrained core | High | Treat it as implementation evidence at its documented constraint. Qualify the new board series explicitly at the intended operating clock. |
| Borrowed board unavailable | Critical | Secure an equivalent authorized board, university loan or purchase option early. Move the submission if genuine hardware evidence remains unavailable. |
| Unknown board revision | High | Obtain PCB and FPGA markings before approving XDC, clocking and any programming package. |
| Vivado installation blocked by disk or licensing | High | Secure an external host during December. Check device support, actual installation footprint and license functionality before scheduling experiments. |
| Box replaced during bulk experiments | High | External durable receipt archive, immutable inputs, resume manifests, toolchain restoration and independently validated output copies. |
| Integrated P>1 exceeds resources or fails timing | High | Explore bank locality, efficient activation broadcasting, accumulator organization and pipeline boundaries. Apply equivalent constraints to competing storage types. |
| BRAM inference continues to fail | High | Audit actual inferred ports and synchronous outputs. Implement explicitly initialized primitives as a separately documented validated realization. |
| SLICEM attribution unsupported by available JSON | High | Extract verified mode information from mapped cells and matching placement artifacts. Cross-check with Vivado. Keep unavailable metrics null. |
| FASM validation is harder than expected | High | Build physical mapping fixtures first. Validate permutations and split cells. Use a separate Vivado implemented-design verification path and disclose any unresolved assurance limitations. |
| Historical training split cannot be reconstructed | High | Preserve historical numerical evaluation separately and conduct a new reproducible training/evaluation series. |
| The model predicts poorly | High | Publish residuals, investigate structural missing terms, lock a new independent evaluation partition and test the revised method. |
| No observed LUT-INIT advantage | Scientifically acceptable | Explain the measured regime, demonstrate the limiting mechanism and evaluate whether the predictive rule identifies that outcome. |
| Thermally unstable or insufficiently resolved power measurement | High | Use longer repeated inference windows, calibrated instrumentation and uncertainty analysis. Do not publish misleading energy differences. |
| Closer prior work appears | Medium–high | Repeat the literature search in January, February and immediately before submission. Maintain a claim-by-claim novelty matrix. |
| Anonymous artifact leaks identity | Medium | Independent audit of Git history, absolute paths, PDF metadata, filenames and receipt hostnames. |
| FPL deadline differs from historical pattern | Medium | Update the scheduling gate when the official CFP appears. Maintain the FPT and TRETS alternatives. |
| Paper becomes too broad | High | Organize the manuscript around the resource-selection question. Let every central experiment answer a defined hypothesis. |

## 8.2 Questions that the experiments must settle

These are genuinely unknown at the planning baseline.

1. Does explicit LUT6_2 storage win any meaningful throughput-constrained comparison on the XC7A200T?
2. Does its apparent advantage survive actual physical re-pairing, selector cost and computation?
3. How strongly does SLICEM scarcity affect distributed memory in the integrated model?
4. Can the parallel engine use the available bandwidth before arithmetic or routing becomes limiting?
5. Does layer-local selection materially reduce congestion?
6. Do the open and vendor flows agree on relative storage rankings?
7. Can a heterogeneous mapping improve on the best uniform implementation?
8. Does the predictive method generalize across depths, weight distributions, tools and devices?
9. How much end-to-end acceleration survives the surrounding Q16.16 operations?
10. How much board energy is saved per verified generated character, if any?

The paper should earn its answers through these experiments.

## 8.3 Final orchestration directive

The main assistant should maintain a single research dashboard with four independent dimensions:

| Dimension | Completion condition |
|---|---|
| Correctness | All approved interfaces, implementations, checkpoint identities and numerical regressions pass |
| Scientific evidence | Matched experiments, physical model, withheld predictions, replication and comparisons completed |
| Hardware | Qualified bitstreams, exact board outputs, counters, timing and DC measurements recorded |
| Publication | Literature audit, independent technical reviews, reproducible artifact and author approvals complete |

**The research priority is to demonstrate a reusable, validated method for deciding where immutable ternary weights belong on an FPGA.**

A successful board demonstration establishes credibility. Fair comparisons establish experimental validity. The predictive model and architectural intervention establish the research contribution. Independent reproduction establishes trust.

Target FPL 2027 with all four. Move to the next suitable venue if the evidence needs more time.