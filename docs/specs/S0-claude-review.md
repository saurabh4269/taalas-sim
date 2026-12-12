# Claude second review of draft S0 (W03)

Independent review of the S0.1 draft. Dispositions are in [S0-experiment-spec.md](S0-experiment-spec.md), Appendix R.

---

# Independent review of draft S0 (W03, gate G0): `codex_s0.md`, 6,154 lines

**Reviewer:** Claude (Opus 5.5), second reviewer. **Basis:** `main` at `cd94f51`.

> Recovery note (executor, 13 Dec 2026 IST): the box reset around 00:18 IST truncated this file to 0 bytes. The text below was restored verbatim from the executor's earlier read of the completed review (Claude, `CLAUDE_CONFIG_DIR=~/.claude-acct4`, ran 00:11–00:22 IST).

**How I reviewed it.** Everything was read-only. I read the whole draft and checked it against:
- the publication plan (§§1–7, including the S0 requirements at lines 1207–1222);
- the joint review;
- `docs/status.md`, `docs/fpga-flow.md` and `docs/ARTIFACT.md`;
- the cited RTL, scripts, checkpoints and test vectors.

I ran no EDA, hashing or other heavy jobs. I did not touch pid 978435, `runs/fpga/full/*` or `runs/box_queue/nexys_video/*`.

---

## (a) Verdict: **Major revision (targeted)**

1. Coverage is complete. S0.1–S0.10 and E01–E26 all have contracts, owners, metrics and acceptance rules. Nearly all device constants, geometry, encodings, pins, flags and attempt arithmetic check out.
2. One **blocker**: §13.1 bans the 12 GiB memory exception. The plan allows it, and every full-model route on record has needed more than 9 GiB. Under the draft as written, the whole integrated and hardware half of the paper (E10/E11/E13/E14) would likely be cut off by the memory cap.
3. Several hypotheses are weaker than they look:
   - H1's binding-class target can be met trivially.
   - H6 can hardly fail.
   - H2's "resource budget" is undefined.
   - H3 manipulates the logical hierarchy but claims a physical effect.
   - H4 handicaps INIT by allowing only the paired-LUT organization, and the consumer and wrapper dilute its 5 % margin.
4. Schedule and validity risks:
   - The board is first powered *after* about 600 h of integrated routes.
   - The 25 MHz target has no preregistered fallback, although the only estimate is 29.25 MHz before routing.
   - Vivado results can reach the people who see results before the prediction seal is set.
   - Placement-seed responsiveness is not tested before 360 attempts depend on it.
5. There are internal contradictions (sticky error vs. no-deadlock; stage lists; partition labels) and the queue is oversubscribed with no preregistered drop order. All are fixable in one revision cycle if the owner answers §(d).

---

## (b) Findings

### BLOCKER

**B1. The 9 GiB-only memory policy makes the integrated builds likely to fail on memory.**
- **Where:** §13.1 item 7 (line 5426); also §6.0 (line 1568), §8.6 (line 3735) and the W23 note "Every stage remains subject to the 9 GiB RSS+swap policy" (line 5677).
- **Evidence:**
  - The plan explicitly keeps "the 12 GiB exception … only to qualified Nexys jobs when the box is otherwise idle" (`plans/publication-plan-2026-12-12.md:978`).
  - The live full-model route runs under a 12 GiB cap (`docs/status.md:95–97`, `NEXYS_MEMCAP_KIB=12582912`).
  - `docs/ARTIFACT.md:61–65` records full-route peaks of about 12–15 GB and about 8 GB for the board placement.
  - The FBG676 full place sat in swap on the 15 GB box (`docs/history.md:108`).
  - Lean synthesis fits easily (peak RSS 1.95 GiB, `status.md:95`). The problem is the nextpnr place/route stage.
  - §8.6 then says a cap kill "does not establish physical FPGA infeasibility". So the paper's hardware evidence would be missing by policy, not by any architectural finding.
- **Fix:** Restore the plan's rule: 9 GiB by default, and 12 GiB for integrated place/route only when the box is idle and the machine-wide lock is held. Record `cap_kib` per stage. Add a W17 measurement of the integrated placement's peak RSS (for example, bring-up plus P1 FREE placement) and forecast from that.

