# Status

**Last updated: 2027-01-02 (**#202** P64 arbiter **`arbiter_complete: true`** — **16 384** walks, **`verify_p64_arbiter_groups` 0–15** OK; **`ARBITER_FULL_SHA256=20020bac…`**; adjudicated map **`sha256=e9785941…`** (**64** cases) via **[#224](https://github.com/saurabh4269/taalas-sim/pull/224)**; coordinator parallel **INIT_50** stopped; **ADR-162** merge **`main`** + **`READY`** pending).**

**Last updated: 2027-01-02 (Codex rescore **5** / **#202**: **`merge_p64_arbiter_full --groups-only`** interim receipt **15 360** walks / **60** tile×keys (**`ARBITER_FULL_SHA256=1719fcf4…`**), **`coverage_attestation`**, **`p64_adjudicated_bram_map.json`**, **`p64_arbiter_fasm_attestation.json`**; group **10** pending; **ADR-164**).**

**Last updated: 2027-01-02 (P64 arbiter **L-224** Y130 reruns on probe: **groups 0–1** [#218](https://github.com/saurabh4269/taalas-sim/pull/218), **2 & 12** [#219](https://github.com/saurabh4269/taalas-sim/pull/219) merged; **`verify_p64_arbiter_groups` 0–1, 2, 12** OK after stale probe-tree cleanup).**

**Last updated: 2027-01-02 (P64 arbiter **group 11** — **INIT_58** + **INITP_0B** dual **RAMB36** **SDP RW72** tiles **BRAM_R_X51Y130/Y125**, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `g11_*.json` + `groups/group_11.json` SHA **`d84fa43c…`**; parallel cloud nextpnr wall **~5038** s, per-shard peak RSS **~2241** MiB; **agree_indep_routed_convention 64**).**

**Last updated: 2027-01-02 (P64 arbiter **group 10** **4/4** shards: backup VM **`BRAM_R_X51Y130_INIT_50`** **256/256** **`agree_learned`**, identity+FASM pass; **`groups/group_10.json`** **1024/1024**; coordinator may **`try_install_p64_shard.sh`**).**

**Last updated: 2027-01-02 (Codex rescore **#202**): **`READY`** after **`verify` 0–15** → **`arbiter_complete`** → retarget **`main`** (**ADR-162**).)**

**Last updated: 2027-01-01 (Prospective **multi-image v2** **#191** → **`main`**, merge-prep after **`main`@`86bf27f6`** + integrity **#203** @ **`1f3080f1`**). **Final frozen primary** @ **`6f9d3650`** (`scored_cohort_complete`, **`score.py`** **`5824116d…`**): **H1** holdout **0/32** exact reuse; **H1 boundary (MI2_DEG_Z non-logic)** **0/8**; **H2** **10/10** any_difference. Artifacts: `prospective_multi_image_v2_score_primary_frozen.json`, annotated score sidecar, WP02 supplementary **50/50** ref `ok`, POST-HOC geometry table, disclosure seals. **Geometry #144:** amendment **`100000Z`** — Table III **`2/2 primary + 1/1 exploratory`**.**

**Last updated: 2027-01-02 (PR **#208** `cursor/p64-arbiter-shards-8ec6` → **`main`**: merge conflicts resolved with **`main`**; P64 arbiter **14/16** group manifests **2–15** incl. **group 6**; **`merge_p64_arbiter_full.py`** + interim `p64_routed_map_arbiter_full.json`; **ADR-154**–**ADR-158**).**

> **Plan pointer (2026-12-13):** Venue retargeted to **FCCM 2027 long paper** (abstract 10 Jan 2027 AoE, paper 17 Jan 2027 AoE, verified on fccm.org). Plan: [../plans/fccm-2027-plan.md](../plans/fccm-2027-plan.md) (GPT-6.3 Astra; projected schedule, gates G0-G12, fallback Tracks A-D, cloud briefs in section 12). Proposed S0 execution amendment: [specs/S0-fccm-execution.md](specs/S0-fccm-execution.md); daily dashboard: [fccm-dashboard.md](fccm-dashboard.md). Supersedes the FPL timeline in [../plans/publication-plan-2026-12-12.md](../plans/publication-plan-2026-12-12.md) for scheduling only; S0 thresholds unchanged until G0. Planning only; no EDA run.

> **Spec pointer (2026-12-13):** S0 experiment contract (W03): [specs/S0-experiment-spec.md](specs/S0-experiment-spec.md). Candidate for G0; owner/orchestrator acceptance pending. No EDA run, no `fpga/` edits.

> **Review pointer (2026-12-12):** GPT-6.3 Astra architect review with Claude second opinion: [../reviews/astra-6.3-review-2026-12-12.md](../reviews/astra-6.3-review-2026-12-12.md). Findings only; no fixes applied.

**Last updated: 2027-01-02 (PR **#178** READY @ **`b303fe22`**: merge **`main`** **`db6b5a0f`** pending; **L-223** anon `.log` scrub; full `ci`+`paper` green).**
**Last updated: 2027-01-02 (PR **#178**: Codex re-score 3 — INIT-P stall cal **fail/fail/pass**; incr.\ outer **0.572**/**2.872**\,s; v2 **48** routed + **2** synth-only).**
**Last updated: 2027-01-01** — PR **#151**: **L-222** fixes `test_prospective_multi_image_v2` subprocess venv/**`PYTHONPATH`** (CI `test`); WP05 **ADR-153** receipt bytes unchanged.
**Last updated: 2027-01-01 (PR **#150** on **`main`**: WP11 100T **H1 24/24** **H2 6/6**; **ADR-151**/**ADR-152**).**
**Last updated: 2027-01-01 (PR **#173** on **`main`**: INIT-P **23/23** bound; **ADR-170**).**
**Last updated: 2027-01-01 (PR **#191**/**#167** on **`main`**: prospective v2 **50/50**; **ADR-149**/**ADR-140**–**144**).**
**Last updated: 2027-01-01 (PR **#178**: prospective v2 in manuscript; anon body **8/8**; Track C paper **ADR-153**).**
**Last updated: 2027-01-01** — WP02 frozen **`0a5d430`**; **40/40** sim. [Audit](matched_v2/audits/codex_audit_rtl_20270101.md).
**Last updated: 2027-01-02 (P64 arbiter **group 13** — **INIT_68** + **INITP_0D** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_13.json` SHA **`abab8e24…`**; wall **3745** s, peak RSS **2240860** KiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 8** — **INIT_40** + **INITP_08** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_08.json` SHA **`84f5d21b…`**; cold nextpnr wall **~3330** s; probe retries **L-200**).**
**Last updated: 2027-01-02 (P64 arbiter **group 4** — **INIT_20** + **INITP_04** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_04.json` SHA **`7e38e330…`**; wall **3960** s, peak RSS **~2.1** GiB; parent **RAMB36** LOC both tiles **L-200**).**
**Last updated: 2027-01-02 (P64 arbiter **group 1** — **INIT_08** + **INITP_01** dual tiles, **`sample_y_step=1`**, **1024** probes: **`agree_learned 1024`**, **`agree_indep_routed_convention 512`**; `shards/group_01.json` + `g01_*.json`; wall **~11545** s; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 2** — **INIT_10** + **INITP_02** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `group_02.json` / `groups/group_02.json`; cold nextpnr wall **~110** min; **`routed_probe_tile` BRAM_R_X51Y125** on OOC probes; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 12** — **INIT_60** + **INITP_0C** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_12.json` SHA **`481f2d9f…`**; nextpnr wall **1:45:45**, peak RSS **2240984** KiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (**P64 full arbiter** shard **group 3** — `group_03.json`, **sample_y_step 1** / full **256** Y × **4** tile-keys, **1024** probes: **agree_learned 1024**, **agree_indep_routed_convention 512**, **agree_indep_internal 64**; wall **~3946** s cloud openXC7; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 6** — **INIT_30** + **INITP_06** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_06.json` SHA **`b1f8689e…`**; nextpnr wall **~2718** s, peak RSS **~2.2** GiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 5** — **INIT_28** + **INITP_05** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_05.json` SHA **`dc5a3143…`**; cold nextpnr wall **59:02**, peak RSS **2240824** KiB; `p64_arbiter_shard_group.py --group 5`).**
**Last updated: 2027-01-02 (P64 arbiter **group 14** — **INIT_70** + **INITP_0E** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_14.json` SHA **`5bae6195…`**; cold nextpnr wall **3467** s (cached manifest replay **~2** min), peak RSS **2240876** KiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 15** — **INIT_78** + **INITP_0F** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_15.json` SHA **`ab79b51f…`**; cold nextpnr wall **~3540** s, peak RSS **~2.2** GiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (P64 arbiter **group 7** — **INIT_38** + **INITP_07** dual tiles, **`sample_y_step=1`**, **1024/1024** → **`learned_greedy_subseq`**; `groups/group_07.json` SHA **`ecbca580…`**; cold nextpnr wall **1:39:08** (~**5948** s), peak RSS **2240948** KiB; branch `cursor/p64-arbiter-shards-8ec6`).**
**Last updated: 2027-01-02 (Full P64 routed arbiter merge **in progress**: probe branch interim **50/64** tile-keys **12576/12576** learned (SHA **272743a7…**); **`run_all_p64_arbiter_shards.sh`** → `p64_routed_map_arbiter_full.json`; shard groups via PR **#208** @ **`335f92cd`** (**group 1** **1024/1024**); gap fill **9–12+0** on coordinator/helpers; **`READY`** after **`arbiter_complete`**. Prior y8 receipt unchanged.)**
**Last updated: 2027-01-02 (Codex rescore **#3** / PR **#202** follow-up: **P64 routed map arbiter** — dual **RAMB36** **SDP RW72** walking-one nextpnr probes agree with **learned_greedy_subseq**, not **independent_zero_baseline** (`p64_routed_map_arbiter_y8.json`, **32** Y samples × **2** tiles, **INIT_00**); receipt **`6897c9d9811c5f51024022815e8c95d7812a26352e19bbbe6d588c0af7591273`** — **fasm2frames**+**xc7frames2bit** bitstream SHA on P8/P64 bram+init_p; **fasm2bels** install still **derived** (conda ToS accepted; `python-sat` link fail). INIT-P learned=indep **pin_perm pass** (X_ORIG_PORT). ADR-147/148, **L-199**).**
**Last updated: 2027-01-01 (PR **#192** integration @ **`main` `1ea08a6d`**; **R1** owns lutram/init_p **functional_sim** receipt — orchestrator merges **R1**/**R2**/**R3** child PRs as CI greens).**
**Last updated: 2027-01-01 (PR **#192** `verified_independent_update.json`: **8/8** families P8/P64 seed **7** `overall_pass` after Verilator functional_sim rerun for **lutram** + **init_p**; decode **0/16384**).**
**Last updated: 2027-01-01 (PR **#188** merge **`origin/main`** incl. **#171** **`8a515164`**; ADR-138 **decided**: keep WP02 acceptance **`0a5d430`**; prototype **`bfaa8c9`** campaign-only; sim matrix **40/40** @ acceptance — [wp02_prototype_decision.md](matched_v2/wp02_prototype_decision.md)).**
**Last updated: 2027-01-01 (TASK B **INIT-S** + **BRAM** verified update **pass** — `verified_independent_update_bram_init_s.json`, ADR-145).**
**Last updated: 2027-01-01 (Task A patched-impl cosim **lutram** + **init_p** **pass** — `patched_implementation_sim.json`, ADR-144).**
**Last updated: 2027-01-01 (INIT-P verified independent FASM P8+P64 — ADR-142, [init_p_update_boundary.md](matched_v2/init_p_update_boundary.md)).**
**Last updated: 2027-01-01 (Legacy vs template LUTRAM B2Q P8/P64 — `legacy_vs_template_update.json`).**
**Last updated: 2027-01-01 (Task C incremental benefit — `incremental_benefit_measure.json`, ADR-143).**
**Last updated: 2027-01-01 (Independent verified update combined receipt — `verified_independent_update.json`, ADR-140).**
**Last updated: 2026-01-01 (opaque P8 s7: **digest_compare** — opaque vs **0a5d430** bound T16 routes **not** byte-identical; **root_cause_bound_wp02_0a5d430_P8_s7.json**; INIT-P Verilator smoke **PASS** after `layout.op_stream` emit + `advance`-gated read (PR **#183** follow-up); off-merge).**
**Last updated: 2026-01-01 (EXT2 root-cause B2Q P8 s7: Yosys/ABC recluster not seed noise; BEL Jaccard **0.07–0.19**; `root_cause_B2Q_P8_s7.json`; PR **#182**).**
**Last updated: 2026-01-01 (cross-stream reuse P8: B2Q `a2423158…` + WP04 `6e4f0c74…` full routes ok; T16-route patch failure receipts; PR branch `cursor/nonzero-edit-stream-reuse-c7fa`).**
**Last updated: 2026-01-01 (EXT2 PR **#177** §5 audit on **#158**: FASM coefficient gate **512** writes INIT-P P8; `functional_ok` **init_p/lutram/init_s** yes, **bram** no; savings via `end_to_end_reuse_s`; retractions in [ext2_reuse.md](matched_v2/ext2_reuse.md); WP02 **`0a5d430…`**; P64 matrix **#158** in flight).**
**Last updated: 2026-12-31 (PR **#128** merge `origin/main` **a6c0b9e** post **#124**/**#131**/**#125**: ADR-119 membership + tournament **130**; **41811b1** snapshot (no pipeline `git`); frozen pool **`c3e7ef55…`**; **ADR-114** anon export; **ADR-111** LOGIC v2 **9/9**; **ADR-122** Nexys prepare; prospective verify **`atol=4e-12`**; `paper.yml` from `main`).**
**Last updated: 2026-12-31 (`main` **29d24e5** **#113** ADR-110 v1 **6/15**; **#125** ADR-111 v2 **9/9**; ADR-116/117; **#123** related-work; **#122** ADR-118 INIT sensitivity; **#126** ADR-115 T16 P=64; **#127** ADR-120 tournament; **#130** ADR-121 geometry).**
**Last updated: 2026-12-31 (cloud Nexys **ADR-122**: `fpga/cloud_nexys_prepare.sh` + digest gates for fresh-clone Azure full-chip; PR pending).**
**Last updated: 2026-12-31 (PR **#124** atop **`main`** post **#126**/**ADR-115**: hash-pinned export skip scrub; identity audit — **0** author/email/github/IIT hits in pinned bytes; **178** sealed-receipt lines with box host paths (`taalas-research` / `taalas-ws` / `/home/ubuntu/`); preregistered **0**; digest self-test in `eval/test_anon_tools.py`; temporary `TRACK_C_SKIP_TOTAL_PAGE_CAP` until **#115**; ADR-121 geometry, **#123** anon **10** pp, ADR-117/118).**
**Last updated: 2026-12-31 (main incl. #121/#123/#129; T32 LOGIC v1 **#113** **6/15**, v2 **#125** **9/9**; ADR-116 replay 20/20; ADR-117 prospective_v1 score **88** receipts / **45** MAE rows; Track~C related-work cites (#123)).**
**Last updated: 2026-12-31 (PR **#126** ADR-115 T16 P=64 replication + frozen production calibration pool `c3e7ef55…`; merge `main` **e12a311** post **#122**: ADR-118 INIT gate sensitivity + clustered bootstrap CIs; **#123** related-work; ADR-116/117).**
**Last updated: 2026-12-31 (`main` **e12a311** **#123**/#**122**/#**121**: related-work + anon **10** pp; ADR-117 **88**/**45** prospective score; ADR-118 INIT sensitivity + clustered CIs; **PR #127** ADR-120 Codex 31b tournament tables on `cursor/codex-tournament-figures-030b`).**
**Last updated: 2026-12-31 (PR **#130** merges `main` through **#129**: **ADR-121** geometry invariance — T16 vs PR16 **24/24** non-logic exact coords where paired; post-hoc copy baseline **19.11** / **10.20** vs ridge **503.46** / **22.06** on **27** cal-width rows; `paper/track_c/generated/geometry_invariance.*` + three TeX tables; **ADR-117** prospective_v1 **88** receipts / **45** MAE rows; **#123** related-work cites; **#129** Nexys `bash` helper fix; anon PDF **10-page** budget per **#123**).**
**Last updated: 2026-12-31 (`main` **c974295** **#123** Codex related-work cites + anon **10** pp; ADR-117 **88**/**45** prospective score; ADR-118 **#122** T16/T32 INIT sensitivity + clustered bootstrap CIs).**
**Last updated: 2026-12-31 (Nexys fallback-board **checker campaign closed**: T16 P=16 BRAM `route_incomplete` hard cap **06:30Z** iter **8** `overuse=13183`; T16 **P=8** BRAM `route_incomplete` stagnation kill **08:01Z** iter **5** `overuse=12193**, log stale since **04:09Z**; **no measured_board**).**

## Open issues

| ID | Symptom | Status |
|---|---|---|
| **O-01** | T16 **LOGIC** `verify_ooc_datapath.py`: **datapath_pruned** vs routed on same nominal closure | **Closed (diagnosed)** — pre-L-95 inline case ROM inferred **RAMB36**; committed `t16_clean_v1` uses readmemh + `rom_style=logic` (**0** synth RAMB on all **5** LOGIC receipts). Repro: `fpga/p_storage/run_t16_logic_repro.sh`. See `results/logic_synth_diagnosis.json`, ADR-103 |

## PILOT7 P=8 BRAM vs LUTRAM paired replication (ADR-104)

Cloud VM (`fpga/cloud_nexys_toolchain_install.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`, `PARALLEL_JOBS=2`). Driver: `fpga/p_storage/run_pilot7_p8_bram_lutram_paired.sh`; seeds **1/2/3/5/7/11/13/17/23/29** (same set as ADR-097 P=8 BRAM corner). **10/10** matched pairs on `pilot7_clean_v1`; **7** new LUTRAM receipts (BRAM peers already on `main`); shared weight inputs verified before pairing. All **20** arms: `wire_overuse==0`, `timing_met=true`, **nextpnr-timed** fmax. Median BRAM **220.80** MHz vs LUTRAM **231.14** MHz; median paired Δ (LUTRAM−BRAM) **+6.88** MHz (bootstrap 95% CI **[-1.80, +24.93]** MHz); Wilcoxon two-sided **p≈0.074**; LUTRAM wins **7/10** seeds. Median routed LUTX **1101** (BRAM) vs **1210** (LUTRAM); median RAMB36eq **0.5** vs dist RAM cells **24**. Report: [pilot7_p8_bram_lutram_paired.md](../results/pilot7_p8_bram_lutram_paired.md). Tool wall/RSS **unverified**.

## Ten-seed fmax replication (near-crossover corners, ADR-097)

Cloud VM (`fpga/restore_box_toolchain.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`). Driver: `fpga/p_storage/run_seed10_replication_sweep.sh` (`PARALLEL_JOBS`, pre-emit, seeds **1–29** set). Corners: PILOT7 P=8 BRAM (mandatory), PILOT7 P=16 LOGIC, PILOT7 P=32 INIT-S, T2 P=16/P=32 BRAM — selected when family mean gap < seed swing on existing `pilot7_clean_v1` / `t2_clean_v1` baselines. **50/50** new/updated receipts; all committed corners report `wire_overuse==0`. Routed fmax is **nextpnr-timed** (100 MHz OOC). Summary table: [../results/seed_replication_table.md](../results/seed_replication_table.md). PILOT7 P=8 BRAM across 10 seeds: min **173.40** MHz, median **220.80** MHz, max **243.37** MHz, IQR **14.06** (seed swing **69.97** MHz on this corner). Winner stability across seeds with all five families at P=8 remains **LUTRAM-biased** (seeds **7/13/29** only). Tool wall/RSS **unverified**.

## PILOT7 clean width sweep (implementation seed 7, attempt `pilot7_clean_v1`)

Cloud VM (`fpga/restore_box_toolchain.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`). Driver: `fpga/p_storage/run_pilot7_clean_sweep.sh` (or env from that script on `fpga/box_queue/run_storage_width.sh`). Receipts: `results/p_storage_P{4,8,16,32,64}_{family}_s7_pilot7_clean_v1.json`. **30/30** pass `verify_ooc_datapath.py`, `eval/test_experiment_receipt_integrity.py`, real **RAMB** on `bram` and **RAM\*** on `dist`, `wire_overuse=0`, `period_ns=10.0`, non-empty census fields (ADR-078–081). Routed fmax is **nextpnr-timed** on `u_unit.clk` (100 MHz OOC), not board-measured; `preroute_fmax_mhz` in receipts is a **pre-route estimate** only. FREE: `fit_eligible: false` (`pilot7_free_timing_unverified`, ADR-072). Tool wall/RSS **unverified** (no `/usr/bin/time` on cloud VM).

| P | INIT-P | INIT-S | LOGIC | LUTRAM | BRAM | FREE |
|---|--------|--------|-------|--------|------|------|
| 4 | 191.20 MHz | 212.95 MHz | 215.10 MHz | 241.84 MHz | 254.45 MHz | 260.69 MHz |
| 8 | 203.79 MHz | 208.42 MHz | 216.73 MHz | 222.12 MHz | 173.40 MHz | 232.83 MHz |
| 16 | 195.27 MHz | 204.88 MHz | 183.05 MHz | 199.72 MHz | 210.00 MHz | 212.09 MHz |
| 32 | 184.98 MHz | 165.43 MHz | 170.33 MHz | 178.89 MHz | 180.86 MHz | 173.64 MHz |
| 64 | 131.84 MHz | 122.90 MHz | 122.00 MHz | 108.18 MHz | 137.99 MHz | 133.92 MHz |

## PILOT7 P∈{8,16,32} clean OOC replication (seeds 13 and 29, attempt `pilot7_clean_v1`)

Cloud VM (`fpga/restore_box_toolchain.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `/home/ubuntu/taalas-research/yosys-nix`, `xc7a200tsbg484.bin`, 16 GiB swapfile). Driver: `SEEDS="13 29" PARALLEL_JOBS=2 fpga/p_storage/run_pilot7_clean_v1_sweep.sh` on `main` `e196bbb` (ADR-078 clock ns + provenance, ADR-079 physical BEL census, ADR-080 RAM primitive gate, ADR-081 `weight_unit_p` **rom_s2** streaming). Receipts: `results/p_storage_P{8,16,32}_{family}_s{13,29}_pilot7_clean_v1.json`. All **36** points: `verify_ooc_datapath.py` pass, INIT-P/S `verify_ooc_init.py` pass, `wire_overuse == 0`, `synthesis_manifest`, `routed_physical_bels`, `critical_path_breakdown`, real block/distributed RAM primitives where required. Routed fmax is **nextpnr-timed** on `u_unit.clk` (100 MHz OOC, `CLK_NS=10`), not board-measured. `SLICE_LUTX` and Yosys RAM counts are **identical across seeds 13 and 29** (placement seed only); fmax varies between seeds. FREE routes with `fit_eligible: false` (`pilot7_free_timing_unverified`, ADR-072).

| P | Family | fmax MHz (seed 13 / 29), nextpnr-timed | `SLICE_LUTX` (both seeds) | RAM primitives |
|---:|---|---:|---:|---|
| 8 | INIT-P | 202.47 / 198.41 | 1499 | 0 |
| 8 | INIT-S | 202.68 / 220.41 | 1307 | 0 |
| 8 | LOGIC | 213.72 / 203.87 | 1329 | 0 |
| 8 | LUTRAM | 219.54 / 244.44 | 1210 | 24× distributed (`RAM*`) |
| 8 | BRAM | 221.34 / 228.36 | 1101 | 1× `RAMB18E1` |
| 8 | FREE | 243.01 / 210.17 | 1122 | 0 |
| 16 | INIT-P | 184.84 / 199.72 | 2452 | 0 |
| 16 | INIT-S | 217.86 / 182.92 | 2324 | 0 |
| 16 | LOGIC | 194.48 / 220.46 | 2380 | 0 |
| 16 | LUTRAM | 184.95 / 206.78 | 2154 | 22× distributed (`RAM*`) |
| 16 | BRAM | 196.77 / 211.86 | 2037 | 1× `RAMB18E1` |
| 16 | FREE | 206.06 / 204.04 | 2058 | 0 |
| 32 | INIT-P | 167.45 / 176.87 | 4579 | 0 |
| 32 | INIT-S | 172.56 / 193.69 | 4323 | 0 |
| 32 | LOGIC | 180.83 / 161.81 | 4323 | 0 |
| 32 | LUTRAM | 164.53 / 188.57 | 3986 | 22× distributed (`RAM*`) |
| 32 | BRAM | 160.98 / 163.61 | 3901 | 1× `RAMB36E1` |
| 32 | FREE | 178.51 / 166.25 | 3922 | 0 |

Per-seed P=8 rollups: `results/pilot7_p8_ooc_summary_s{13,29}_pilot7_clean_v1.json`. Seed **7** full width grid: table above (`P=4` and `P=64` only on seed 7).

## T32 sealed holdout (`t32_clean_v1`, partition `holdout_size`)

Emitter: `fpga/p_storage/memory.py` / `emit.py --image t32` (**T32** `b1_gate` 128×256, N=32 768, `logical_trits_sha256` `a9775f6ba8390dd8eb3251345cebb8b626084ca629af54b6e907a926969172fa`, controller ROM bind `964fe29f…`). Per-seed dirs `sealed/t32_clean_v1/seed{7,13,29}/`; combined manifest at cohort root via `write_sealed_manifest.py --combine`. No Track C scoring on sealed cohort. **Historical sealed sweep:** **15** total LOGIC **`datapath_pruned`** (**5** $P$ widths $\times$ **3** seeds; monolithic readmemh, **L-111** / **L-122**). **Post-hoc v1** `t32_logic_banked_v1` (**ADR-110**, **#113** on `main`): **6/15** routed (`P=4,8`); **9/15** `datapath_pruned` at `P≥16`; `results/t32_logic_banked_v1_cohort_report.json`. **Post-hoc v2** `t32_logic_banked_v2` (**ADR-111**, **#125**): **9/9** routed+`timing_met` at P∈{16,32,64} (readmemh-only emitter); synth **RAMB36E1=0**; $f_{\max}$ **107–132** MHz (**nextpnr-timed**); `SLICE_LUTX` **6373/8415/12322**. Holdout metrics withheld.

## Nexys Video fallback board (Track B, ADR-092)

Distinct from the protected full-model route (PR #67). Target **Digilent Nexys Video** `XC7A200T-1SBG484C`, openXC7 Nix pin `68a64b21…` (`fpga/cloud_nexys_toolchain_install.sh`). **T16** `b0_q` at **P=16**, seed **7**, **40 ns** core clock (`CLK_NS=40`):

| Storage | nextpnr-timed fmax | `wire_overuse` | `SLICE_LUTX` | `RAMB36E1` | Bitstream sha256 (storage OOC only) |
|---------|-------------------:|---------------:|-------------:|-----------:|-------------------------------------|
| BRAM | **198.29 MHz** | 0 | 2049 | 1 | `69c97de50a49197ebedf76daf3ba1bc3cda6d0647248687dd29ce8911c7c6763` |
| INIT-S | **140.61 MHz** | 0 | 3587 | 0 | `c3f3d8e75cf8443ef2c6aebde57c58e4580caef4e7c3133302df365efddd5b77` |

Receipts: `results/nexys_fallback_t16_p16_{bram,init_s}.json` (**storage-only** summary; `storage_reference` → `results/p_storage_P16_*_s7_nexys_fb.json`). Driver: `fpga/nexys_fallback/run_ooc_storage.sh`. **Checker top** (`nexys_fallback_core` + MMCM + golden UART): L-121 synth/JSON gate **pass**; checker campaign **closed** (**L-163**) — T16 P=16 BRAM **`route_incomplete`** (`results/nexys_fallback_t16_p16_bram_checker.json`, iter **8**, `overuse=13183`, hard cap **06:30Z**); T16 P=8 BRAM **`route_incomplete`** (`results/nexys_fallback_t16_p8_bram_checker.json`, iter **5**, `overuse=12193`, route log stale **04:09Z**–**08:01Z**). **No** checker bitstream or **nextpnr-timed** fmax claimed; **not measured_board**. INIT-S checker **not run** (ADR-092).

## T2 openXC7 OOC sweep (implementation seed 7, attempt `t2_clean_v1`)

Cloud VM (`fpga/restore_box_toolchain.sh`, Yosys **0.72** Nix, chipdb `xc7a200tsbg484`). Driver: `fpga/p_storage/run_t2_clean_sweep.sh`. Image: primary checkpoint slice **T2** (`b0_k`, 16×128, N=2048, `logical_trits_sha256` `0bc84773c25f990ad19e742083b28ccc638ab65ca353af1106e979f144f7adf2`, trained zero fraction **0.314** — **measured_software**). Receipts: `results/p_storage_P{4,8,16,32,64}_{family}_s7_t2_clean_v1.json`. **29/30** corners meet 100 MHz OOC (`timing_met=true`); exception: `results/p_storage_P64_logic_inferred_s7_t2_clean_v1.json` — **nextpnr-timed** route legal, `routed_fmax_mhz` **94.8**, `failure_class=timing_miss`. All **30** pass `verify_ooc_datapath.py` and INIT-P/S gates; `wire_overuse=0`. `partition=calibration` at P∈{8,32,64} (**14** Track-C-fit rows after excluding `timing_miss`; **15** receipts on disk); `holdout_width` at P∈{4,16} (`fit_eligible=false`, 10 blind rows). Routed fmax is **nextpnr-timed**, not board-measured. Receipt `wall_s` / peak RSS **unverified** on cloud VM.

| P | partition | INIT-P fmax | INIT-S fmax | LOGIC | LUTRAM (`dist`) | BRAM | FREE |
|---:|---|---:|---:|---:|---:|---:|---:|
| 4 | holdout_width | 191.2 MHz | 213.0 MHz | 210.0 | 241.8 | 254.5 | 260.7 |
| 8 | calibration | 203.8 | 208.4 | 223.7 | 222.1 | 173.4 | 232.8 |
| 16 | holdout_width | 195.3 | 204.9 | 203.7 | 199.7 | 210.0 | 212.1 |
| 32 | calibration | 185.0 | 165.4 | 177.8 | 178.9 | 180.9 | 173.6 |
| 64 | calibration | 131.8 | 122.9 | 94.8 | 108.2 | 138.0 | 133.9 |

## T2 multi-seed replication (seeds 13 and 29, attempt `t2_clean_v1`)

Cloud VM, `PARALLEL_JOBS=3`, driver `fpga/p_storage/run_t2_clean_v1_sweep.sh` (skips completed receipts). **Measured_eda:** **60** new receipts `results/p_storage_P{4,8,16,32,64}_{family}_s{13,29}_t2_clean_v1.json` plus **30** seed **7** → **90/90** total; datapath + INIT gates, `wire_overuse=0`, **nextpnr-timed** fmax. Partitions match S0 matrix (`holdout_width` P∈{4,16}, `calibration` P∈{8,32,64}). `SLICE_LUTX` matches across seeds at fixed (P, family); routed fmax varies by implementation seed (see `paper/track_c/generated/seed_variance_t2_clean_v1.json`). Tool wall/RSS **unverified**.

## Track C prospective_v1 (phase 1 predictions + phase 2 EDA + score, ADR-106 / ADR-112 / ADR-113 / ADR-117)

**PR16** trained image: layer **`b1_q`**, 128×128 (N=16 384), `logical_trits_sha256` `5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f` — same geometry as **T16** `b0_q` but distinct coefficients from primary checkpoint `weights.hex` `964fe29f…`. Phase **1** (**ADR-106**): **projected** ridge + mapper picks sealed under `paper/track_c/preregistered/prospective_v1/` (bundle `ecb0b0c2…`; CI `eval/track_c/verify_prospective_v1.py`; preregistered manifest file digest `5d15413e…1f4`). Phase **2** EDA (**ADR-112**, receipt PRs only): openXC7 (`fpga/cloud_nexys_toolchain_install.sh`, Nix `68a64b21…`, `xc7a200tsbg484`, `CLK_NS=10`); drivers `run_pr16_prospective_v1_sweep.sh`, `run_prospective_v1_seed{7,29}_sweep.sh`, `run_prospective_v1_seed7_resume.sh`, `run_prospective_v1_sweep.sh`; manifests via `write_sealed_manifest.py --preregistered-manifest paper/track_c/preregistered/prospective_v1/manifest.json`. Sealed `sealed/prospective_v1/seed{7,13,29}/`, `attempt_tag` `pr16_prospective_v1`, partition `holdout_content`. **On #120 after merges:** seeds **7** and **29** — **29** files each; seed **13** — **30** files; manifests `c06735f6f38c8a17…` / `2525d0338d743050…` / `0b1b9d81120fb680…`. **ADR-118 (#122):** emission `macro_trits` fix, census `datapath_reeval_v1.json` (**70** INIT flips); POST-HOC [prospective_v1_score_sensitivity_initfix.md](../paper/track_c/generated/prospective_v1_score_sensitivity_initfix.md) (**75** rows); T16/T32 uniform INIT sensitivities via `make t16-t32-datapath-sensitivity-initfix`.

Phase **2** scoring (**ADR-113** / **ADR-117**, workload-clustered CIs **ADR-118**, width-cluster sensitivity **ADR-119**): **88** receipts; **45** primary MAE rows — pooled LUT **434.6** (95% **clustered** bootstrap **360.1–516.4**), fmax **23.46** MHz (**18.57–28.41**); **30** INIT excluded (`datapath_gate_failed`); **13** FREE; winner **15/15** (**5** widths × **3** seeds, up to **5** families). POST-HOC INIT sensitivity **75** rows: [prospective_v1_score_sensitivity_initfix.md](../paper/track_c/generated/prospective_v1_score_sensitivity_initfix.md). [prospective_v1_score.md](../paper/track_c/generated/prospective_v1_score.md). Tool wall/RSS **unverified**.

## Track C (multi-image calibration + T2 blind, projected MAE, ADR-099 / ADR-102 / **ADR-109** / ADR-107)

**Measured_eda** receipts; ridge predictions are **projected**. Canonical membership (**ADR-109** / **ADR-119**): `paper/track_c/generated/population_manifest.json` and `evaluation_membership.json` (CI asserts **64** production rows, bytes hash **`c3e7ef55…`**, **57** balanced-seed rows, **25** T2 seed-7 mapper census rows). Row counts use `receipt_gate` on committed JSON (not a second INIT leaf re-check); synth-time INIT enforcement is per-image **N** on `macro_trits` — pre-**ADR-118** sweeps on N>2048 images may have used gate default N=2048 (#122). **Historical production** `track_c_ridge_residual_v2_selected` (T32 replay **`ad7e0db`** unchanged): **64** rows; global inner-CV; T2 blind **324.9** / **13.53** LUT / fmax MHz. **Balanced sensitivity**: **57** rows; T2 blind **333.8** / **13.07**; T32 post-hoc **1109.4** / **26.34** MHz (not freeze). LOO **T2-only** `train_t2_test_t16` (**n_train=49**, **n_test=25**): pooled fmax **39.42** MHz; BRAM fmax MAE **10.98** MHz (**n=5**). Mapper $\mathrm{DF}_{\max}$ **365** RAMB36-equiv; seed-7 census packed vs occupied LUT. **Mechanism** (**ADR-107**): storage-vs-MAC decomposition, Pareto, matched-seed rollups in `paper/track_c/sections/mechanism.tex`. **T32** freeze replay **1304.6** / **28.85** MHz on **59** rows (GHA-canonical digest). Tournament scoring (**ADR-119** authority **130** receipts; **ADR-120** tables): **PRIMARY** **9** fit-disjoint workload groups vs **RETROSPECTIVE** **12** (incl. **3** T16 calibration-width overlaps); matched seeds **7/13/29**; `table_tournament_scenarios.tex` reports `$n_{\mathrm{oracle}}$`, mapper/`always_bram`/best-fixed median bounded loss, strict W/T/L — ties are not wins; **225 MHz** scenarios flagged insufficient-$n$. At 100 MHz / 25% modeled BRAM preconsume (RETROSPECTIVE): mapper median **0** vs `always_bram` **0.01644** with **12** strict workload wins.

## T16 openXC7 OOC sweep (implementation seed 7, attempt `t16_clean_v1`)

Cloud VM (`fpga/cloud_nexys_toolchain_install.sh`, openXC7 Nix pin `68a64b2137d6229599ae149f43c8dfa43235cd26`, Yosys **0.72** Nix, `xc7a200tsbg484`, 16 GiB swapfile). Driver: `PARALLEL_JOBS=2 fpga/p_storage/run_t16_clean_sweep.sh`. Image: **T16** primary `b0_q` 128×128, N=16 384, `logical_trits_sha256` `858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8` (**measured_software**). Receipts: `results/p_storage_P{4,8,16,32,64}_{family}_s7_t16_clean_v1.json`. All **30** routed with `wire_overuse=0`, datapath + INIT gates, ADR-079 census, ADR-080 RAM primitives on `bram`/`dist`. OOC top is **`weight_unit_p` + `ternary_mac_p`** (same as all `*_clean_v1` cohorts — storage–MAC **integrated**, not storage-only; `emit._ooc_top_sv`). **Simulated:** `eval/test_t16_consumer.py` (E06 Verilator, P∈{8,32,64}, seed 7); measured timing/resources cite this holdout cohort only (L-118). Every row `partition=holdout_size`, `fit_eligible=false` (blind size extrapolation). Routed fmax is **nextpnr-timed** (100 MHz OOC), not board-measured; `critical_path_breakdown.cp_owner` uses endpoint-aware binding (`physical_census.critical_path_owner`). FREE routes, excluded from Track C blind pools. Track C ridge blind on **25** non-FREE holdout rows — [history.md](history.md) 2026-12-29; `paper/track_c/generated/t16_holdout_size_blind.json`.

| P | INIT-P fmax | INIT-S fmax | LOGIC | LUTRAM (`dist`) | BRAM | FREE |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 130.2 MHz | 154.4 MHz | 143.3 | 162.5 | 213.8 | 255.8 |
| 8 | 140.4 | 166.5 | 137.9 | 155.1 | 227.5 | 239.1 |
| 16 | 123.4 | 140.6 | 146.3 | 192.7 | 198.3 | 207.9 |
| 32 | 123.0 | 128.9 | 126.3 | 174.7 | 185.8 | 168.6 |
| 64 | 147.6 | 152.2 | 122.5 | 116.2 | 116.1 | 129.8 |

## T16 P=64 INIT-S vs BRAM — ten-seed paired replication (ADR-115)

Cloud VM (`fpga/cloud_nexys_toolchain_install.sh`, openXC7 Nix pin `68a64b21…`, Yosys **0.72**, `xc7a200tsbg484`, 16 GiB swap). Driver: `fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh` (`PARALLEL_JOBS=2`, pre-emit `t16` P=64, seeds **1–29** set matching ADR-097). Matched cohort `t16_clean_v1`, `partition=holdout_size`, `logical_trits_sha256` `858d7fd5…cc2b8`. Receipts: `results/p_storage_P64_{init_s,bram}_s{seed}_t16_clean_v1.json` (**20** paired rows; **18** new + seed **7** unchanged). Summary: [t16_p64_init_s_bram_paired_seed10.md](../results/t16_p64_init_s_bram_paired_seed10.md). All routes `wire_overuse=0`; fmax **nextpnr-timed** (100 MHz OOC).

| Metric | Value (INIT-S − BRAM MHz) |
|---|---:|
| Median paired Δ | **+2.55** |
| Mean paired Δ | **+1.97** |
| INIT-S wins (of 10) | **5** |
| Wilcoxon two-sided *p* | **0.959** |
| Bootstrap 95% CI on median Δ | **[−17.76, +16.34]** MHz |
| Seed **7** single-seed Δ (paper row) | **+36.1** (INIT-S **152.2** vs BRAM **116.1**) |

Routed resources stable across implementation seeds per family: INIT-S `SLICE_LUTX` **9542**, `SLICE_FFX` **8260**, no block RAM; BRAM `SLICE_LUTX` **7656**, `SLICE_FFX` **7876**, `RAMB36E1` **2**. Tool wall **unverified**: ~**4.96 h** first pass (INIT-S only after L-155 joblist bug) + ~**1.87 h** BRAM top-up; peak RSS ~**2.4 GiB** per nextpnr from `/usr/bin/time` on cloud VM. **Conclusion (measured_eda):** the seed-**7** INIT-S timing lead **does not** survive ten-seed replication; paired median near zero with wide seed dispersion.

## T16 P=16 paired BRAM vs LUTRAM replication (ten seeds, ADR-108)

Cloud VM (`fpga/cloud_nexys_toolchain_install.sh`, openXC7 Nix pin `68a64b21…`, Yosys **0.72**, `xc7a200tsbg484`, 16 GiB swapfile). Driver: `PARALLEL_JOBS=3 fpga/p_storage/run_t16_p16_bram_lutram_seed10.sh` (ADR-097 seed set; skips existing seed **7** receipts on `main`). **Measured_eda** **20/20** `results/p_storage_P16_{bram,dist}_s{1,2,3,5,7,11,13,17,23,29}_t16_clean_v1.json`; `logical_trits_sha256` `858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8` on every row; `wire_overuse=0`; **nextpnr-timed** fmax. Paired Δ (BRAM−LUTRAM): seed **7** **+5.57** MHz (198.29 vs 192.72); median **+31.22** MHz (bootstrap 95% CI **15.46–47.86** MHz); Wilcoxon two-sided **p=0.001953**; BRAM faster on all **10** seeds. `SLICE_LUTX` / FF / RAM primitives invariant across implementation seeds (**2049** / **139** / **1.0** `ramb36_equiv` vs **2910** / **139** / **176** distributed RAM). Summary: [../results/t16_p16_bram_lutram_paired_replication.md](../results/t16_p16_bram_lutram_paired_replication.md). Sweep wall **3154** s on cloud VM; peak RSS **unverified**.

## Ten-seed fmax replication (near-crossover corners, ADR-097)

Cloud VM (`fpga/restore_box_toolchain.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`). Driver: `fpga/p_storage/run_seed10_replication_sweep.sh` (`PARALLEL_JOBS`, pre-emit, seeds **1–29** set). Corners: PILOT7 P=8 BRAM (mandatory), PILOT7 P=16 LOGIC, PILOT7 P=32 INIT-S, T2 P=16/P=32 BRAM — selected when family mean gap < seed swing on existing `pilot7_clean_v1` / `t2_clean_v1` baselines. **50/50** receipts on this branch; committed corners report `wire_overuse==0`. Routed fmax is **nextpnr-timed** (100 MHz OOC). Summary: [seed_replication_table.md](../results/seed_replication_table.md). PILOT7 P=8 BRAM across 10 seeds: min **173.40** MHz, median **220.80** MHz, max **243.37** MHz, IQR **14.06**. Paper: `paper/track_c/generated/table_seed10_replication.tex`. Tool wall/RSS **unverified**.

## Track C mechanism census (`eval/track_c/mechanism.py`)

Regenerated via `python3 -m eval.track_c.pipeline` on committed `pilot7_clean_v1` and `t2_clean_v1` receipts (**measured_eda** routed BEL fields; run trees under `runs/fpga/` are **not** in git — receipts hold census JSON; **no re-route** this pass). Outputs: `paper/track_c/generated/mechanism_rows_*.json`, `crossover_regime_*.json`, `table_mechanism_summary.tex`, `table_reservation_policy.tex`, figure `paper/track_c/generated/figures/track_c_crossover_regime.png`.

| Finding | Label | Detail |
|---|---|---|
| $DF_{\max}$ winner (25 policy rows, P∈{4…64}) | measured_eda | **Block RAM (`bram`)** at every P on T2+PILOT7 blind/calibration merge; **no** baseline width crossover |
| INIT vs BRAM LUT occupancy at P=32 | measured_eda | Example: INIT-P **3.40%** vs BRAM **1.60%** occupied LUT positions (`physical_lut_fraction_pct` on T2 seed 7) |
| BRAM fragmentation | measured_eda | Macro OOC uses **RAMB18-only** (`ramb18_fragmented`) at most widths; P=32 BRAM can bind **RAMB36E1** |
| SLICEM / LUTRAM | measured_eda | `dist` arms show **24×** (P=8) / **22×** distributed RAM cells; `slicem_demand_proxy` from BEL/Yosys |
| Mux depth / fanout | projected / unverified | Mux proxy from Yosys `LUT2–LUT5`/`MUXF*` inventory; **max fanout unverified** (nextpnr `--write` JSON has no net sink lists) |
| Reservations 50%/90% BRAM or SLICEM | projected | **Modeled budgets** on measured occupancy — winners unchanged vs baseline on this cohort; Vivado pblocks **unverified** |

Cloud toolchain shim: `fpga/cloud_nexys_toolchain_install.sh` (see ADR-094).

## PILOT7 P=8 RAM primitive gate (implementation seed 7, attempt `pilot7_ramgate`)

Cloud VM (openXC7 via `fpga/restore_box_toolchain.sh`, Yosys 0.72 `taalas-research/yosys-nix`, chipdb `xc7a200tsbg484.bin` under nix store). Driver: `IMPLEMENTATION_ATTEMPT=pilot7_ramgate IMPLEMENTATION_SEED=7 P_SWEEP=8 STYLE_SWEEP="init_p init_s logic_inferred dist bram free" fpga/box_queue/run_storage_width.sh` (+ manual nextpnr with SBG484 `CHIPDB` when queue env pointed at a missing path). Routed fmax is **nextpnr-timed** on `u_unit.clk` (100 MHz OOC). Yosys `cells_by_type` below; wall time/RSS **unverified**.

| Family | Datapath + INIT gate | Yosys LUT6 / LUT6_2 | Block RAM | Distributed RAM | Routed fmax |
|---|---|---:|---:|---:|---:|
| INIT-P | pass / pass | 433 / 64 | 0 | 0 | 186.43 MHz |
| INIT-S | pass / pass | 465 / 0 (64 leaves) | 0 | 0 | 211.95 MHz |
| LOGIC | pass | 469 / 0 | 0 | 0 | 197.98 MHz |
| LUTRAM (`dist`) | pass | 377 / 0 | 0 | **24× RAM64M** | 245.34 MHz |
| BRAM | pass | 361 / 0 | **1× RAMB18E1** | 0 | 250.63 MHz |
| FREE | pass | 361 / 0 | 0 | 0 | 223.06 MHz |

## PILOT7 P=8 openXC7 sweep (implementation seeds 7, 13, 29)

Cloud VM (`fpga/restore_box_toolchain.sh`, openXC7 Nix pin `68a64b21…`, Yosys 0.72, `taalas-research/yosys-nix`, `xc7a200tsbg484.bin`). Driver: `IMPLEMENTATION_ATTEMPT=pilot7_c6 SEEDS="7 13 29" fpga/p_storage/run_pilot7_p8_seed_sweep.sh`. Receipts: `results/p_storage_P8_{family}_s{seed}_pilot7_c6.json`. Routed fmax values are **nextpnr-timed**, not board-measured. FREE arms route but stay `fit_eligible: false` (`pilot7_free_timing_unverified`, ADR-072).

| Family | Seeds 7 / 13 / 29: datapath + INIT gate | Routed fmax (nextpnr-timed) | Notes |
|---|---|---|---|
| INIT-P | pass / pass / pass | 186.43 / 187.83 / 197.86 MHz | 64 `weight_init_leaves` |
| INIT-S | pass / pass / pass | 211.95 / 203.75 / 217.16 MHz | 64 named leaves |
| LOGIC | pass / pass / pass | 197.98 / 188.04 / 200.84 MHz | ADR-076 closure |
| LUTRAM (`dist`) | pass / pass / pass | 149.66 / 151.98 / 158.78 MHz | |
| BRAM | pass / pass / pass | 149.66 / 151.98 / 158.78 MHz | |
| FREE | pass / pass / pass | 214.73 / 232.45 / 219.11 MHz | diagnostic timing (`fit_eligible: false`) |

Superseded attempt `pilot7_p8_main` (pre-ADR-076): `results/p_storage_P8_*_s{7,13,29}_pilot7_p8_main.json` — INIT-P/S only.

## PILOT7 P=4 / P=64 openXC7 sweep (implementation seed 7)

Receipts: `results/p_storage_P{4,64}_{family}_s7_pilot7_c6.json`. Unified six-family Yosys closure (ADR-076). All **12** points pass `verify_ooc_datapath.py`; INIT-P/S pass `verify_ooc_init.py`; **nextpnr-timed** route. FREE: `fit_eligible: false` (`pilot7_free_timing_unverified`, ADR-072).

## PILOT7 P=16 / P=32 openXC7 sweep (implementation seed 7)

Cloud VM (`fpga/restore_box_toolchain.sh`, Yosys 0.72, `xc7a200tsbg484.bin`). Driver: `fpga/p_storage/run_pilot7_p16_p32_sweep.sh`. Receipts: `results/p_storage_P{16,32}_{family}_s7_pilot7_c6.json`. All **12** points pass datapath gate and **nextpnr-timed** route on `u_unit.clk` (100 MHz OOC). Routed fmax is **nextpnr-timed**, not board-measured. Tool wall time / peak RSS in receipts: **unverified** (cloud image has no `/usr/bin/time`). FREE: `fit_eligible: false` per ADR-072.

| P | INIT-P | INIT-S | LOGIC | LUTRAM | BRAM | FREE |
|---|--------|--------|-------|--------|------|------|
| 16 | 195.12 MHz | 201.21 MHz | 180.96 MHz | 141.62 MHz | 141.62 MHz | 209.91 MHz |
| 32 | 170.01 MHz | 137.61 MHz | 169.98 MHz | 122.31 MHz | 122.31 MHz | 164.04 MHz |

## Box resets, 6 Dec 2026, and the lost FBG676 route

Two box replacements on 6 Dec 2026 killed the live FBG676 `nextpnr-xilinx` route and then wiped the first recovery toolchain.

**Measured (from the archived logs):** static placement had finished. The place-stage wrapper exited 0 at 08:48:33 IST on 6 Dec with the line "placed JSON is chip_placed.json. Route it with STAGE=route (no bitstream yet)." That exit is only the place stage, not a successful place-and-route. Route started immediately after and never wrote a final wrapper exit. `nextpnr-route.log` ends mid-router2 with no "Routing complete". Overuse fell 281,531 → 109,146 → 53,730 → 35,809 at iterations 1–4 (`overuse` 366,115 → 117,151 → 58,538 → 39,927). The last lines also show 248/20761 nets not multi-threadable. The last status heartbeat is 2026-12-06 20:34:10 IST, still "nextpnr still running stage=route placer=static router=router2 cap=40h layers=4". Then the box reset. There is no routed netlist, no bitstream (`chip.bit` was never written), and no routed or board-measured fmax. The 29.22 MHz figure (FAIL at 90.00 MHz) is a **pre-route place estimate** from `nextpnr-place.log` only, against a 90 MHz target — not a routed or board-measured frequency.

The netlist was synthesized from the **pre-TinyStories** checkpoint (`model_sha256` 250efb0f…), on device `xc7a200tfbg676`, so it is **routability evidence only**, not a result for the shipped TinyStories weights (`ead5edb…`) or the Nexys Video SBG484 package. The files that survived the restore (logs, status, `chip.json`, `chip_placed.json`, `chip_route_in.json`) were archived untouched on 2026-12-07 to `runs/fpga/full_fbg676_pretinystories/` (gitignored). That route is not resumed and is not restarted.

A first recovery after the ~20:40 IST reset (PR #26 as originally opened) rebuilt single-user nix and Yosys, and described a bind-mount of `/workspace/taalas-research/nix-store` onto `/nix`. A second replacement, with the box coming back around 23:51 IST on 6 Dec (workspace restore finished; uptime ~23 min at 00:14 IST on 7 Dec), left `/nix` absent, no `/workspace/taalas-research/nix-store`, and no `/workspace/taalas-research/yosys-nix`. The checkout was still the stale branch at `3d29e3e`; `origin/main` had moved to `ea15b2b` (PR #25). The 8 GB swapfile at `/workspace/taalas-research/swapfile` survived but was inactive (`/proc/swaps` empty) and was re-enabled on 2026-12-07; it is kept. PID 3065472 from `logs/fpga_driver.pid` was not alive. This update records the second reset, rebases the recovery branch onto current `main`, and leaves the one-at-a-time queue (`fpga/box_queue/run_reset_queue.sh`) to run after the toolchain is rebuilt on this box. Nix is reinstalled as single-user on `/nix` on the root disk (systemd is offline, so a multi-user daemon install will not start). A full bind-mount of `/workspace/taalas-research/nix-store` onto `/nix` is not used on this restore: `/workspace` had about 18 G free, and the 8 GB swapfile also lives there, so filling that filesystem would be unsafe.

New queue (starts only after openXC7, Yosys with `read_slang`, and the SBG484 chipdb are verified): `fpga/box_queue/run_reset_queue.sh` runs one 200T job at a time (storage-width sweep, pack factorial corners, then the full Nexys Video SBG484 place and route behind the INIT gate). It writes `logs/fpga_driver.pid`, `runs/fpga/full/build.pid` and `runs/fpga/full/status.log`, and symlinks `runs/fpga/full/nextpnr-route.log` to the live route log in `runs/box_queue/nexys_video/`. `env/openxc7.sh` may default `CHIPDB` to FBG676; the queue overrides it to `xc7a200tsbg484.bin` for Nexys Video (XC7A200T-1SBG484C). `NEXYS_PNR_ONLY=1` skips the board-smoke gate for place and route only; bitstream packing and programming stay gated.

**P-storage:** Brief D adds word-packed explicit INIT-P / INIT-S / `logic_inferred` emitters (`fpga/p_storage/{layout,explicit_init,emit}.py`) and **simulated** `eval/test_explicit_init.py` (32k-word exhaustive legal reads; leaf counts **projected**). Verilator at P∈{1,8,32,64,128} remains **simulated (bit-exact vs integer reference)** when weights exist; box `lut` sweep sources now use `weight_lut_read_P{P}.sv` (not replicated per-lane macros). OOC INIT primitive survival is **unverified** until box structural audit. **Measured** pack receipts come from the box running `fpga/box_queue/run_storage_width.sh` after `runs/fpga/full` is free. Cost model: `eval/storage_model.py` (`P_SWEEP_BOX` = anchors; model document also sweeps 16…1024).

## Third box reset, 7 Dec 2026

A third box replacement, with boot about 03:16 IST on 7 Dec (2026-12-06 21:46 UTC; uptime ~22 min at the 03:38 IST watch), wiped the recovered queue and toolchain from the 00:38 IST recovery. `--box-copy-in` was not running. The box was then up and usable.

The recovered queue was dead. Driver pids 77715 and 76763 were not running, and no `nextpnr`, Yosys, `run_storage_width`, `run_reset_queue`, `run_pack_matrix`, or `fpga_driver` process was alive. The primary pid file `logs/fpga_driver.pid` (under the checkout) was missing because `taalas-sim/logs/` did not exist. A stale leftover `/workspace/taalas-research/logs/fpga_driver.pid` still held 3065472 from the already-dead 6 Dec FBG676 route — that pid is not live and must not be treated as a running driver.

`runs/fpga/full/` contained only `ARCHIVED.txt` (dated 7 Dec 03:34 IST). There was no `status.log`, no nextpnr logs, no `chip.bit`, and no `queue.out` / `queue_storage_width.log` / `build.pid`. Unsynced `results/p_storage*` receipts from the recovered storage-width sweep were lost, so that sweep restarts from scratch. The archived FBG676 pre-TinyStories route at `runs/fpga/full_fbg676_pretinystories/` survived the copy-in; it is not resumed. Placement had finished; route died mid-router2 at iteration 4 (overuse 281,531 → 109,146 → 53,730 → 35,809). Last heartbeat 2026-12-06 20:34:10 IST. The 29.22 MHz figure remains a **pre-route place estimate** against a 90 MHz target, not a routed or board-measured fmax. A place-stage wrapper exit 0 is not a successful place-and-route. There is still no bitstream.

The toolchain was gone: `/nix` absent, `/workspace/taalas-research/yosys-nix` a dangling symlink into `/nix/store`, `venv-fasm` missing. The 8 GB swapfile at `/workspace/taalas-research/swapfile` still existed after the replace but was inactive; it was kept and re-enabled (`swapon`) at 03:40 IST. A few minutes later that file disappeared on its own (about 8 GB of free space returned on `/workspace`; this recovery did not delete it). An 8 GB swapfile was recreated at the same path and re-enabled. It must be kept. Nix was reinstalled as single-user 2.36.0 on `/nix` on the root disk (the official installer needed `xz-utils`; systemd is still offline). A `/workspace` bind-mount of the Nix store is still not used.

Leftover `fpga/gen/weights.hex` hashed to `6d039996…`, not the intended TinyStories digest `964fe29f…` in `fpga/test_vectors/manifest.json`. The leftover `runs/tiny/bundle` also disagreed with checkpoint `model_sha256` `ead5edb…`. The bundle was recompiled from that checkpoint and `fpga/gen_model.py --lut` was re-run. `fpga/bitstream_init_gate.sh --lut fpga/gen/weight_rom_lut.sv` now matches: `weights_hex_sha256` `964fe29f…`, 20,480 LUT cells.

PR #26 was already on `main` as merge commit `c49117a` (7 Dec 2026 00:34 IST, Asia/Calcutta) but GitHub had left the pull request open; it was closed with no further changes from that branch.

To make the next replace cheaper without a large redesign, this recovery adds [box-toolchain-restore.md](box-toolchain-restore.md) and `fpga/restore_box_toolchain.sh` (re-enables the existing swapfile, single-user Nix, openXC7, Yosys gc-root, and the Python 3.12 `venv-fasm`, and refuses to export that venv onto the global `PYTHONPATH`). `fpga/fasm2frames-wrap` execs the venv only for that process. `run_reset_queue.sh` now fails clearly if `yosys-nix` is a dangling symlink, and puts the wrap on `PATH`.

The one-at-a-time queue is then restarted with `fpga/box_queue/run_reset_queue.sh` (nice'd, `setsid`/`nohup`), writing `logs/fpga_driver.pid` and `runs/fpga/full/status.log`. There is still no bitstream and no routed or board-measured fmax.

That restart (driver pid 59308, 03:57:46 IST) was stopped cleanly during `P32_bram` Yosys. MEMORY_LIBMAP was expanding a 32-port $mem on the unpacked trit array (DEPTH was already 2048; the cost is the port count). The Yosys process reached about 12.5 GiB RSS plus 6.1 GiB swap (~21 GiB VSZ). That pattern is the most likely cause of tonight's three box resets. Earlier P=1 lut/bram/const corners had already failed nextpnr with `unconstrained IO not supported` (the OOC XDC only had `create_clock`), and dist had failed synth with `no valid mapping found for memory` because Xilinx LUTRAM rules `prune_rom`. Those receipts were tooling failures, not storage results. `run_storage_width.sh` was also re-sourcing `env/openxc7.sh` and losing the SBG484 `CHIPDB` override (same 200T database, FBG676 filename).

Fixes (do not treat a cap kill or a tooling abort as a measured point): packed P-trit words with at most two read ports plus a shift and a dummy sticky-0 write so LUTRAM can bind; a tiny-IO wrapper (`clk`, `stim`, 8-bit `probe`) with Nexys Video pin LOCs in `fpga/constraints/p_storage_ooc.xdc`; a 9 GiB RSS+swap watchdog (`fpga/box_queue/run_memcap.sh`, default `MEMCAP_KIB=9437184`) around each Yosys/nextpnr tree, plus a 24 GiB `RLIMIT_AS` backstop (`ulimit -v` at 9 GiB would be wrong: healthy Yosys can reserve a large VSZ); `CHIPDB` is preserved after sourcing `env/openxc7.sh`; `read_slang --top` and a pre-packed word hex so slang does not exhaust its unroll limit. P=1 lut/dist/bram/const all placed and routed on this box (nextpnr routed fmax, not board-measured): see the receipts in `results/p_storage_P1_*.json`. The 8 GB swapfile is kept. The queue is relaunched one job at a time after this lands.

### Queue exit, 7 Dec 2026 (pid 116123)

The relaunched driver exited at 13:12:33 IST, Asia/Calcutta, with no `chip.bit` and no nextpnr log under `runs/fpga/full/`.

**Storage-width** logged exit 0 in 69 seconds because a leftover `P_SWEEP=1` from the P=1 smoke was inherited, so only P=1 was re-run under the fixed flow (all four styles placed and routed; nextpnr routed fmax, not board-measured). P=8/32 files left on disk from the earlier broken sweep are tooling failures (unconstrained IO / failed dist mapping) and are not results. P=64 and P=128 have not been run with the fixed flow.

**Pack factorial** is incomplete and is not a measured result. `rom_*` and `weightless_*` synthesized but nextpnr pack failed (exit 125) on pins that do not exist on `xc7a200tsbg484` (e.g. U19, A22). `seq_vcc` / `seq_literal` hit the 9 GiB cap (exit 152). `combo_vcc` / `combo_literal` recorded exit 124 after ~2h11m and ~2h25m against a 90-minute cap. The late 124 is from GNU `timeout` not reliably expiring under swap, and `run_memcap.sh` had `setsid`'d Yosys into a new session, so the timer could not reap the tree. combo_literal left `/usr/bin/time` 652358, Yosys 652360, and yosys-abc 657712/657713 running; that group was SIGTERM'd at 13:39 IST. combo_literal is recorded as a timeout `tooling_failure` and is not re-run in front of the Nexys route.

**nexys_place** exited 1 in about 0.6 s because `run_nexys_video.sh` wrote `synth.ys` with a trailing `\` after the last Verilog file, so `hierarchy -check` was folded into `read_verilog`. Yosys: `ERROR: Command syntax error: Found option, expected arguments.` No `chip.json` was written. The INIT gate had already matched (`964fe29f…`, 20,480 LUT cells). After the fix, place was relaunched alone (`QUEUE_FROM=nexys`) under the memcap, same pid/status paths: driver pid 852315 starting 13:46:12 IST, Asia/Calcutta, job `nexys_place` (cap 8 h). That job hit the 9 GiB RSS+swap cap at 14:07:12 IST during Yosys `SYNTH_XILINX` pass 11.47 ABC9 (stamp `used_kib=9443956`, exit 152) while remapping already-kept LUT6_2 INIT cells in `wmacro_235` of 320; ABC9 would then have mapped `chip_core`. No `chip.json`, no nextpnr log, no bitstream. That is not a routed or board-measured result. The Nexys headline job is retried after driver 901026 exits, with a memory-lean synth (no ABC9; plain `abc -lut 6` on non-ROM primitives so 20,480 LUT6_2 INIT cells stay intact) and a 12 GiB cap used only when the box is idle.

The queue now `setsid`s each job and, on a wall-clock cap (`date +%s`), `kill -TERM` / `kill -KILL` the negative pgid. `run_memcap.sh` no longer `setsid`s, so the job stays in that group.

Pack chip corners now use `fpga/constraints/chip_sbg484.xdc` (R4/G4/V18/AA19); `write_xdc.py` selects the SBG484 package CSV so rom/weightless pack is not assigned FBG676 balls (A22, A17, U19). `seq_*` memcap and `combo_*` timeouts were ABC9 on the full TinyStories chip under the 9 GiB cap, not the P-storage multi-port `$mem` bug, and stay `tooling_failure` until a later isolated retry. `P_SWEEP` defaults to `P_SWEEP_BOX` `{1, 8, 32, 64, 128}` unless `P_SWEEP_FORCE=1`. The follow-on waiter (`fpga/box_queue/run_after_pid.sh 852315`) started at 14:07:51 IST after that exit: driver pid 901026, `QUEUE_FROM=storage QUEUE_UNTIL=pack P_SWEEP_FORCE=1 P_SWEEP='8 32 64 128'`, same `logs/fpga_driver.pid` and `runs/fpga/full/status.log`. First job is `storage_width` (P8_lut). After 901026 exits, waiter pid 954093 (`run_after_pid.sh 901026`) starts `QUEUE_FROM=nexys` with `NEXYS_MEMCAP_KIB=12582912` (12 GiB) and an 8 h place cap, same pid/status paths, once no other Yosys/nextpnr is running. There is still no bitstream and no board-measured fmax.






### Chain result, 7 Dec 2026, and the Nexys route exit 125 (updated 12 Dec 2026)

All times IST (Asia/Calcutta). Nothing here is board-measured.

**Storage-width** (driver 901026, `storage_width` exit 0 at 14:37:13). OOC corners, CHIPDB `xc7a200tsbg484`. Routed fmax is nextpnr-timed. `run_storage_width.sh` does not pass `--timing-allow-fail`, so a corner that routed cleanly (overuse 0) but came in under the 100 MHz constraint exits 1, and `write_receipt.py` labels that receipt `tooling_failure`. Those are routed nextpnr-timed results that missed 100 MHz, not tool crashes. The table says so.

| P | style | SLICE_LUTX | BRAM | routed fmax (nextpnr-timed) | result |
|---|---|---:|---|---:|---|
| 1 | lut | 275 | 0 | 177.81 MHz | pass |
| 1 | dist | 198 | 0 (LUTRAM) | 250.50 MHz | pass |
| 1 | bram | 34 | 1× RAMB18E1 | 213.54 MHz | pass |
| 1 | const | 311 | 0 | 171.26 MHz | pass |
| 8 | lut | 2754 | 0 | 87.67 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 8 | dist | 750 | 0 (LUTRAM) | 123.40 MHz | pass |
| 8 | bram | — | — | — | tooling_failure: Yosys `no valid mapping found for memory` (`ram_style = block`) |
| 8 | const | 2783 | 0 | 93.29 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 32 | lut | 9861 | 0 | 69.82 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 32 | dist | 2628 | 0 (LUTRAM) | 96.14 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 32 | bram | — | — | — | tooling_failure: Yosys `no valid mapping found for memory` |
| 32 | const | 9900 | 0 | 75.03 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 64 | lut | 13705 | 0 | 63.98 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 64 | dist | 4667 | 0 (LUTRAM) | 78.41 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 64 | bram | — | — | — | tooling_failure: Yosys `no valid mapping found for memory` |
| 64 | const | 13634 | 0 | 59.31 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 128 | lut | 21997 | 0 | 61.87 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 128 | dist | 9671 | 0 (LUTRAM) | 70.09 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |
| 128 | bram | — | — | — | tooling_failure: Yosys `no valid mapping found for memory` |
| 128 | const | 21999 | 0 | 65.42 MHz | routed, FAIL at 100 MHz (receipt `tooling_failure`) |

**Interpretation (do not overclaim):** The labeled `lut` rows are constant-folded logic without verified `LUT6_2` primitives; `dist` uses word-packed LUTRAM with a different read contract. Lower `dist` `SLICE_LUTX` than `lut` at every P here is **not** a valid “distributed RAM beats LUT-INIT” conclusion. Projected macro-tile LUT-site dominance for BRAM vs INIT lives only in `results/storage_model.json` (**projected**). Receipt `tooling_failure` for routed timing misses is a receipt-schema label, not a tool crash; routed fmax values are **nextpnr-timed**.

The `bram` style fails Yosys MEMORY_LIBMAP for every P ≥ 8 (`found attribute 'ram_style = block' … forced mapping to block RAM`, then `no valid mapping found`). Only P=1 bram mapped. Those four corners have no result.

**Pack factorial** is still incomplete; main effects are null. After the SBG484 pin fix, `rom_vcc` and `rom_literal` packed (exit 0, SLICE_LUTX 59,848 / 134,600, 20,480 LUT6_2) and `weightless_seq` packed (exit 0, SLICE_LUTX 43,910). `weightless_combo` hit the 90-minute wall-clock cap (status.log exit 124 at 16:35:55); its receipt still describes the earlier exit-125 pin failure and was not rewritten. `seq_vcc` / `seq_literal` hit the 9 GiB cap (exit 152). `combo_vcc` / `combo_literal` timed out (exit 124; combo_literal ended 21:05:47). `pack_analyze` exit 0 at 21:05:48. No 2×2 cell packed, so there is no measured factorial result.

**Nexys place** (lean synth, 12 GiB cap, driver 954093): `nexys_place` exit 0 at 21:46:52. Lean synth took 2:18 wall, peak RSS 1,952,344 KiB. INIT gate on `chip.json` matched `964fe29f…`, 20,480 LUT cells. From `nextpnr-place.log`, device utilisation after placement: SLICE_LUTX 93,131 / 134,600 (69%), SLICE_FFX 54,647 / 269,200 (20%), RAMB36E1 164 / 365 (44%), RAMB18E1 13 / 730 (1%), DSP48E1 59 / 740 (7%), CARRY4 1,425 / 33,650 (4%). Pre-route fmax (estimate, not routed, not board-measured): `core_clk` 29.25 MHz. That clock has no timing constraint and is checked against nextpnr's default 12.00 MHz. `board_clk` 1070.66 MHz is checked against 100.00 MHz. The core runs at board_clk/4 (25 MHz intended).

**Nexys route** started 21:46:55 and exited 125 at 21:47:05. Cause: the route stage passed `--xdc fpga/constraints/nexys_video.xdc` again on `chip_placed.json`, which already carries the PACKAGE_PIN/IOSTANDARD constraints that place applied. nextpnr: `ERROR: found multiple properties 'PACKAGE_PIN' for cell 'board_clk'` (8 errors, one pair per port). Fix: route like `fpga/run_full.sh` STAGE=route, with no `--xdc`, `--no-pack --no-place`, `--router router2`, from `chip_route_in.json` (a copy of the placed JSON with the saved `router` setting removed). `QUEUE_FROM=route` runs only that stage behind the INIT gate. Relaunched 19:20:13 on 12 Dec as driver pid 978435, nice 19, 12 GiB cap, 30 h cap, same pid/status paths. At 19:21 the log showed `Running router2...` with no XDC error. The failed log is kept as `runs/box_queue/nexys_video/nextpnr-route.failed-125.log`. There is still no routed netlist, no bitstream, and no routed or board-measured fmax.


## Agent work split

| Role | Who | Scope |
|---|---|---|
| **Architect / reviewer** | Codex | Review plans and PRs; no implementation queue |
| **Builder** | [bc-2d6be89e](https://cursor.com/agents/bc-2d6be89e) | Box step **(j)** OOC P×style receipts; extend P-storage on `codex/p-storage-pr16-baseline` per [codex_handoff_p_storage.md](codex_handoff_p_storage.md) (sim RTL on `main` per ADR-044 / PR #23) |
| **Builder** | [bc-1f76feff](https://cursor.com/agents/bc-1f76feff) | Pack factorial (divider×I5 corners) and BEL attribution (`parse_bel.py`, `bel.py` rollups) |
| **Builder** | [bc-2e37af7e](https://cursor.com/agents/bc-2e37af7e) | Artix storage **cost model**, `make paper-figs`, honest figure pipeline ([PR #19](https://github.com/saurabh4269/taalas-sim/pull/19), ADR-043) |
| **Builder** | [bc-227e0398](https://cursor.com/agents/bc-227e0398) | Artifact package (manifest, blinded bundle, box receipt wiring) |
| **Platform queue (done on `main`)** | Cursor cloud agents | UART multi-vector + no-reset UART CI; Nexys wrapper/XDC/smoke/Vivado Tcl; `chip_uart_host` / `taalas_board.sh`; digest-bound goldens; `efficiency.json` projected-power labels; stage receipts; paper/docs; INIT digest bitstream gate — see **Merged platform work** below |

**INIT digest (TinyStories):** intended `weights_hex_sha256` is `964fe29f…` (`manifest.json`, checkpoint `model_sha256` `ead5edb…`). Box `scripts/decode_init.py` on the live FBG676 `chip.json` reportedly decodes to the **old** `250efb0f…` weight image — **do not** run `xc7frames2bit` or `program` until decode matches intended. Gate: `fpga/bitstream_init_gate.sh`, `fpga/run_xc7_box.sh` (before `.bit`), host `program` (use `--skip-init-check` only for Nexys bringup smoke).

### Merged platform work (this queue → `main`)

| Item | PR | Notes |
|---|---|---|
| UART `n_prompt+n_new` rearm, harness no-reset, multi-vector UART tests | [#14](https://github.com/saurabh4269/taalas-sim/pull/14), [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | `fpga/test_chip.py`, `chip_harness.cpp` |
| Nexys Video top/XDC, bringup top, Vivado Tcl, smoke gate script | [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | Box P&R still unverified |
| Host `chip_uart_host.py`, `taalas_board.sh`, mock-test CI | [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | |
| Goldens + `weights_hex_sha256` / checkpoint digests | [#14](https://github.com/saurabh4269/taalas-sim/pull/14), [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | `model/golden_bind.py`, `fpga/test_vectors/` |
| `efficiency.json` projected-power labels | [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | |
| Stage receipts | [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | `fpga/stage_receipt.py` |
| Paper reframe (XC7A200T ROM study, citations) | [#14](https://github.com/saurabh4269/taalas-sim/pull/14), [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | |
| INIT digest before bitstream / program | [#17](https://github.com/saurabh4269/taalas-sim/pull/17) | |
| Box run queue scaffolding (not executed on box) | [#15](https://github.com/saurabh4269/taalas-sim/pull/15), [#16](https://github.com/saurabh4269/taalas-sim/pull/16) | Builders run the box steps |

**Not merged:** PR [#19](https://github.com/saurabh4269/taalas-sim/pull/19) (cost model / figures — bc-2e37af7e). SBG484 routed bitstream and board UART goldens remain box-side.

## Model quality (TinyStories)

| Item | State | Detail |
|---|---|---|
| Primary checkpoint | **done** | `model/checkpoint/` — TinyStories export for compile/RTL |
| Regression corpus | **done** | `model/checkpoint_regression/` — memorized toy corpus (`make train-regression`) |
| Sparse alternate | **done** | `model/checkpoint_sparse/` — L1-regularized second weight set |
| Metrics | **done** | Held-out official validation + legacy training-run val labeled separately — `results/model_accuracy.json`, [model-evaluation.md](model-evaluation.md) |
| S0 E15 manifest eval | **done** | **measured_software** on frozen `model/s0_eval_manifest.json` (101 600 preds, checkpoint `ead5edb…`) — `results/model_accuracy_s0.json`: integer BPC 1.5731, exported 1.5731, paired Q16−integer ΔBPC −0.000429 (32 strided windows), story bootstrap seed 9001 / 10 000 draws |
| RTL logit CI | **done** | Multi-prompt, 159/160 context, UART vector-count rearm (no harness reset between frames), multi-vector `n_new`, golden vectors — `fpga/test_chip.py` |
| Export fidelity | **done** | `model/export_infer.py`, `results/export_diagnostic.json`, Q16 metrics scaled by `ONE` |

## One-line summary

ASIC (SKY130, `proj3r`) is a routed projection controller with the ROM off the die. It is not a weight-bearing ASIC. ECP5 FPGA blocks are built with bitstreams. The sequential-divider full-model pack at 02:11 IST fitted: `SLICE_LUTX` 100,787 / 134,600 (74.9%), FF 54,626 / 269,200 (20%), RAMB36 164 / 365 (44%), DSP48E1 59 / 740 (7%). The 01:37 IST combinational pack (208%, [L-30](lessons-learned.md)) is superseded. Place of that netlist started at 02:40 IST and was killed at 20:07 IST on 5 Dec after 41 h stuck in HeAP ([L-32](lessons-learned.md), [ADR-027](decisions.md)). The 20:35 IST static runs (commit `5019f4c`, 10 h cap) both placed. Pre-route estimates were 29.28 MHz (1 layer) and 29.22 MHz (4 layers) at a 90 MHz target. The FBG676 router was censored at the 6 Dec box reset ([L-33](lessons-learned.md)). Nexys SBG484 placement for TinyStories finished 7 Dec; route relaunched 12 Dec (driver pid 978435) and had not completed in this log. There is still no model bitstream and no routed or board-measured fmax. An IEEEtran preprint is in [../paper/main.pdf](../paper/main.pdf) ([ADR-029](decisions.md), [ADR-030](decisions.md)). It now cites the closest works from [../paper/related_work_scite.md](../paper/related_work_scite.md): TOM, the DCiROM line, PENSA, TerEffic, TeLLMe v2, PolyLUT, and Table-Lookup MAC. It still does not claim Ankhdjet's compiler, a whole-model ASIC place-and-route, or a routed Artix fmax. The full-model build is still routing. PR #1 merged into `main` at 03:02 IST (`1ace2a8`); the branch stays ([ADR-026](decisions.md)).

## ASIC (final)

| Item | State | Detail |
|---|---|---|
| Sim | done | 28/28 projections bit-exact; see [../README.md](../README.md) |
| `tiny_cirom_tile` | done, clean | [asic-flow.md](asic-flow.md#runs) |
| `slice_ctrl` | done, clean | ss setup fails at the 25 ns constraint; fmax 34.5 MHz slack-implied |
| `proj_ctrl` `proj3r` | **final** | max-cap 0; max-slew 7,123 at worst ss corner (13 at tt), recorded as a warning; setup +4.38 ns ss; DRC/LVS/antenna 0; GDS `results/proj_ctrl_proj3r.png`, metrics `results/physical_proj_proj3r.json` |
| Whole model P&R | **not run** | 28 controllers do not fit a 15 GB machine ([L-36](lessons-learned.md), [ADR-031](decisions.md)). ROM-only LEF abutment is 1.7105 mm², 383,137 weights/mm², zero channel, labelled extrapolated in `results/hier_extrapolation.json`. The cloud VM probe (`results/hier_status.json`) had no OpenROAD and no sky130 PDK, so place-and-route did not start. Box command is in [asic-flow.md](asic-flow.md) |
| Tokens/s, energy/token | **partial** | `make efficiency` writes `results/efficiency.json`. One signed gate matmul is 3,328 RTL cycles and 11.67 µJ using **projected** OpenROAD post-route power at 40 ns (not DC bench). A full-model token rate is not measured on any target ([L-37](lessons-learned.md), [ADR-032](decisions.md), [ADR-041](decisions.md), [efficiency.md](efficiency.md)) |
| Open-tool scaling | **partial** | Layers 1 and 4 of nextpnr-xilinx both stopped at the 10 h cap. Layer 2 was not run. `make scaling` writes `results/scaling.json`. The ECP5 0.8 wall-versus-LUT4 slope on three blocks is 1.68 (descriptive). HeAP draft: [heap-upstream-issue.md](heap-upstream-issue.md), not filed ([L-38](lessons-learned.md), [ADR-033](decisions.md)) |
| Packing 2×2 | **partial** | Four LUT6_2 cells measured (`results/pack_study.json`). Phase-1 tooling: `attribute.py`, `pack_receipt.py`, `analyze_pack_factorial.py` on `run_pack_matrix.sh` ([L-39](lessons-learned.md), [L-44](lessons-learned.md), [ADR-034](decisions.md), [ADR-046](decisions.md)). Full-chip box runs not started while nextpnr uses `runs/fpga/full`. Target spec: [specs/pack-factorial.md](specs/pack-factorial.md). |
| Box queue | **restarting after two box resets** | Driver is `fpga/box_queue/run_reset_queue.sh` (storage-width, pack factorial, then SBG484 TinyStories P&R). Order: [box-run-queue.md](box-run-queue.md) ([ADR-036](decisions.md), [ADR-045](decisions.md)). The FBG676 pre-TinyStories route is archived and is not resumed. |
| P-storage RTL + Verilator | **streaming MAC W04 + INIT emitter W05 (simulated)** | S0 `req`/`rsp` on `weight_unit_p` (ADR-057); word-packed INIT-P/INIT-S/`logic_inferred` emitters and OOC tops driving `weight_unit_p` (ADR-058); `eval/test_explicit_init.py` + `docs/fpga-streaming-mac-interface.md`. Quick CI: `eval/test_weight_storage_p.py`; full E04 via `WEIGHT_STORAGE_FULL=1`. **Hold:** `fpga/` PR until Nexys route exits. |
| LUT/BRAM cost model | **done (projected)** | UG474/UG473 geometry; dominance/sign-change JSON (no P=1 “crossover”); macro: BRAM lower **projected** LUT-site total across `P_SWEEP_BOX` (not a measured sweep conclusion); `make paper-figs` ([ADR-043](decisions.md), [ADR-048](decisions.md), PR #25) |
| Paper evidence lint | **done** | `make lint-paper` / CI ([ADR-043](decisions.md)) |
| FCCM artifact quick path | **CI + docs** | `make artifact-quick`, `docs/ARTIFACT.md`, `toolchain/pins.json`, `.github/workflows/artifact.yml`; complements `fpga/stage_receipt.py` (ADR-047). Zenodo DOI still absent. |

## FPGA

| Item | State | Detail |
|---|---|---|
| ECP5 `slice_ctrl`, tile, `proj_ctrl` (nextpnr 0.8, bitstreams) | done | [fpga-flow.md](fpga-flow.md#runs) |
| ECP5 pipelined `rom_lut_pipe` slice and tile (nextpnr 0.6, no bitstream) | done | fmax 89.7 / 95.1 MHz |
| ECP5 pipelined `proj_ctrl` (45F) | **abandoned** | nextpnr ran ~7.5 h (the `.time` file shows about 8:51 wall for the wrapper, exit status 0; the log shows nextpnr killed, exit 143) with ~20k overused wires. The unpipelined 54.5 MHz result stands. Do not retry unchanged |
| xc7a200t full model synthesis (published) | done | 124,966 LUT (92.8%), 53,720 FF, 170.5 BRAM36, 70 DSP, Yosys 0.33. `results/fpga_full_synth.json` |
| openXC7 install | **done 23:36 IST** | First install: 7:27 wall, peak RSS 6.4 GB, paths in gitignored `env/openxc7.sh`, chipdb present. The 23:49 relaunch of `install_openxc7.sh` failed in 0.01 s (`sudo: nix: command not found`, then `PATHS[0]` unbound, L-18). The script now skips the nix build when that env file and its chipdb are still there, and otherwise calls nix by absolute path (L-23). Not re-run on the box |
| numpy / Python for xc7 synth | **fixed** | 23:44 fail was L-10. `76af246` points synth at a venv with numpy. The 23:49 relaunch got past `gen_model.py` |
| xc7a200t P&R, fmax, bitstream | **no bitstream; FBG676 route archived; SBG484 place relaunch after synth.ys fix** | Pack `SLICE_LUTX` 100,787 / 134,600 in `results/fpga_full_pack_seqdiv.json`. The 20:35 IST static runs are in `results/fpga_slice1_static_10h.json` and `results/fpga_full_static_10h.json`. The incomplete FBG676 pre-TinyStories route (`model_sha256` 250efb0f…) is archived at `runs/fpga/full_fbg676_pretinystories/` and is not resumed. Placement finished; router2 died mid-iteration 4 when the box reset (overuse 281,531 → 109,146 → 53,730 → 35,809). 29.22 MHz is a **pre-route place estimate** against a 90 MHz target, not a routed or board-measured fmax. A place-stage wrapper exit 0 is not a successful P&R. There is no `chip.bit`. The Yosys 0.33 row in `results/fpga_full_synth.json` is unchanged. After the third reset on 7 Dec, the one-at-a-time queue (`run_reset_queue.sh`) restarts storage-width from scratch, then the pack factorial, then the Nexys Video SBG484 TinyStories route behind the INIT gate. |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga`. The P&R wrapper does not change that top |
| Nexys Video bring-up bit | **open-flow bit built 19:22 IST (Asia/Calcutta)** | `nexys_bringup_board` on `xc7a200tsbg484-1`: Yosys 0.62 + slang → nextpnr-himbaechel → fasm2frames → xc7frames2bit. Routed fmax 887.31 MHz on the 100 MHz pin (PASS); core_clk 306.65 MHz fmax (timed at nextpnr's default 12 MHz because `create_generated_clock` is ignored; intended 25 MHz would still pass). Utilisation 345/134600 LUT (0%). Bit is gitignored under `runs/fpga/nexys_bringup/` and copied to `/workspace/taalas-research/board-ready/`. Receipt: `results/nexys_bringup_openxc7.json`. In-repo XDC had Nexys A7 pins (C12, J13, A16/A17, 16× LVCMOS33 LEDs); now Digilent master pins, active-low `cpu_resetn` on G4, 8× LVCMOS25 LEDs. Host UART mock tests passed. The smoke **gate still fails** until a board UART receipt with `BOARD_CAPTURE_ID` exists. The FBG676 router is no longer running; that route is archived. Full `chip_top_nexys_video` P&R is job 3 of `run_reset_queue.sh` (SBG484, TinyStories `ead5edb…`, behind the INIT gate, `NEXYS_PNR_ONLY=1` until bitstream packing). Vivado is not installed on the box. |

The 01:37 IST netlist packed at 208% and must stay unplaced. The 02:11 IST sequential-divider pack is the full-model netlist to place. The 02:40 IST process is dead. Older logs (the truncated json, the 4,096-byte wrapper log) are in [fpga-flow.md](fpga-flow.md#runs). Step logs are `runs/fpga/step_*.log`.

## Box state

- Keep and re-enable the 8 GB swapfile at `/workspace/taalas-research/swapfile` after every replace (`sudo /sbin/swapon`). Do not delete it. After this replace it was re-enabled, then disappeared on its own a few minutes later; it was recreated at the same path (8 GB) and re-enabled. (An older 16 GB swapfile was removed at 01:40 IST on a previous image; that is history, not current state.)
- `/nix` is a single-user Nix 2.36.0 install on the root disk. `/workspace/taalas-research/yosys-nix` is a gc-root symlink into `/nix/store` and will dangle after a replace — recreate it with `fpga/restore_box_toolchain.sh`. Do not bind-mount the store onto `/workspace` (the swapfile also lives there).
- `/workspace/taalas-research/venv-fasm` is a Python 3.12 venv for `fasm2frames`. Never put it on the global `PYTHONPATH`. Use `fpga/fasm2frames-wrap`.
- The live driver pid file is `taalas-sim/logs/fpga_driver.pid`. Ignore a stale `/workspace/taalas-research/logs/fpga_driver.pid` left over from the dead FBG676 route (pid 3065472).
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

0. **G0 (owner/orchestrator):** Accept or reject S0.2-reconciled (**Q21**) and the proposed [S0-fccm-execution.md](specs/S0-fccm-execution.md) amendment; resolve Q1–Q20 per [fccm-dashboard.md](fccm-dashboard.md). No policy in the amendment is granted until recorded. Launch parallel cloud briefs from [fccm-2027-plan.md §12](../plans/fccm-2027-plan.md) only as authorized.
1. Nexys route relaunched 12 Dec 19:20 IST as driver pid 978435 (`QUEUE_FROM=route`, router2, 12 GiB cap, 30 h cap) from the existing placed JSON). **Live state unverified** from this assignment; executor reconciles with [fccm-dashboard.md](fccm-dashboard.md). Do not start another 200T job beside a running route. `bram` storage corners for P ≥ 8 fail Yosys block-RAM mapping and have no result. Routed fmax is **nextpnr-timed**, never board-measured.
2. A slice rerun, if still needed after the queue, is `CLK_NS=40 ROUTER=router1 STAGE=place` then `STAGE=route` on `fpga/run_xc7_box.sh slice`. Commands are in [fpga-flow.md](fpga-flow.md). A slice fmax is not the 4-layer fmax. Do not place the 01:37 IST 208% netlist. Do not resume the archived FBG676 route.
3. When a run exits, record the log outcome here, in [history.md](history.md), and in [fpga-flow.md](fpga-flow.md). Do not call a simulation or a pre-route estimate "measured".
4. The preprint is `make -C paper` (output `paper/main.pdf`). When a routed or board-measured Artix result exists, replace the two Artix `\TODO` marks from that log. Do not fill them in before that.
5. The hierarchical ASIC run is a second worktree, not this checkout: `git worktree add /workspace/taalas-research/hier-asic main` then `bash physical/run_hier_box.sh proj`. `slice` is the smaller one-macro run. Do not start either beside a 200T FPGA route.
6. GitHub ([ADR-026](decisions.md)): every change goes through a pull request into `main` and merges with a merge commit once CI is green.
7. **W13 Vivado (Brief M):** manifest scripts land in `fpga/vivado/`; qualify an external host per [vivado-host.md](vivado-host.md) before W21 bulk E12. Hold `fpga/` PRs until the live Nexys route exits. All Vivado timing/util remains **unverified** until external `run_manifest.tcl` completes.

