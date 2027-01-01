# FCCM evidence audit | 2027-01-01

**Stop submission of the matched-comparison claims.** The historical paper compares implementations whose MAC inputs have not been shown equivalent. The replacement runs cannot establish which RTL was synthesized. Both archived LOGIC intervention runs contain the original coefficients. Six of ten historical Vivado comparisons appear to time a nearly empty design. No amount of rescoring fixes those defects.

**Withdraw** the functional ranking, fixed-RTL speed/area deltas, pooled synthetic intervention effect, six Vivado comparisons, and demonstrated routed reuse/speedup. **Keep** the historical EDA observations as observations of the particular builds, the negative equivalence results with their scope, and clearly marked retrospective calculations. No evidence here establishes board performance or justifies a claim of misconduct.

## Scope and citation key

I fetched origin, inspected remote branches and read Git objects directly. The supplied checkout was detached at `5ac4cf6`, identical to `origin/codex/wp02-single-slot`. The audit covers that tree, `origin/main` at `e0d3450` and all 20 requested cursor tips. Exact refs are in [the pin file](audit_receipts_pins.json). No branch switch, hardware flow, new simulation, commit or publication. I used the supplied names as scope, irrespective of PR state.

Line numbers refer to the named tip, not the local working tree. Default is main. Short paths below expand as follows.

| Prefix | Path |
|---|---|
| R | results/matched_v2 |
| D | docs/matched_v2 |
| T | paper/track_c |
| G | paper/matched_v2/generated |
| M | fpga/matched_v2 |
| H | results |
| L | R/core/logic/P8/s7/T16/T16_OP_logic_P8__seed7 |
| I | R/intervention_runs |

| Group | Tip identifiers in order |
|---|---|
| WP01, 02, 03, 04, 05-8529, 11-device | d40d40b, 04b7596, fda3e11, a31a6d4, 1ddc83a, 14a231c |
| BRAM, INIT-P, INIT-S, INIT-S fix shadows | 919b81d, 0e3a722, 4c8296e, 02fd7c2 |
| LOGIC, LOGIC fix, LUTRAM, LUTRAM fix shadows | d7dc111, e567636, 33d9401, c48d7f1 |
| EXT1, EXT2, geometry, topology, exact path, Vivado | ee7bd29, 0416010, 50a25d2, b832d18, 8e186da, 18f8244 |

The [inventory and checks](audit_receipts_checks.jsonl) enumerate every results/ file by path, blob and refs. There are 13,494 occurrences, 2,587 paths, 2,676 distinct path/blob pairs and 1,710 JSON versions. Main has 483 files. I counted identical path/blob pairs once and also checked main's sealed receipts for paper claims. Inventory coverage exceeds verification coverage. Broken links, missing payloads and unsupported checks remain **unverified**. A contradiction in an annotation is weaker evidence than a contradiction in a ROM bank or synthesis log.

## P0 • Findings that invalidate paper conclusions

### 1. Historical linear packing and exact-path failures defeat the matched MAC claim

**Affected** — T/main.tex:35–41,102–113,287–310,365–392,452–461,624–632. The resource minima can be computed. “Only the weight realization varies” and an equal-work performance ranking cannot be defended.

* WP01 D/wp01.md:10–21 and R/oracle/fixture_t16_p8_layout.json:2–10 show the schedule error. At P8, 2,045/2,048 T16 words and 2,042/2,048 PR16 words differ between linear and output-parallel (OP) packing. T16 word 1 is 0x2865 versus 0x8596. A logical coefficient hash survives this permutation.
* At historical pin `637e7df`, fpga/p_storage/emit.py:312,322–328 constrains address stimulus to 11 bits even for 16,384/32,768-trit images. fpga/rtl/weight_storage_mem_p.sv:386–391,414–425,451–453 uses distinct aligned memory and truncated INIT-P addressing. Compare fpga/rtl/weight_unit_p.sv:111–124 for INIT-S/LOGIC. Large-image timing can exclude address logic or reachable data. Check full legal coverage on the actual top.
* Exact path H/equivalence_exact_path_v1.json:2–7,21–77,620,987,1163,1271,1291 records **zero passes in 15** T16 cells at P8/32/64 across five families. Thirteen have functional failures in the exhaustive, consecutive-request or stall tests. LOGIC P32/64 abort on memory-load bounds, leaving two unresolved. The 75 RTL and 33 regenerated file checks agree for this test tree. Its hash list excludes the OOC top and does not bind every hex input (eval/equivalence_exact_path_v1.py:129–138). The tested revision differs from historical builds. It would be wrong to claim that every historical netlist was proven faulty.

**Retract** the matched functional characterization and any deployment recommendation inferred from it. Label surviving rows historical linear-layout microbenchmarks. Require independently decoded OP words, accepted-request/output scoreboards under stalls, and the exact routed wrapper and sources before reinstatement.

### 2. The source mismatch extends to the fix campaign and other families