### MAJOR

**M1. The board is first powered after W23 (about 600 h of integrated routes).**
- **Where:** §13.6 Gate C (line 5657: "Clock/reset design qualified on the bring-up implementation"); W24 (lines 5710–5718); job 9 (line 5554).
- **Evidence:** Gate C accepts an MMCM/reset/UART design that has only been checked by timing analysis, not run on a board. The repo has never used an MMCM or PLL (grep of `fpga/` finds no `MMCME2`/`PLLE2`). If the 15 Feb smoke session shows a clock, reset, UART or pinout defect, all 17 integrated routes are invalidated, because the board top is part of the netlist.
- **Fix:** Make physical smoke (Gate D1) an entry condition for Gate C, or at least for the jobs after the first INIT/BRAM pair. Ask the owner whether a short smoke-only lab visit in mid or late January is possible (see Q2). If not, state the risk explicitly and keep the board top as a separately compiled hierarchy, so a fix doesn't change the core netlist.

**M2. The integrated clock is fixed at 25 MHz with no preregistered fallback.**
- **Where:** §6.0 (line 1555); §7.5 (lines 3507–3509); §11.2 (lines 4764–4782); §8.5 (line 3714); W23 (line 5704).
- **Evidence:**
  - The only estimate for the current P1 INIT core is 29.25 MHz *before routing*, measured against a 12 MHz default constraint (`status.md:95`).
  - Routing usually lowers that.
  - The new design adds a registered layer-selection stage, but the long serial paths (64-bit divider set-up, `mul_q` chains in `chip_core.sv:376`, the attention arithmetic) are unchanged.
  - The draft forbids lowering the clock after the fact, but provides no alternative treatment. The likely outcome is "all integrated images `timing_miss` → no board image qualifies → E13/E14 empty".
- **Fix:** Preregister a clock ladder now, for example 25 → 20 → 12.5 MHz (MMCM `CLKOUT0_DIVIDE_F` 40/50/80, same VCO). Apply it to all families together, triggered by an objective rule such as "no INIT and no BRAM P1 seed-1 image meets 25 MHz". Treat it as a separate cohort, like the P16/P8 fallback in §6.11.

**M3. Vivado results can leak held-out outcomes before the prediction seal.**
- **Where:** §6.12 (lines 2396–2401: all 120 primary configurations, including held-out widths and T32); §7.4 "Tool holdout" (line 3451); §8.9 (lines 3768–3794).
- **Evidence:** The plan's calendar runs the "Vivado aligned series" from 29 Dec to 7 Jan (`plan:1021`), in parallel with W18 jobs 12–13 and *before* job 14 sets the prediction seal. Vivado resource counts for identical RTL strongly predict open-flow counts on held-out configurations (T2/T16 at P=2/4/16, all of T32). Sealing in §8.9 controls only the box queue.
- **Fix:** Add a rule: no external-host implementation of any held-out configuration starts until the open-flow prediction seal exists, or its results are held in escrow by the evidence custodian until then. Before the seal, Vivado may run only calibration-partition configurations.

**M4. H4 and E01 handicap INIT by allowing only the paired LUT6_2 organization.**
- **Where:** §5.2 (lines 1134–1236); §6.8 (lines 2071–2074: "Evaluate the single-output formula as a distinct analytical or implemented alternative"); §15.1 (line 1962).
- **Evidence:**
  - The joint review (lines 1089–1098) says to "choose the cheaper valid realization".
  - For depths of 64 words or more, single-output LUT6 storage (64-deep, `I5 = addr[5]`) uses the same number of LUTs as the paired form: \(2P\lceil D/64\rceil = P\lceil D/32\rceil\). But it has **half as many depth groups to select between**.
  - Only O6 outputs can feed MUXF7/MUXF8, so the paired form's O5 plane cannot use those dedicated multiplexers.
  - LOGIC can find the single-output form on its own. A "LOGIC beats INIT" result would then reflect the organization, not explicit versus compiled storage. That makes a negative H4 uninterpretable.
- **Fix:** Add an `lut_init_single` arm (explicit LUT6 INIT, 64-deep, with a MUXF7/F8-eligible selector) to E01 and the larger-depth grid, at least for P ≤ 16 where depth is 64 or more. Define H4 against the better INIT organization chosen by the sealed model, and report both.

