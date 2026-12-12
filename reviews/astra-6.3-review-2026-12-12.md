# Architect/reviewer pass: GPT-6.3 Astra (Codex) + Claude second opinion, 12 Dec 2026

**Scope.** Read-only review of `taalas-sim` at `main` = `59f6934` (PR #32), plus `/workspace/taalas-research/reviews/fullpaper_plan.md` and `/workspace/taalas-research/pitch/lab-pitch.tex`. No code fixes were applied in this pass. No EDA job was run, and the live Nexys route (driver pid 978435) was not touched.

**How the reviews were run.**
- **Astra:** `codex exec` with Codex CLI 0.177.3, model `gpt-6.3-astra`, `-c model_reasoning_effort=xhigh`, read-only sandbox, `--ephemeral`. It ran 21:22–22:21 IST on 12 Dec, about 59 min wall time. No persistent mode was exposed by `codex --help` / `codex exec --help` in this version, so a single long `exec` session was used.
- **Claude:** the same prompt through the Claude CLI under a separate account config (`CLAUDE_CONFIG_DIR=~/.claude-acct3`), read-only tools only. It ran about 18 min (21:23–21:41 IST).
- Both reviewers read source, receipts and archived logs. This document reports **review findings**, not new results. Items marked "unverified" by a reviewer were not independently re-checked by the executor; the spot checks below were.

**Executor spot checks (confirmed by reading the files):**
- `fpga/rtl/lut6_trit_cell.sv:13-14` is behavioural (`assign o5 = INIT[col]`). The real `LUT6_2` primitive wrapper is behind \`ifdef WEIGHT_STORAGE_XILINX_PRIM. `fpga/p_storage/emit.py:69` instantiates the behavioural `lut6_trit_cell`, and `run_storage_width.sh:87` does not define `WEIGHT_STORAGE_XILINX_PRIM`. **Both reviewers' P0-1 holds.**
- `fpga/rtl/weight_storage_mem_p.sv`: blocking reads `w0 = memw[word0]; w1 = memw[word1];`, then the variable shift `pack = {w1, w0} >> sh;` before `trit_pack <=`, plus the dummy write `memw[0] <= memw[0]`. This is consistent with the BRAM root cause both reviewers give.
- `fpga/host/chip_uart_host.py:383` and `docs/box-run-queue.md:90,93,155` use `openFPGALoader -b nexysVideo -f ...`. **Astra's P0-6 holds as written**: the `-f` option selects flash.
- `fpga/gen_test_vectors.py` computes `wh = weights_hex_digest(weights_hex)` once, before looping over the primary and regression checkpoints, which supports Astra's P0-7.
- `paper/main.tex:31-33` says "paired held-out windows and board-checked UART execution (exact integer logits)". `README.md:28-29` labels Verilator bit-exactness and grid cycles "measured". Both audit findings hold.

---

## Reconciled action list (Astra + Claude), ordered

Both reviewers independently reached the same core conclusions: the `lut` sweep arm is not LUT6_2 storage; the BRAM P≥8 failure is an RTL inference problem; the INIT gate does not bind the bitstream; the abstract claims a board result that does not exist; receipts mislabel failures and timing misses; and the pack factorial has zero valid full-chip cells. Astra additionally found the P-wide MAC activation misalignment, the schedule mismatch with the integrated core, the flash-programming flag, the regression-golden digest, probable training/evaluation overlap, and bibliography errors.

| # | Action | Source | Owner |
|--:|---|---|---|
| 1 | **Correct public claims now.** Remove "board-checked"/"board-verified" from the abstract and contributions; stop describing the storage comparison and factorial as done; fix README rows that call simulation and STA "measured"; fix pitch lines (packed cells ≠ sites, USB power meter, stale FBG676 "routing"). Mark `pack_factorial_analysis.json` incomplete (zero valid full-chip cells). | Both (Astra P0-9) | Cloud agent |
| 2 | **Lab safety:** change `openFPGALoader ... -f` to volatile SRAM programming (`-m`) in the host and docs before any board session. | Astra P0-6 | Cloud agent |
| 3 | **Freeze the experimental contract:** aligned P-wide word reads with the same latency/II for every style; pick an output-parallel or input-parallel schedule that matches the integrated core; add a storage-free control. | Both (Astra P0-2/P0-4, Claude P0-2) | Codex architect |
| 4 | **Fix P-wide functional bugs:** real `LUT6_2` instances in the `lut` arm (keep the behavioural version as a separately named inferred-logic baseline); register activations with the ROM read and pipeline `valid` (Astra P0-3); simulate the exact synthesized sources and defines. | Both | Cloud agent |
| 5 | **BRAM fix:** aligned synchronous read `trit_pack <= mem[base_addr >> LG];`, drop the dummy write; if unaligned reads are kept, register the memory outputs first and shift afterwards (even/odd banking if needed). Prove P=8 maps to a RAMB before running the rest of the grid. | Both | Cloud agent, box later |
| 6 | **Sweep timing:** add `--timing-allow-fail` to the `run_storage_width.sh` nextpnr call; fix `--freq` (Hz passed where MHz is expected); receipts must separate `route_completed`, `timing_met` and `failure_class`; recover the 11 archived routed-but-timing-miss receipts as nextpnr-timed results. Add seeds {1,2,3}. | Both | Cloud agent |
| 7 | **Receipts, provenance, queue hardening:** clean stale stage outputs per corner; `CELL_RE` must count RAM32M/RAM64M/SRL; one shared heavy-job lock; attempt-specific output dirs; supervisor-written receipts after kills; per-checkpoint golden digests; check whether evaluation windows overlap training. | Both | Cloud agent, Codex review |
| 8 | **INIT gate / bitstream binding:** bind synthesis → placed → routed → FASM → bitstream by sha256; never re-synthesize in `STAGE=route`; add a FASM-stage INIT check (BEL → `LUT.INIT`) before `xc7frames2bit`; add negative tests. | Both (Astra P0-5, Claude P0-3) | Cloud agent, Codex review |
| 9 | **Board-path RTL before any bitstream:** UART rx and reset synchronizers, stop-bit/length validation, AXI `valid && ready`, constrain the divided `core_clk` to 25 MHz, on-core cycle counters, separate benchmark and verification UART modes. | Both | Cloud agent |
| 10 | **Pack factorial:** use one shared lean synthesis recipe (stop before `map_luts`, plain `abc -lut 6`) for all corners, after checking the `%n` selection semantics Astra flagged; use one RTL base with a divider switch; fix analyzer contrasts and presence checks; run controls first, then seq, then combo; censor rather than impute. | Both | Cloud agent, box later |
| 11 | **Metric and model:** adopt the normalized device fraction (maximum over resource-class utilization from a placed BEL census, including SLICEM and BRAM); rewrite `eval/storage_model.py` on physical geometry; validate predictions on held-out configurations. | Both | Codex architect |
| 12 | **Paper:** rewrite around a validated resource-and-bandwidth decision rule ("when LUT-stored weights are and aren't worth it", possibly "never on this device"); fix the bibliography titles Astra found wrong; compare against Table-Lookup MAC, Tridgell 2019, LogicNets/PolyLUT/NullaNet, FINN, TeLLMe, TerEffic, gateGPT/ZyboGPT, Ankhdjet/BitROM/TOM and Taalas HC1. | Both | Codex architect + cloud agent |

Box-heavy items (the reruns for 5, 6 and 10, and the placed BEL census) wait until the live Nexys route exits, one job at a time.

---

## Part A. GPT-6.3 Astra review (verbatim)

# taalas-sim — architecture, correctness and full-paper review

**Review date:** 12 December 2026  
**Target:** Nexys Video XC7A200T-1SBG484C, Yosys 0.71, openXC7 nextpnr-xilinx  
**Review mode:** Read-only source inspection, archived-log analysis, lightweight independent data checks and literature verification.

I did not execute any EDA tools, modify files, inspect running processes, or access either protected run directory. The current Nexys route is treated as pending. Its latest documented state comes from `docs/status.md`.

## Executive verdict

**The current manuscript is a strong reject for an FCCM/FPL full paper.** The principal problem is experimental validity. The existing storage sweep does not implement the comparison claimed in the abstract, and the packing experiment has no successful full-chip factorial cells.

There is a viable paper here, including the possibility of a useful negative result. The strongest question is:

> For immutable ternary transformer weights on a commercial FPGA, under which bandwidth, locality and resource-pressure conditions does explicit LUT initialization improve the achievable design over inferred distributed memory and block RAM?

The answer may legitimately be **“none of the tested conditions.”** That becomes publishable if the experiments are controlled, the negative result is explained by the architecture, and the resulting model predicts outcomes on configurations withheld from model development.

### What the existing evidence establishes

| Question | Verdict |
|---|---|
| Are the generated primary projection weights correct? | **Yes, at source-image level.** Independently checked all 655,360 trits. |
| Is the full FPGA implementation genuinely using explicit `LUT6_2` ROM? | Yes at generated RTL and documented synthesis level. Physical packing and final bitstream identity remain unverified. |
| Does the current P sweep establish that distributed RAM beats explicit LUT6_2 storage? | **No.** The LUT arm uses behavioral logic and a different read architecture. |
| Does the current `weight_unit_p` support correct independent inputs every clock? | **No.** Activations and weights are temporally misaligned. |
| Did the storage sweep produce useful route evidence? | Yes. Sixteen routes completed, five met 100 MHz, eleven missed timing, four BRAM cases failed synthesis. |
| Is BRAM infeasible at P≥8? | No such conclusion follows. The current RTL prevents valid synchronous BRAM inference. |
| Is the divider × I5 effect established? | **No.** Zero completed full-chip factorial cells. |
| Has the primary model been validated on a board? | **No evidence of this.** The draft abstract claims otherwise. |
| Is the current paired software evaluation demonstrably held out? | **No.** Its dataset construction appears to select part of the training prefix. |
| Does a completed Nexys route alone make this a full paper? | No. It would establish an important feasibility result. |

---

# 1. Prioritized correctness findings

**P0** blocks scientific conclusions, reliable hardware operation, or safe board use.  
**P1** materially affects reproducibility, implementation correctness, or interpretation.  
**P2** improves robustness, maintainability or publication quality.

## P0 — Submission and hardware blockers

### P0-1. The LUT arm of the storage sweep does not instantiate the advertised primitive

**References**

- `fpga/p_storage/emit.py:48–96`
- `fpga/rtl/lut6_trit_cell.sv:5–40`
- `fpga/gen/p_storage/weight_lut_macro0.sv:9–11`
- `fpga/box_queue/run_storage_width.sh:85–96`
- `runs/fpga/p_storage_P1_lut/yosys.log:5946–5950`
- `results/p_storage_P128_lut.json:203–225`

The generated macro instantiates `lut6_trit_cell`. That module contains behavioral assignments:

```verilog
assign o5 = INIT[col];
assign o6 = INIT[32+col];
```

The actual `LUT6_2` primitive lives in a different module, `lut6_trit_cell_prim`, behind a conditional definition.

The synthesis script defines `WEIGHT_STORAGE_USE_GEN_LUT`. It does not select the primitive implementation. Merely defining `WEIGHT_STORAGE_XILINX_PRIM` would still leave the generated instance pointing at the behavioral module.

The P1 synthesis log reports 145 LUT5 and 49 LUT6 cells, among other ordinary LUTs. The P128 receipt has `lut6_2: null`.

This invalidates the headline comparison in `paper/main.tex:27–33,59–62,190–197`.

**Fix**

- Generate actual `LUT6_2` instances for the explicit-INIT arm, preferably using the same emitter and encoding as `fpga/gen_model.py:77–127`.
- Use a simulation primitive model with verified Xilinx semantics.
- Add synthesis assertions checking the expected primitive count and bit-plane contents.
- Reject a run if its requested storage implementation is absent, optimized into another class, or partly realized through an undocumented fallback.
- Preserve the current behavioral implementation as a separately named inferred-logic baseline.

### P0-2. The sweep changes the memory architecture along with the storage technology

**References**

- `fpga/p_storage/emit.py:76–96,105–131`
- `fpga/rtl/weight_storage_mem_p.sv:29–34,54–86`
- `docs/storage-cost-model.md:32–45`
- `docs/specs/crossover-hypothesis.md:7–26`

The LUT arm instantiates one complete 2,048-trit macro per lane, each reading `base_addr + lane`.

The distributed and block RAM arms read two adjacent packed words and shift the concatenation.

The `const` arm performs indexed case-table lookups for each lane. It does not specialize the arithmetic into a genuine constant-coefficient reduction network.

| Property | Current LUT | Current dist/BRAM |
|---|---|---|
| Memory organizations | P copies of a narrow reader before optimization | One packed array |
| Logical address ports | P | At most two useful data reads |
| Selection | Per-lane macro selection | Shared word selection and rotation |
| Unaligned access | Independent addresses | Adjacent packed words |
| Scaling mechanism | Replication and logic optimization | Packing, width banking and shift |

The measured difference includes replication, selector topology, sharing, memory inference and placement.

**Fix**

Create two explicitly separate experiments.

1. **Aligned bandwidth experiment.** Each implementation exposes a word address and exactly `2P` output bits. Each word contains P consecutive trits. No arbitrary-base shifter is permitted.
2. **Unaligned bandwidth experiment.** Each implementation uses equivalent banking, two-word access and rotation semantics. Report this cost separately.

Keep fixed-weight arithmetic specialization as a third architectural family with its own computation contract. Preserve the replicated reader as an ablation demonstrating the cost of independent ports.

### P0-3. The P-wide MAC consumes the wrong activation vector under streaming operation

**References**

- `fpga/rtl/weight_unit_p.sv:17–45`
- `fpga/rtl/ternary_mac_p.sv:31–37`
- `fpga/p_storage/emit.py:169–196`
- `fpga/sim/weight_unit_tb.sv:62–88`
- `fpga/sim/weight_storage_tb.sv:27–49`

The ROM registers its output. The MAC reads that registered output together with the current, undelayed activation input.

For independent requests A, B and C on successive clocks, the effective computation is:

| MAC clock | Weight used | Activation used |
|---|---|---|
| 1 | Previous or undefined | A |
| 2 | A | B |
| 3 | B | C |

The unit test holds each stimulus for two positive edges, masking this problem. It also does not check output validity. The MAC sets `valid` high permanently after its first edge.

The generated OOC wrapper has the same defect. Its address and activation registers also shift in the same stimulus bit, creating unnecessary correlations.

**Fix**

- Register activations alongside the ROM request.
- Pipeline valid bits through both stages and reset them.
- Define whether stalls are allowed. If they are, freeze all related data and metadata together.
- Use an independent scoreboard that issues a different address and activation vector every clock.
- Exercise bubbles, reset during activity, signed extrema, alternating signs, all-zero weights, first and last legal addresses, and repeated transactions.
- Sample after nonblocking assignments have settled.

The existing P-sweep timing numbers remain measurements of the implemented netlists. They cannot establish performance for a correct II=1 MAC.

### P0-4. The P-wide computation does not correspond to the integrated transformer's access pattern

**References**

- `fpga/rtl/chip_core.sv:141–153,421–432`
- `fpga/gen_model.py:37–69`
- `fpga/rtl/ternary_mac_p.sv:18–37`
- `fpga/box_queue/lat1.py:1–10,53–73`

The integrated core addresses a macro using:

```verilog
waddr = {i[5:0], j[4:0]};
```

The input dimension is `i`, the output dimension is `j`. Adjacent stored trits usually belong to different output columns of the same input row.

The sweep instead multiplies P adjacent trits by P independent activations and reduces them into one scalar.

These are different matrix-vector schedules.

**Fix**

Choose and implement one useful schedule first.

- **Output parallelism:** broadcast one activation to P adjacent output columns and maintain P accumulators. This follows the existing row-major mask layout. P>32 spans multiple macros.
- **Input parallelism:** transpose or repack the projection so a P-wide read supplies P input coefficients for one output, then reduce P products.

For both, specify behavior at macro, output-column and projection boundaries. Verify a complete 128×128, 128×256 and 256×128 projection against the independent integer reference.

Do not silently equate the original core's one trit per MVM clock with the experimental `lat1.py` schedule, which takes two clocks per weight.

### P0-5. The INIT gate does not establish the identity of the programmed bitstream

**References**

- `fpga/bitstream_init_gate.sh:15–20`
- `fpga/init_decode.py:23–28,49–79,103–140`
- `fpga/box_queue/run_reset_queue.sh:156–170,175–193`
- `fpga/box_queue/run_nexys_video.sh:117–149`
- `fpga/run_xc7_box.sh:138–168`
- `fpga/host/chip_uart_host.py:363–386,418–431`
- `docs/decisions.md:45–47`

#### Independent source-image check

I independently decoded the projection signs from the checkpoint's safetensors data, reordered them into the controller's macro order, and compared them with the generated images. I also decoded every source INIT using its low and high 32-bit halves.

| Artifact checked | Outcome |
|---|---|
| Primary checkpoint projection signs | 655,360 trits, 430,398 nonzero |
| `fpga/gen/weights.hex` | Exact match, digest prefix `964fe29f262f` |
| `fpga/gen/weight_rom_lut.sv` | All 20,480 INITs decode exactly |
| Cached pack `weight_rom_vcc.sv` | All 20,480 INITs decode exactly |
| Cached pack `weight_rom_literal.sv` | All 20,480 INITs decode exactly |
| Generated P1/P8/P32/P64/P128 word images | All match the first 2,048 trits, zero padding verified |

This establishes source-level consistency for the primary weights.

#### What the gate misses

The JSON decoder walks module definitions in dictionary order and selects names containing `LUT6_2`. It does not reconstruct the instantiated design from its top, verify macro reachability, check the address pins, verify I5, or establish that O5 and O6 reach the intended outputs.

A netlist can have the right INIT values and incorrect wiring. A reordered JSON serialization can also give a false mismatch.

After packing, nextpnr may represent the primitive as separate `SLICE_LUTX` cells. The decoder cannot establish the packed implementation's equivalence by searching for the original primitive name.

The host can fall back from a netlist to the current source ROM or bypass the check. Those files need not be associated with the selected `.bit`.

The queue's presence check for `NEXTPNR_BEL` in a placed file does not establish that the placed file came from the gate-checked synthesis result.

**Fix**

Implement a single, immutable chain of artifact identities:

```text
checkpoint + vocab + architecture
    → canonical projection image and auxiliary tables
    → generated RTL + constraints + toolchain
    → synthesis netlist
    → packed/placed netlist
    → routed netlist + FASM
    → frames + bitstream
    → programmed image + board capture
```

Require all parent hashes to match before advancing.

At synthesis, walk the reachable hierarchy, enforce exactly one instance of each expected macro and leaf, verify pins and output-plane order, and decode by numeric macro and row identity.

At pack and route, verify split-cell provenance and physical input permutations. Cross-check post-synthesis or post-route functionality. Bind the generated embedding, scale, norm, RoPE and exponential tables as well.

Add negative tests that swap O5/O6, permute address pins, change one INIT bit, disconnect a macro, duplicate another, substitute an old placed JSON, or substitute an unrelated bitstream.

### P0-6. The documented programming path writes persistent flash

**References**

- `docs/box-run-queue.md:90,93,155`
- `fpga/host/chip_uart_host.py:381–385`
- `fpga/host/nexys_video_smoke.sh:18–31`
- `fpga/box_queue/check_nexys_smoke_gate.sh:13–31`

The host and queue documentation use `openFPGALoader -b nexysVideo -f ...`.

`-f` means write flash. `-m` means write SRAM, which is also the documented default. See the [openFPGALoader command reference](https://manpages.debian.org/testing/openfpgaloader/openFPGALoader.1.en.html).

This matters particularly for a borrowed laboratory board. The current command can overwrite its persistent configuration.

**Fix**

- Use explicit volatile SRAM programming with `-m` for the laboratory workflow.
- Remove persistent programming from the ordinary smoke and model commands.
- Require a separate, deliberately authorized operation for any flash update.
- Fail if the bitstream, programmer, device identity, required digest or expected UART response is missing.
- Require a nonempty capture ID and the exact smoke bitstream hash in the smoke receipt. The existing gate merely prints a missing capture ID.
- Route every programming backend through the same checks.

### P0-7. Golden-vector provenance is wrong for the regression checkpoint

**References**

- `fpga/gen_test_vectors.py:22–50`
- `fpga/test_vectors/regression_golden.json:2–11`
- `fpga/test_vectors/primary_once_upon.json:2–11`
- `model/golden_bind.py:18–28,40–46`
- `fpga/host/chip_uart_host.py:59–66`

The generator computes the weight digest once before iterating over both checkpoints.

My independent decoding produced:

| Checkpoint | Model digest prefix | Correct canonical weight digest prefix | Recorded golden weight digest prefix |
|---|---|---|---|
| Primary | `ead5edb40f` | `964fe29f262f` | `964fe29f262f` |
| Regression | `5fe9a0c0e2` | `3be1db7d5236` | `964fe29f262f` |

The regression golden is bound to the primary weight image.

In addition, `golden_bind.py` accepts missing optional fields or a missing weight file. The host unconditionally checks against the primary checkpoint.

**Fix**

Generate each checkpoint's weight digest independently, make all required bindings mandatory, and identify the intended checkpoint explicitly in the host. Regenerate both goldens and add negative cross-checkpoint tests.

Both current golden files use `n_new=0`. Add checkpoint-bound, multi-token generation goldens.

### P0-8. The paired evaluation windows appear to come from training data

**References**

- `model/dataset_tinystories.py:89–116`
- `model/val_windows.py:17–44`
- `model/val_windows_manifest.json:2–8,78–79,149–150,252–253`
- `model/train_real.py:230–241,282–313`
- `results/model_accuracy.json:11–28,87–106`
- `paper/main.tex:31–33`

The dataset loader always streams the TinyStories `train` split from its beginning. Its `seed` argument does not shuffle or select the dataset.

The training run records 6,000,000 training characters. The paired-window generator independently requests a 500,000-character training budget and 120,000-character validation budget. The loader concatenates approximately 620,000 characters and takes the last 2% as validation.

That places the paired evaluation pool at approximately character 607,600 onward in the same stream, well inside the original six-million-character training prefix, assuming the same dataset revision and ordering.

The recorded manifest's starts of 1,101, 9,556, 8,061 and 5,404 are consistent with that small tail. Its digest matches the one recorded in `results/model_accuracy.json`.

The exact historical dataset revision is unverified. The current construction cannot substantiate a held-out claim.

**Fix**

- Pin the dataset revision.
- Use its official validation split, or retain the exact original training/validation split manifest.
- Split by story before concatenation.
- Record story identifiers, normalized text hashes, vocabulary and window offsets.
- Assert disjointness from training.
- Evaluate FP, actual live-QAT, frozen export, integer reference and Q16 on the same examples.
- Use a substantially larger evaluation set and report uncertainty across stories.

The current windows remain useful for numerical equivalence testing. Withdraw the held-out quality interpretation until this is repaired.

### P0-9. The paper claims experiments that have not happened

**References**

- `paper/main.tex:27–38,59–67`
- `paper/main.tex:343–353,472–484`
- `docs/status.md:64–95,172`
- `results/pack_factorial_analysis.json:1–25`
- `../pitch/lab-pitch.tex:58,69,89–94`

The abstract claims board-checked UART execution, a controlled latency-matched storage comparison, and separation of divider and constant-input effects.

The available evidence supports none of these claims at the stated level.

The manuscript's later sections acknowledge several of the same missing results. The pitch states that no board measurement has happened.

**Fix**

Correct the abstract, contribution list, captions and conclusion together immediately. Treat future experiments as planned work. Make the paper build reject claims for which the required successful evidence does not exist.

### P0-10. Queue isolation and stale receipts can produce false success

**References**

- `fpga/box_queue/guard.sh:3–15`
- `fpga/box_queue/run_reset_queue.sh:14–23,97–153,163–199`
- `fpga/box_queue/run_memcap.sh:22–43,47–58,60–114`
- `fpga/box_queue/run_pack_matrix.sh:20–65,110–138`
- `fpga/box_queue/pack_receipt.py:55–76,114–130,137–144`
- `fpga/p_storage/write_receipt.py:107–126`

Four independent problems exist.

1. The guard searches process arguments containing the legacy full-run path. The current queue intentionally runs tools under different paths. An individually invoked runner can miss an active heavy job.
2. The lock is specific to one checkout's queue. Other worktrees and direct runners can bypass it.
3. The memory watchdog polls a descendant tree each second, starts the command before installing its address-space limit, and conditionally kills descendants only while the original leader remains alive. Descendants can be missed or survive.
4. Results and exit stamps are reused in fixed per-corner directories. `pack_receipt.py` defaults to success and prefers `pack.exit` over `yosys.exit`, allowing old pack evidence to override a new synthesis failure.

There is a concrete contamination example:

| P8 BRAM artifact | Recorded evidence |
|---|---|
| `runs/fpga/p_storage_P8_bram/yosys.time:1–11` | Current synthesis failed in 0.89 s, 140,880 KiB peak RSS |
| `runs/fpga/p_storage_P8_bram/nextpnr.time:1–11` | Older FBG676 attempt, exit 125, 142,604 KiB |
| `results/p_storage_P8_bram.json:197–201` | Peak RSS 142,604 KiB |

The receipt took its peak from a different failed stage of a different attempt. `write_receipt.py:115–116` overwrites the synthesis timing dictionary with the route timing dictionary.

**Fix**

- Establish one machine-wide exclusive lock shared by every heavyweight entry point.
- Use fresh directories keyed by experiment, series, seed and attempt.
- Place the entire stage inside an independently supervised process group and, where available, a dedicated cgroup v2.
- Enforce a conservative combined memory budget of 9 GiB. Keep RSS+swap telemetry separately because cgroup accounting has different semantics.
- Install resource limits before executing the tool.
- On timeout, terminate the entire group and verify that it is empty even if the leader has exited.
- Generate receipts in the external supervisor, including after kills.
- Store synthesis, packing, placement and routing exits, elapsed time and memory independently.
- Return a failing or explicitly partial aggregate status when required corners fail.

Do this before starting another factorial series.

---

## P1 — Material implementation and reproducibility problems

| Finding and evidence | Concrete fix |
|---|---|
| **P1-1. Inconsistent end-of-memory semantics.** `fpga/p_storage/emit.py:83–95,123–130` wraps 11-bit addresses. `fpga/rtl/weight_storage_mem_p.sv:29–34,70–86` pads the final word with zero. `emit.py:175–178` can generate any 11-bit base. | Define legal addresses as `0 ≤ base ≤ N−P`, or implement identical padding or wraparound in every style. Enforce the contract in RTL and include the last legal address in tests. |
| **P1-2. The simulation does not exercise the complete synthesized storage path.** `eval/test_weight_storage_p.py:58–60,87–114` uses behavioral paths and textual checks. `fpga/sim/weight_storage_tb.sv:27–33` uses the memory implementation as its own reference. | Simulate the emitted primitive, case and word-hex implementations directly. Compare them against an independent decoded array. Add synthesis-netlist tests for representative widths. |
| **P1-3. The intended 25 MHz core clock is unconstrained.** `fpga/constraints/nexys_video.xdc:3–8,21`, `fpga/box_queue/run_nexys_video.sh:101–107`, `docs/status.md:93`. The documented placement was checked at 12 MHz on the core. | Set an explicit 25 MHz fallback at placement while retaining the explicit 100 MHz board clock. Verify that both constraints survive staging and appear in final timing reports. Cross-check generated-clock timing and the speed grade in Vivado. |
| **P1-4. Clock and reset implementation needs CDC review.** `fpga/rtl/board_clk_div.sv:13–24`, `chip_top_nexys_video.sv:9–27`, `uart_axis.sv:37–68`. Fabric-divided clock, asynchronous reset release, raw UART RX sampling, and no stop-bit validation. | Use a supported global-clock implementation or clock enable, synchronized deassertion in each clock domain, a two-flop RX synchronizer and explicit framing-error handling. Verify global-clock routing and reset recovery/removal. |
| **P1-5. Invalid UART frames can hang the transaction.** `fpga/host/chip_uart_host.py:69–72`, `fpga/rtl/uart_axis.sv:170–190,220–230`, `chip_core.sv:318–339,602–618`. The host accepts lengths through 255. The core clamps execution at 160 positions, while the UART expects `n_prompt+n_new` vectors. | Reject zero-length prompts, out-of-vocabulary IDs and totals exceeding 160 at both endpoints. Add a deterministic error response and rearm behavior. Test 159+1, 160+0, 160+1, 161+0 and malformed frames. |
| **P1-6. AXI input consumption violates the handshake contract.** `fpga/rtl/chip_core.sv:287–302,318–325` initializes ready low and consumes when valid alone is asserted. `fpga/sim/chip_harness.cpp:154–175` waits for ready first. | Consume only on `valid && ready`. Add randomized stalls, a source that asserts valid before ready, and assertions for stability while stalled. |
| **P1-7. The no-reset UART coverage is narrower than implied.** `fpga/test_chip.py:171–217,234–236`, `fpga/sim/chip_harness.cpp:154–159,204–210`. Three consecutive same-token, zero-generation frames share a UART session. The generation test starts another process. AXI commands reset the harness. | Run distinct multi-character transactions including generation back-to-back through the same UART instance. Include long-to-short sequences to expose stale KV state. Check every logit and rearm. |
| **P1-8. Host timing fields conflate computation and communication.** `fpga/host/chip_uart_host.py:197–219,291–307,338–350`, `chip_top_nexys_video.sv:52–56`. `transfer_s` overlaps prefill and decode. Benchmark vectors are discarded. | Expose core cycle counters and separate compute-active, output-stall and transfer counters. Validate benchmark outputs, measure host elapsed time independently, and state the exact token denominator. |
| **P1-9. The Nexys build entry points disagree.** `fpga/run_nexys_video.sh:27–43` delegates to a generic pack job and exits successfully on missing tools. `fpga/run_xc7_box.sh:103–116,138–168` includes a fixed FBG676 part. `fpga/box_queue/run_nexys_video.sh:57–61` invokes generation without `--lut`, which is required by `fpga/gen_model.py:221–234`. | Consolidate behind one SBG484 runner with explicit stage names, source list, part, XDC, top and failure statuses. Fail preflight if any required artifact is missing. |
| **P1-10. The Vivado fallback is not equivalent.** `fpga/vivado/nexys_video.tcl:8–20` globs the RTL directory, including `fpga/rtl/weight_rom_mem.sv:1–14`, the behavioral simulation ROM. It omits the explicit generated ROM and does not open the completed implementation run before reporting. | Supply an exact synthesis fileset, generated include paths, explicit INIT implementation and clock constraints. Check completed run status, open the implemented design, and verify primitive preservation and timing. Match the OOC part in `fpga/vivado/p_storage_ooc.tcl:12,24–32` too. |
| **P1-11. The proposed bank-local selector is currently an identity operation.** `fpga/rtl/macro_index_banked.sv:8–9`, `weight_rom_bank_local.sv:13–16`. Splitting at bit 7 creates 128-macro groups, then concatenates them back. `run_pack_matrix.sh:85–91` supplies identical hardware for both bank-local I5 styles. | Use explicit layer identity or quotient/remainder by 80. Implement four independently preserved 80-macro selectors feeding a final 4:1 selector. Verify structure, placement locality, critical paths and output equivalence. |
| **P1-12. The full-core storage baseline is a separate, weakly controlled flow.** `fpga/box_queue/run_artix_rom.sh:62–69,88–96,120–151`, `rtl/weight_rom_lat1_mem.sv:13–16`. Legacy XDC, uncapped launches, success inferred from log existence and no routed JSON from the route command. | Move it into the common runner, use SBG484 constraints and the same memory guard. Verify actual inferred cell classes. Save each stage artifact and distinguish the two-clock schedule. |
| **P1-13. Synthesis reuse does not adequately identify inputs.** `fpga/run_full.sh:144–165,341–369`, `fpga/box_queue/manifest.py:20–37,81–108`. The reuse stamp mainly identifies top and pad configuration. | Key reuse by the exact ordered source closure, generated inputs, defines, tool binaries, chipdb, constraints, command line and checkpoint. Refuse incomplete or mismatched stamps. |
| **P1-14. The export diagnostic misidentifies re-quantized exports as live QAT.** `model/train.py:62–74,186–218`, `model/export_infer.py:132–155`, `model/export_diagnostic.py:126–169`. The loader places already-exported weights into a module that quantizes them again. | Retain the actual latent training checkpoint. Name this path `requantized_export`, evaluate frozen export separately, and preserve the original live-model comparison as a distinct historical experiment. |
| **P1-15. The stage-divergence diagnostic is not equivalent across paths.** `model/export_diagnostic.py:38–54,78–86,156–162`. RoPE is missing from the manually reconstructed PyTorch attention path. The reported scale ratio recomputes an export from already re-quantized weights. | Capture intermediate values with hooks on the real forward path. Compare the same pre/post-RoPE stages. Define the ratio as reloaded effective scale divided by the original stored nonzero magnitude. Recompute the diagnostic. |

## P2 — Artifact and maintenance problems

| Finding | Fix |
|---|---|
| `fpga/pack_study/run_study.sh:186–199` and `collect.py:68–73` can turn execution and collection into nominal success without sufficient evidence checks. | Share stage-validation logic with the newer queue and retain the old four-cell study as historical evidence. |
| `fpga/box_queue/run_reset_queue.sh:57–69` can retain an existing valid file from another package when no SBG484 candidate is found. | Require the correct package and an approved chipdb digest. Validate the device and speed grade in the actual invocation. |
| `docs/status.md:45,53,64–95,140,153,170–174` mixes multiple historical states with current instructions. `docs/lessons-learned.md:47,51` reuses L-44. | Maintain one current-state table, move historical observations into dated sections, append corrections to history, and give lessons unique identifiers. |
| `eval/lint_paper_numbers.py:20–42` recognizes evidence keywords and broad exemptions. It cannot detect a false board claim surrounded by valid evidence terminology. | Generate important numeric claims from a versioned evidence registry. Require a successful board-capture record for board-verification wording. |
| `paper/figs/paper_pipeline.py:74–85,119–123,238` overlays measured packed OOC cells on projected storage-only LUT-site totals and counts discovered receipts as measured. | Plot like-for-like quantities, include explicit failed/missing markers, and count accepted measurements separately from discovered files. |

---

# 2. BRAM mapping, sweep timing and pack-factorial recovery

## 2.1 P0 — Why BRAM fails at P≥8

### Root cause

The current implementation creates a logical synchronous interface whose actual memory reads are not both recognizable as synchronous BRAM ports.

The critical RTL is `fpga/rtl/weight_storage_mem_p.sv:70–86`:

```verilog
word0 = base_addr / P;
word1 = word0 + 1'b1;
sh = integer'(base_addr % P) * 2;

always_ff @(posedge clk) begin
    dummy_we <= dummy_we;
    if (dummy_we)
        memw[0] <= memw[0];
    w0 = memw[word0];
    w1 = (P == 1) ? '0 : memw[word1];
    pack = {w1, w0} >> sh;
    trit_pack <= pack[2*P-1:0];
end
```

The blocking assignments to `w0` and `w1` do not provide independent registered memory outputs. The variable shifter sits between the memory and the architectural output register. The second address also includes an incrementer.

Yosys can absorb some existing address registers, but it cannot absorb both useful reads in this implementation.

### Log evidence

| Evidence | Interpretation |
|---|---|
| `runs/fpga/p_storage_P1_bram/yosys.log:955–961,1098–1100` | The useful read merges its output FF. Mapping succeeds through `__XILINX_BLOCKRAM_TDP_`. |
| `runs/fpga/p_storage_P8_bram/yosys.log:981–993` | Three initial read ports, including the artificial feedback read. None has a mergeable output FF. Only one address FF merges. |
| Same log `:1182–1208` | Feedback optimization runs. A remaining port still has neither a mergeable address FF nor an output FF. |
| Same log `:1229–1232` | Forced block mapping ends with `no valid mapping found for memory`. |
| `runs/fpga/p_storage_P32_bram/yosys.log:1054–1065,1518–1520` | Equivalent mapping failure. |
| `runs/fpga/p_storage_P64_bram/yosys.log:1902–1904` | Forced block mapping fails. |
| `runs/fpga/p_storage_P128_bram/yosys.log:2670–2672` | Forced block mapping fails. |

The mapping restriction is consistent with the [Yosys memory inference documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/memory.html) and [Xilinx BRAM mapping rules](https://github.com/YosysHQ/yosys/blob/main/techlibs/xilinx/brams_xc4v.txt). Block RAM requires synchronous read behavior.

**Confidence:** High that the unregistered remaining read is a mapping blocker. The exact internal rejection of each candidate rule is unverified because the archived logs suppress detailed mapper diagnostics.

This is a different failure from the earlier 32-port memory explosion documented in `docs/history.md:237`. The current P8 failure took less than a second and approximately 138 MiB of RSS.

### Fix A — Preferred aligned implementation

For the primary bandwidth experiment use one synchronous memory read:

```systemverilog
localparam int LG = $clog2(P);
localparam int WORDS = DEPTH / P;

(* ram_style = "block" *)
logic [2*P-1:0] mem [0:WORDS-1];

initial $readmemh(WORD_HEX, mem);

always_ff @(posedge clk)
    trit_pack <= mem[base_addr >> LG];
```

Require power-of-two P, divisible depth and an aligned base address. Better still, expose `word_addr` directly.

Remove the dummy write from the BRAM implementation. Generate an exactly sized memory image without an unnecessary padding word in the aligned case.

### Fix B — Unaligned access when it is actually required

Expose the memory output registers directly:

```systemverilog
always_ff @(posedge clk) begin
    lo_q <= mem[word0];
    hi_q <= mem[word1];
    shift_q <= shift_bits;
    act_q <= act_pack;
    valid_q <= in_valid;
end

always_comb begin
    aligned_pack = {hi_q, lo_q} >> shift_q;
end
```

The registered memory outputs feed the rotator. Add another pipeline stage if the rotate-plus-MAC path is too long, then add the corresponding stage to all compared implementations.

If dual-read inference is still problematic, stripe the words across even and odd banks. Consecutive words always touch opposite banks. Register the bank-order bit and reconstruct the correct order after reading.

For wide words, explicitly bank the data width when necessary. A RAMB36E1 supports up to 36 bits per true-dual-port access or 72 bits in simple-dual-port mode, including parity capacity. A data-only convention may deliberately use 32 or 64 bits. State which convention was used. See [AMD UG473](https://docs.amd.com/api/khub/documents/9gZGbqBxtlKXxBfkBt~lAg/content#page=24).

### Required acceptance tests

1. P8 maps first, with an observable synchronous read and at least one actual RAMB primitive.
2. Inspect the post-`memory_dff` memory ports before running the other widths.
3. Map P32, P64 and P128 serially.
4. Verify all packed words against the source image and all legal transactions against the reference.
5. Count RAMB18, RAMB36, replicas, banking and LUT glue separately.
6. Reject silent LUT fallback.
7. Run placement and routing only after synthesis and functional checks pass.

The existing four BRAM failures must stay in the archive as failed attempts.

---

## 2.2 P0 — Repair the sweep's timing and result classification

### Exact script change

In `fpga/box_queue/run_storage_width.sh:118–126`, add `--timing-allow-fail` to the nextpnr invocation.

There is a second bug at line 121. The script provides a frequency in Hz to an option that expects MHz. It also truncates fractional clock periods.

The correct conversion from nanoseconds is:

\[
f_{\mathrm{MHz}} = \frac{1000}{T_{\mathrm{ns}}}.
\]

For example, at 10 ns the script currently supplies `100000000` instead of `100`.

The mistake is visible in the stored P1 routed JSON settings at line 57, which contain a default target of \(10^{14}\) Hz.

The explicitly constrained clock in `fpga/constraints/p_storage_ooc.xdc:8` overrides this default for the reported MAC clock. The archived reports do show the intended 100 MHz target. See [nextpnr's option definitions](https://github.com/YosysHQ/nextpnr/blob/main/common/kernel/command.cc#L343-L344) and [constraint handling](https://github.com/YosysHQ/nextpnr/blob/main/docs/constraints.md).

A suitable replacement is:

```bash
FREQ_MHZ=$("$PYTHON" -c '
import sys
period = float(sys.argv[1])
assert period > 0
print(1000.0 / period)
' "$CLK_NS")

MEMCAP_STAMP="$OUT/memory_cap" "${MEMCAP[@]}" \
  /usr/bin/time -v -o "$OUT/nextpnr.time" nextpnr-xilinx \
    --xdc "$XDC_OOC" \
    --freq "$FREQ_MHZ" \
    --timing-allow-fail \
    --chipdb "$CHIPDB" \
    --json "$OUT/netlist.json" \
    --write "$OUT/routed.json" \
    --fasm "$OUT/routed.fasm" \
    > "$OUT/nextpnr.log" 2>&1
```

Also change lines 38–39 to generate the clock constraint from the same validated period, or remove the configurable period and explicitly fix the experiment at 100 MHz.

### Receipt changes are essential

Changing the command alone can convert every timing miss into a misleading `measured` success.

Repair:

- `fpga/box_queue/run_storage_width.sh:47–59,127–149`
- `fpga/p_storage/write_receipt.py:70–93,107–126,141–178`
- `fpga/box_queue/route_log.py:10–15,28–45`
- `eval/receipts.py:99–115`

Use independently recorded fields such as:

```json
{
  "synth_completed": true,
  "pack_completed": true,
  "place_completed": true,
  "route_completed": true,
  "route_legal": true,
  "timing_constraint_mhz": 100,
  "timing_met": false,
  "routed_fmax_mhz": 87.67,
  "timing_evidence": "nextpnr_post_route",
  "failure_class": "timing_miss",
  "board_verified": false
}
```

The parser should recognize the actual router2 format:

```text
iter=9 wires=62845 overused=0 overuse=0 archfail=0
```

Require final route-stage evidence, legal resource and wire counters, a final clock report, and current-attempt artifacts where produced. A normal termination string alone cannot distinguish a placement-only command from a completed route.

Preserve the raw exit code. An old nonzero result should be recovered only when its failure is demonstrably timing-only.

### Existing sweep reconstructed from the allowed logs

Each numeric cell below is **packed `SLICE_LUTX` / nextpnr post-route MHz**. The style names are the implementation labels in the existing experiment.

| P | `lut` | `dist` | `bram` | `const` |
|---:|---:|---:|---:|---:|
| 1 | 275 / 177.81 | 198 / 250.50 | 34 / 213.54¹ | 311 / 171.26 |
| 8 | 2,754 / 87.67† | 750 / 123.40 | Mapping failure | 2,783 / 93.29† |
| 32 | 9,861 / 69.82† | 2,628 / 96.14† | Mapping failure | 9,900 / 75.03† |
| 64 | 13,705 / 63.98† | 4,667 / 78.41† | Mapping failure | 13,634 / 59.31† |
| 128 | 21,997 / 61.87† | 9,671 / 70.09† | Mapping failure | 21,999 / 65.42† |

¹ Plus one RAMB18E1.  
† Completed route with a 100 MHz timing miss.

References: `docs/status.md:64–89`, `results/p_storage_P*_*.json` and the corresponding `runs/fpga/p_storage_P*_*/nextpnr.log`.

A representative P8 LUT log shows the distinction particularly clearly:

| Log location | Evidence |
|---|---|
| `runs/fpga/p_storage_P8_lut/nextpnr.log:75` | 2,754 packed cells |
| `:201` | 94.28 MHz pre-route |
| `:242` | Final reported zero overuse and architecture failures |
| `:1245` | Router2 completion time |
| `:1313,1405` | 87.67 MHz post-route, fails 100 MHz |

The five timing passes and eleven timing misses provide **sixteen useful implementation observations**. They do not provide sixteen verified equivalents of the intended architecture.

Further problems:

- The sweep spans multiple commits. `results/p_storage_P1_lut.json:13`, `P8_lut.json:13` and `P128_lut.json:13` record different revisions. Re-establish source equivalence before combining them as one controlled series.
- `fpga/parse_xilinx_stat.py:20–24` omits the RAM32M/RAM64M cell classes from its ordinary LUT inventory. The synthesis logs show 32 RAM64M at P1, 49 RAM64M at P8, 55 RAM32M at P32, 85 RAM64M at P64 and 86 RAM32M at P128.
- The P128 distributed critical path includes substantial arithmetic and carry logic, visible in `runs/fpga/p_storage_P128_dist/nextpnr.log:1450–1468`. The reported frequency is for the complete wrapper and MAC.

---

## 2.3 P0 — Make the pack factorial complete under the 9 GiB limit

### Actual status

| Corner | Latest documented outcome | Usable factorial observation? |
|---|---|---|
| `seq_vcc` | Memory cap, exit 152 | No |
| `seq_literal` | Memory cap, exit 152 | No |
| `combo_vcc` | Timeout, exit 124 | No |
| `combo_literal` | Timeout, exit 124 | No |
| `rom_vcc` | 59,848 packed cells | Control only |
| `rom_literal` | 59,848 packed cells | Control only |
| `weightless_seq` | 43,910 packed cells | Control only |
| `weightless_combo` | Latest timeout, stale earlier receipt | No |

References: `docs/status.md:47,53,91`, `results/pack_matrix_seq_vcc.json:10–28`, `results/pack_matrix_combo_vcc.json:10–28`, `results/pack_matrix_weightless_combo.json:10–16`.

The root cause is in synthesis, before placement or routing.

- `runs/box_queue/pack/seq_vcc/yosys.log:99810–99928` shows repeated ABC9 mapping of the ROM macros.
- `runs/box_queue/pack/seq_literal/yosys.log:99784–99788` ends in the same expensive synthesis region.
- `runs/box_queue/pack/combo_vcc/yosys.log:88013–88023` reaches an extracted `chip_core` network of **432,632 AND gates, 177,947 inputs and 422,241 outputs** before ABC9.
- `runs/box_queue/pack/combo_literal/yosys.log:87693–87703` has the corresponding failure.

Increasing the timeout on the same recipe is a poor use of the box.

### Step 1. Move every corner to the same memory-lean synthesis recipe

Replace the unconditional full `synth_xilinx` invocation at `fpga/box_queue/run_pack_matrix.sh:100–108`.

Use the strategy already demonstrated for the separate Nexys top at `fpga/box_queue/run_nexys_video.sh:78–96`:

1. Run Xilinx synthesis only through the stage preceding `map_luts`.
2. Preserve the explicit technology primitives.
3. Map remaining generic combinational logic with ordinary `abc -lut 6`, without `-dff`.
4. Apply the Xilinx LUT technology maps.
5. Run `xilinx_dffopt`, `opt_lut_ins` and finalization.
6. Check cell legality, INIT integrity, expected divider structure and functional equivalence.

**Important correction:** the existing selection expression at `run_nexys_video.sh:88` ends a sequence of separate type selectors with `%n`. Yosys `%n` inverts the top stack element. It does not automatically invert the union of every previously supplied selector. The remaining stack elements are unioned at the end. See [Yosys selection semantics](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/more_scripting/selections.html).

Do not copy that line blindly. Build a named selection containing the complete union of protected primitives, then invert the named selection, or positively select only supported generic gate types. Verify the selection using an exported cell inventory.

The same broad strategy reportedly synthesized the lean Nexys design in 2:18 with 1,952,344 KiB peak RSS (`docs/status.md:93`). That is feasibility evidence for trying it. The combinational-divider corner may remain substantially harder.

### Step 2. Isolate the experimental factors

`fpga/box_queue/run_pack_matrix.sh:60–68` substitutes the complete historical `chip_core.sv` and `q16_sqrt.sv` files for the combinational level.

The cached source comparison shows additional changes, including layer parameterization. The intended factor is the divider implementation and its necessary control schedule.

Use one current RTL base with a controlled divider implementation switch. Record the allowed source diff, including changed control states. Verify equal numerical results over a common set of requests.

Check the actual I5 connection after synthesis. If both the literal and VCC forms canonicalize to the same netlist, report that as the result of the treatment. Do not interpret their identical output as evidence that I5 has no possible physical effect under other tools.

### Step 3. Use a bounded escalation sequence

| Order | Experiment | Stop condition |
|---|---|---|
| 1 | ROM VCC and literal controls, lean recipe | INIT and primitive census correct |
| 2 | Weightless sequential and combinational controls | Identify whether the divider alone exceeds the cap |
| 3 | Full sequential VCC and literal | Both synthesize and pack with exact matching source provenance |
| 4 | Full combinational VCC and literal | Both synthesize and pack, or explicitly censor |
| 5 | Repeat the quartet at pack seeds 2 and 3 | Reuse byte-identical per-corner synthesis netlists |

Use a 9 GiB limit, one heavyweight operation at a time, with separate proposed 60-minute synthesis and 20-minute packing ceilings as specified in `docs/specs/pack-factorial.md:303–320`.

Keep these as **pack-only** runs. Routing is unnecessary for the primary packing response.

If the combinational control still exceeds the budget:

- Try the fast ordinary ABC mapping recipe as a **new complete series**.
- Preserve and independently map hierarchy boundaries for the ROM, selector and divider-containing datapath.
- Synthesize immutable ROM submodules once per I5 treatment, then link verified mapped modules into each top.
- Apply the same hierarchy boundaries to all experimental cells.
- Use an isolated divider/selector benchmark to explain the failure if full-chip cells remain censored.

These are proposed recovery strategies. Completion under 9 GiB is unverified.

Do not raise the cap for only one factorial treatment. Do not replace a missing corner with an archived 0.62 result.

### Step 4. Repair the analysis before collecting more data

`fpga/box_queue/analyze_pack_factorial.py:41–78,100–112` currently has four statistical and evidence errors.

- Presence is determined by filename.
- Exit status and measurement validity are ignored.
- Expressions such as `seq_l or seq_v` discard legitimate zeros and can double values when cells are missing.
- The I5 effect uses only the sequential pair. The specified effect is averaged over both divider levels.

The signs of the divider and interaction also conflict with the specification.

For a response \(Y\), define \(SV,SL,CV,CL\) as sequential-VCC, sequential-literal, combinational-VCC, combinational-literal.

Use the prescribed contrasts from `docs/specs/pack-factorial.md:256–267`:

\[
\Delta_{\mathrm{divider}}
=\frac{(CV-SV)+(CL-SL)}{2}
\]

\[
\Delta_{\mathrm{I5}}
=\frac{(SV-SL)+(CV-CL)}{2}
\]

\[
\Delta_{\mathrm{interaction}}
=(CV-CL)-(SV-SL)
\]

Compute each only when every required cell is valid for that response, seed and series.

The current `results/pack_factorial_analysis.json:3–19` says `evidence: measured`, lists all four full-chip corners as present, and has an empty response-cell dictionary. Its correct top-level status is **incomplete, zero valid full-chip cells**.

### Step 5. Repair attribution and physical occupancy

`results/pack_matrix_rom_vcc.json:35–59,475–483` reports:

- 59,848 packed LUT cells.
- 20,480 LUT6_2 splits.
- Zero synthesized LUT cells in the attribution total.
- All 59,848 packed LUT cells classified as `other`.

The instrumentation cannot currently explain the mechanism.

Relevant defects:

- `fpga/box_queue/attribute.py:99–119` assigns all `wmacro_*` internals to ROM, including selector logic, and assigns all core BRAM to KV.
- `attribute.py:144–151` can descend into primitive module definitions as if they were ordinary hierarchy, losing primitive leaves.
- `fpga/box_queue/bel.py:42–72` only recognizes cells named `LUT6_2`, overlooking split packed cells.
- `parse_bel.py:18–34` can count binding-like attributes without proving completed placement.

Build a reconciled census of source leaves, split packed cells, duplicated carry-input LUTs, selectors, divider logic and physically occupied LUT positions. Mark unresolved attribution explicitly. A pack-only run has no complete physical occupancy measurement.

Finally, `docs/specs/pack-factorial.md:245` still specifies FBG676 while lines 303–306 specify SBG484. Resolve that conflict before naming the new series.

---

# 3. Honesty audit

## Evidence vocabulary

Use these labels consistently throughout the repository and paper.

| Label | Meaning |
|---|---|
| **Measured — software** | Actual training, evaluation or file-inventory observations |
| **Measured — EDA** | Actual synthesis counts, packed counts, implementation reports, elapsed time and memory |
| **Simulated** | RTL, behavioral model, gate-level or numerical execution |
| **Nextpnr-timed** | Post-route static timing reported by nextpnr |
| **Pre-route estimate** | Timing after placement or before completed routing |
| **Projected** | Analytical extrapolation, tool power estimate, hypothetical throughput or derived energy |
| **Board-measured** | A physical observation from an identified programmed board and capture |
| **Failed/censored** | A failed or interrupted experiment with no valid observation for the requested outcome |

A software measurement, synthesis count and laboratory measurement must never share an unqualified `measured` label in a comparison table.

## 3.1 Model, numerical fidelity and simulation

| File and line | Claim | Correct label and required correction |
|---|---|---|
| `README.md:5,27`, `paper/main.tex:31–32`, `../pitch/lab-pitch.tex:64` | Four layers, width 128, four heads, MLP 256, 655,360 ternary projection weights, vocabulary 32 | **Measured inventory / architecture.** Correct. Limit the count to projection weights. |
| `README.md:25`, `results/model_accuracy.json:7–10,77–80` | 2,500 steps, seed 42, ternary CE 1.045, FP CE 1.026, perplexity about 2.84 and 2.79 | **Measured — software.** Sampled validation from the original training run. |
| `paper/sections/model_quality_table.tex:10–13`, `../pitch/lab-pitch.tex:64` | Training 1.537 BPC, validation 1.507, FP 1.481, difference 0.018 nats | **Measured — software.** Training value is the last minibatch. FP and ternary evaluations used independently sampled windows. Avoid implying a paired accuracy difference. |
| `paper/sections/model_quality.tex:5–14`, `results/model_accuracy.json:85–106` | Six million training characters, 126,007 validation characters; 430,398 primary and 339,896 sparse nonzeros | **Measured — software/inventory.** The primary zero fraction is 34.33%. Distinguish the alternate checkpoint. |
| `README.md:26` | Float training forward versus integer, \(5.7\times10^{-6}\), 100% on 96 tokens | **Incorrect for the recorded primary training experiment.** `results/model_accuracy.json:103–107` reports 8.08593 and 81.25%. Identify the checkpoint and path behind the older number or remove it. |
| `paper/sections/model_quality_table.tex:14`, `results/export_diagnostic.json:137–141` | Original 96-token live-QAT argmax agreement 81.25% | **Measured — historical software comparison.** Keep distinct from the current frozen-export evaluation. |
| `results/export_diagnostic.json:9–18,123–135` | 71.875% live QAT, 100% frozen export, maximum frozen error \(4.74\times10^{-6}\) | **Measured — software**, but 71.875% is re-quantized export under current code. The frozen 96-token comparison is valid numerical evidence. Stage attribution requires repair. |
| `results/model_accuracy.json:20–74` | Four paired windows of 64, 64, 96 and 96 tokens | **Measured — software numerical comparisons.** Frozen export agrees with integer at 320/320 positions. Q16 agrees at 319/320. BPC covers 316 next-character predictions. Held-out status unverified and likely invalid. |
| `paper/sections/model_quality.tex:20–29`, `model_quality_table.tex:14–16` | Separate 64-token Q16 comparison, 100%, previous encoded-unit caveat | **Historical software observation.** Replace with the current four-window results, retain the one Q16 disagreement, and state logit units. |
| `README.md:28–29`, `results/sim_bitexact.json:2–19,244–265`, `../pitch/lab-pitch.tex:68` | 28/28 projections, unsigned and signed checks, 1,408/1,664/2,560 cycles | **Simulated.** One random vector per sign mode per projection. README currently calls these measured. |
| `README.md:46–58`, `sim/run_sim.py:225–249`, `paper/main.tex:425–428` | Toy text, 120 characters, corpus-prefix match | **Stale and partly tautological.** Current recorded TinyStories generation has 64 new characters. For the current fallback, `goal = rtl_text` makes corpus agreement self-confirming. Retain integer-reference agreement. |
| `docs/status.md:135,155,171`, `results/logit_bitexact_ci.json:1–15,269–275` | Full-top exact logits, 16 generated tokens, 159/160 contexts and rearm | **Simulated.** The test sources contain significant coverage. The compact historical summary lacks per-case vectors and checkpoint binding. Its existence does not prove the latest bench ran on the latest synthesized image. |
| `paper/sections/model_quality.tex:35–46`, `paper/main.tex:451–455` | Only one UART frame per reset, long contexts unverified | **Outdated description of current test sources.** Document the newer same-session tests accurately and preserve outstanding coverage gaps. |
| `paper/main.tex:27–33,59–63` | Board-checked exact integer logits | **Unsupported. Remove now.** The board target emits signed Q16.16 words. Exact comparison should be against the Q16 twin, with integer-reference argmax comparisons reported separately. |

## 3.2 ASIC and scaling claims

| File and line | Claim | Correct label and required correction |
|---|---|---|
| `README.md:27,30–35`, `docs/history.md:45` | 320 macros, 64×32, no padding | **Measured — compiler inventory.** |
| `README.md:30–31`, `paper/main.tex:280–286` | Tiny SKY130 20.47 mm², 1,039 cycles/token, 192,123–192,864 tok/s at 200 MHz; 18.77 mm² alternative | **Projected.** The 18.77 mm² result is an optimistic density bound for a rejected encoding. |
| `README.md:32–35`, `paper/main.tex:169–176` | 69,468,160 weights in BitNet 2B block 0, 33,920 macros | **Measured emission only.** Full block arithmetic is unverified. Worst-case \(6912\times127=877824\) requires at least 21 signed bits. |
| `README.md:34–35`, `docs/history.md:142` | 2.084B fabric weights, 13,981.40 mm², 1,091 cycles/token, 183,318 tok/s, 8,560.18 mm² density bound | **Projected.** These are compiler estimates for a different model and machine. No physical 2B execution result exists. |
| `README.md:36–40`, `paper/main.tex:258–274`, `docs/asic-flow.md:34` | Tile, slice and projection dies of 0.036, 0.25 and 1.69 mm² | **Measured — EDA layout geometry.** These are separate designs. Only the tile contains the weight macro. |
| Same sources | Setup slack +29.18, −3.988, +4.38 ns; 48.0, 34.5, 28.07 MHz | **EDA timing report and derived slack-implied frequency.** No clock sweep. Slice fails its 25 ns target. |
| Same sources | Power 1.44, 19.3 and 87.7 mW | **Projected — post-route power analysis.** No silicon measurement or validated inference activity profile. |
| `docs/status.md:147–149`, `docs/history.md:46–51`, `results/physical_proj_proj3r.json:155–166,237–247` | Clean/final signoff | **Qualified EDA outcome.** Tile has two deferred PSM violations. Projection has 7,123 worst-case max-slew violations and 2,833 max-fanout violations. DRC/LVS/antenna cleanliness is narrower than unrestricted signoff cleanliness. |
| `docs/history.md:47–51`, `README.md:38–40` | `proj1` 1.44 mm², −9.46 ns; `proj2` OOM; `proj3` and `proj3r` 1.69 mm² | **Measured — EDA**, with `proj2` a failed attempt. Separate successful and failed design revisions. |
| `docs/status.md:150`, `docs/history.md:135`, `paper/main.tex:277–285` | 1.7105 mm², 383,137 weights/mm² | **Projected geometric abutment.** Zero-channel, zero-halo macro-template sum. No routed array integration. |
| `results/efficiency.json:25–52`, `docs/history.md:140`, `docs/efficiency.md:9–11` | 3,328 cycles, 11.67 µJ, 92,160 cycles, 271.3/s, 323.1 µJ | **Simulated cycles × projected power/clock.** These are a gate projection and a sequential set of projections, respectively. They exclude the full transformer and off-die ROM energy. |
| `../reviews/fullpaper_plan.md:58–60` | `efficiency.json` still labels OpenROAD power measured | **Historical review finding, now partly corrected.** The current JSON uses `projected_post_route`. Its descriptive `how` fields still say “measured cycle sum” at lines 44 and 131. |
| `docs/status.md:152`, `results/scaling.json:75–122` | ECP5 wall-time slope 1.68 | **Derived descriptive fit.** Three heterogeneous blocks are insufficient to infer a general scaling law. |

## 3.3 FPGA, packing and timing claims

| File and line | Claim | Correct label and required correction |
|---|---|---|
| `README.md:41–43`, `docs/history.md:55–59`, `paper/main.tex:293–328`, `../pitch/lab-pitch.tex:66` | ECP5 tile/slice/projection 103.68/79.60/54.50 MHz at 150/150/100 MHz | **Nextpnr-timed, post-route.** All three missed the stated high targets. Bitstream generation is measured EDA evidence. The projection used rolled weight chunks, `docs/lessons-learned.md:48`. |
| `README.md:133`, `docs/status.md:165`, `paper/main.tex:303–306` | Local slice 48.49→89.69 MHz and tile 72.45→95.10 MHz | **Nextpnr-timed**, different local version and architecture. Keep separate from the original bitstream series. The approximately 7.5 h pipelined projection attempt remains censored. |
| `docs/efficiency.md:12`, `results/efficiency.json:63–70` | `measured_fmax` 54.5 MHz, 16,376 gate matmuls/s | **Nextpnr-timed** frequency and **projected** throughput using an assumed cycle count. |
| `README.md:44`, `docs/status.md:167` | 124,966 LUT sites, 53,720 FF, 170.5 RAMB36 equivalents, 70 DSP, 92.8% | **Measured — Yosys 0.33 synthesis inventory.** No pack, placement or route conclusion from this number. |
| `docs/history.md:96–99`, `paper/main.tex:334–353`, `results/pack_study.json:11–23` | 130,044→68,235 synthesis LUTs and 281,221→100,787 packed `SLICE_LUTX` | **Measured — historical EDA counts.** Combined divider and I5 change. No isolated causal effect. |
| Same sources | Carry-input duplication 16,895→9, 20,480 LUT6_2 splits in each | **Measured — packer statistics.** Valuable mechanism evidence, still confounded. Splitting does not establish physical co-location. |
| `docs/status.md:140,153`, `../pitch/lab-pitch.tex:67,76,80` | 100,787/134,600 = 74.9% of physical LUT sites | **Measured packed-cell count divided by nominal physical capacity.** Unique occupied LUT positions are unverified. The pitch should say packed-cell ratio. |
| `docs/history.md:154–155`, `results/pack_study.json:26–73` | Four-cell VCC and literal controls each become ten packed cells | **Measured — tiny control, Yosys 0.33.** No full-chip divider or I5 conclusion. |
| `docs/history.md:114–115`, `docs/status.md:9–11,140`, `results/fpga_full_static_10h.json:10–32` | 29.28 and 29.22 MHz, 90 MHz target | **Pre-route estimates.** The static 10 h runs were censored. A later FBG676 route was lost on reset. No full-model routed frequency. |
| `docs/status.md:9–11,140,170,174`, `../pitch/lab-pitch.tex:67,94` | FBG676 still routing or ready to resume | **Stale.** That experiment is archived, pre-TinyStories, and unsuitable as the current board candidate. |
| `docs/status.md:64–89`, `results/p_storage_P*_*.json` | P1–128 OOC timing and utilization | **Measured packed counts and nextpnr-timed frequencies**, with eleven misclassified timing misses and four actual mapping failures. See Section 2.2. |
| `paper/main.tex:190–197,221` | Widths 1,8,16,32,64 and controlled explicit-INIT comparisons | **Incorrect experiment description.** Box anchors are 1,8,32,64,128. No P16 box result in the supplied receipts. Explicit-primitive comparison remains unverified. |
| `docs/status.md:91`, `results/pack_factorial_analysis.json:1–25` | Factorial measured, all four corners present | **Failed/incomplete.** Three successful controls, zero full-chip cells. Four receipt files do not constitute four observations. |
| `docs/status.md:91` | ROM controls 59,848 each, weightless sequential 43,910 | **Measured — nextpnr pack-only.** Subtracting these from a different full-chip pack would confound optimization and hierarchy effects. |
| `docs/status.md:93`, `docs/history.md:253` | Lean Nexys 93,131 packed LUT cells, 54,647 FF, 164 RAMB36, 13 RAMB18, 59 DSP, 1,425 CARRY4 | **Documented measured EDA placement-stage inventory.** 170.5 RAMB36 equivalents total, about 46.7% of device capacity. Independent live-directory verification excluded from this review. |
| Same sources | 29.25 MHz core and 1,070.66 MHz board clock | **Pre-route estimates.** Core checked against 12 MHz. Board oscillator target is 100 MHz. Neither number is a physical operating frequency. |
| `docs/status.md:95` | First Nexys route exit 125, duplicate pin properties, route restarted | **Failed first attempt.** Restarted route pending. The route script now correctly avoids reapplying the placement XDC. |
| `docs/status.md:172`, `results/nexys_bringup_openxc7.json:2–14,29–40` | 345 LUT cells, 887.31/306.65 MHz, bitstream built | **Separate bring-up design.** Bitstream generation is measured EDA. Frequencies are nextpnr-timed at 100/12 MHz targets. The ROM signature is zero. No model execution or board verification follows. |
| `results/efficiency.json:78–115`, `paper/main.tex:433–443` | 792,993 cycles at context one, 36.8 tok/s | **Simulated** prefill cycles and **projected** rate from an old pre-route frequency. The stored prompt byte `0x54` is outside the current 32-ID vocabulary and is truncated by the core. Re-run with checkpoint-bound valid IDs. |
| `../reviews/fullpaper_plan.md:44–50`, `paper/main.tex:435–438` | 655,360 projection cycles, approximately 38.1 tok/s at 25 MHz | **Architecture-derived cycle lower bound and projected throughput upper bound.** Excludes all other operations, memory stalls and UART. |

### Two particularly misleading extrapolations

**The 74.9% pack ratio does not prove that every implementation is too large for a 100T.** A 100T provides 63,400 physical LUTs. The historical netlist is clearly a poor candidate, but a packed-cell count including split halves cannot alone establish the minimum number of physical positions for every equivalent implementation.

**The 164 RAMB36 plus 13 RAMB18 are not all KV cache.** The core also declares embedding, normalization, trigonometric and other memories at `fpga/rtl/chip_core.sv:93–120`. The statement in `../reviews/fullpaper_plan.md:40` assigning the entire total to KV requires a memory-by-memory mapping census.

## 3.4 Pitch corrections

`../pitch/lab-pitch.tex` should be revised before circulation.

- **Line 58:** Remove “first measured open demonstration” and the unsupported completeness claim about prior open designs. The repository is private, so describe its actual availability.
- **Lines 64–68:** Retain the software, layout and simulation labels. Add the ASIC residual violations and ECP5 rolled-weight limitation where relevant.
- **Lines 67, 76, 80:** Distinguish the historical FBG676 packed-cell ratio from the current SBG484 placement inventory. Avoid equating packed cells with occupied physical sites.
- **Line 69:** The draft is not yet consistently evidence-labelled. Its abstract contains a nonexistent board result.
- **Lines 85–89:** A USB power meter cannot measure complete Nexys Video input power through the JTAG/UART link. The board uses its separate DC power input. Use an inline DC-input monitor or appropriate instrumented supply. See the [Digilent Nexys Video reference manual, power supplies](https://digilent.com/reference/_media/nexys-video%3Anexys_video_rm.pdf#page=5).
- **Line 94:** The Nexys implementation changes clock generation, reset, UART timing, top module, constraints, package and synthesis strategy. It is more than a pinout substitution.
- **Line 103:** Preserve the explicit statement that full-model throughput, energy and physical execution remain pending.

---

# 4. Full-paper plan critique

## 4.1 Strongest framing

Suggested working title:

**When Should Immutable Ternary Weights Live in FPGA LUTs? A Controlled Study of Storage, Selection and Routing**

The distinguishing contribution should be an experimentally validated design rule connecting:

- Weight layout and immutability.
- Useful read bandwidth.
- Selector topology.
- Physical LUT packing.
- Scarcity of SLICEM and BRAM resources.
- Timing closure and end-to-end implementation cost.

The TinyStories transformer supplies realistic weights and a complete execution environment. The ASIC work supplies useful historical context for the difference between mask-programmed storage and configurable fabric. The two should occupy substantially different amounts of paper space.

The plan in `../reviews/fullpaper_plan.md:26–38,46–50,83–96` overcommits to finding a crossover. Avoid making the novelty depend on which curve happens to win.

### A stronger falsifiable claim

For a fixed device, workload and throughput requirement, explicit INIT storage becomes advantageous only when physical locality or pressure on memory-capable resources offsets its selection and packing overhead.

Three outcomes would be informative:

1. Explicit INIT wins in a reproducible region of the design space.
2. Distributed memory or BRAM dominates throughout the tested domain, with a validated explanation.
3. A hybrid or layer-local implementation outperforms all uniform storage assignments.

The current data cannot distinguish these outcomes.

## 4.2 Define a normalized device-fraction metric precisely

Counting LUTs alone rewards BRAM for consuming an omitted resource. Counting all distributed-memory LUTs as interchangeable general LUTs hides SLICEM scarcity.

For the XC7A200T, use the documented device resources of 134,600 LUT positions, 269,200 FFs, 33,650 slices, 11,550 memory-capable slices, 365 RAMB36 equivalents and 740 DSPs. See [AMD UG474](https://docs.amd.com/r/en-US/ug474_7Series_CLB/7-Series-FPGA-CLB-Resources) and [AMD DS180](https://docs.amd.com/api/khub/documents/2LByHkO~nSZXcei2D55fTg/content#page=3).

For a placed design \(d\), define:

\[
\begin{aligned}
L(d)&=\text{distinct occupied physical LUT positions},\\
M(d)&=\text{distinct physical positions requiring SLICEM functionality},\\
F(d)&=\text{occupied flip-flop positions},\\
B(d)&=N_{\mathrm{RAMB36}}+\tfrac12N_{\mathrm{RAMB18}},\\
D(d)&=\text{occupied DSP48E1 blocks},\\
C(d)&=\text{occupied CARRY4 sites}.
\end{aligned}
\]

A physical LUT position is identified by `(SLICE_XxYy, A/B/C/D)`. A colocated 5LUT and 6LUT count once. Distributed RAM and SRL positions contribute to both \(L\) and the constrained subset \(M\).

Report the full utilization vector:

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

Define the **normalized device fraction** as the bottleneck coordinate:

\[
\boxed{\operatorname{NDF}(d)=\max_i u_i(d)}
\]

Also report distinct slices and memory-capable slices required by actual RAM/SRL configurations. If memory modes impose whole-slice restrictions, include that additional constraint in the maximum.

### Why the metric changes the interpretation

I independently counted the physical BEL assignments in the four small, completed P1 routed JSON files.

The files demonstrate actual 5LUT/6LUT co-location. For example, `runs/fpga/p_storage_P1_lut/routed.json:634,2245` references two halves of the same physical LUT position. The distributed RAM flags are visible in `runs/fpga/p_storage_P1_dist/routed.json:78–105`.

| Existing P1 style | Packed LUT cells | Unique physical LUT positions | RAM-required positions | BRAM36 equiv. | NDF |
|---|---:|---:|---:|---:|---:|
| `lut` | 275 | 223 | 0 | 0 | 0.1657% |
| `dist` | 198 | 186 | 128 | 0 | **0.2771%** |
| `bram` | 34 | 25 | 0 | 0.5 | **0.1370%** |
| `const` | 311 | 269 | 0 | 0 | 0.1999% |

These are **derived from archived placed/routed resource bindings** using the proposed metric. No new EDA run was performed.

For P1 distributed memory:

\[
186/134600=0.1382\%,\qquad
128/46200=0.2771\%.
\]

The second coordinate controls the maximum.

The distributed configuration uses fewer general LUT positions and achieves higher nextpnr frequency than the existing LUT-labelled configuration, while consuming a larger fraction of the scarce memory-capable positions. This already shows that “distributed RAM wins at every P” depends on the objective being optimized.

The comparison remains subject to the architectural and correctness defects in Section 1.

### Throughput normalization

For a correct implementation with initiation interval \(II\), define useful sustained weight bandwidth as:

\[
R_w=\frac{P_{\text{useful}}f_{\text{op}}}{II}.
\]

For designs with stalls, derive \(P_{\text{useful}}/II\) from accepted useful operations over observed cycles. Do not count padding, idle cycles or replicated reads as additional useful throughput.

At a declared throughput requirement \(R_0\), compare:

\[
\operatorname{NDF}^{*}(s,R_0)=
\min_{d\in s}
\left\{
\operatorname{NDF}(d):
d\text{ verified},\;
d\text{ legally routed},\;
R_w(d)\ge R_0
\right\}.
\]

For the primary comparison, use a common timing-met clock and verify useful work per cycle. Report post-route timing estimates separately.

For integration, let \(b_i\) be the fixed non-weight resource requirement and \(c_i\) the capacity of each resource. Then:

\[
\operatorname{NDF}_{\text{residual}}(s)
=\max_i\frac{\Delta r_i(s)}{c_i-b_i}.
\]

Measure \(\Delta r_i\) with controlled matched builds. A weightless implementation can allow aggressive constant folding, so validate the preserved computation before using its subtraction.

**Limitations:** The maximum resource fraction is a capacity-pressure indicator. It does not model fragmentation, routing congestion, clocking restrictions or placement feasibility. Publish the full vector, timing and Pareto front alongside it.

## 4.3 The analytical model needs a structural rewrite

**P1 — References:** `eval/storage_model.py:95–114,117–166,170–209`, `docs/storage-cost-model.md:32–64`, `docs/specs/crossover-hypothesis.md:7–26`.

### Defect 1. Storage capacity is used in place of simultaneous-read capacity

The model takes the minimum of a raw \(N/32\) leaf count and a geometry-derived count.

For \(N=2048\), \(P=128\), there are 16 words of 256 bits. A paired LUT6_2 gives at most two output bits for one address. A conventional fully parallel 128-trit read requires at least 128 paired output leaves, even though the raw storage bit count fits into 64 LUT INITs.

For an aligned word organization, use:

\[
D=\lceil N/P\rceil,\quad W=2P,
\]

\[
L_{\mathrm{paired}}=
\left\lceil\frac W2\right\rceil
\left\lceil\frac D{32}\right\rceil,
\qquad
L_{\mathrm{single}}=
W\left\lceil\frac D{64}\right\rceil.
\]

Choose the cheaper valid realization, with mode and selector costs accounted for explicitly.

### Defect 2. Wiring is charged as arbitrary LUT logic

At P64, `docs/storage-cost-model.md:42` charges 768 read LUTs on top of 64 leaves, giving 840 total projected LUT sites.

An aligned 32-word × 128-bit ROM can produce all 128 output bits directly from 64 dual-output leaves. It does not inherently require 768 logic LUTs for wiring.

Model routing pressure independently with fanout, wire length, congestion, placement distance and register requirements. Charge real multiplexers only where the RTL requires selection.

### Defect 3. BRAM geometry omits practical alternatives

`eval/storage_model.py:117–148` uses a restricted width/depth organization and, in places, a fixed control-cost formula.

Enumerate legal RAMB18 and RAMB36 configurations, both SDP and TDP, width/depth decomposition, parity utilization, duplicated ports and final-word waste.

For the entire 655,360-trit image, the raw 2-bit capacity lower bound is:

\[
\left\lceil\frac{1,310,720}{36,864}\right\rceil=36
\]

RAMB36 equivalents. That lower bound is a projection. Actual banking, address layout, ports and BRAM18 combinations determine mapped usage.

### Defect 4. Uncalibrated factors have no predictive evidence

The distributed and constant factors of 1.15 and 1.05 in `eval/storage_model.py:192–209`, fixed control overhead and quadratic width terms need either a structural derivation or calibration.

Use actual primitive geometry plus separate empirically fitted residual terms. Develop on one subset of depths, widths, layouts or weight images. Reserve others for validation.

Report:

- Median and worst relative error.
- Predicted versus observed resource bottleneck.
- Correct winner at a declared throughput target.
- Confidence or prediction intervals.
- Cases classified as infeasible, censored or unsupported.

The current crossover hypothesis also invokes a BRAM bandwidth ceiling to justify an increase in LUT-INIT cost. That causal direction is unclear. Rewrite the hypothesis around actual port demand, replication and residual resource pressure.

---

## 4.4 Minimum experimental program for a full paper

| Priority | Experiment | Required evidence |
|---|---|---|
| **P0** | Correct aligned storage comparison | Explicit INIT, inferred ordinary ROM logic, distributed RAM and BRAM, identical latency and initiation interval, verified primitive inventories |
| **P0** | Streaming correctness | Independent scoreboard, consecutive distinct requests, generated RTL, signed extrema, boundary conditions, randomized stalls |
| **P0** | Real projection implementation | Complete matrix-vector operations for all three projection shapes with useful layout and accumulation |
| **P0** | Integrated low-bandwidth anchor | Full-model matched P1 variants on the same top, clock, checkpoint and toolchain |
| **P0** | Physical implementation evidence | Completed Nexys route, constrained core clock, digest chain and board verification, or a clearly delimited CAD-only paper |
| **P1** | Width/depth scaling | P=1,2,4,8,16,32,64,128 and larger where justified. Multiple depths, including shallow/wide and deep/narrow regimes |
| **P1** | Locality and banking | Global selector, projection-local and layer-local selectors, registered boundaries, input- versus output-parallel layouts |
| **P1** | Resource-pressure sweep | BRAM reservations reflecting real KV and activation storage, SLICEM pressure, additional compute occupancy |
| **P1** | Complete pack factorial | Four valid cells, four controls, same synthesis series, reconciled packing census |
| **P1** | Weight sensitivity | Primary, sparse and multiple distinct projection macros. Include controlled synthetic sparsity as a separate experiment |
| **P1** | Place-and-route variability | At least three matched seeds for decisive configurations, raw observations and spread |
| **P1** | Tool sensitivity | Identical OOC anchors in Vivado and openXC7, with verified storage realization |
| **P2** | Hybrid deployment | Assign different projection groups to INIT, distributed RAM and BRAM under fixed capacity or throughput targets |
| **P2** | Physical energy | DC-input idle and active measurements with verified inference and instrumentation details |

### Recommended experimental sequence

Avoid launching hundreds of full-model jobs before establishing the mechanism.

**Phase A — cheap structural screening.** Synthesize a compact aligned grid over P, depth and storage. Audit memory realization. Select representative and boundary cases for routing.

**Phase B — controlled route sweep.** Route all primary macro anchors and selected depth/locality configurations. Vary seeds around the apparent transition or strongest dominance region.

**Phase C — architecture validation.** Implement a real P>1 projection engine and compare predicted versus achieved bandwidth, resource usage and cycles.

**Phase D — full design.** Integrate a matched P1 comparison plus at least one useful P>1 configuration chosen from the earlier evidence. Use full-model resource pressure to validate the proposed selection rule.

**Phase E — hardware.** Validate a checkpoint-bound image on the intended board. Measure core and host performance independently.

The factorial is valuable if packing is a central explanatory claim. If it cannot be completed, narrow its role to observed tool behavior and remove causal attribution from the primary contribution.

## 4.5 Required metrics

### Per storage configuration

- Actual inferred primitive classes, counts, modes and replication factors.
- Logical trits stored and effective storage bits per physical LUT position.
- Packed logical cells and occupied physical LUT positions.
- LUT logic, distributed RAM, SRL, FF, CARRY4, DSP, MUXF7/8 and BRAM utilization.
- Selector depth, maximum fanout and critical path classification.
- Useful trits per accepted transaction.
- Read latency, initiation interval and sustained useful trits/cycle.
- Timing target, reported post-route frequency, timing pass/fail and slack.
- Routed wire or congestion metrics where available.
- Normalized device fraction and the full resource vector.
- Synthesis, pack, place and route wall time and peak memory, separately.
- Tool, chipdb, constraint and generated-source hashes.
- Failure reason and the denominator of attempted configurations.

### Per end-to-end implementation

- Prompt length and generated-character count.
- Time to first generated token, prefill latency, steady-state decode latency and throughput.
- Context dependence, including near the 160-position limit.
- Core active cycles, idle cycles and output-stall cycles.
- UART-inclusive host latency.
- Exact Q16 logit errors, maximum absolute deviation, top-1 agreement and token sequence agreement.
- Cold programming and repeated-frame results.
- Actual clock configuration and observed frequency.
- DC-input gross and idle-subtracted energy per verified generated character, if instrumentation is available.

### UART is a significant measurement confound

The current interface emits 32 × 32-bit logits per processed position. With 8N1 UART at 115,200 baud, the serialized output alone takes at least:

\[
\frac{32\times4\times10}{115200}
=11.11\ \text{ms per logit vector}.
\]

That gives an output-only ceiling of 90 vectors/s before framing delays or compute stalls.

Compare this with approximately 31.72 ms for 792,993 simulated cycles at an assumed 25 MHz.

A P>1 implementation will increasingly expose the UART bottleneck. Provide a verification mode that emits full logits and a benchmark mode that emits token IDs, checksums or selected logits with on-core counters. Demonstrate that both modes execute the same numerical computation.

---

## 4.6 Prior work and novelty audit

The draft already identifies several relevant works. Its taxonomy and bibliography require substantial correction.

### Essential comparisons

| Work | Relevance and required distinction |
|---|---|
| [Ma et al., *The Era of 1-bit LLMs: All Large Language Models Are in 1.58 Bits*](https://arxiv.org/abs/2402.17764) | Defines the BitNet b1.58 ternary-weight motivation. The current hardware uses an explicit two-bit trit encoding. 1.58 bits describes the ternary alphabet's information content, not this implementation's physical bit count. |
| [Umuroglu et al., FINN, FPGA 2017](https://arxiv.org/abs/1612.07119) | Foundational streaming FPGA inference architecture, folding, parallelism and on-chip weight storage. Compare memory bandwidth and processing-element organization. |
| [Wang et al., LUTNet](https://arxiv.org/abs/1904.00938) | Learns LUT-based inference operators. Distinguish learned Boolean computation from an addressed table returning fixed coefficients. |
| [Umuroglu et al., LogicNets](https://arxiv.org/abs/2004.03021) | Maps constrained neural functions to FPGA logic with extreme throughput. Relevant to function specialization and fan-in effects. |
| [Andronic and Constantinides, PolyLUT](https://arxiv.org/abs/2309.02334) | Learns polynomial functions implementable through LUT-based inference. Compare expression, input dimensionality and logic cost. |
| [Nazemi et al., NullaNet Tiny](https://arxiv.org/abs/2104.05421) | Fixed-function combinational inference. Especially important when claiming constant-folded or immutable-weight arithmetic advantages. |
| [*Table-Lookup MAC: Scalable Processing of Quantised Neural Networks in FPGA Soft Logic*](https://arxiv.org/abs/2403.11414) | One of the closest academic precedents. Embeds trained weight-dependent computation in FPGA tables and studies routing. Compare table contents, input indexing, sharing, compression, routing and storage-versus-compute separation in detail. |
| [*Trading BRAM for LUTs: Hybrid Bit-Level Weight Storage for FPGA-Based Spiking Neural Networks*](https://arxiv.org/abs/2611.32288) | Particularly relevant recent storage-tradeoff work. Different network family, but a close challenge to broad novelty claims about LUT/BRAM allocation. |
| [TeLLMe v2](https://arxiv.org/abs/2510.15926) | Ternary transformer prefill/decode with table-lookup matrix multiplication and memory buffering. Compare what the lookup table contains, memory traffic and the boundary around vocabulary processing. |
| [TerEffic v2](https://arxiv.org/abs/2502.16473v2) | On-chip and HBM-assisted ternary transformer architectures. Compare weight movement, parallelism and on-chip capacity. Pin the cited revision because the reported performance differs between versions. |
| [PENSA](https://arxiv.org/abs/2611.10648) | End-to-end BitNet implementation on an HBM-equipped Alveo FPGA. Useful comparison for actual board validation, context-dependent throughput and power methodology. |
| [LUT-LLM](https://arxiv.org/abs/2511.06174) | Memory-based LLM computation on FPGAs. Distinguish activation/partial-product lookup from fixed projection storage. |
| [TENET](https://arxiv.org/abs/2509.13765) | Sparsity-aware ternary lookup architecture. Relevant to exploiting zero patterns and model-dependent cost. |
| [Geens et al., *Hardware Generation and Exploration of Lookup Table-Based Accelerators for 1.58-bit LLM Inference*](https://arxiv.org/abs/2604.25183) | Important analytical-model and hardware-generation precedent. Its reported technology evaluation uses ASIC synthesis, including 16 nm designs, so classify the evidence accordingly. |
| [FixyNN](https://arxiv.org/abs/1902.11128) | Fixed-weight feature extraction and the cost/benefit of specialization. Helps articulate the immutability tradeoff. |
| [DCiROM](https://doi.org/10.1145/3658617.3697585) | Fully digital compute-in-ROM. Compare computational integration with a design that reads a trit and accumulates separately. |
| [BitROM](https://arxiv.org/abs/2509.08542) and [TOM](https://arxiv.org/abs/2602.20662) | Direct ternary LLM ROM precedents. Compare storage encoding, adaptation, processing location and evidence class. BitROM reports post-layout evaluation and TOM uses cycle-accurate simulation for system performance. |
| [Pai, Ankhdjet](https://arxiv.org/abs/2608.26206) | Direct upstream compiler and mask-ROM prior work. Attribute compiler, bitcell and macro design to that work. Identify the new FPGA mapping and controlled experiments separately. |
| [Taalas HC1](https://taalas.com/products/) | Commercial hardwired-model motivation. Its published Llama 3.1 8B demonstrator claims are vendor-reported. The implementation and measurement conditions are not sufficiently exposed for a controlled numerical comparison. |

### Open implementation precedents

These also weaken any “first complete fixed transformer on FPGA” claim.

- [gateGPT](https://github.com/fguzman82/gateGPT) describes a small character transformer on Virtex-5 with LUT-baked ROMs generated as combinational cases. It is a directly relevant implementation precedent.
- [ZyboGPT](https://github.com/mpai17/ZyboGPT) describes a ternary character model on a Zybo Z7-10 with weights held in BRAM. It is a useful competitor for the P1 integrated baseline.
- [Baked-Weights](https://github.com/Geometrically/baked-weights) describes a TinyTapeout submission. Classify it as an ASIC-oriented artifact unless a specific FPGA implementation is independently established.

These are repository-reported results. Distinguish them from independently reproduced experiments.

### Bibliography errors requiring correction

`paper/main.tex:98–114` incorrectly groups several works. `paper/refs.bib:193–240` has multiple titles that do not correspond to their linked papers.

| Bibliography location | Actual work |
|---|---|
| `paper/refs.bib:200–205` | [TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees](https://arxiv.org/abs/2501.01511) |
| `:207–212` | [Differentiable Weightless Neural Networks](https://arxiv.org/abs/2410.11112), not a Dynamic Weight Network for ternary inference |
| `:214–219` | [LUT-LLM: Efficient Large Language Model Inference with Memory-based Computations on FPGAs](https://arxiv.org/abs/2511.06174) |
| `:221–226` | [LEAF: LUT-aware Efficient Attention on FPGAs](https://arxiv.org/abs/2610.27078) |
| `:228–233` | [LL-ViT: Edge Deployable Vision Transformers with Look Up Table Neurons](https://arxiv.org/abs/2511.00812) |
| `:235–240` | [BitLogic: Training Framework for Gradient-Based FPGA-Native Neural Networks](https://arxiv.org/abs/2602.07400) |

NeuraLUT and TreeLUT should also be separated conceptually. [NeuraLUT](https://arxiv.org/abs/2403.00849) hides neural-network density in Boolean synthesizable functions. TreeLUT concerns gradient-boosted trees.

Incorrect reference titles are a serious manuscript credibility problem. Regenerate citations from authoritative metadata, then verify each prose assertion against the cited paper.

### Prior-work numerical claims

`paper/main.tex:138–153` contains a cross-system comparison table.

| Claim | Audit |
|---|---|
| TeLLMe v2, up to 25 decode and 143 prefill tokens/s | Supported as author-reported headline figures in [TeLLMe v2](https://arxiv.org/abs/2510.15926). Preserve workload and host-processing boundaries. |
| TerEffic, 16,300 and 727 tokens/s | Supported by [revision 2](https://arxiv.org/abs/2502.16473v2). The earlier version reports different figures. Cite the revision explicitly. |
| PENSA, 58.09 and 24.60 tokens/s at contexts 128 and 2,048 | Supported by [PENSA](https://arxiv.org/abs/2611.10648). These are two-stream aggregate figures. |
| TOM, 3,306 tokens/s | Author-reported cycle-accurate simulation. See the [evaluation methodology](https://arxiv.org/pdf/2602.20662#page=8). |
| BitROM, 20.8 TOPS/W | Author-reported post-layout evaluation. See [BitROM's evaluation](https://arxiv.org/pdf/2509.08542#page=6). |

I would replace the numeric ranking table with an architectural taxonomy covering weight residence, lookup contents, mutability, on-chip versus external traffic, processing boundary and validation method. The workloads and token definitions vary too much to support a useful direct ranking.

---

## 4.7 Likely reviewer attacks

| Reviewer objection | Current exposure | Evidence needed |
|---|---|---|
| “Your explicit-LUT experiment never instantiated the primitive.” | Fatal | Structural synthesis checks and post-synthesis equivalence |
| “Distributed memory wins because you replicated the entire LUT reader P times.” | Fatal | Same aligned layout, banking and interface across styles |
| “Your MAC is computing the wrong product at II=1.” | Fatal | Correct activation pipeline and streaming scoreboard |
| “The benchmark is unrelated to the transformer's actual matrix schedule.” | Fatal | Complete projection and integrated P>1 execution |
| “The held-out test examples were used for training.” | Fatal | Dataset revision and disjoint story manifests |
| “You claim a board result without a board.” | Fatal | Remove claim or provide bitstream-bound captures |
| “A LUT count ignores BRAM and memory-capable LUT scarcity.” | Major | Full resource vector, physical occupancy and NDF |
| “Your crossover is an artifact of arbitrary analytical coefficients.” | Major | Structural model with held-out predictive validation |
| “The two packing runs changed multiple factors and tool versions.” | Major | Successful same-series factorial and controls |
| “One model, one macro and one seed establish little.” | Major | Multiple actual weight images, layouts, depths, seeds and independent tool checks |
| “The result is specific to a bug in openXC7.” | Major | Cross-tool mapping and selected Vivado implementation results |
| “Your claimed throughput excludes communication or the vocabulary head.” | Major | Explicit processing boundaries, counters and validated end-to-end timing |
| “Immutable LUT coefficients are already known.” | Major | Reproducible decision rule and mechanistic explanation beyond implementation novelty |
| “ASIC projection and FPGA prototype numbers are incomparable.” | Major | Separate evidence classes and sharply reduced ASIC material |

## 4.8 Threats to validity that belong in the paper

- **Internal validity:** latency mismatches, read replication, correlated inputs, optimization of constant controls, primitive substitution and tool canonicalization.
- **Construct validity:** packed logical cells versus physical positions, trits/cycle versus useful operations/cycle, prefill versus decode, and omission of auxiliary memories.
- **External validity:** one small character transformer, one FPGA family, one synthesis/packing stack and a limited set of sparsity patterns.
- **Statistical validity:** few seeds, correlated windows, selective omission of timing misses and censoring of expensive synthesis attempts.
- **Timing validity:** nextpnr frequency estimates, the divided clock constraint, speed-grade configuration and absence of device-specific board frequency sweeps.
- **Hardware validity:** functional simulation of behavioral ROMs, lack of complete implementation equivalence and limited coverage of long-running board operation.
- **Comparative validity:** different technology nodes, vocabulary sizes, batch sizes, context lengths, activation precision and power measurement boundaries.
- **Reproducibility:** multiple historical checkpoints, multiple Yosys versions, package selection, incomplete tool identification and a currently private artifact.

## 4.9 Proposed paper structure

For an eight-page body budget, subject to the eventual venue's official CFP:

| Section | Pages |
|---|---:|
| Motivation, question and specific contributions | 0.7 |
| Related work and architectural taxonomy | 0.8 |
| Storage mappings, trit encoding and matrix schedules | 1.2 |
| Cost model and normalized resource metric | 1.0 |
| Experimental methodology and equivalence | 0.8 |
| Width, layout, locality and storage results | 1.5 |
| Packing mechanism and tool sensitivity | 0.8 |
| Integrated transformer and board validation | 0.8 |
| Limitations and conclusions | 0.4 |

Move most SKY130, ECP5 and toolchain-recovery material into the artifact or supplementary material.

### Suggested submission gates

**Full architecture paper**

- Correct implementations and matched experiments.
- Explained resource/performance trends.
- Predictive model validated on held-out configurations.
- A real integrated parallel projection.
- Board evidence or comparably strong implementation evidence appropriate to the claimed contribution.

**CAD-oriented contingency**

- Reproducible mapping or packing mechanism.
- Multiple affected designs and tool versions.
- Controlled evidence isolating the mechanism.
- A demonstrated mapping transformation or accurate predictive model.
- Honest limits on full-system execution.

If the board does not materialize and the packing mechanism cannot be established, defer the full-paper submission. A collection of heterogeneous implementation attempts is unlikely to carry it.

---

# 5. Top 10 next actions

Costs below are **projected engineering effort**, excluding queue waiting. Heavy jobs belong on the box after the current route finishes, one at a time. None was launched during this review.

| Rank | Priority | Action and acceptance criterion | Owner | Rough cost |
|---:|---|---|---|---|
| **1** | P0 | **Correct public-facing claims and board programming.** Remove nonexistent board and factorial contributions, correct README evidence labels and pitch, replace persistent flash programming with explicit SRAM programming. | Cloud agent, Codex review | 3–5 h |
| **2** | P0 | **Freeze the experimental contract.** Specify aligned versus unaligned layouts, useful P-wide matrix schedules, II, latency, legal addresses, primitive expectations, NDF and success classification. | Codex architect | 3–5 h |
| **3** | P0 | **Fix the P-wide execution path.** Register activations, pipeline validity, use independent stimuli and streaming scoreboards. Verify generated implementations and complete projection reductions. | Cloud agent | 8–14 h |
| **4** | P0 | **Repair provenance and validation.** Regenerate per-checkpoint golden digests, introduce mandatory artifact bindings, negative INIT tests, disjoint TinyStories evaluation and corrected export diagnostics. | Cloud agent, Codex review | 8–14 h |
| **5** | P0 | **Harden the runner and receipts.** One shared lock, attempt-specific output directories, enforced memory and timeout limits, stage-specific times, final timing parser and corrected failure classifications. Recover the eleven archived timing misses as a historical series. | Cloud agent | 6–10 h |
| **6** | P0 | **Build genuine matched storage arms.** Explicit LUT6_2, inferred logic, LUTRAM and synchronous banked BRAM. Fix MHz conversion and add `--timing-allow-fail`. Prove P8 BRAM inference before expanding the grid. | Cloud agent, box execution | 8–12 h plus box |
| **7** | P1 | **Recover the factorial.** Implement the common memory-lean recipe, correct Yosys selection, control the source diff, fix contrasts and reconcile the cell census. Run controls and quartet within 9 GiB. | Cloud agent, Codex experiment review | 8–14 h plus box |
| **8** | P1 | **Replace the cost model and run the designed sweep.** Physical primitive geometry, multiple depths, local versus global selection, memory pressure, sparsity, matched seeds and a held-out prediction test. | Codex architect, cloud implementation | 12–20 h plus box |
| **9** | P1 | **Integrate and verify the Nexys implementation.** Archive the current attempt when complete, constrain both clocks, fix UART/reset behavior, add counters, implement matched P1 and selected P>1 paths, perform an independent tool check. | Cloud agent, Codex architecture review, box execution | 16–28 h plus box |
| **10** | P1 | **Complete board validation and rewrite the paper from accepted evidence.** Smoke, cold reprogram, multi-request exact logits, latency breakdown, optional DC-input energy, corrected bibliography, generated tables and artifact instructions. | Codex architect for evaluation and paper, cloud agent for harness, owner for physical board | 10–18 h plus lab access |

### Dependencies

Actions 1–5 are the immediate priorities. The architecture decision in action 2 must precede further P-wide implementation work. The receipt fixes must precede additional expensive data collection.

The corrected storage experiment is more important to the proposed paper than completing the factorial. The factorial is worth pursuing alongside it as a separate, bounded experiment once the box is available.

## Final assessment

The most consequential new finding from this review is that the current sweep compares **different access architectures and a behavioral LUT implementation**, while its streaming MAC is also misaligned. Reclassifying the timing misses and fixing BRAM inference will recover useful engineering evidence, but those changes alone will not repair the experiment.

The most promising research finding is that the resource ranking already changes when physical LUT occupancy and SLICEM scarcity are considered. The P1 resource census demonstrates why a general-LUT-only comparison is inadequate.

**Build the paper around a validated resource-and-bandwidth decision rule.** Preserve negative outcomes, including the possibility that explicit LUT initialization never wins on the tested device. A rigorous explanation of that outcome is a substantially stronger contribution than an unsupported claim of density, novelty or board performance.

---

## Part B. Claude second opinion (verbatim)

# taalas-sim: architect review, 12 Dec 2026

**Scope.** I only read files. I ran no EDA, touched nothing in `runs/fpga/full/*` or `runs/box_queue/nexys_video/*`, and signalled no process. I could not run Python here (the sandbox needed approval), so the numbers below come from reading JSON receipts, Yosys/nextpnr logs under `runs/fpga/p_storage_*` and `runs/box_queue/pack/*`, and the sources.

**Short version.** The paper's central storage claim is not supported by the code that produced it. The "lut" corner of the P-sweep contains **no LUT6_2 primitives**: it is constant-folded logic that copies the weight image P times. The BRAM failure for P ≥ 8 is caused by the RTL itself (asynchronous read ports), not by Yosys. The abstract claims a "board-checked" result that is a Verilator run. The model, the receipts and the paper don't measure the same thing. All of this can be fixed cheaply: the out-of-context (OOC) corners take ≤150 s and ≤2.5 GB each.

---

## 1. Correctness bugs and risks

### P0

**P0-1. The "lut" storage style never instantiates LUT6_2, so the sweep has not measured LUT-INIT storage.**
- **Evidence.**
  - `fpga/p_storage/emit.py:63-66` instantiates `lut6_trit_cell`.
  - `fpga/rtl/lut6_trit_cell.sv:13-14` is behavioural: `assign o5 = INIT[col]`. The real primitive wrapper `lut6_trit_cell_prim` sits behind `` `ifdef WEIGHT_STORAGE_XILINX_PRIM `` (`:17-40`), and nothing defines or instantiates it.
  - `synth_xilinx -flatten -abc9` (`fpga/box_queue/run_storage_width.sh:95`) turns the INIT into `$_MUX_` trees (38,946 `$_MUX_` in `runs/fpga/p_storage_P64_lut/yosys.log:240183`). The final stat (`:242425-242438`) has LUT2–LUT6 and 64 dangling VCC cells, and **0 LUT6_2**.
  - The receipts agree: `"lut6_2": null` in every `results/p_storage_P*_lut.json`.
  - That is why lut ≈ const at every P (P8 2,754 vs 2,783; P128 21,997 vs 21,999, `docs/status.md:72-87`).
- **Second problem.** `emit.py:79-80` builds one full 2,048-trit macro per lane (`for g < P … weight_lut_macro_0 u_macro`). The LUT style therefore pays **P× storage replication**. The dist/bram styles pack P-trit words instead (`weight_storage_mem_p.sv:35`).
- **Consequence.** "Distributed RAM beats LUT-stored at every P" really compares word-packed LUTRAM against P copies of constant logic. It must not appear as a LUT-INIT result.
- **Fix.**
  - Emit an aligned, word-packed LUT6_2 ROM with direct `(* keep *) LUT6_2` instances, the way the full chip does (`fpga/gen_model.py:116-125`). Lane k of word w goes in LUT (k, ⌊w/32⌋) at INIT bits w%32 and 32+w%32.
  - That needs ⌈D/32⌉ LUT6_2 per lane plus a ⌈D/32⌉:1 mux, with D = 2048/P. At P = 64 that is 64 LUT6_2 and **no mux at all**.
  - Delete the per-lane replication.

**P0-2. The read contract differs between styles, and the shared MAC dominates the measured cost.**
- **Unaligned reads.** Every style supports reads starting at any address. lut/const add P 11-bit adders (`emit.py:79`, `:110-111`). The memory styles add an adder on the second address plus a barrel shifter over 4P bits (`weight_storage_mem_p.sv:76-80`, `:94-97`). At P = 128 that shifter alone is a large mux network. A ternary matvec only needs aligned P-wide reads.
- **MAC.** `ternary_mac_p.sv:30-35` is a single-cycle, unpipelined P-term 32-bit adder tree. It is included in every corner's SLICE_LUTX and sets fmax.
- **No storage-free control.** None exists, so the storage-only cost cannot be recovered.
- **Fix.**
  - Use an aligned contract (`base_addr[LG-1:0]==0`, one word per cycle) for all styles.
  - Add a **storage-free control**: the same top with `trit_pack` driven from a stim shift register so the MAC survives.
  - Either pipeline the adder tree, or measure a storage-only top that keeps every output bit observable through a keep'd FF scan chain. Do not use an XOR reduce: parity of a constant ROM word folds to a 1-bit ROM.

**P0-3. The INIT gate checks the synthesis netlist, not the bitstream.**
- **Evidence.**
  - `fpga/init_decode.py:51-54,57-72` reads only modules named `wmacro_*`/`weight_rom` in a hierarchical Yosys JSON. A placed or routed nextpnr JSON is flattened, so the gate cannot read it.
  - `run_reset_queue.sh:163,186` gates `chip.json`. The route then runs on `chip_placed.json` → `chip_route_in.json` (`run_nexys_video.sh:125-149`), and nothing ties those files to that `chip.json`.
  - Worse: `run_nexys_video.sh:61` re-runs synthesis whenever `chip.json` is missing, even when `STAGE=route`. It would then gate a **new** `chip.json` and route the **old** placed JSON.
  - The gate also never checks LUT address wiring, because no post-synthesis netlist is simulated.
- **Fix.**
  - In `route`, never re-synthesize. Record the sha256 of `chip.json` in a place receipt and check it before routing.
  - Add a FASM-stage gate. For each ROM cell name in `chip_routed.json`, read its `NEXTPNR_BEL`, then the `…LUT.INIT[63:0]` feature for that site in `chip.fasm`. Undo the A5/A6 split and compare against `weights.hex`. Make `xc7frames2bit` conditional on it.
  - Optionally round-trip the `.bit` through `bit2fasm`.
  - Add one post-synthesis gate-level Verilator run (write_verilog of `chip.json` plus `cells_sim.v`) on a single token.

### P1

**P1-1. Receipt and parser bugs that corrupt evidence labels.**
- **Wrong labels.**
  - `fpga/p_storage/write_receipt.py:146,148,150,159` labels Yosys synthesis counts `"simulated"`. Those are tool counts, not simulation; your own rule R-B18 says to call them measured at the synthesis stage.
  - `:157` labels a null overuse `"simulated"`.
  - `:126` falls back to `"simulated"` when a run did not finish.
  - `:117-120` gives routed-but-timing-failed corners `label: tooling_failure`.
- **Dropped cells.** `fpga/parse_xilinx_stat.py:20-23` (`CELL_RE`) drops RAM64M/RAM32M/RAM64X1D/SRL*. `p_storage_P1_dist.json` shows 46 LUTs and no RAM, while the log has `32 RAM64M` (`runs/fpga/p_storage_P1_dist/yosys.log:5140`).
- **Stale inputs.** The receipt reads `nextpnr.log`/`netlist.json` from the output directory even when nextpnr did not run this time (`write_receipt.py:107,112-114`), and `run_storage_width.sh:73-75` never cleans them. `runs/fpga/p_storage_P8_bram/` still holds `netlist.json`/`nextpnr.log` from 03:58, alongside a 14:08 `yosys.log`.
- **Dead code.** `run_storage_width.sh:134-135` reads keys (`fmax`, `overutilized`) that do not exist in routed.json, so they are always null.
- **Fix.** Add an `rm -f` of all stage outputs per corner. Add a `"synthesized"` label. Separate `failure_class` from `timing_met`. Widen `CELL_RE` to include `RAM\w+|SRL\w+`.

**P1-2. `analyze_pack_factorial.py` reports a failed factorial as measured.**
- `:101,105-106` treats any receipt as "present". The result is `pack_factorial_analysis.json:3-10`: `"evidence": "measured"`, `"full_chip_corners_missing": []`, although all four full-chip corners failed (memcap 152 or timeout 124).
- `:68-70` fills a missing cell with the other level (`seq_l or seq_v`; a value of 0.0 is falsy).
- `:73-74` calls a simple effect (`seq_v - seq_l`) a "main effect".
- `:78` uses the opposite interaction sign from spec R-B11.
- `:46-48` loads `pack_factorial_analysis.json` itself as a corner.
- Attribution writes 0, not null, on populated designs (`attrib_lut_cells: 0` for `rom_vcc` with 59,848 SLICE_LUTX).
- **Fix.** Require `exit_code==0 && pack_exit==0`. Never fill in a missing cell. Use the R-B11 formulas. Use null for unobserved values.

**P1-3. The pack matrix reuses cached inputs without checking digests.**
- `run_pack_matrix.sh:44-47,61-65` reuses `runs/box_queue/pack/src/weight_rom_{vcc,literal}.sv` and `rtl_combo/` if they exist. The current files are dated 04:44 on 7 Dec, after the 03:45 regeneration, so they are probably TinyStories, but nothing checks that.
- `$OUT` is never cleaned.
- A queue timeout leaves an old receipt in place: weightless_combo still describes exit 125 (`status.md:91`).
- **Fix.** Before each corner, run `decode_init.py --lut src/… --check`. Remove stale outputs. On a cap kill, the queue (`run_reset_queue.sh:118-133`) should write a `timeout` receipt.

**P1-4. Board-path RTL hazards (fix before any bitstream).**
- **UART input not synchronized.** `uart_axis.sv:48,55,60` samples the asynchronous `rx` directly in the FSM, with no 2-FF synchronizer. The stop bit is never checked (`:64-69`).
- **Reset not synchronized.** `cpu_resetn` drives the asynchronous reset of the core and UART without a synchronizer (`chip_top_nexys_video.sv:36-38`).
- **Core clock not timed.** `core_clk` comes from a fabric divider (`board_clk_div.sv`). Its header comment still says AC701 90 MHz. It is unconstrained (`nexys_video.xdc:105` constrains only `board_clk`), so nextpnr times it against 12 MHz (`status.md:93`). The router will not aim for 25 MHz, and a "pass" proves nothing at 25 MHz.
- **Fix.** Add synchronizers. Add `create_clock -period 40` on the `core_clk` net if himbaechel's XDC parser accepts `get_nets` (**unverified**; test it on the bring-up design). Otherwise, refuse to program unless the routed core_clk fmax is at least 25 MHz × 1.2, or fall back to /8 with `CLKS_PER_BIT=109`.

**P1-5. The CI simulation does not cover what is synthesized.**
- `eval/test_weight_storage_p.py:58` sets only `WEIGHT_STORAGE_SLICE`. Synthesis adds `USE_WORD_HEX` and `USE_GEN_LUT` (`run_storage_width.sh:87`).
- So the generated LUT macro, the `weight_const_fold_p` emitted by `emit.py:93-127`, and the word-hex initialisation are never simulated. CI simulates behavioural arrays.
- `run_lut_init_roundtrip` (`:105-114`) only counts strings, although its docstring calls it a round-trip.
- The styles also behave differently at the top of the address range: lut/const wrap modulo 2048 (`emit.py:79`), while the memory styles pad zeros (`weight_storage_mem_p.sv:31-33`).
- **Fix.** Simulate the exact synthesis file list and defines. Also simulate each corner's post-synthesis netlist (Yosys `write_verilog` plus `cells_sim.v`); this takes seconds.

**P1-6. The storage cost model contradicts its own geometry.**
- `eval/storage_model.py:103-107` charges `w_bits × (⌈log2 D⌉+1)` "pack wiring" LUTs when P ≥ 32 and D ≤ 32. With D ≤ 32 the LUT itself is the 32:1 selector, so the read path costs **0 LUTs**: P = 64 should be 64 + 8 LUT sites, not 840.
- `:99-102` charges P = 1 a 64:1 mux only as "MUXF equivalent", with 0 LUT6, which undercounts about 32 LUT6.
- `:196-200` reuses the BRAM read formula and a 1.15 fudge factor for LUTRAM.
- `:142` is quadratic in `width_banks`.
- There is no MAC term, yet the receipts include the MAC, so the model cannot be falsified against them.
- **Fix.** Rewrite the model per aligned word geometry. Add a MAC term, or compare against the storage-free control from P0-2.

### P2

- **`--freq` unit.** `run_storage_width.sh:121` passes `--freq 100000000`, but himbaechel expects MHz. It works only because the XDC `create_clock` overrides it. Use `$((1000 / CLK_NS))`.
- **memcap watchdog.**
  - `run_memcap.sh:35-36,69-70` walks only `/proc/$p/task/$p/children`, so children forked by non-main threads are missed. Whether Yosys forks `yosys-abc` from worker threads is **unverified**. Iterate over `/proc/$p/task/*/children`.
  - `:56-57` applies `prlimit` after the fork, so Yosys may already be running without the limit. Prefix the command instead: `prlimit --as=… -- "$@"`.
- **Symlink into the source tree.** `run_storage_width.sh:17-18` writes a symlink into `fpga/sim/`.
- **Single seed and single macro.** Macro 0 of one layer was used for every P-sweep corner. Constant folding depends on sparsity, and no sparsity sweep exists.
- **I5 factor.** `rom_vcc` = `rom_literal` = 59,848 SLICE_LUTX, and both split all 20,480 LUT6_2. The `gen_model.py:84-85` comment ("a bare 1'b1 … nextpnr splits the pair") is refuted at pack level: the kept VCC also splits. Physical re-pairing at placement is still unverified.

---

## 2. BRAM P ≥ 8, `--timing-allow-fail`, and making the pack corners finish

### Why BRAM fails for P ≥ 8 (root cause)

7-series BRAM has only **synchronous** reads. `weight_storage_mem_p.sv` creates asynchronous read ports in three ways:

1. **Output FF blocked by the shifter.** Read data passes through `{w1,w0} >> sh` before the `trit_pack` register (`:94-97`), so MEMORY_DFF finds no output FF. Log: `runs/fpga/p_storage_P8_bram/yosys.log:982-987`, "no output FF found" on ports [0..2].
2. **Address FF blocked by an adder.** `word1 = word0 + 1` (`:83`) puts an adder in the address path, so no address FF can be merged ("no address FF found", `:992-993`). Only port [1] (`base_addr/P`, plain wiring) merged.
3. **Dummy write adds a third port.** `memw[0] <= memw[0]` (`:92-93`) adds a constant-address asynchronous read plus a write port. OPT_MEM_FEEDBACK rewrites it as write-enable logic (`:1183-1200`).

With `ram_style="block"` forced (`:35`), MEMORY_LIBMAP has no candidate: "ERROR: no valid mapping found" (`:1229-1232`).

At P = 1, the generate block sets `w1='0` and `sh=0`, so the output FF merges ("merging output FF to cell", P1 log `:957-958`) and the memory maps to a RAMB18 TDP.

LUTRAM supports asynchronous reads, which is why dist "worked" for P ≥ 8. The comparison favoured dist by construction.

### BRAM fix (pick A; B as a backstop)

- **A. Aligned, synchronous read for all styles.**

  ```systemverilog
  (* rom_style="block" *) logic [2*P-1:0] memw [0:NWORDS-1];
  initial $readmemh(`WEIGHT_STORAGE_WORD_HEX, memw);
  always_ff @(posedge clk) trit_pack <= memw[base_addr >> LG];
  ```

  - Drop the dummy write for bram; the P = 1 log shows Yosys maps an initialised BRAM fine.
  - Keep the dummy write only for dist, and check that RAM64M/RAM32M survive.
  - If unaligned reads must stay: register `word0_r`/`word1_r`/`sh_r`, do two synchronous reads (`w0 <= memw[word0_r]; w1 <= memw[word1_r]`, TDP read/read), then shift in a third stage. Apply the same latency to every style.
- **B. Primitives.** Emit RAMB36E1/RAMB18E1 primitives with `INIT_xx`/`INITP_xx` from `emit.py`, as LUT6_2 already is. This removes the dependence on inference and also skips ABC9.

### `--timing-allow-fail` (exact edit)

- **`fpga/box_queue/run_storage_width.sh:119-126`.** Add `--timing-allow-fail \` after `--fasm "$OUT/routed.fasm" \` (line 125). Also fix `--freq` at line 121, and add `--seed "${SEED:-1}"` with an outer seed loop {1, 2, 3}.
- **Same script, `write_receipt()` (`:53-59`).** With the flag, rc is 0 on a timing miss. Classify only rc ≠ 0 as `tooling_failure`.
- **`fpga/p_storage/write_receipt.py`.**
  - Capture `(PASS|FAIL)` from `_CLK_FMAX` (`:57-59`, group 2 already exists).
  - Emit `timing_met: bool`, `target_mhz`, and `routed_fmax_label: "nextpnr_routed"`.
  - Set `label: "measured"` whenever `Routing complete` is present (`:87`).
  - Remove the `slice_lutx_label="unavailable"` override for routed runs (`:176-178`).
- **Data you already have.** The existing 12 "routed, FAIL" receipts already contain valid routed fmax values (for example `P8_lut/nextpnr.log:1313,1434`: 87.67 MHz, "Program finished normally"). Re-label them now with a one-off script, and still re-run after the RTL fixes.
- **Elsewhere.** `run_nexys_video.sh:106,148` already passes the flag; pack-only runs don't need it.

### Finishing the pack-factorial seq/combo corners within 9 GiB, one job at a time

- **Cause.** `seq_*` hit the 9 GiB cap and `combo_*` hit the 90-minute timeout inside **ABC9** (`status.md:47,53`). The runner uses plain `synth_xilinx -top $TOP -family xc7` (`run_pack_matrix.sh:106`); in Yosys 0.71 that always runs ABC9, which also re-maps the kept LUT6_2.
- **Measured counterexample.** The Nexys lean recipe (`run_nexys_video.sh:84-95`: `-run begin:map_luts`, then `abc -lut 6` on non-primitives, techmap, `xilinx_dffopt`, `opt_lut_ins`, `-run finalize:`) synthesized the **full seq chip in 2:18 with 1,952,344 KiB peak RSS** (`status.md:93`). The ABC9 ROM-only `rom_vcc` alone used 5.39 GB.
- **Fix.**
  1. Move the lean recipe into a shared script (`fpga/box_queue/lean_synth.ys.sh TOP`) and use it in `run_pack_matrix.sh:100-109` for **all** corners.
  2. Re-run rom_* and weightless_* too, because a different synthesis recipe means the corners are no longer comparable.
  3. Clean `$OUT`. Check the src digests (P1-3).
  4. Give combo corners `CAP_PACK=4h`. Write a `pre_lut.il` checkpoint after `-run :map_luts` so a timeout can resume.
  5. **Descope the I5 factor.** The ROM-only control already shows a null I5 effect at pack level (59,848 vs 59,848; split 20,480 vs 20,480). Run seq_vcc, combo_vcc, weightless_seq and weightless_combo. The divider effect is (seq−combo); the weightless pair gives a ROM-free check. That leaves 4 corners instead of 8.
  6. If combo still times out with the lean recipe, record it as censored and report weightless_seq vs weightless_combo only.
- **Sequencing.** Run nothing while the Nexys route (12 GiB cap) is alive.

---

## 3. Honesty audit

Labels used: **M** = measured at the named tool stage (pack, place, or synthesis counts); **S** = simulated; **P** = projected or analytical; **NT** = nextpnr- or OpenSTA-timed (a tool estimate, not board-measured); **PR** = pre-route estimate; **F** = failure or censored, no result.

| file:line | Claim as written | Correct label / problem |
|---|---|---|
| `paper/main.tex:32-33` | "validated … with … board-checked UART execution (exact integer logits)" | **S.** A Verilator UART smoke case (`paper/sections/model_quality.tex:36-38`); no board run exists. **Remove.** |
| `paper/main.tex:62` | "board-verified inference with frozen checkpoint digests" (as a contribution) | **Not done.** No bitstream, no board. |
| `paper/main.tex:27-31,59-61` | "We contribute a latency-matched comparison … LUT6_2 initialization versus inferred distributed ROM and initialized BRAM … plus a controlled packing and routing study that separates divider and constant choices" | **F / incorrect.** The "lut" corners hold no LUT6_2 (P0-1), bram has no result for P ≥ 8, and the factorial has no completed cell. |
| `paper/main.tex:193-197` | OOC estimates at P ∈ {1,8,16,32,64}; "CI proves bit-exact agreement … at P ∈ {1,32,64}" | The box P set is {1,8,32,64,128}. CI is **S** on bounded vectors, not proof, and does not simulate the synthesized LUT/const/word-hex paths (P1-5). |
| `paper/main.tex:221` | Crossover figure: "Measured SLICE_LUTX … appear as markers" | Markers for "lut" are constant-folded logic. The projected curve is off by 10–100× from the receipts. Relabel, or hold back the figure. |
| `paper/main.tex:336-337` | "Yosys reports 68,235 LUT sites" | **M (synthesis cell count)**, not sites. Pre-TinyStories checkpoint, FBG676. |
| `paper/main.tex:346` | 281,221 → 100,787 SLICE_LUTX | **M (pack cells)**. The cause is confounded; both netlists are pre-TinyStories. |
| `paper/main.tex:374` | 29.28 / 29.22 MHz | **PR.** Correctly labelled. |
| `paper/main.tex:400-407` | "staged run remained in routing" | Stale. The route died at the box reset: **F/censored**. |
| `paper/main.tex:437,439-440` | 38.1 tok/s; 11.67 µJ | **P** (S cycles × estimated power). Labelled correctly. |
| `paper/main.tex:452` | 90 MHz AC701 oscillator | Stale. Nexys Video uses 100 MHz, divided to 25 MHz for the core. |
| `paper/main.tex:269-270` | 28.07 MHz; 87.7 mW | **NT/STA** and tool-estimated power. Labelled correctly. |
| `README.md:21` | "Training, simulation, and the estimates below were measured" | Simulation is **S**. |
| `README.md:28` | Verilator 28/28 bit-exact — "measured" | **S** |
| `README.md:29` | Grid cycles — "measured" | **S** (RTL cycle counts) |
| `README.md:36-40` | Slack-implied fmax and power — "measured" | **NT (OpenROAD STA) / tool-estimated power** |
| `README.md:41-43` | ECP5 Fmax 79.60 / 103.68 / 54.50 — "measured" | **NT**, not board |
| `README.md:44`, `docs/fpga.md:133` | 124,966/134,600 LUT sites (92.8%), "fits" | **M (synth cells, Yosys 0.33)** for a netlist that packed at **208%**. "Fits" is misleading; mark it superseded. |
| `docs/status.md:66-87` | P-sweep table, "lut" rows | Must say "constant-folded logic; no LUT6_2". The receipt label `tooling_failure` for routed timing misses is wrong (should be routed, timing not met, **NT**). |
| `docs/status.md:93` | 93,131/134,600 SLICE_LUTX (69%); 29.25 MHz | **M (place-stage cell count)**. Counts cells, not sites (LUT6_2 splits count twice). 29.25 MHz is **PR**, measured against an unconstrained 12 MHz default. |
| `docs/status.md:140` | "As of this preprint it is still routing" | Stale; **F/censored**. |
| `docs/status.md:153-154` | "Full-chip box runs not started"; "restarting after two box resets" | Stale. The runs happened and failed. |
| `docs/status.md:155` | P-storage "done (simulated)" | Partial. The simulated LUT style is not the synthesized one. |
| `docs/status.md:156`, `docs/storage-cost-model.md:80` | "BRAM lower LUT-site total at all box P"; P=64: 840 vs 24 | **P**, and the model is wrong (P1-6). It excludes BRAM tiles from the coordinate; by device fraction the ranking reverses (Section 4). |
| `results/pack_factorial_analysis.json:3,10` | `"evidence": "measured"`, `missing: []` | **F** (failure receipts counted as present). |
| `results/p_storage_*.json` | `lut_cells_yosys_label`/`ff_label`/`cells_by_type_label: "simulated"` | **M (synthesis)**; RAM cells are missing from the counts. |
| `results/efficiency.json:44` | "measured cycle sum" | **S** |
| `results/efficiency.json:64` | `"label": "measured_fmax"` (ECP5 54.5) | **NT** |
| `pitch/lab-pitch.tex:67` | "packs at 100,787 of 134,600 SLICE_LUTX **sites** (74.9%) (measured, nextpnr pack). Placement has completed. Routing is still running" | **M (pack cells, not sites)**, pre-TinyStories, FBG676. Placement and routing refer to the dead FBG676 run: stale. |
| `pitch/lab-pitch.tex:80` | "uses 74.9% of the 200T LUT sites" | Cells, not sites. Current SBG484 place is 93,131 cells (69%). The "100T won't fit" conclusion probably still holds (verify with a site census). |
| `pitch/lab-pitch.tex:58` | "no prior open FPGA design stores a complete BitNet-style transformer's projection weights as LUT INIT" | Unverified priority claim (gateGPT, Baked-Weights, hls4ml-style constant weights). Drop it. |
| `pitch/lab-pitch.tex:85` | "USB power meter" | Cannot measure a Nexys Video (12 V barrel input); your own plan notes this. Use an inline DC meter on the 12 V input. |
| `pitch/lab-pitch.tex:94` | FBG676/AC701 is "the present P&R" | Stale |
| `paper/sections/model_quality.tex:41-43` | "harness resets before each request … without reset remains unverified" | Stale vs PR #14/#16 (no-reset UART tests). Reconcile. |

No simulation is presented as measured in `docs/status.md` 5-95; that section is careful. The serious problems are in the paper abstract, the introduction, the pitch, and `pack_factorial_analysis.json`.

---

## 4. Paper plan critique

### Normalized device-fraction metric (define and use it)

For design d on device D, take resource classes k ∈ {LUT positions, FF, SLICEM LUT positions used as LUTRAM/SRL, RAMB18 units (RAMB36 = 2), DSP48E1}. Let Uₖ be the count from the **placed BEL census** (occupied A–D LUT positions, with A5 and A6 counted once; never SLICE_LUTX cells). Let Cₖ be the device capacity.

- **Per-class utilisation:** uₖ = Uₖ/Cₖ.
- **DF_max(d) = maxₖ uₖ.** The fraction of the part consumed by the binding resource. This is the headline number.
- **DF_area(d) = Σₖ αₖUₖ / Σₖ αₖCₖ.** αₖ is the silicon area per unit relative to one LUT position, from a stated tile-area model (for example, one RAMB36 ≈ one 5-CLB-tall column segment ≈ 40 LUT-position equivalents). The α values are **assumptions**; report sensitivity over 0.5×–2×.
- **Weight-bandwidth efficiency:** Θ(d) = (sustained trits/cycle × routed f) / DF_max(d), in trits/s per whole device. For the full model, use tok/s / DF_max.
- **Storage increment:** ΔDF = DF(d) − DF(control), using the storage-free control from P0-2.

This metric changes the current conclusion. At P = 64 on one macro, the aligned LUT ROM uses about 72 LUT positions (0.053% of the part). BRAM uses 2 RAMB36 (0.55%), filled to 5.5%. "BRAM has fewer LUT sites" (`storage-cost-model.md:80`) becomes "LUT ROM uses 10× less of the device". These are **P** numbers and need receipts.

### Missing experiments (in priority order)

1. **Corrected OOC sweep.** Aligned contract, real LUT6_2, synchronous-read BRAM (or primitives), LUTRAM, constant-folded logic, plus a storage-free control. P ∈ {1,8,32,64,128}, 3 seeds, `--timing-allow-fail`. Report the placed site census, ΔDF, and routed fmax (**NT**).
2. **Depth/size sweep.** N ∈ {2k, 16k, 128k, 655k} at fixed P. This exposes the SLICEM capacity cliff for LUTRAM (11,550 SLICEM slices = 46,200 positions) and BRAM fragmentation.
3. **Sparsity/statistics sweep** for constant-folded logic (random ternary at 0/33/66/90% zeros, plus trained macros). INIT size does not shrink with zeros; folded logic may.
4. **Consumer-bound analysis.** Projected peak weight bandwidth on a 200T: LUT ROM ≈ 20,480 trits/cycle; all-BRAM ≈ 365 × 36 = 13,140 trits/cycle (TDP, 72 bits). LUT ROM is therefore at most about 1.56× BRAM. Feeding 8-bit activations at 20k trits/cycle would need far more adders than the device has. Measure the adder cost per trit, then locate the activation bit-width where weights-in-LUT pays (the LogicNets regime).
5. **Vivado cross-check** of every OOC point and the full chip. The free edition covers XC7A200T. This rules out open-tool artifacts (BRAM inference, router2 congestion). Disk on the box (about 18 GB free) is a blocker; use another host.
6. **Full model at P > 1.** At least one macro-parallel variant (for example P = 32 per macro), placed and routed. The P = 1 serial core spends LUTs on a 655,360:1 selector: `rom_vcc` has 59,848 cells for 20,480 LUT6_2, so about 19k cells of selector, **M pack**. That is the worst case for LUT residency.
7. **Board:** bit-exact goldens without reset, on-chip cycle counter, and DC power on the 12 V input (not USB).
8. **Placed BEL census** of the Nexys `chip_placed.json`, read-only on a copy after the route exits. This gives the true LUT-position count and the LUT6_2 re-pairing rate.

### Prior work to position against

Where I am unsure of authors or venue, I say so.

- **LUT-function networks:** LogicNets (Umuroglu et al., FPL 2020); PolyLUT (Andronic & Constantinides, FPT 2023) and PolyLUT-Add (FPL 2024, I believe); NeuraLUT (FPL 2024); NullaNet (Nazemi et al., arXiv 2018); LUTNet (Wang et al., FCCM 2019); Logic Shrinkage (FPGA 2022); TreeLUT (FPGA 2025); Differentiable Weightless NNs (Bacellar et al., ICML 2024).
- **Weights as constants in fabric:** Tridgell et al., "Unrolling Ternary Neural Networks", ACM TRETS 2019 (ternary, unrolled, constant weights, sparsity: the most direct precedent; cite it); hls4ml (Duarte et al., JINST 2018); Prost-Boucle et al., ternary CNN on FPGA (FPL 2017); FINN (FPGA 2017) and FINN-R (TRETS 2018); Table-Lookup MAC (already cited).
- **Classic LUT-ROM arithmetic:** distributed arithmetic (White, IEEE ASSP Magazine 1989); KCM constant-coefficient multipliers (Chapman 1994; Wirthlin 2004); adder graphs (Kumm/Zipf). Reviewers will ask why this isn't just DA.
- **Ternary/LUT LLM on FPGA and CPU:** TeLLMe and TerEffic (2025 arXiv; verify authors and venues); FlightLLM (FPGA 2024); T-MAC (EuroSys 2025, LUT-based low-bit inference on CPU); LUT Tensor Core (ISCA 2025, **verify**); ZyboGPT, gateGPT, Baked-Weights (GitHub repos, **unverified**, no license).
- **Hardwired/immutable weights in silicon:** Taalas HC1 (company material, 2026; no peer-reviewed data); Ankhdjet (arXiv 2608.26206); Tiny Classifier circuits (Iordanou et al., Nature Electronics 2024); printed/bespoke ML classifiers (Mubarik et al., MICRO 2020); DCiROM, BitROM, TOM, YOLoC (DAC 2022, **verify**).
- **Models:** BitNet (Wang et al., 2023); BitNet b1.58 (Ma et al., arXiv 2402.17764); BitNet b1.58 2B4T (arXiv 2504.12285).
- **Tools:** Yosys+nextpnr (Shah et al., FCCM 2019); openXC7/prjxray.

### Strongest framing

Lead with the negative result as a **design rule**, not the design.

> "On a 7-series FPGA with 8-bit activations, LUT-resident ternary weights only pay when the read width approaches one trit per LUT per cycle and enough fabric remains to consume that bandwidth. That window is narrow (≤ ~1.6× BRAM peak bandwidth on a 200T, projected) and closes once the multiply-accumulate is costed. LUT residency wins only when the activation is narrow enough for the LUT to absorb the MAC, which is the LogicNets regime."

Support it with the corrected OOC sweep, the device-fraction metric, the consumer-bound model, a Vivado cross-check, and one full-model case study (routed, plus a board run if possible). An FPL short or full paper is realistic. FCCM needs the board, or a very clean CAD/measurement story.

### Threats to validity and reviewer attacks

1. "Your LUT style isn't LUT6_2." This is currently true and fatal if found.
2. Open-tool QoR: results may be nextpnr/Yosys artifacts. Without Vivado this is weakly answered.
3. SLICE_LUTX cells are counted as "sites", inflating LUT style costs by up to 20,480.
4. Unaligned reads and an unpipelined 32-bit MAC dominate the cost and fmax.
5. One macro, one seed, one weight image; constant folding is weight-dependent.
6. A serial P = 1 full chip: "why put weights in LUTs and read one per cycle?"
7. Tiny character model: nothing above ~1.3 Mbit of weights fits LUTs on any Artix, so the general relevance is limited. Answer: it is a bound.
8. Mixed recipes: Yosys 0.33, 0.62 and 0.71, ABC9 vs lean, FBG676 vs SBG484, pre-TinyStories vs TinyStories. Each number needs its full provenance.
9. No power or energy, and no tok/s on hardware; comparisons to TeLLMe and TerEffic are impossible.
10. Novelty against distributed arithmetic, Tridgell 2019 and hls4ml.

---

## 5. Top 10 next actions

| # | Action | Owner | Rough cost |
|--:|---|---|---|
| 1 | Retract or relabel: abstract and intro ("board-checked", "board-verified", "we contribute a … comparison/factorial"), README "measured" rows, pitch L58/67/80/85/94, `pack_factorial_analysis.json`, `efficiency.json:44,64`, stale status rows. | Cloud agent | 2–3 h |
| 2 | Spec the corrected P-sweep: aligned contract, LUT6_2 and BRAM primitives, LUTRAM, constant-folded, storage-free control, pipelined MAC or scan-out, device-fraction fields. Rewrite the `storage_model.py` geometry (P1-6). | Codex architect | 0.5 day |
| 3 | Implement #2 in `emit.py` / `weight_storage_mem_p.sv`. CI simulates the exact synthesis sources plus post-synthesis netlists. Receipt fixes (P1-1): labels, `CELL_RE`, stale-output cleanup, `timing_met`. Add `--timing-allow-fail` and `--seed`. | Cloud agent | 1–1.5 days |
| 4 | Fix the analyzer and pack runner (P1-2, P1-3). Shared lean-synthesis script. Descope to the 4-corner divider design. | Cloud agent | 0.5 day |
| 5 | Board-path RTL: rx and reset synchronizers, core_clk constraint or check, FASM-stage INIT gate, bind route to place by digest, no re-synthesis in `route` (P0-3, P1-4). Do not touch the live route; this applies to the next build. | Cloud agent, Codex review | 1 day |
| 6 | After the Nexys route exits: archive the receipt; on a copy, run the placed and routed BEL census (true LUT positions, LUT6_2 pair rate) and the FASM INIT gate. | Cloud agent | 2–3 h, light CPU |
| 7 | Box: corrected OOC sweep, 20 corners × 3 seeds (each ≤150 s, ≤2.5 GB, **M/NT**), then the 4 lean factorial corners (seq ≈ minutes; combo ≤4 h cap). One job at a time, nothing beside a 200T route. | Cloud agent on the box | ~4 h sweep + ≤10 h factorial, wall time |
| 8 | Consumer-bound and device-fraction analysis: LUT-ROM vs BRAM peak bandwidth, adder cost per trit at 2/4/8-bit activations, and the crossover rule. Validate against #7. | Codex architect | 1 day |
| 9 | Vivado cross-check (OOC sweep plus full chip) on a host with about 80 GB of free disk. | Owner decision; cloud agent runs it | 1 day setup + about 1 day of runs |
| 10 | Board session only after the smoke gate, a routed core_clk ≥ 30 MHz, and the FASM gate pass. Goldens without reset, cycle counter, 12 V DC power. Then rewrite the paper around the design rule and device fraction (8 pages). | Owner (lab) + cloud agent (paper) | 3–4 h lab + 2–3 days writing |

Do not start #7 or #9 beside the live route. Everything else is light CPU and can proceed now.