**Affected** — all 242 matched-v2 experiment receipts under R, including WP11-device. Their configuration hashes authenticate a legacy source list. **0/242** lists `matched_weight_unit.sv`. The actual matched storage, wrapper and loaded memory bytes cannot be recovered from that list. Legacy generated-file entries include null digests. Compare WP03 eval/experiment_integrity.py:126–142 with M/runner/run_cell.py:52,86–87, M/runner/run_matched_cell.sh:70–81,97–111,118–125 and M/generator/emit_cell.py:34–36. Generation and source resolution can come from the coordinator checkout while separate inputs advertise a candidate SHA. A SHA supplied as a label cannot pin a file opened by an absolute path.

**LOGIC** — for the baseline read `L/shadow_t16_p8_s7/` at d7dc111 and for the fix `L/fix_shadow_t16_p8_s7/` at e567636.

* Compare implementation_closure.json:3–10, status_summary.json:7,22–23, synth.ys:5–10 and gen/top_logic_P8.sv:18,29,37,55,62–69. The external execution path includes `taalas-sim-exec`. All **19 baseline and 29 fix** archived LOGIC tops declare 8-bit request and response tags. No matching width override. Ready is tied high. The 196 width/depth/address/trit parameter checks on 49 archived tops pass. Both tag checks fail on each of those 49, including the INIT-P intervention.
* Baseline yosys.log:1564,2318 shows an internal 8-bit register. WP03's unit matches the older `8661311` bytes (SHA-256 prefix b3fd40d9), with 8-bit tags, M/generator/emit_ooc.py:64,75. At both `a270789` and `1266d14`, M/rtl/matched_weight_unit.sv:15 defaults to 16. M/generator/emit_ooc.py:63,74,100 also leaves only eight independent stimulus bits. A resized port and an internally eight-bit design are different problems. Logs establish width, not the exact historical source hash.
* Baseline receipt_publish/p_storage_P8_logic_inferred_s7_shadow_t16_p8_s7.json:139,193–204,409–462 has the same configuration digest prefix `19f5bc24` as a 100T device run and an intervention. The fix closure still names a270789 for generation. Its execution pin `4c7e32dd4bf357f2c17cf444853e17492e1ce42e` could not be fetched from origin. That leaves 145 RTL and 29 constraint checks unverified.
* **29/29 fix publications fail their recorded receipt SHA-256.** Compare fix status_summary.json:134 with receipt_publish/p_storage_P8_logic_inferred_s7_fix_shadow_t16_p8_s7.json:466–468. Removing only `receipt_label`, `wp02_candidate_sha` and `wp02_candidate_branch` and restoring two-space JSON with final LF recovers every recorded hash. This isolates a post-hash annotation problem. There is no evidence here of a metric edit. Preserve the original and sign a separate annotation linking its hash.

**INIT-S** — R/core/init_s/P8/s7/T16/terminal_receipt.json:5–12 and yosys.log:446,2948. All 25 old logs show eight-bit tag state despite the a270789 attribution. All 25 fix logs show 8→16 resizing, e.g. R/core/init_s/fix_candidate_shadow/P8/s7/T16/yosys.log:1982–1983. D/shadow_init_s.md:44–63 cannot attribute +316/+1,134/+2,225 LUT changes solely to the skid logic.

**INIT-P** — R/core/init_p/P8/s7/T16/terminal_receipt.json:9–21 and wp02_synthesis_manifest.json:13–17 reference a separate `taalas-sim-wp03` tree. I/init_p/t16_p8_s7_rearranged_synthetic/attempt/yosys.log:446,4292,5102 shows eight-bit state. Treat the 18 core runs as unverified. A P8 count of 1,606 against WP11's 1,614 is a warning, not proof of their width.

**BRAM** — D/shadow_bram.md:39–48 describes an overlay. The 36 ten-field closure digests recompute. Without the resolved wrapper and unit bytes that demonstrates metadata consistency only.

**LUTRAM** — the 29 paired old/fix records agree exactly on packed LUT, FF and Fmax despite changed artifact hashes. P8 shows 728 LUTs on both, versus 736 in WP11. This warrants checking the consumed source before any claim of zero overhead. D/shadow_lutram_fix_candidate.md:9–19,25–53 and R/core/lutram/P8/s7/T16/terminal_receipt.json:7,37–39,56–61 carry an invalid 41-character runner identifier in 58 fix status/terminal fields. Two baseline intervention fields have 42 characters. The runner tip is fda3e11. The stated 3,927 s total also disagrees with 239 + 2,779 = 3,018 s.

**Retract** all accepted, fixed, matched-baseline or isolated area/timing-delta claims from these runs. Do not transfer qualification to the single-slot checkout (unit digest prefix 986ed8b versus 9797ed8 at 1266d14). Preserve the raw results with explicit provenance warnings. Rebuild both arms from one immutable source tree per arm, archive resolved files, reject width changes and compare dynamic-ready as well as tied-ready designs.

### 3. Both LOGIC “rearranged” runs loaded the original T16 ROM