**M5. The H1 and H4 thresholds can be met trivially or are diluted.**
- **Where:** H1 (lines 192–203); H4 (lines 243–253); §9.2 (lines 3821–3868); §5.8 (line 1400 onward); §6.0 OOC top (line 1553).
- **Evidence:**
  - In an otherwise empty 200T, the binding coordinate is almost always the family's native resource: B for BRAM, M for LUTRAM, L for INIT and LOGIC. A "native resource" rule would score close to 100 %, so the "≥ 80 % binding classification" target tests nothing.
  - The 32-bit accumulators (B_min = 17, line 932), the activation broadcast and the observation and scan wrapper are identical across arms. At small N they dominate \(DF_{\max}\). For example, at P=128 the 128 × 32-bit accumulators are about 4k flip-flops and about 4k adder LUTs, against 128 INIT leaves.
  - So the 5 % (H4) and 10 % (H1) relative margins measured on *total* \(DF_{\max}\) are compressed toward "tie".
  - The observation mechanism for **compute** outputs is never defined. §5.8 covers storage-only; for E01, line 1595 says only "same observation backend".
  - None of the thresholds says whether it applies to the point estimate or to a confidence bound.
- **Fix:**
  - Give every H1 component its own baseline (add a "native-resource" heuristic to §6.8's baselines and require the model to beat it on binding classification).
  - Evaluate H4 and H1 regret on both total \(DF_{\max}\) and storage-incremental \(DF_{\max}\) (complete minus FREE, with the producer's cost corrected; see m3). Preregister which one is primary.
  - Define the compute-output observation path (for example, a scan chain over all accumulators, identical across arms) and report its cost separately.
  - State each decision rule explicitly (for example, "point median below the threshold, with the 95 % bootstrap interval reported").

**M6. H6 is almost certain to be confirmed, and E11 mostly measures the serial divider.**
- **Where:** H6 (lines 274–282); §6.11 (lines 2310–2375); §4.6 (lines 1046–1073).
- **Evidence:**
  - Quantization performs one restoring division per input element (`chip_core.sv:390–419`, about 8 cycles each per `q16_div.sv:6`). Dequantization performs one per output (`436–449`).
  - For a 128×128 projection at P32, the multiply phase is about 512 cycles while quantize plus dequantize is about 2.5k cycles. Attention and softmax stay serial.
  - So P32 beats P1 by some factor almost regardless of design quality, and "no improvement" (the falsifier) is essentially impossible.
  - P\*=32 is frozen at G0 before the Amdahl breakdown at P = 8/16/32 has been simulated.
- **Fix:**
  - Give H6 a quantitative target, for example "achieves ≥ X % of the projected S(P) bound" or "≥ Y× generated characters per second on the board".
  - Require the simulated cycle breakdown at P = 1/8/16/32 before P\* is frozen, which means moving the P\* decision to Gate C.
  - Make an explicit architecture decision about parallel quantize/dequantize. Bit-exact output needs several dividers; a changed numerical contract is a new series (Q7).

**M7. Seed responsiveness is not tested before 360 attempts depend on it.**
- **Where:** §8.2 (lines 3643–3647); W17 (lines 5538–5559, seed 1 only); §8.3–8.4.
- **Evidence:**
  - Two thirds of E01, and every "two of three seeds" rule (§9.8, line 4113), assume `--placer static --seed N` changes the placement.
  - No evidence of seed sensitivity exists in the repo.
  - In addition, "matched seeds" across different netlists are nominal pairs, not a blocking factor. Pairing by seed label gives no variance reduction.
- **Fix:** Add a W17 job: seeds 1–3 on two or three pilot configurations, then compare normalized placement bindings. If the seeds collapse, rewrite the W18 budget (for example, one seed plus strategy perturbations) *before* the seal. Describe seed pairing as nominal.

**M8. The queue is oversubscribed with no preregistered drop order, and the plan's integrated reservation was enlarged.**
- **Where:** §7.6–7.8 (lines 3520–3616); W20 (lines 5620–5647); W23 (lines 5669–5708).
- **Evidence:**
  - W20 needs 181.5 h nominally and 523.5 h under stress. The plan's W20 window is 12–18 Jan (168 h, `plan:1023`) before W23 starts on 19 Jan.
  - W23 is 646 h at its caps against a 600 h window.
  - S0 doubles the plan's "four additional matched-seed attempts" (`plan:1079`) to eight (jobs 50–53, which adds 152 h). That is the source of the overrun.
  - The only preregistered cut is jobs 36–37, about 3 h.
  - The larger-depth P=1 LOGIC case tables (131k and 164k entries) at "45 min" and the full-model LOGIC builds under 9 GiB are unexamined risks.
  - Cuts decided ad hoc, after outcomes are seen, threaten the preregistration.
- **Fix:** Preregister an ordered drop list. For example:
  1. Replication seeds 3, then 2, for P1.
  2. The E05c routed subset reduced to independent-pattern images only.
  3. E05b reduced to P=8.
  4. The E09 projection-local topology.
  5. E21 and E19.

  Restore the plan's four replication routes, or justify eight. Add a synthesis-only feasibility screen of the full-model LOGIC and LUTRAM backends before any 38 h route slot is reserved for them.

**M9. The board-lab time is not budgeted.**
- **Where:** E13 (lines 2485–2487); E14 (lines 2536–2540); §11.8 (lines 5171–5186); §11.9.
- **Evidence:**
  - Up to 5 images × 3 programming blocks.
  - Each image-block needs about 4.5 min of fixed windows (30 s warm-up, 2 × 30 s idle, 2 × 60 s active). On top of that come the 2,606-position verification corpus, at least 100 endurance requests, the context-sensitivity runs (prompt lengths 1/64/128, generation 8/32) and a reload repeat.
  - At P1 and 25 MHz, a position costs about 1M cycles (about 40 ms) plus 11 ms of UART time.
  - A realistic total is 4–6 h. The plan books one session of 2–3 hours (`plan:1030`).
- **Fix:** Add a time budget per lab session and a priority order: P1 INIT, P1 BRAM, P32 INIT, P32 BRAM, with blocks 1–2 before block 3. Add a mandatory pre-lab check of whether the instrument can resolve the expected power difference between images. If it cannot, E14 reports whole-board energy per character only and makes no between-family claim.

**M10. H2 is ambiguous and its grid does not match the hypothesis.**
- **Where:** H2 (lines 205–221); E06 (lines 1945–1955).
- **Evidence:**
  - Condition 2, "exceeds a resource budget that the storage-only implementation satisfies", never names the budget.
  - The primary test uses P ∈ {32, 64, 128}, but the A-width sweep in E06 covers P ∈ {8, 32, 128}, so "A shifts the boundary" cannot be checked at P=64.
  - The contract mandates registered output-parallel (OP) accumulate and input-parallel (IP) tree stages, so missing 100 MHz because of the consumer is unlikely by construction. H2's outcome then depends mainly on the single clock target.
- **Fix:** Tie condition 2 to the §7.5 \(DF_{\max}\) budget ladder. Add P=64 to E06, or change H2 to {32, 128}. Add a preregistered higher-clock treatment (for example 200 MHz) for E02/E06 at T16, so the consumer can actually become the limit.

**M11. H3 changes the logical hierarchy but claims a physical effect.**
- **Where:** H3 (lines 223–237); E09 (lines 2207–2258).
- **Evidence:**
  - Nothing constrains placement: no pblock or region mechanism is specified, and nextpnr-xilinx's support for one is unverified.
  - An analytic placer can scatter a "layer-local" network, and ABC can flatten it (S0 itself warns of treatment collapse).
  - With 3 seeds, the criterion "closure of ≥ 2 additional matched seeds" can be met only in one narrow case.
  - "Selector-path delay" needs per-path timing reports that nextpnr may not produce (only the worst paths are reported).
  - The projection-local "final selector" is ambiguous: a single 28-way selector, or 7-way then 4-way?
- **Fix:** Either add a preregistered floorplanning treatment (after checking the tool can apply region constraints), or restate H3 as "logical hierarchy preservation → placement spread", with spread measured, not assumed. Specify how per-path delays are extracted (a pilot fixture). Define the projection-local selector tree exactly.

**M12. Contradiction: a sticky error blocks requests, yet "no deadlock" is required.**
- **Where:** §2.4 (line 418, sticky error); §3.5 (line 724, `req_ready = rst_n && advance && !error`); §3.7 (lines 766–768, "must not produce a deadlock … can be followed by a subsequent valid transaction"); §3.6 (sticky error cleared only by reset).
- **Evidence:** As written, the first invalid request drops `req_ready` permanently until reset. That is exactly the deadlock §3.7 forbids. Builders C and E will resolve this differently, which breaks the "identical handshake" fairness rule in §5.12.
- **Fix:** Separate a per-transaction error response (`rsp_valid` with an error flag and tag; no accumulator update; pipeline keeps running) from a sticky *diagnostic* error that does not gate `req_ready`. Reserve reset-only recovery for illegal *stored* codes (`11`).

**M13. Gate C can be blocked by one family's synthesis failure.**
- **Where:** Gate C (line 5660, "Four correctly realized integrated backends"); E10 acceptance (lines 2302–2304).
- **Evidence:** A full-model LOGIC case table of 655,360 entries under 9 GiB may well never finish synthesis (`proj_ctrl` with a 128×256 ROM needed about 11.8 GB of Yosys, `fpga-flow.md:86`). As written, Gate C then never opens, even though §6.10 treats fit failures as outcomes.
- **Fix:** "Correctly realized" should mean RTL- and simulation-level realization plus a *recorded* synthesis outcome, where a censored or failed outcome is acceptable. Only INIT and BRAM should be hard requirements for Gate C.

### MINOR

1. **FREE subtraction includes the trit producer.** §5.7 (lines 1392–1398) and E02 (lines 1645–1652): Δ = complete − FREE subtracts the FREE trit producer, which the complete design does not contain. Define Δ against FREE minus the attributed producer, and require the producer to be a separate kept hierarchy. Also specify that trits must change every cycle (the serial staging register is vague).
2. **Matched-consumer claim is broken for LOGIC.** §5.12 (line 1524 "Consumer identical") vs §5.3 (lines 1251, 1262): LOGIC may constant-propagate into the consumer (for example, a column with no −1 drops its subtract path), but kept INIT and BRAM cannot. Report the change in consumer-cone size per arm, especially for the 90 % and clustered sparsity images.
3. **Mixed-stage joins.** The integrated FREE controls are placement-only (lines 2306, 5683–5684), but §9.5 (line 4018) rejects joins across stages. Take the integrated census at post-placement for every arm, or route the controls.
4. **Vocabulary drift.**
   - Partitions are listed three different ways: §10.2 (line 4231), §7.4 (lines 3440–3453) and §12.1 (lines 5256–5272).
   - "Derived from measured-EDA occupancy" (line 139) is not a machine label in §0.6.
   - Define one partition enum and a `derived` flag that carries the weakest input label.
5. **Stage lists disagree.** §10.5 (lines 4284–4302) has no `timing` stage, but §10.6 (line 4342) validates one. The single `routed_fmax_mhz` field (line 4658) cannot hold the board design's two clocks. Make timing per-clock.
6. **Unaligned read addresses are unspecified.** §3.3 (lines 681–683) defines how words are striped across banks but not the per-bank read addresses. For base word w the even bank reads ⌈w/2⌉ and the odd bank reads ⌊w/2⌋, which needs an incrementer. State this, or builders will diverge.
7. **Some images lack the I/J needed for first/last flags.** GEO prefixes (lines 1907–1909) and the concatenated T131/T164 streams have no defined I/J, and therefore no accumulator `first`/`last` boundaries. Declare a logical shape, or declare them storage-only.
8. **E20 seed repeats are uninformative.** E20 (lines 3035–3041) uses pack-only treatments, and nextpnr packing does not depend on the seed. Reusing the synthesis netlist at seeds 2 and 3 yields identical cells, which looks like replication but is not. Drop those repeats or make them placement runs.
9. **E21 geometry yields almost no savings.** At T16, the dense encoding saves no BRAM at P=8 (16 vs 13 bits, both 2K×18) or P=32 (64 vs 52 bits, both 512×72), and only one RAMB36 at P=128. Add a deep case (T131 or FULL), where raw capacity drops from 36 to 29 RAMB36.
10. **E22 and E24 mix tool transfer with device or model transfer.** The model is calibrated on open-flow data but evaluated on Vivado. State that the comparison baseline is the Vivado XC7A200T cohort, as E22 does at line 3200, and apply the same to E24.
11. **The sealing mechanism is undefined.** §8.9 (line 3776) asks for an "independently retained dated seal". Specify it: for example, a signed tag pushed to GitHub plus an external timestamp (OSF registration or an RFC 3161 timestamp).
12. **Digest anchors cannot be reproduced from the draft.** §2.6 (lines 471–531) gives no script. I corroborated:
    - primary `model`/`vocab`/`weights_hex` digests (`fpga/test_vectors/manifest.json:14–19`);
    - the regression `weights_hex` digest `3be1db7d…` (`reviews/astra-6.3-review-2026-12-12.md:325`);
    - the sparse `model_sha256` (`results/model_accuracy.json:157`);
    - the primary and sparse nonzero counts (`model/checkpoint*/train_meta.json`);
    - that `regression_golden.json:9` carries the primary digest `964fe29f…`.

    I could **not** corroborate any `logical_trits_sha256` value, the sparse `weights_hex`, or the regression nonzero count of 438,947; these are unverified. Add the reference script so the G0 checklist item "independently reviewed" can actually be met.
13. **The fixed-point oracle has unbounded precision.** `fpga/fixed.py:35–58,116–121` uses Python integers, while §4.5 (lines 1011–1015) demands 64-bit semantics. `acc × s_w × a_max` can approach 2⁶³. Make the overflow audit compare against an explicitly 64-bit-wrapped oracle.
14. **The single 100 MHz OOC target decides feasibility.** Historically, 11 of 16 routed corners missed 100 MHz (`status.md:68–89`). Preregister a secondary OOC clock treatment on the calibration subset, rather than leaving lower-clock analysis "optional".
15. **The FREE arm is replicated where it doesn't vary.** FREE has no image, but E01 runs it at all three N (72 attempts). About 48 of them differ only in address width. Run FREE once per P at the largest address width.
16. **The pressure reservations are undocumented and narrow.** In E06, RM = 11,552 positions = 25 % of M. That number coincides numerically with the SLICEM count, which invites confusion. Document the rationale. RB = 160 matches the current core's 164 RAMB36, which is sensible. With only P=32/T16, the "resource-pressure holdout" has just 3 workload groups; say so.
17. **Small OOC designs can be IO-limited.** With 8 probe pins on a nearly empty device, the critical path can be the IO path. Register all IO and classify IO-limited timing separately.
18. **"License availability" is probably moot.** E12 (line 2391) and §15.2 (line 6001) ask about a Vivado licence. To my knowledge, the free Vivado ML Standard edition covers XC7A200T (I did not check this here). The real constraint is the host and its capacity: 516 runs, including about 24 full-model runs, with no runtime forecast.
19. **Usability.** At about 92k tokens, the draft is impractical as a contract for cloud agents. Split it into a normative core (contracts, matrix, thresholds, schema) and appendices (protocol, corpus, retraining hyperparameters, traceability). Make each brief cite specific section IDs.
20. **Cosmetic.** In §2.3 (lines 369–370), `i_c` reuses the input symbol for a column index. Rename it `c_m`.
21. **Git workflow is deferred.** §0.4 (line 87) and §15.1 (line 1976) leave the ADR-026 conflict open. `AGENTS.md` (working copy) says to integrate through `cursor/ternary-mask-rom-asic-1e3b`; the plan's executor note (`plan:12`) says that branch is stale. This needs an owner decision before the first integration (Q6).

### Facts verified as correct (no change needed)

| Area | What I checked | Where verified |
|---|---|---|
| Trit coding | `00` = 0, `01` = +1, `10` = −1; the test vector `8'h24` | `gen_model.py:30`; `lut_trit.py:11–23` |
| LUT6_2 | O5 = INIT[a], O6 = INIT[32+a] with I5 high | `gen_model.py:84–86,123–125` |
| Macro index | Formula and 320 macros | `chip_core.sv:144–148`; `gen_model.py:37–69` |
| Auxiliary tables | KV 4×160×128; tables 32×128, 4×640+128, 160×16, 257 and 28 | `chip_core.sv:93–100`; `gen_model.py:161–195` |
| Device capacities | XC7A200T: L 134,600, M 46,200 (4 × 11,550), F 269,200, B 365, D 740, CARRY4 33,650. XC7A100T: 63,400 / 19,000 / 126,800 / 135 / 240 / 15,850 | Published values |
| BRAM modes | RAMB18/RAMB36 mode lists, including SDP-only ×36 / ×72 | Published values |
| Board pins | R4/G4/V18/AA19 and the I/O standards | `nexys_video.xdc:10–21`; the LED pins match the Digilent master XDC |
| Clocking and UART | MMCM VCO 1,000 MHz (within the −1 range); 25 MHz output; 217 clocks per bit at 115,200 baud; 11.11 ms per logit vector | Arithmetic |
| openFPGALoader | `-m` writes SRAM, `-f` writes flash; `nexysVideo` is a supported board name | Published documentation |
| Code defects cited by the draft | MHz bug (`run_storage_width.sh:121`); exit 152 (`run_memcap.sh:8,117`); MAC valid stuck high and activation unregistered (`ternary_mac_p.sv:31–37`, `weight_unit_p.sv:39–45`); BRAM shift and dummy write (`weight_storage_mem_p.sv:56–87`); input consumed while ready is low (`chip_core.sv:318–321`); smoke gate missing capture ID and digest (`check_nexys_smoke_gate.sh:24–31`) | Cited files |
| Arithmetic | R-B11 contrasts (`pack-factorial.md:256–260`); B_min = 17; 2,606 positions and 83,392 logits; 101,600 predictions; 40d²; every attempt total (360/132/36/72/336/504/72/225/45; 2,003 + 268 = 2,271; 516 Vivado); time totals (780.5 h; W20 181.5 h) | Recomputed |

---

## (c) Missing items

1. A single-output and MUXF7/F8 explicit-INIT arm (M4).
2. A preregistered clock ladder for integrated images (M2) and a secondary OOC clock treatment (m14).
3. A memory-cap policy for integrated place/route, plus a measured RSS forecast (B1).
4. A preregistered drop order for scope cuts (M8).
5. A Vivado timing and escrow rule tied to the prediction seal (M3).
6. Seed responsiveness checked in the pilot (M7).
7. An Amdahl cycle breakdown before freezing P\*, and a decision on quantize/dequantize parallelism (M6).
8. The observation path for compute outputs in OOC wrappers (M5).
9. A lab-session time budget and a check of power-meter resolution (M9).
10. A specified sealing mechanism (m11) and a digest reproduction script (m12).
11. A placement or region-constraint mechanism for H3 (M11).
12. A per-transaction error path (M12).
13. Per-clock timing fields in the receipt schema (m5).
14. A narrative for the case where no integrated image meets timing. What does the paper claim then? Preregister the reduced claim set.

---

## (d) Open questions for the user

1. **Memory cap (B1).** May integrated place/route use the 12 GiB cap when the box is idle and under the lock, as the plan allows?
2. **Board timing (M1, M9).** Can you get a short smoke-only board session before 19 Jan? Is a board loan, or a longer (4–6 h) measurement session, realistic?
3. **Clock fallback (M2).** Do you accept a preregistered 25 → 20 → 12.5 MHz ladder? Is a board result below 25 MHz still worth publishing?
4. **Vivado host.** Which machine? Is the free Vivado edition on a personal machine acceptable? What run capacity per day can it give?
5. **Power meter.** Which DC analyzer or instrumented supply, with what resolution? This decides whether between-family energy claims are possible at all.
6. **Git workflow.** Follow `AGENTS.md`/ADR-026 (integrate through the permanent branch) or the plan's executor note (each branch PRs into `main`)?
7. **Parallel quantize/dequantize (M6).** Spend area on P bit-exact dividers, or accept a new numerical contract (and a new series) for the parallel core?
8. **Scope priorities (M8).** When box time runs short, which goes first: E20 (factorial), E05c (synthetic sparsity), E09 (locality) or E21?
9. **Archive.** Where should durable evidence live, given that the box has been wiped three times?
10. **Venue fallback.** Do you endorse moving to FPT 2027 or TRETS if G4 or G5 fails, instead of cutting evidence?