**Affected** — D/shadow_logic.md:25,32,48, both LOGIC shadow tips and any pooled intervention result. For each read I/logic/T16_OP_logic_P8__seed7/{shadow_intervention_s7,fix_shadow_intervention_s7}/status_summary.json:114–118, cell_meta.json:10–13 and gen/weight_logic_inferred_P8.sv:18–19.

WP04 R/intervention_definition/intervention_manifest.json:19–47 binds the synthetic scheduled stream to `6e4f0c74…` and packed text to `e04a1c396bf4…` (starts 0000, 0000). Both purported treatments contain `8350bedf…` and `ef7aab84398b…` (starts 58A6, 8596). I reconstructed the checkpoint schedule and concatenated the actual readmemh banks in load order with uppercase normalization. Both match **original** T16. Both full-word hex copies in each run and the collateral INIT-P/S leaves also disagree with the requested treatment. All 46 other archived LOGIC bank sets match their intended image.

* BRAM I/bram/T16_P8_s7_rearranged_synthetic/status_summary.json:119–134 retains the original scheduled digest next to synthetic word metadata. R/core/bram/shadow_batch_progress.jsonl:36 distinguishes the treatment, but status_summary.json:4–10 reuses the control cell ID. Joining on cell ID alone collides. Both LUTRAM I/lutram/T16_P8_s7_rearranged/status_summary.json:123–126 carry synthetic scheduled codes but a different packed digest `e1f146ef…`. Missing payloads prevent distinguishing encoding differences from wrong words.
* The INIT-P attempt above has matching synthetic hex and 512 matching INIT leaves. The experiment-level logical ID still points to original T16. INIT-S has no comparable completed treatment. The WP04 binary and hex fixtures themselves pass all four byte and digest checks. I recomputed the 10,515 changed codes and the reduction in distinct INIT-P/S payloads from 512 each to 73/196 (D/wp04.md:27–38).

**Remove** both LOGIC treatments and all cross-family intervention effects. Separate parent-image, transformed-stream and consumed-file hashes. Require a verified baseline/treatment difference after synthesis.

### 4. Six of ten historical Vivado comparisons are unusable

**Affected** — Vivado D/wp11.md:4,9–17 and H/vivado_crosscheck_v1.json:233–250,338–355,443–460,758–775,863–880,968–985,1072. **All 18** P16 LOGIC, LUTRAM and BRAM observations (two images × three directives × three families) report exactly 3 LUTs, 9 FFs, zero memory, +8.783 ns slack and 821.69 MHz. A BRAM comparison with no BRAM and a LUTRAM comparison with no LUT memory have failed the experiment. The tiny identical LOGIC result is equally unusable. Nominally successful tool exits do not validate the tested design.

* “10/10, 0 failures” can describe populated final slots only. H/vivado_crosscheck_failures.json:5–19 has 18 failure records, including a PR16 label pointing at a T16 log. Inspect relative memory-file staging in fpga/vivado/s0_filesets.py:213–222 and tools/vivado_ooc_impl.tcl:31–56. The cause of pruning is unverified.
* Even the historical INIT-P T16 baseline mixes revisions. H/vivado_crosscheck_v1.json:75–124 shows 5,038 vs 3,489 LUTX and a 39.64 MHz spread. All six added T16 seed 13/29 openXC7 receipts declare a dirty 6237772 tree. H/p_storage_P16_init_p_s13_t16_clean_v1.json:32,118–128 records `1f746a02…` for the unit versus `625331b7…` at that pin. The recorded hash matches 18f8244 fpga/rtl/weight_unit_p.sv:98–108. Seed 7 uses an earlier revision. The spread confounds source and seed.
* All 30 openXC7 comparison joins and 40 Vivado WNS→MHz conversions, including ten separate P8 observations, check out. Vivado directives are not nextpnr implementation seeds. Keep each tool's resource definitions separate. R/vivado/pre_acceptance_p8_vivado.json:1–35 has consistent image metadata. tools/vivado_matched_v2_p8.sh:9,34–46 permits a supplied SHA and reuse of successes without proving source identity. The 20 tied/dynamic fix results cited in D/wp11.md:4 are a separate PR #159 (`83a971d`, cross-reference only) for 1266d14.

**Withdraw** the six comparisons, all associated speed ratios and any ten-of-ten validation claim. Treat the four INIT comparisons as descriptive until matched-source reruns. Demand post-synthesis primitive counts, real output cones and a functional test of the netlist before accepting STA.

### 5. EXT2 reports successful patches that wrote zero FASM features

**Affected** — EXT2 D/ext2_reuse.md:12–34,51–61. In R/reuse/feasibility_report.json:48–57,78–96,181–189,230–236,322–330,371–377,485–493,534–540, **all four** FASM checks report zero donor INIT sites, zero feature writes and success. The JSON patch counts are a different operation. The original scoreboard uses `wp01_pack_op_words_checkpoint` as the response source. Comparing oracle words against themselves cannot validate a patched circuit. Inherited parent timing is labeled nextpnr_timed.

R/reuse/feasibility_reviewer_table_p8_v2.json:2–45 records blocked RAM simulation alongside functional success. M/reuse/reviewer_verify.py:198–221 constructs response metadata from expected transactions. At best, independently decoded INIT leaves test coefficient readback. They do not exercise tags, MAC, latency or backpressure. R/reuse/p8_patched_timing.json:1–28 and p64_bram_large_case.json:88–114,137–146 describe fresh implementation. The 152.79 MHz result belongs to a reroute. The older and newer evidence must remain separate.

**Retract** “patched hardware verified”, unchanged-route timing validation and demonstrated end-to-end savings of ~37–46 s at P8 or ~136 s at P64. R/reuse/feasibility_reviewer_table_p8.json:12,24,36,60 and the P64 record support operation times and subtraction only. Count donor generation, verification and any reroute needed for a usable artifact. Require nonempty edits and independent PR16 readback before claiming reuse.

## P1 • Wrong populations, provenance and labels

### 6. Device and geometry claims outrun the receipts

* WP11-device R/device_replication/runs/wp02_preaccept/T16_OP_logic_P8__seed7/wp11_device_t16_logic_s7/status_summary.json:25–36 versus adjacent receipt_publish/p_storage_P8_logic_inferred_s7_wp11_device_t16_logic_s7.json:26,398,406–409. **31** status records have a 100T chip database and 200T device metadata. Six legacy device records also retain 200T metadata. See M/device_replication/run_matched_cell_device.sh:55,129,147,170–178. R/device_replication/runs/wp02_preaccept/placement_metrics.json:2–16 correctly joins all 30 final rows. Report the device inferred from invocation/chipdb separately. Reissue a binding between package, constraints, device database, netlist and result before using D/wp11_device.md:53–65 as replication.
* Geometry G/preaccept_wp02_100t/content_vs_seed_summary.md:5–15 and D/analyst_b_historical.md:36–44 transfer a P16 seed-7 OP observation to P8, other seeds and historical linear layout. R/topology/fasm_adjudication_xc7a{100tcsg324,200tsbg484}_P16_s7.json:3–23,87–110 supports non-LOGIC BEL/PIP Jaccard 1.0 **only on the tested pair per device and family**. LOGIC is about 0.181/0.049 on 100T and 0.24/0.06 on 200T. G/preaccept_wp02_100t/content_vs_seed_decomposition.json:187,259,403,419,503 limits the 12–49 MHz range to non-LOGIC. T16 LOGIC spans 2.98 MHz. Equal rounded Fmax and equal resource totals alone cannot establish identical placement or routes. Drop the universal claim.
* Geometry R/topology/historical_p16_s7_v1.json:2–16,61,92 misidentifies the T16 side as PILOT7 (also D/topology.md:3–8). Topology H/netlist_topology_v1.json:4–17,1014–1040 gives a 10,772/16,384 input difference and a structural summary. Raw paired netlists are unavailable for independent replay. Keep it as a derived comparison, without inferring routed identity or timing.

### 7. Historical copy errors include implementation-seed changes

Main T/generated/table_copy_baseline.tex:6–13 and geometry_invariance.md:5–13 reproduce. The predictor **always copies T16 seed 7**. PR16 includes seeds 7, 13 and 29. Thus **18/27, 30/45, 30/45 and 50/75** respective comparisons mix implementation seeds. Keep 19.11 LUTX / 10.20 MHz and the other copy MAEs only as post-hoc prediction errors. Retract the interpretation as isolated coefficient sensitivity. The 75-row scorer excludes FREE, despite “incl. FREE”. The matched non-LOGIC counts 20/20 at seed 7 and 28/28 available pairs survive as coordinate equality. The prose omits extra P64 INIT-S and BRAM pairs.

Geometry G/historical_linear_layout/paper_115_mixed_seed_retraction_register.md:1–28 targets `20ce092` on another branch. Its quoted prose is not the main manuscript at these lines. Apply its mixed-seed warning, not its blanket physical-identity claim.

T/main.tex:73–76 accurately rounds the P64 seed-7 result to 152 vs 116 MHz. H/t16_p64_init_s_bram_paired_seed10.md:7–22 gives INIT-S only **5/10** paired wins. BRAM wins **10/10** at P16. The extra replications differ from seed 7 in source guards for NEXYS_FALLBACK_FLAT. Do not describe these as a frozen-netlist experiment. H/logic_repro_o01_t16.json:4–9 is synthesis evidence. I found no repeated identical-netlist, identical-seed P&R pair supporting T/main.tex:314–317. Delete that sentence.

### 8. The blind and integrity-gate statements contradict the fit

* T/main.tex:40–46,201–217,226–230 acknowledges 15 T16 rows and then says the full holdout_size grid never entered fit. Production uses 49 T2 rows and **15 T16 holdout_size rows at P8/32/64**. Six included INIT rows store a failed datapath gate. See H/p_storage_P8_init_p_s7_t16_clean_v1.json:13–16,210 and T/generated/t16_blind_score_sensitivity_initfix.md:3–21. Delete “only calibration”, “never” and universal gate-pass claims. Distinguish the T2-only leave-image-out fit from the production model.
* H/datapath_reeval_v1.json:4–42 links correctly to 424 receipts with 70 corrected flags. It covers 48 T16 rows, missing 18 later replications including nine additional false flags. The corrected census fixes the assumed macro size, without proving functional equivalence. T16 sensitivity uses 43 unevenly replicated non-FREE rows versus 25 at seed 7. Label denominators. T/generated/prospective_v1_score.md:7–18 and prospective_v1_score_sensitivity_initfix.md:3–18 support 45 primary PR16 rows at 434.65/23.46 and 75 post-hoc rows at 451.69/25.14 (LUTX/MHz) from 88 attempts. Keep the primary endpoint intact.
* T/main.tex:83–86,342,490–496,595 overstates “90/90 nextpnr-timed”. Of **90 attempts**, 15 LOGIC builds were pruned before timing, 75 routed, 74 met timing, 15 diagnostic FREE rows were excluded and **59 scored**. See sealed/t32_clean_v1/seed7/p_storage_P16_logic_inferred_s7_t32_clean_v1.json:27,155–159. The 1,305/28.8 MAEs apply to those 59 only. H/t32_logic_banked_v1_cohort_report.json:4–22 and t32_logic_banked_v2_cohort_report.json:4–22,103–106 report separate 6/15 and 9/9 experiments. Do not generalize pruning to intrinsic LOGIC infeasibility. Main lines 77–82 correctly disclose a replay freeze after results were available. Call it retrospective.
* T/main.tex:59–65,403–427 uses **12** workloads, **nine** fit-disjoint and three overlapping. In the 225 MHz, zero-reservation case the evaluable denominator is two primary groups or three including retrospective groups. State the denominator next to 0% median finite regret. A tie at 100 MHz/0% is supported. The strongest heuristic varies with the scenario, including 100 MHz/25% and 50%. Count only underlying route observations as measured_eda. Floors, reservation scenarios, recommendations, MAEs and losses are modeled or derived.

### 9. Historical pins cannot reproduce the advertised closure

Main has 362 v2 records (341 measured_eda, 12 censored, nine unverified). Of the 264 PILOT7/T2/T16 clean-v1 records, **263 report a dirty tree**. Dirty status alone can arise from output files. The byte comparisons below are stronger evidence.

| Failure | Evidence and disposition |
|---|---|
| Static source hashes | 88 mismatching fields. Main has 36 pilot7_p8_main, 36 pilot7_c6, six ramgate and four nexys_fb discrepancies. Another six are the Vivado branch additions in §4. See H/p_storage_P8_bram_s7_pilot7_p8_main.json:135,261–276 and the per-field ledger. Quarantine these revisions. |
| Generated source replay | 35 mismatching fields, split into 24 pilot7_p8_main, four pilot7_c6, five T16 LOGIC and two T32 banked v2. H/p_storage_P8_logic_inferred_s7_t16_clean_v1.json:119–130,464–467 records a modified explicit_init.py. A clean 637e7df emits case logic instead of the later readmemh form at 13a2097. See paper/sections/logic_exclusion_and_equiv.tex:6–11. H/p_storage_P16_logic_inferred_s7_t32_logic_banked_v2.json:300,596–599 and seed 13 disagree on the reader. Treat these as replay failures until the build environment and dirty inputs are recovered. |
| Unreplayable T2 | H/p_storage_P8_bram_s7_t2_clean_v1.json:124,180,479–488. The 660eee3 CLI lacks the recorded T2 image capability and emit.py is dirty. A matching logical digest cannot validate this wrapper. |
| Wrong FF scope | The old LOGIC receipt in §2 at lines 203,220,251,265 reports 75 FFs versus 1,166 routed. Its yosys.log:13270,13298 shows exactly 75 FDRE in the wrapper and 1,166 in the whole design. H/p_storage_P16_init_p_s7_t16_clean_v1.json:211–219,283 also shows 139 vs 2,212 FFs and 1,024 vs 512 LUT6_2, with 512 actual INIT leaves vs 64 expected. Reject flat FF comparisons including the copied openXC7 fields in WP11. Re-extract whole-design counts and keep packed cells, physical sites and logical primitives separate. |
| Clock identity | T/main.tex:287–292 says u_unit.clk. fpga/constraints/p_storage_ooc.xdc:8 constrains top-level clk at 10 ns. Report that port and the actual timing path separately. |

### 10. WP02, WP03 and WP05 qualification numbers are stale or missing

* WP02 D/wp02.md:5,50–89,115–142 at **04b7596** disagrees with its own R/synth/synth_matrix_results.json:13,246,322 across **20/20** primitive rows. T16 P8 LUT6 in LUTRAM/BRAM/INIT-P/INIT-S/LOGIC order reads 386/354/684/1,042/1,044 in prose versus 368/336/666/1,024/827 in the result. The prose matches the other matrix on 5ac4cf6. Regenerate by revision. R/qualification/wp02_sim_matrix_summary.json:2–8 and wp02_stress_sweep_240_1266d14b.json:2–7 identify 526b636 and 1266d14. Neither qualifies the single-slot unit.
* Single-slot D/codex_wp02_area_review.md:5,11–35 and D/codex_wp02_skid_review.md:3–5,37–45 are local reports. The +613 packed delta is a raw historical comparison with the width confound above. Local 1,928→1,299 LUTs, 667→363 INV, 240/240 and 40-configuration statements have documentation (including docs/fpga-flow.md:247–255), without corresponding raw single-slot run receipts in these trees. Keep unverified until archived. Never use the 8095c4c pruned path as an area baseline.
* WP03 D/wp03.md:34–41,112–126. R/runner_tests/preacceptance_t16_p8/preacceptance_summary.json:1–12 and subsequent rows give stage seconds and RSS, with **no Fmax values** for the five claimed timed cells. Five historical ingests mark qualified despite a failed timing check, e.g. R/runner_tests/acceptance/historical/p_storage_P8_bram_s7_t16_clean_v1/status_summary.json:206–216. These are runner demonstrations. Exclude them from scientific success counts.
* WP05 D/wp05.md:82–90 claims 133–195 errors and 128/128 issued/drained on five families. R/qualification/continuous_req_stress_ef77d4dd.json:2–28 contains **only LUTRAM**, 133 errors, accepted/drained 128/128 and lost_rsp_pulse=false. Its explanatory note claims a dropped pulse anyway. Keep the payload counterexample. Delete the upper endpoint, universal count and pulse-loss claim. R/qualification/matrix_summary.json:14–19 covers INIT-S alone. Five separate T16 P8 verdict files fail, e.g. t16_P8_bram.json:98–110, on a different pin/test. They cannot fill in the missing stress rows.

## P2 • Traceability and editorial corrections

### 11. Track C tables and numeric claim register

I ran `python3 -m eval.track_c.pipeline --out /tmp/ar27/tables` in an isolated archive of main. [Replayed tables and membership](audit_receipts_tables/) are saved alongside this report. The three tracked TeX tables (geometry_invariance, copy_baseline, init_mechanism with the table_ prefix) reproduce byte for byte. Most other input tables are generated at build time. The replay verifies the calculation given those receipts, subject to §§1–10.

| Paper location | Trace and required change |
|---|---|
| T/sections/mechanism.tex:10–21,34–35 | **Wrong image.** eval/track_c/pipeline.py:191–205 supplies PILOT7 for margins. Regenerated table_cost_decomposition_summary.tex:6–10 explicitly says PILOT7. Withdraw **0.06–0.13 pp as T2** and correct the right-hand figure and caption. Separate a seed-7 winner from a three-seed median. Residual MAC/control LUT allocation is a proxy derived from inventories. |
| T/main.tex:43–56,219–241,443–450,470–480,525–532 | Replayed 64/57 production/balanced rows, 30 T2 holdout rows, selected versus full 324.9/13.53 vs 1,285.1/16.25, and T2→T16 1,315.9/39.42, reverse 893.9/24.42. See regenerated table_blind_holdout_mae_compare.tex:6–7, table_t16_blind_extrapolation.tex:6–10 and loo_image_size_cv.json:165–169,366–370. Keep as projected errors on the specified historical population. |
| T/main.tex:57–58,242–247,424–425 | **Unverified old snapshots.** The 45-row trim's 86.6, 29-row 51.99 MHz / 3,150 LUT and prior all-seed 7.4% are missing their matching scored receipt lists and predictions in the audited release. Delete or publish the exact old inputs and script version. |
| T/main.tex:71–72,321–355 | H/model_accuracy_s0.json:3–13,69,90–92 supports 1.57312 BPC and [1.556,1.590] as measured_software. Manifest body and three checkpoint hashes match. H/p_storage_P64_logic_inferred_s7_t2_clean_v1.json and the seed-7 grid support 29/30 T2 timing successes and the 94.8 MHz miss. Drop the stale TODO for T2 seeds 13/29. |
| T/main.tex:305–308,366–392,455–467,515–577 | T16 P8 BRAM path (H/p_storage_P8_bram_s7_t16_clean_v1.json:352–362), T2 seed-7 device-fraction minima, T16 timing rows, PILOT7 means and five ten-seed corners trace to the respective clean-v1 receipt grids. Regenerated table_t16_routed_fmax.tex:6–10, table_seed_variance.tex:6–20, table_seed10_replication.tex:6–10 support the rounded values, including 173.40–243.37 and median 220.80 MHz. The matched-seed delta table at T/sections/mechanism.tex:55–60 uses **one** seed per displayed pair. Call these seed-7 differences. H/t16_p16_bram_lutram_paired_replication.md:7–21 instead supports 31.22 MHz median across ten seeds versus 5.57 at seed 7. |
| T/main.tex:403–440,486–503 | Regenerated table_tournament_scenarios.tex:10–18, table_tournament_summary.tex:6–14 and table_t32_blind_extrapolation.tex:6–9 reproduce descriptive arithmetic, subject to §8. T32 INIT-P is 3,114.7 LUTX error on 14, a modeled error. |
| paper/sections/logic_exclusion_and_equiv.tex:26–32 | H/functional_equivalence_coverage.json:2–42 is a hand-authored coverage inventory (eval/functional_equivalence_coverage.py:12–49). The generated “yes” entries are test references. Neither an executed pass receipt per image nor post-synthesis evidence follows from them. Replace with exact executable, verdict, implementation and widths, including failures in §1. |
| EXT1 D/ext1_populations.md:7–20 | R/populations/preregistration/ext1_populations_prereg_v1.json.sha256:1 says f4ccd16d… while current v1 hashes to f4a24c94… like v2. Recover historical v1, preserving its original sidecar. Active v3 verifies. All 48 image/width triples independently reproduce logical, OP and packed hashes. BPC rows trace to R/populations/validation/tinystories_training_validation.json:40–43,85–93,134–142,183–191 and 2,714 s to checkpoints/tinystories_sequential_wall.log:8. This is training and transformation evidence only. |

### 12. Legacy paper/main.tex

| Lines | Audit disposition |
|---|---|
| 27–37,166–189,214–221 | H/compile_tiny.json:2–15 plus its layer list supports the 320 arrays and 655,360 weights. H/compile_bitnet_block0.json supplies the separate 6,912 fan-in. Width bounds and 20,480 dual-output leaves are arithmetic. |
| 206–212,233–236 | The old 20-cell sweep has 15 status-1 failures. Eleven failed runs still print a frequency. See H/p_storage_P8_lut.json:8,197–216. Keep pack counts only when that stage completed. Remove any failed-route frequency presented as a successful nextpnr_timed result. A behavioral CI assertion needs its run log. |
| 243–299 | H/physical_{tile,slice,proj,proj_proj3r,proj_proj1}.json:5–22 anchor layout metrics and slack-implied clocks. H/hier_extrapolation.json:88 and H/estimate_*.txt:35 are estimates. Keep extrapolation projected. |
| 308–342 | H/fpga_{tile,slice,proj}.json:4–22 and local/pipe variants support ECP5 block observations at their reported timing status. **No run receipt** for 7.5 h, ~20,000 wires and wrapper 8:51 at lines 321–323 (docs/status.md:369 only). Remove or mark operator-reported. |
| 349–370 | H/fpga_full_pack.json:4–10 and fpga_full_pack_seqdiv.json:4–10 support 281,221→100,787 cells and 74.9% nominal capacity. Pack only. H/pack_study.json:2–16 uses bare measured for a tool study. Use measured_eda. Preserve the missing-factorial caveat. |
| 371–373 | **93,131, 69%, 29.25 MHz** are in docs/status.md:295 without matching stage receipt. H/cloud_nexys_video_openxc7_cloud.json:50–69,85–96 is a different run with 93,064 and 32.09 MHz pre-route. Do not substitute or call either routed timing. |
| 385–425 | The 2,147,483,646 cap and ~41 h are narrative (docs/fpga-flow.md:132). H/fpga_full_static_10h.json:12–32 and fpga_slice1_static_10h.json support static progress. Lines 28–29 of the full summary also support 08:13 and the first 40 h cap. The 08:25 exit 143, 08:48 save and subsequent router-only relaunch lack a matching staged-run receipt. Delete the precision or archive the logs. |
| 439 and paper/sections/model_quality{,_table}.tex | H/model_accuracy.json:26–32,72–90,120–147,166–185,213 traces 1.537, 1.507, 1.481 BPC, 0.018 nats, 81.25%, the two nonzero counts and 100% Q16 agreement on val_w0 only. The next 64-token window gives 98.41%. **Remove 75%** at model_quality.tex:26–30 without the old window receipt. Current val_w0 reports 60.32% QAT/integer. Separate export_diagnostic.json:9–19 gives 69.79% on another 96-token window. H/logit_bitexact_ci.json:270–272 records only chip “ok”. Lines 37–48 of model_quality.tex can describe harness intent, but the 61-character and 16-generated-character coverage lacks a per-vector run receipt. |
| 443–474 | H/sim_bitexact.json:2–13 and efficiency.json:7–37,88–113 cover simulation and cycle estimates. **Retract “90 MHz measured wire”** at line 474. No board/wire measurement receipt. Separate the clock setting, derived baud and projected throughput. |

External literature numbers, RTL dimensions, model settings and experiment design choices are not empirical outcomes of this repository. They require their own source or design citation. This register concerns local claims. Missing data preclude certifying every individual numeral or the contents of every plotted PDF.

## Checks that passed and limits of this audit

* Geometry G/historical_linear_layout/macros_geometry_seed.tex:4–16 maps to geometry_seed_analysis.json:11–65,2829–2862,3453–3463 and the paired reports. Independently recomputing the 40 **within-PR16** non-LOGIC seed-7 versus seed-13/29 contrasts gives 40 equal LUTX, zero equal occupied counts, zero equal Fmax, mean/max absolute MHz differences 12.0083/32.17 and occupied differences 22.4/118. These are valid seed contrasts. They do not measure a change of image.
* Summed Yosys and nextpnr seconds from shadow status_summary.json stage arrays (example L/shadow_t16_p8_s7/status_summary.json:39–53) reproduce BRAM 3,412, INIT-S 3,560/4,458, LOGIC baseline 1,638 and LUTRAM baseline 3,396. The LOGIC fix set sums to 3,029. INIT-P's 1,747 s in D/shadow_init_p.md:26–29 is driver wall time, a separate measure from summed stages. The LUTRAM fix exception is in §2.
* **616** v2 versions under results/ plus **178** sealed (90 T32 and 88 PR16) match both canonical configuration digest fields. All 757 non-null routed Fmax rows indicate legal routing and nextpnr_timed. This internal check cannot validate source identity, frequency on silicon or even circuit function. Seven main sealed manifests and 268 file links, including repeated T32 entries, verify.
* Static RTL fields give 3,673 matches, 88 mismatches and 145 unverified. Generated fields give 1,349 matches, 35 mismatches, 223 recorded with no successful replay and 754 absent digests. Each logical/image hash field has 656 matches and 138 unverified. Input manifests have 6,352 matches and 944 unavailable fields. Hardware tool binaries and host-only chip databases were unavailable for independent hashing.
* 217/246 status→receipt byte links pass and §2 explains the other 29. All 246 status→receipt joins agree on image, P, style and implementation seed. This cannot detect a wrong image behind two matching labels. Of 723 indexed route/netlist/FASM artifacts, only three are archived and hash-verifiable, all in the old LOGIC T16 P8 seed-7 directory. All 480 separately referenced historical synthesis manifests and corresponding scripts are unavailable at the recorded paths. For matched-v2, 49 archived generation manifest copies agree. Other missing payloads stay unverified.
* The counts are per field or link. Different tests frequently flag the same run. The [counts file](audit_receipts_counts.txt) should never be summed as a count of invalid experiments.

### Reproduction

Run from the audit checkout with Git, Python and NumPy. Fetch the recorded commits first if cloning elsewhere. The checker uses local Git objects only and prints failures separately from missing evidence.

```bash
python3 scripts/check_receipt_closure.py \
  --pins ../audit_receipts_pins.json \
  --regen ../audit_receipts_regen.json \
  --out ../audit_receipts_checks.jsonl 2>../audit_receipts_counts.txt
```

The [checker](audit-receipts/scripts/check_receipt_closure.py) returned **1** as expected for contradictions. Exit 2 means incomplete evidence alone. Omitting --pins selects current matching remote refs. Omitting --regen leaves historical generated-source comparisons unknown. Inventory rows give full ref membership. For identical receipt bytes, linked artifacts are checked in the first listed tree. The script handles the observed schemas and treats the Vivado FF floor as a sanity check. It does not validate every arbitrary JSON key or infer execution from a passed digest.

The [regeneration map](audit_receipts_regen.json) contains diagnostic SHA-256 values from isolated Git archives at the recorded revisions, plus the exact-path tip and a comparison revision. I fetched 18 additional historical T32 commits. For each supported image I ran `python3 -m fpga.p_storage.emit --image <lowercase-id> --p 4 8 16 32 64` on a fresh output directory. The pinned Ankhdjet decoder was unavailable. The diagnostic substitute checked that all weights belonged to {−max_abs, 0, +max_abs} and returned int8 signs and the positive scale. This is an independent reconstruction, **not a certified reproduction of the original build environment**. The checker separately decodes checkpoint bytes and checks available OP payloads, LOGIC bank files and INIT literals directly. No replay substitutes for missing build inputs.

### Minimum evidence for reinstatement

1. Preserve failed attempts and original hashes. Resolve every opened source, include, memory file, top, define, constraint, tool and chipdb before synthesis. Archive the bytes keyed by digest. Reject dirty or cross-checkout inputs unless the exact patch is archived and bound to the run.
2. Check elaborated parameters and connected widths, legal address coverage, memory primitive counts, output reachability, and independent word readback. Stop on resizing, pruning or a treatment identical to its control. Test full tag range, stalls and back-to-back traffic on the archived implementation.
3. Use a common device and seed set per pair and retain every failed/censored row. Publish the analysis membership, exclusion reason, metric stage and immutable receipt link per table cell. Split primary and retrospective populations. Re-run STA on the exact artifact claimed.
4. Reserve simulated for executed tests, measured_eda for the actual EDA stage, nextpnr_timed and vivado_timed for their respective valid timing reports, measured_software for evaluated software, projected for modeled quantities and unverified for absent evidence. Reserve board measurements for instrumented runs.
