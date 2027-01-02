# History

Append new entries at the bottom, dated, never rewrite. Times are IST unless marked otherwise. This timeline is curated from the main chat (2026-12-03 01:31 onward), the repo, and box logs. It is not a transcript dump.

## Phase 0: origin, research, and the stack choice (01:31–02:06)

The workstream started at 01:31 IST on 2026-12-03. The owner's first message (t0u) was a Google AI Mode share (`share.google/aimode/...`) from a 29 Nov chat titled along the lines of "fpga", with a request to look for a "sprint tire chart". That earlier chat had no sprint or tier chart. It compared three ways to put weights on a chip (mask-ROM ASICs, weights hardcoded into FPGA LUTs, and weights in FPGA block RAM), discussed who does this (Taalas, Cerebras, Groq), listed papers (Hardwired-Neurons LPU, Physical Foundation Models, LUTNet, LogicNets, BitNet b1.58) and named FINN/hls4ml. Those public Taalas claims (Llama 3.1 8B in mask ROM, about 17k tok/s, a reported AMD acquisition in Aug 2026) were read from that chat and were not independently verified in this project.

t4u is the real project brief: the owner is interested in "this Talus thing" (Taalas), wants a first-trial simulation with open-source tools (FPGA "or whatever is right"), and asked for research first rather than writing everything from scratch — papers' codebases, GitHub, and X posts — to find the resources that would get a simulation standing fastest.

**What was surveyed** (cloned on the box around 01:40–01:43; first two already run there):

| Project | What it is | Why it was looked at | Why it was not the primary codebase |
|---|---|---|---|
| [MiniTaalas](https://github.com/Jayguoo/MiniTaalas) | Hardwired 840K-parameter BitNet "Micro-Llama" in SystemVerilog; Verilator + cocotb; targets an Arty A7-100T | Fastest path to a running sim. Sims passed here in about 15 minutes, with placeholder weights | Weights live in FPGA BRAM/LUT, not ASIC mask ROM; project was new and looked AI-written |
| [kev-gpt](https://github.com/MichaelAyles/kev-gpt) by Mike Ayles | 3.16M-parameter INT4 model on a Kria KV260, about 19k tok/s for a single stream ([write-up](https://www.mikeayles.com/blog/on-chip-llm-kv260/)) | The only surveyed project with measured hardware results. Its real value is making the RTL match a Python integer model bit for bit. Tests need a trained checkpoint first | FPGA memory, not mask-ROM ASIC; INT4 rather than ternary. The bit-exact method was kept |
| [Ankhdjet](https://github.com/mpai17/ankhdjet) by Mohnish Pai (arXiv 2608.26206) | Compiles a BitNet checkpoint into mask-ROM blocks plus RTL; estimates area/speed on SKY130; LibreLane P&R; a block submitted for Tiny Tapeout | Closest public match to Taalas | Chosen (see below) |
| [OpenTallas](https://github.com/bojieli/OpenTallas) | Performance models for which resource limits you first as you scale | Useful for analysis, not a build | Not a chip implementation |
| [OpenTaalas](https://github.com/manageryzy/OpenTaalas) | Full Llama 3.1 8B decoder RTL, written in Kanagawa HLS | Closest architecture to Taalas' Llama | Heavier build (Haskell compiler, Docker, machine-generated SystemVerilog, days of setup); no full-chip P&R |
| hls4ml, LUTNet, AmigoLUT, Hardwired-Neurons LPU | "Weights as constants" or LUT-net papers | Named in the prior chat | HNLPU released no code; LUTNet is effectively dead; AmigoLUT was still under construction |

Mohnish Pai's X launch post was noted. A "Config AI 48k tok/s FPGA" claim was ignored (people said the demo reused Taalas' own ASIC footage). ZyboGPT, Pai's separate public FPGA repo, had no license and was not used. Pai has posted on X about a 10M-parameter ternary model at 28.6k tok/s on an FPGA; no code for that was found.

**Requirements that were locked in this phase:**

- t5u: no hard timing constraints. If OpenTaalas (the user said "OpenTales") gives simulations and SystemVerilog, that is fine. Question: digital or analog, and are tools like "quarters" needed?
- t6u: "quarters" meant Quartus (Intel/Altera's FPGA tool).
- Answer given then, and still the rule: this is **all digital**. Taalas stores weights as fixed bits in mask ROM and metal wiring; arithmetic is ordinary digital logic. SystemVerilog + Verilator is enough. No SPICE, no analog or transistor-level tools (those are for in-memory compute like Mythic or IBM). Quartus is the wrong vendor tool for these projects (MiniTaalas and kev-gpt target AMD/Xilinx; this repo later used Lattice ECP5 and Xilinx 7-series with open tools, plus SKY130).
- t7u: take the extra step of synthesis and place-and-route, and do **both FPGA and ASIC**. Also asked why Kanagawa is a heavier build: extra compiler in front of SystemVerilog, Haskell/GHC toolchain (OpenTaalas ships a Docker pin), and machine-written RTL that is hard to debug.
- t8u: is there a free Vivado alternative? Two free routes were laid out: Vivado ML Standard (no license, covers Arty A7, PYNQ-Z2, KV260) and the fully open Yosys + nextpnr path (openXC7/F4PGA on 7-series; no UltraScale+/Kria support; Lattice ECP5/iCE40 and Gowin Tang have the most solid open support). The project later went with the open path only.
- **t9u (the deciding requirement):** rewrite everything so it is closest to what Taalas would have done, go all the way through synthesis and place-and-route, and **pick one codebase** rather than jumping between open-source projects.
- That decision is Ankhdjet: it is the public project that actually builds an ASIC with weights fixed in mask ROM, already runs LibreLane on SKY130, and checks bit-exact Verilator sims on real BitNet slices. MiniTaalas and kev-gpt keep weights in FPGA memory; OpenTaalas only hands you RTL. The main difference from Taalas, stated then: Ankhdjet hardwires a ternary BitNet, while Taalas uses Llama 3.1 8B at higher precision; ternary is the practical way to fit this on open tools and a free 130 nm process. FPGA would come afterwards from the same generated RTL, with weights in LUTs or BRAM instead of mask ROM.
- t10u: Ankhdjet's public tree is ASIC-only; "ternary" means each weight is −1, 0 or +1 (under 2 bits; multiply is add, subtract or skip, so no multipliers).
- t12u–t13u: build on the box (Linux), not the owner's Mac (LibreLane/OpenROAD/SKY130 are Linux-native; Vivado does not run on macOS). The box: 8 CPU cores, about 15 GB RAM, 48 GB free disk at the time — enough for sims and medium-block P&R, not for a whole 2B-parameter ROM as one chip. Ankhdjet's method (estimate the full chip, lay out one representative block) is what we use.
- t14u–t15u: Cursor Cloud is a poor fit for the heavy EDA install and long P&R (fresh machines, no persistent PDK). The first plan was "everything on my computer, skip Cursor cloud for now," in two stages: (1) a tiny ternary model, a few hundred thousand to about 1M weights, all the way through P&R; (2) Microsoft's BitNet b1.58 2B through the same flow as an estimate plus one representative block.
- **t16u:** go end to end (hardwire, Verilator, synthesis, P&R) and report when that is finished; push to a private GitHub repo if wanted.
- **t17u–t18u, t20u:** change of plan: use Cursor Cloud, with the bot optimizing its own token use. Cloud should use a SOTA model (Grok 4.7 extra high). The box keeps the heavy flows.
- **t19u:** "Create the repo." Private repo `saurabh4269/taalas-sim` was created; Cursor Cloud agent `bc-73761573-648a-5a93-a94a-954732b21e3b` was launched to write the code. Commits `510b6f4` (scaffold, 02:06) and `38d3b72` (compile + grid proof) follow.

The phrase "Underline A two" in t4u was never clarified and was ignored.

## Phase 1: ASIC place-and-route on the box (02:06–14:42)

- LibreLane 3.0.3 via Nix; the SKY130 PDK fetch failed (first attributed to GitHub rate-limiting the box IP). t21u: the owner allowed using the existing GitHub login on the box ("okk No need to ask, yeah, I believe in you.") and said routine steps need no confirmation. The PDK was pulled from GitHub releases with `gh`. LibreLane smoke test passed.
- Cloud wrote training, compile, Verilator and P&R setup. PR #1 opened. Tiny model: 655,360 weights, 320 macros, 28/28 projections bit-exact; Ankhdjet estimate about 20 mm² for the tiny chip, about 14,000 mm² for BitNet 2B on SKY130 (why Taalas is described as using a much newer node).
- `slice_ctrl` and `tiny_cirom_tile` P&R came out clean (`673d77a`, `d263558`). First `proj_ctrl` Yosys run was killed: only about 2 GB free. t22u "How much ram"; t23u "Yes" to free RAM and retry. Temporary 16 GB swapfile added.
- `proj1` (`6bcd62e`): 1200×1200 µm, 25 ns, 4:31 wall, 12.3 GB peak, DRC/LVS/antenna 0, setup −9.46 ns at ss, slew/cap 47,541 / 164. A 30-minute watcher routine was started during detailed routing (about 18k spacing conflicts at one point).
- t24u: "ok rerun and then if all looks good, go to fpga."
- `proj2` (`b529e4f`): 40 ns and 40% repair margins, OOM-killed after 25 min in post-GPL repair. Restarted 09:09 IST as `proj3` with lighter repair (`479a5f8`).
- t25u asked for a short account of the stack, what was tried, and what worked; the answer given then is the same stack recorded here (Ankhdjet, BitNet-style ternary, LibreLane on SKY130, Cloud writes code, box runs EDA).
- `proj3` (`c68fa3c`): setup closed, slew/cap 13,280 / 59 left. Incremental `proj3r` post-GRT repair (`af36a6b`): max-cap 0, max-slew 7,123. **ASIC declared final** (send to the user around then: 1.69 mm², 88 mW, 4.4 ns slack at the slow corner).

## Phase 2: FPGA (from about 12:15, overlapping the ASIC repair)

- `5d4cedb` (12:52): open ECP5 flow (Yosys, nextpnr 0.8, ecppack), bitstreams, no board: tile 103.7 MHz, slice 79.6 MHz, `proj_ctrl` 54.5 MHz on the 45F. Weights in LUTs, not BRAM, to match ASIC fixed wiring. The full 320-macro model does not fit one ECP5.
- t26u: "Yeah keep going. Give tasks to cursor cloud." Cloud was asked to fit the whole model on one FPGA (Artix via openXC7, or a split across ECP5s), build a tokens-in / logits-out top with a bit-exact test, and speed up adder/ROM paths.
- `12ff2f3`: whole model on xc7a200t with `LUT6_2` packing, synth only, 92.8% LUT; Verilator bit-exact 16-token generation; pipelined `rom_lut_pipe` on local nextpnr 0.6 raised slice 48.5→89.7 MHz and tile 72.5→95.1 MHz.
- `2579857` (14:42): sequential box driver. Long jobs detached (`setsid nohup`) plus a watcher, because executors were being interrupted.
- Pipelined ECP5 `proj_ctrl` ran about 7.5 h without converging; stopped. Unpipelined 54.5 MHz stands.
- First driver run: openXC7 install and xc7a200t step both exited 127 (`/usr/bin/time` cannot exec a bash function).

## Phase 3: driver fixes and the first openXC7 install (evening of 2026-12-03)

- `0e953c0` (23:36): driver times real scripts and skips the stuck ECP5 step.
- 23:36–23:44: openXC7 install succeeded (7:27 wall, 6.4 GB peak).
- 23:44: `xc7a200t_full` failed in 0.12 s, `ModuleNotFoundError: numpy`, because `env/eda.sh` puts the LibreLane/Nix Python first.
- `76af246` (23:47): point xc7 synth at a project/box venv that has numpy. `63c83e3`: pass the Nix GitHub token via a config file, not sudo argv.
- Owner t27u asked for status; t28u–t30u asked for complete handoff docs under `docs/` and a standing practice of keeping them current. First doc set: `22e9f7a`, `88a973f`.

## Phase 4: transcript fill and the xc7 relaunch (late evening, still open)

- `605fe95` (23:49:07): fix openXC7 install syntax; emit wmat files without torch.
- 23:49:08: `fpga/run_box_builds.sh` relaunched (PID 1077712). The openXC7 install step failed in 0.01 s (`sudo: nix: command not found`, then `PATHS[0]: unbound variable`). The successful 23:36 install (`env/openxc7.sh`) is still on the box. The driver continued.
- From 23:49, `xc7a200t_full` is running: numpy is resolved (`PYTHON=.../.venv/bin/python`), `gen_model.py --lut` emitted all 320 macros (655,360 weights), and Yosys 0.62 is synthesizing `chip_top_fpga`. This is a newer Yosys than the published synth number (0.33). Place-and-route has not started. Swapfile still on.
- This history entry, and the matching updates to status, lessons, decisions, architecture and the FPGA flow doc, replace the earlier "reconstructed / unverified" Phase 0. The chat transcript itself lives outside the repo and must not be committed.

## Phase 5: xc7a200t P&R failed at 23:55 IST (2026-12-03 night)

Phase 4's "still open" ended when the driver printed `ALL_DONE`. The owner reported PID 1077712, `ALL_DONE` 2026-12-03 23:55 IST.

- The openXC7 install step still failed in 0.01 s (`sudo: nix: command not found`, then `PATHS[0]: unbound variable`). The 23:36 install was left in place, and the driver continued.
- `gen_model.py --lut` had already emitted 320 macros. Yosys 0.62 synthesized `chip_top_fpga` with `-noiopad`. The stat summary printed `lut_sites`, `lut6_2`, `ff` and `bram36_equiv` as 0 and `fits_lut` null. That is the 0.33 line parser missing the 0.62 table, not a measured utilization. Those zeros were not committed. `results/fpga_full_synth.json` is still the Yosys 0.33 row (124,966 LUT, 92.8%).
- nextpnr-xilinx then failed: `ERROR: IO port 'dbg_cyc[30]' is missing an IO buffer`. No route, no fmax, no bitstream. Wall time of that Yosys run was not recorded in this repo.
- Code fix, not re-run: P&R top `chip_top_fpga_io` (clk, active-high rst, UART) without `-noiopad`; AC701 FBG676 pins in `fpga/constraints/chip.xdc`; stat parser reads `stat -json` and the 0.62 column table; `install_openxc7.sh` skips a rebuild when `env/openxc7.sh` and the chipdb are already there, and otherwise calls nix by absolute path. The token stays in the environment.

## Phase 6: IO-buffered synth finished, netlist truncated (2026-12-04 00:18–00:30 IST)

- 00:18 IST: `xc7a200t_full` relaunched. 00:30 IST: exit 1. Yosys 0.62 had already finished an IO-buffered synth of `chip_top_fpga_io` (`End of script`, peak 2,680 MB, 840 warnings). `runs/fpga/full/yosys.log` is 5.2 MB. Parsed on the box as `text-0.62`: LUT6 58,687, LUT6_2 20,480, IBUF 3, OBUF 1, flip-flops about 53,725, RAMB36E1 164, RAMB18E1 13, DSP48E1 70, lut_sites 130,044 / 134,600, `fits_lut` true. That summary is `results/fpga_full_pnr_synth.json` on the box.
- nextpnr did not start. `runs/fpga/full/nextpnr.log` is still the 23:55 IST `dbg_cyc` error. After yosys, `stat.json`, `yosys.time`, `synth.stamp`, and the outer `/usr/bin/time` files were 0 bytes. `logs/fpga_xc7a200t_full.log` is exactly 4,096 bytes and stops mid-warning. No OOM. The filesystem later accepted a 320 MiB write in the same directory.
- `chip.json` is 319,057,920 bytes. It starts with a Yosys 0.62 JSON header and ends inside a `lut_map.v` attribute. A manual nextpnr start failed immediately: `unexpected end of input`. That file cannot be reused.
- Code fix, not re-run here: empty time and stat files are warnings; the stamp is written only after `json.load` succeeds; `write_json` is preceded by `hierarchy -purge_lib` and `setattr -unset src`, with `-noscopeinfo` when Yosys lists that flag. That first cut also passed `-compat-int`. Step logs are also stored under `runs/fpga/step_*.log`.
- 01:11 IST: `20a5a2e` drops `-compat-int`. nextpnr-xilinx had exited within 4 s with `Found an out-of-range integer parameter` on 1,208 `LUT5.INIT` values >= 2^31 (L-28). The resynth command is unchanged.

## Phase 7: packing at 208%, then the divider shrink (2026-12-04 01:17 IST onward)

- 01:17–01:37 IST: Yosys 0.62 wrote a complete `chip.json` (about 239 MB, no `-compat-int`). The generic `chipdb-xc7a200t.bin` aborted in 10 s on `package_info` (`himbaechel/arch.cc:592`, exit 134). The `xc7a200tfbg676.bin` symlink, same bytes, packed. `SLICE_LUTX` 281,221 / 134,600 (208%). Place was stopped. Counts and the chipdb choice are L-29, L-30, and `results/fpga_full_pack.json`. The object that records that is `cafc1ff`; `d50ae95` is not a commit on this branch.
- The swapfile was removed at 01:40 IST. `/workspace` had about 22 GB free after that.
- The shrink, not yet packed: `quant_one`, `deq_q`, the softmax weight, and both sqrt divisions go through `q16_div` instead of a combinational `/`. Weight `LUT6_2.I5` is a kept `VCC`. `fpga/run_xc7_box.sh pack` resynthesizes and runs `nextpnr --pack-only`, then stops. Place is a separate command, and only if that utilisation is under 100%. ASIC RTL and the ECP5 results are unchanged. No nextpnr-xilinx was run for this change (this VM does not have it).
- **2026-12-04 02:11 IST.** Sequential-divider pack (`1a488c3`) finished in about 6 minutes: SLICE_LUTX 100,787 / 134,600 (74.9%), FF 20%, RAMB36 44%, DSP 7%. Place-and-route of that netlist started 02:40 IST with `REUSE_SYNTH=1`.

## Phase 8: merge-on-green (2026-12-04 03:02 IST)

- 03:02 IST: PR #1 merged into `main` (`1ace2a8`). Branch `cursor/ternary-mask-rom-asic-1e3b` stayed. [ADR-026](decisions.md): push that branch, open or reuse a pull request into `main`, merge with a merge commit once CI is green, and leave the branch in place, because the box builds run from it.
- Place-and-route started at 02:40 IST is still running. This change does not edit `fpga/`.

## Phase 9: the 41-hour place, then a cap and a slice (2026-12-05)

- The 02:40 IST full-model place (74.9% pack, `REUSE_SYNTH=1`, xc7a200tfbg676) printed `Running main analytical placer, max placement attempts per cell = 2147483646` and nothing further. It sat at 100% CPU, RSS swapped, on the 15 GB box with 8 GB swap, and was killed at 20:07 IST on 5 Dec. That cap is nextpnr 1.0.0's default HeAP divisor (L-32).
- `PLACER` selects `sa`, `heap`, or `static` (default `static`). Heap gets a finite attempt divisor. `PN_TIMEOUT` (default 10h) stops nextpnr and logs exit 124 as a failure. `-v` is on, and the wrapper writes a status line every 5 minutes.
- `fpga/run_xc7_box.sh slice` places the first layer (80 of 320 macros; `LAYERS=2` is 160) into `runs/fpga/sliceN`. The 4-layer stamp `chip_top_fpga_io iopad-seqdiv` is unchanged and is still the bit-exact target. A slice result is not that result. No routed fmax and no bitstream yet, for either run.

## Phase 10: static place, then the router cap (2026-12-06)

- 20:35 IST on 5 Dec, commit `5019f4c`, placer `static`, 10 h cap, both jobs at once on the 15 GB box (5 GB swap in use). slice1 placed; pre-route estimate 29.28 MHz at the 90 MHz target. Router overuse 5023, 4771, 4596 at iters 6–8. Cap at 08:11 IST on 6 Dec. No bitstream.
- The full model placed; pre-route estimate 29.22 MHz. Overuse 203134, 92862, 39858 at iters 1–3. Cap at 08:06 IST. No bitstream. Logs kept as `runs/fpga/full/nextpnr_10h_cap.log` and `status_10h_cap.log`. Counts in `results/fpga_slice1_static_10h.json` and `results/fpga_full_static_10h.json` (L-33).
- 08:13 IST: the full model was relaunched alone with `PN_TIMEOUT=40h` and is placing again. That job is left running.
- `ROUTER` selects `router1` or `router2`. The 10 h runs did not pass `--router`; the Xilinx default is router2. `STAGE=place` writes `chip_placed.json`. `STAGE=route` routes it with `--no-pack --no-place` and does not rebuild the measured delay matrix. `CLK_NS` overrides the 11.111 ns clock for one run. The two pre-route estimates match, so the critical path is the shared controller. This nextpnr has no pblock. The slice rerun uses `CLK_NS=40` (25 MHz), under the 29.28 MHz estimate (ADR-028).

## Phase 11: preprint (2026-12-06)

- `paper/main.tex` is an IEEEtran preprint. `make -C paper` writes `paper/main.pdf`. Figures come from `paper/figs/make_figs.py`, which reads `results/*.json`.
- The literature notes are `paper/related_work_notes.md`. The preprint does not claim Ankhdjet's compiler, a full-model ASIC, or an Artix bitstream (ADR-029, L-34). Routed Artix fmax and the bitstream are marked TODO. The full-model build was still routing when this was written.
- A GitHub Actions job builds the PDF when `paper/` changes.

## Phase 12: Scite closest works in the preprint (2026-12-06)

- `main` (PR #5, `32f5a10`) added `paper/related_work_scite.md` and `paper/refs_scite.bib` (45 works, DOIs resolved by Scite). That history was merged into the preprint branch before the prose change.
- `paper/main.tex` and `paper/refs.bib` now cite the closest works that the first draft lacked: TOM; DCiROM, DSC-ROM, SPIDER, and the A-SSCC QLC CiROM; PENSA, TerEffic, and TeLLMe v2; PolyLUT; and Table-Lookup MAC (ADR-030, L-35).
- The preprint still does not claim Ankhdjet's compiler, a whole-model ASIC place-and-route, or an Artix-7 post-route fmax. Those two Artix results stay as TODO marks. The full-model build was still routing.

## Phase 13: hierarchical ASIC, not a full-chip layout (2026-12-06)

- `physical/run_hier_box.sh slice` places one 64×32 macro beside `slice_ctrl` (2,048 weights). `proj` places `b0_gate` (16 macros, 32,768 weights) with the same 2×8, 8-bit controller contract as `proj3r`. A layer and the full model are refused: one `proj_ctrl` already peaked at 12.3 GB with the ROM off the die (ADR-031, L-36).
- The cloud VM (host `cursor`, 15:48 IST) had Magic and KLayout and 7.3 GB MemAvailable, and did not have OpenROAD or `sky130A.magicrc`. Place-and-route did not start (`results/hier_status.json`).
- `make hier` writes `results/hier_extrapolation.json` and `results/hier_floorplan.pdf`. The full-model ROM abutment is 1.7105 mm² (383,137 weights/mm²) from the template LEF, zero channel. It is extrapolated. It is not a die, and it is not added to the 1.69 mm² `proj3r` controller. The floorplan figure is the LEF grid, captioned as not a routed layout.

## Phase 14: efficiency, labelled (2026-12-06)

- `make efficiency` writes `results/efficiency.json` and `results/efficiency_cycles.pdf`. Gate-level simulation was not run. Cycle counts are RTL Verilator. Power is the OpenROAD total at the 40 ns constraint (ADR-032, L-37).
- One signed 128×256 matmul is 3,328 cycles and 11.67 µJ on the `proj3r` controller, ROM off the die. The 28 projections are 92,160 cycles, 271.3 tok/s at 25 MHz. Attention is not in that count. No target has a measured full-token rate.
- The FPGA top takes 792,993 cycles for one prompt token at vocabulary 32. Artix tokens/s stays empty because there is no routed fmax. A figure of 36.8 tok/s from the 29.22 MHz pre-route estimate is stored as not a result.
- The 2B and 8B rows reuse this model's cycles per weight on one controller. That is a projection. Ankhdjet's own 2B estimate (13,981 mm², 183,318 tok/s at an ideal 200 MHz) is stored beside it and is not mixed into it. A pitch-squared scale uses SKY130 met1 at 0.34 µm and the ASAP7 predictive M1 pitch of 36 nm.

## Phase 15: open-tool scaling, with the missing layer (2026-12-06)

- `make scaling` writes `results/scaling.json` and `results/scaling.pdf`. A 2-layer slice has no result file. The 1-layer and 4-layer nextpnr-xilinx runs both ended at the 10 h cap while sharing the box, so wall time and RSS are not fitted. Their router-overuse logs are at different iterations (6–8 and 1–3) and are plotted as two series (ADR-033, L-38).
- nextpnr-ecp5 0.8 finished tile, slice, and proj. Log-log least squares of nextpnr seconds against LUT4 has slope 1.68 on those three points, with a relative residual under 1.1%. The proj point is the 45k part; the other two are the 25k part. RSS against LUT4 has slope 0.63 and a relative residual up to 8.2%. These are not layer sweeps.
- OpenROAD tile and slice wall times were not recorded. The proj rows are one controller. No size fit.
- `docs/heap-upstream-issue.md` is a draft for YosysHQ/nextpnr. It was not filed. Master on this day caps the default at 1e9 attempts. The 2147483646 line is what openXC7's nextpnr 1.0.0 printed. YosysHQ tags do not include 1.0.0.
- `eval/slice2_box.sh` prints the 2-layer commands and does not start nextpnr. Place with `CLK_NS=40` first. The route step keeps that clock.

## Phase 16: the I5 tie, measured on four cells (2026-12-06)

- Four `LUT6_2` cells were synthesized with Yosys 0.33 and packed with nextpnr 1.0.0. A kept VCC and a literal `1'b1` both split all four cells and both report SLICE_LUTX 10 (`results/pack_study.json`, L-39, ADR-034).
- The archived full-chip packs (281,221 and 100,787) both report 20,480 splits. The divider change and the VCC change are one commit. The full-chip 2×2 was not started. nextpnr is routing `runs/fpga/full`.
- After that process exits: `fpga/pack_study/run_study.sh rom`, then `mem`, then `chip`. `rom` is the 20,480-cell ROM. `mem` is distributed ROM versus block RAM of the same weight image. `chip` is the 2×2. The script exits if a tool is still using `runs/fpga/full`.
- The preprint no longer calls `proj3r` a signoff of a weight-bearing die. `make -C paper anon` drops the author block.

## Phase 18: Codex round-2 export fidelity (2026-12-06)

- Export-frozen PyTorch inference (`model/export_infer.py`), shared `rint` activation quant, paired validation windows, `results/export_diagnostic.json`, block-0 stripe int64 check, UART tests and 159/160 chip cases (ADR-037, L-42).

## Phase 19: Codex round-3 UART, Nexys, paper (2026-12-06)

- UART counts `n_prompt + n_new` vectors before `W_A5` (L-43). Harness omits reset between UART commands in one session.
- Nexys Video constraints, top, box queue (g), host smoke script, Vivado Tcl (ADR-038).
- Paper contribution reframe and related-work citations; `paper/review_codex_round3.md`.

## Phase 20: Prior-work host tools and ROM checks (2026-12-06)

- `chip_uart_host.py` / `taalas_board.sh`: mock-test, benchmark split, frozen JSON goldens (ADR-039).
- `rom_integrity.py`, Nexys `nexys_bringup_top`, `parse_bel.py`, `docs/third-party-licenses.md`.

## Phase 26: Builder-owned implementation (2026-12-06)

- Codex architect/reviewer only; builders bc-2d6be89e, bc-1f76feff, bc-2e37af7e (#19), bc-227e0398 (ADR-045, status work-split table).

## Phase 27: Pack factorial phase-1 tooling (2026-12-06)

- `fpga/box_queue/attribute.py`, `pack_receipt.py`, `analyze_pack_factorial.py`; `run_pack_matrix.sh` receipts; CI `eval/test_attribute.py` (ADR-046, PR #18). Codex spec in [specs/pack-factorial.md](specs/pack-factorial.md) remains the target for full R-B6.

## Phase 23: Work split and INIT bitstream gate (2026-12-06)

- INIT gate and handoff docs (ADR-042); `scripts/decode_init.py`, `fpga/bitstream_init_gate.sh`.

## Phase 24: Storage cost model and paper figure pipeline (2026-12-06)

- `eval/storage_model.py` (LUT/BRAM vs `P`), `eval/receipts.py`, [storage-cost-model.md](storage-cost-model.md), [specs/p-sweep-storage.md](specs/p-sweep-storage.md) (ADR-043, PR #19).
- `make paper-figs`, `make lint-paper` in CI.

## Phase 25: P-storage sweep RTL and box scripts (2026-12-06)

- `fpga/p_storage/*`, `run_storage_width.sh`; Verilator P∈{1,8,32,64,128} simulated bit-exact; `P_SWEEP` includes 128 (ADR-044).

## Phase 26: Storage model architect-review fix (2026-12-06)

- PR #19 comment geometry: `eval/storage_model.py`, [storage-cost-model.md](storage-cost-model.md), `paper/figs/paper_pipeline.py`; tests; `results/storage_model.json` **projected** labels and dominance JSON (ADR-045).

## Phase 22: Opus review — P-wide storage and labels (2026-12-06)

- `weight_storage_*_p.sv`, Verilator CI, box queue (j); Nexys `check_nexys_smoke_gate.sh` (ADR-041).
- `efficiency.json`: OpenROAD power `projected_post_route`; `paper/citation_audit_fccm.md` for TOM/PENSA/BitROM/LEAF.

## Phase 21: Full-paper review bindings (2026-12-06)

- Golden/parity bound to checkpoint and `weights.hex` digests; paired-window fidelity only (ADR-040).
- `stage_receipt.py` for host and ROM stages; bank-local selector RTL + `test_bank_local_sel`.
- Paper abstract/intro: XC7A200T latency-matched ROM contribution; no HC1/energy/first claims.

## Phase 17: TinyStories training, checkpoint sensitivity (2026-12-06)

- Trained the fixed-shape BitNet model on a TinyStories stream (`model/train_real.py`). Primary export `model/checkpoint/`; toy memorization in `model/checkpoint_regression/`; sparse alternate `model/checkpoint_sparse/`. Metrics in `results/model_accuracy.json`. Codex review items 6 and 10 (`paper/review_codex.md`).
- RTL CI expanded for multiple prompts and boundary lengths (`fpga/chip_prompts.py`, `model/test_rtl_logit_match.py`, ADR-035, L-40).

## Phase 20: FCCM artifact scaffolding (2026-12-06)

- Added `flake.nix`, `toolchain/pins.json`, `docker/Dockerfile`, `.github/workflows/artifact.yml`, `make artifact-quick` / `make artifact-full`, `scripts/receipt_lib.py`, `scripts/verify_receipts.py`, `scripts/archive_manifest.py`, and `docs/ARTIFACT.md` (ADR-047, L-48). CI runs `artifact-quick` on the runner; Docker `quick` image is build-smoke only.
- `fpga/lut_trit.py` shares LUT pack helpers with `fpga/gen_model.py`; INIT digest decode stays `fpga/init_decode.py` / `scripts/decode_init.py` (ADR-042).

## Phase 18: box queue, not run (2026-12-06)

- `docs/box-run-queue.md` is the order for the latency-matched Artix ROM comparison, the divider × I5 pack matrix, the isolated 1/2/3/4-layer runs, the real 16-chunk ECP5 `b0_gate` plus a block ROM, the divided board clock, and the one-macro SKY130 probe (ADR-036, L-41).
- None of those steps was started. The Artix route on `runs/fpga/full` was still alive. Each script exits if that command line is still present.
- `fpga/gen_rom.py --real-gate` stitches `b0_gate`. The no-argument write is still the rolled proxy behind `results/fpga_proj.json`.

## 2026-12-06 — Pack-factorial spec (docs only)

- Added `docs/specs/pack-factorial.md`: the builder spec for work item B (BEL-attribution parser, divider × I5 factorial with ROM-only and constant-trit controls, deferred box recipes). Written by Codex as architect/reviewer; nothing in it was run. No EDA was started and `runs/fpga/full` was not touched.
- Codex's critical review of PR #19's storage model was posted on that PR, not committed here.

## 2026-12-07 — Queue timeout reap and Nexys synth.ys fix

Driver pid 116123 exited at 13:12:33 IST with no bitstream. nexys_place failed in ~0.6 s because a trailing backslash in `synth.ys` merged `hierarchy` into `read_verilog`. combo_literal (and combo_vcc) recorded timeout 124 well after the 90 m cap, and `setsid` in `run_memcap.sh` left Yosys/abc running; that tree was reaped. combo_literal is a timeout tooling_failure and is not re-run ahead of the Nexys route. Storage-width on that relaunch only did P=1 (`P_SWEEP=1` leaked from the smoke). Pack factorial is incomplete (wrong-package IO, memcap, timeouts). Queue jobs are now session leaders and a wall-clock cap kills `-$pgid`.

## 2026-12-07 — OOC memory cap, tiny-IO wrapper, and P=1 smoke

The storage-width queue restarted after the third reset (driver pid 59308) was stopped during `P32_bram` Yosys: MEMORY_LIBMAP on a 32-port unpacked trit array reached ~12.5 GiB RSS + 6.1 GiB swap. P=1 lut/bram/const had failed nextpnr (`unconstrained IO not supported`); P=1 dist had failed mapping (`no valid mapping found for memory` because LUTRAM rules prune ROMs). Those were tooling failures, not results. Packed two-port memory + dummy write, tiny-IO OOC XDC, 9 GiB RSS+swap watchdog (24 GiB AS backstop; not a 9 GiB `ulimit -v`), CHIPDB preserved after `env/openxc7.sh`. P=1 all four styles placed and routed (see `results/p_storage_P1_{lut,dist,bram,const}.json`; nextpnr routed fmax is not board-measured). The 8 GB swapfile is kept. Full sweep relaunches after this.

## 2026-12-07 — Third box reset and toolchain restore

A third box replacement overnight (boot about 03:16 IST) wiped the recovered FPGA queue and toolchain. The 00:38 IST recovery driver (pids 77715 / 76763) was dead. Unsynced storage-width receipts were lost, so that sweep restarts from scratch. The archived FBG676 pre-TinyStories route at `runs/fpga/full_fbg676_pretinystories/` survived and is not resumed: place finished, route died mid-router2 iteration 4, no bitstream, 29.22 MHz is a pre-route place estimate only. `/nix` and `venv-fasm` were gone; `yosys-nix` was a dangling `/nix/store` symlink; the 8 GB swapfile was kept and re-enabled. Leftover `weights.hex` did not match intended `964fe29f…` and was regenerated from checkpoint `ead5edb…` (20,480 LUT cells; INIT gate matches). Added `docs/box-toolchain-restore.md`, `fpga/restore_box_toolchain.sh`, and `fpga/fasm2frames-wrap`. PR #26 had already merged as `c49117a` but GitHub left it open; it was closed. The one-at-a-time queue is restarted after the toolchain verifies. There is still no bitstream and no routed or board-measured fmax.

## 2026-12-07 — SBG484 pack pins, P_SWEEP default, and post-Nexys follow-on

Pack rom/weightless nextpnr exit 125 was wrong-package IO: `chip.xdc` and `write_xdc.py` used FBG676 balls (U19, A22, A17) that are missing on xc7a200tsbg484. Chip corners now use `fpga/constraints/chip_sbg484.xdc` (Nexys Video R4/G4/V18/AA19); auto XDC uses the CHIPDB-matching package CSV. `seq_*` (9 GiB cap) and `combo_*` (timeout) failed in ABC9 on the full TinyStories chip, not a cheap multi-port `$mem` map, and stay tooling_failure. `P_SWEEP` always defaults to `{1, 8, 32, 64, 128}` unless `P_SWEEP_FORCE=1`. Driver 852315's nexys_place hit the 9 GiB cap at 14:07:12 IST (Yosys SYNTH_XILINX, used_kib=9443956, exit 152; no chip.json). After that exit, `run_after_pid.sh` starts storage-width for P=8,32,64,128 then the pack factorial (`QUEUE_UNTIL=pack`) on the same pid/status paths. The Nexys route was not killed by this work and is not retried beside the follow-on queue.

## 2026-12-07 — Nexys lean synth (skip ABC9, keep ROM INIT)

Driver 852315's nexys_place died at 14:07:12 IST in `synth_xilinx` pass 11.47 ABC9 (`used_kib=9443956` of 9 GiB) while remapping `wmacro_235`. Yosys 0.71 `synth_xilinx` always runs ABC9 in `map_luts` (no `-noabc9`); `(* keep *)` and `keep_hierarchy` did not stop it, and that remapping would have broken the INIT gate. The new flow stops at `begin:map_luts`, leaves LUT6_2 INIT cells in `wmacro_*` alone, maps remaining gates (including the per-macro 64:1 trit mux and `chip_core`) with plain `abc -lut 6` and no `-dff`, then finishes `finalize`. The INIT decoder now counts only `wmacro_*` LUT6_2 and parses Yosys binary INIT strings. A 2-LUT fixture smoke kept both INIT values, did not run ABC9, and peaked at ~136 MiB RSS. After driver 901026 exits, `run_after_pid.sh` starts the Nexys route (`QUEUE_FROM=nexys`, 8 h place, `NEXYS_MEMCAP_KIB=12582912` / 12 GiB) on the same pid/status paths once the box is idle. 901026 was not touched and no second full 200T job was started. There is still no bitstream and no board-measured fmax.

## 2026-12-12 — Nexys route exit 125: duplicate XDC on the placed JSON

The 7 Dec chain finished storage-width and the pack factorial (still incomplete: no 2×2 cell packed). The lean-synth Nexys place succeeded at 21:46:52 IST (SLICE_LUTX 93,131 / 134,600, SLICE_FFX 54,647, RAMB36E1 164, RAMB18E1 13, DSP48E1 59; pre-route core_clk estimate 29.25 MHz). nexys_route exited 125 ten seconds later because it re-applied `nexys_video.xdc` to `chip_placed.json`, which already holds those pin constraints ("found multiple properties 'PACKAGE_PIN'"). The route stage now routes a copy of the placed JSON with no `--xdc` and `--no-pack --no-place`, and `QUEUE_FROM=route` runs only that stage. Route relaunched 19:20 IST on 12 Dec as driver 978435; router2 started. No bitstream and no routed or board-measured fmax.

## 2026-12-12 — Bibliography audit (Brief I)

Audited all keys in `paper/refs.bib` against arXiv, Crossref, and live URLs. Fixed six wrong titles (`treelut`, `dwn`, `lutllm`, `leaf`, `llvit`, `bitlogic`), added `tridgell2019` and `hls4ml`, and aligned the FPGA related-work paragraph in `paper/main.tex`. Verification table: `docs/bib-audit.md` (ADR-049).

## 2026-12-12 — Brief A (W01): public claims correction

GPT-6.3 Astra + Claude review ([reviews/astra-6.3-review-2026-12-12.md](../reviews/astra-6.3-review-2026-12-12.md)) flagged overclaims in the paper abstract, README evidence labels, pitch, `pack_factorial_analysis.json`, and P-storage receipts. Cloud agent corrected those sources (no `fpga/` edits while Nexys route pid 978435 runs): retract board-checked inference and completed storage/factorial claims; distinguish simulated Verilator checks, measured synthesis/pack counts, nextpnr-timed fmax, and projected cost-model curves; note that OOC `lut` receipts are not verified LUT6_2 INIT and that lower `dist` packed-cell counts must not be read as a LUT-INIT vs LUTRAM result (ADR-050).

## 2026-12-12 — Brief J: held-out TinyStories evaluation (W11)

- Pinned `roneneldan/TinyStories` revision `f54c09fd23315a6f9c86f9dc80f725de7d8f9c64`. Validation metrics use the official HF `validation` split with story-hash disjointness checks; legacy train-stream tail documented as not held-out (`docs/model-evaluation.md`).
- Regenerated `model/val_windows_manifest.json`, `results/model_accuracy.json` (101,600 next-char predictions on held-out stream, measured software), and golden vectors. Regression golden no longer binds primary `weights.hex` digest.
- Integer BPC uses teacher-forced `forward_parallel` for throughput; Q16 paired metrics stay on the four-window manifest (ADR-052).

## 2026-12-12 — Brief E: matched BRAM, LUTRAM and unaligned memory (W06)

Cloud agent on `cursor/fccm-matched-memory-f3f9`: replaced the combined `weight_storage_mem_p` shifter/dummy-write pattern with S0 family A aligned synchronous BRAM (`trit_pack <= mem[word_addr]`, exactly `N/P` words) and a separately identified LUTRAM path (`WEIGHT_STORAGE_LUTRAM_COMB_READ`). Added family U `weight_storage_unaligned.sv` (even/odd banks, `Lr=2`) with exhaustive T16-slice Verilator regressions at P∈{8,32,128} and aligned sweeps at P∈{1,2,4,8,16,32,64,128} (**simulated**, not measured). Added `fpga/p_storage/memory.py`, PILOT7 preflight script `fpga/p_storage/pilot7_preflight.sh` (projected checklist; RAMB audit box-gated). Integration with main kept the legacy trit-linear `weight_storage_mem_p` reader used by Brief C `weight_unit_p` (arbitrary legal bases); family A/U modules are added alongside. No box EDA; Nexys route untouched. PR labelled `hold-until-route-exits` (ADR-062).

## 2026-12-13 — Brief N: integrated output-parallel projection engine (W15)

Cloud agent on `cursor/fccm-parallel-core-df50`: `proj_op_engine` / `proj_layer_store` / `proj_serial_engine`, `chip_core` `PROJ_P` hook, `eval/test_proj_op.py` (**measured_software**, 28 projections × P∈{1,8,16,32}), optional Verilator path in `eval/test_proj_op_sim.py` (**simulated**), and `eval/s0_cycle_breakdown.py` (**simulated/projected**). Documented in [fpga-op-engine.md](fpga-op-engine.md); ADR-063. No box EDA; Nexys route untouched. PR labeled `hold-until-route-exits` (fpga/ edits). CI: `lat1.py` enum anchor updated for `S_OPWAIT` so `artifact-quick` passes.
## 2026-12-20 — Nexys `exps` LUTRAM congestion fix (cloud)

Cloud agent on `cursor/nexys-exps-lutram-c5cb`: renamed softmax buffer to `exps_mem` with `(* ram_style = "distributed" *)`, added reference module `fpga/rtl/exps_lutram.sv`, kept FSM read/write in `chip_core` for Verilator parity (L-66). **Simulated (bit-exact):** `make test` subset via `fpga/test_chip.py` and `model/test_rtl_logit_match.py` on cloud VM (Yosys 0.33). **Synthesis/pre-route estimate (Yosys 0.33, isolated 160×32 module):** `exps_regs` / `exps_lutram` → 30× `RAM32M`, 342 cells, 0 `FDRE` in OOC `synth_xilinx`; box full-chip `u_core.exps` before route was **2720 FDRE** (**measured** placement on archived `chip_placed.json`, not re-run here). ADR-065. No box route.

## 2026-12-13 — Brief L1/L2: Nexys clock shell and UART protocol v2 (W12)

Cloud agent on branch `cursor/w12-clock-protocol-9030`: `nexys_clk_shell` (B25/B20/B12P5 projected cohorts), `nexys_reset_ctrl`, D1 `nexys_bringup_top` with nonzero `BUILD_ID`, `chip_top_nexys_video` integration, `taalas_protocol_v2` + `taalas_counters` + `fpga/host/protocol_v2.py`, CI tests `eval/test_protocol_v2.py` and `eval/test_nexys_board_constraints.py` (**simulated** host/constraint checks only). Host and `docs/box-run-queue.md` now mandate `openFPGALoader -m` (ADR-061). No box EDA, no bitstream, no board program; PR labeled **hold-until-route-exits** per AGENTS.md while `fpga/` edits cannot merge beside the live Nexys route.
## 2026-12-13 — Brief M: manifest-driven Vivado flow (W13)

Cloud agent replaced broad Vivado RTL globs and FBG676 OOC defaults with manifest-driven filesets (`fpga/vivado/s0_manifest.py`, `s0_filesets.py`, `run_manifest.tcl`, `generate_manifests.py`, `validate_reports.py`), static tests `eval/test_s0_vivado.py`, fixtures, and external-host documentation `docs/vivado-host.md`. Projected E12 inventory: 182 native configurations, 569 primary external attempts (three strategies, smoke, common-netlist); E22/E24 indices 48 and 144. No Vivado execution on the cloud VM or build box. ADR-060.
## 2026-12-13 — Brief J2: S0 E15 story manifest and numerical-path report (W11)

Cloud agent added `model/s0_story_manifest.py`, `model/s0_evaluation.py`, `model/test_s0_evaluation.py`, frozen `model/s0_eval_manifest.json` (800 stories, 101,600 scored predictions, measured software), and `results/model_accuracy_s0.json`. PR #38 `results/model_accuracy.json` unchanged in role (official random-window mass eval + paired Q16 windows). Live QAT and full-precision checkpoints remain unavailable on the primary hardware image (`unverified`). No `fpga/` edits; no EDA. ADR-056.

## 2026-12-12 — Brief I2: prior-work and novelty matrix (FCCM W14)

- Built [prior-work-matrix.md](prior-work-matrix.md) (E16 comparison matrix, claim inventory, reviewer objections, supported novelty sentences).
- Added anonymous related work: [../paper/sections/fccm_related_work.tex](../paper/sections/fccm_related_work.tex).
- Extended [../paper/refs.bib](../paper/refs.bib) with `finnr`, `fixynn`, `hybrid_bram_lut`; updated [bib-audit.md](bib-audit.md) and [../paper/citation_audit_fccm.md](../paper/citation_audit_fccm.md). ADR-054.

## 2026-12-12 — Brief C (W04): streaming MAC and transaction interface

Cloud agent on `cursor/fccm-streaming-mac-d77c`: replaced misaligned `weight_unit_p` / `ternary_mac_p` with S0-style reset, `req`/`rsp` handshake, OP broadcast + IP reduction schedules, recoverable address errors, and ROM address hold for aligned trit reads. Added `weight_unit_smoke_tb` scoreboard (simulated), `weight_unit_defect_tb` for legacy MAC misalignment, and [fpga-streaming-mac-interface.md](fpga-streaming-mac-interface.md). `eval/test_weight_storage_p.py` covers P∈{1,2,4,8,16,32,64,128} in quick mode (`n_random=256`); full E04 4096/10k cycles per seed when `WEIGHT_STORAGE_FULL=1`. Evidence: **simulated** only. PR labelled `hold-until-route-exits` (ADR-057).

## 2026-12-13 — S0 experiment specification (W03)

GPT-6.3 Astra (Codex, read-only, xhigh) wrote draft S0.1 of the experiment contract; Claude reviewed it independently (*Major revision (targeted)*: 1 blocker, 13 major, 21 minor, 14 missing items); Astra reconciled all 49 findings (none rejected) into S0.2-reconciled. Landed as [specs/S0-experiment-spec.md](specs/S0-experiment-spec.md) with Appendix R and the review in [specs/S0-claude-review.md](specs/S0-claude-review.md); ADR-051. The ~00:18 IST box reset truncated the saved Claude review and killed the first reconciliation run; the review was restored from the executor's earlier read and reconciliation rerun. Status: candidate for G0, owner/orchestrator sign-off pending. No EDA ran; `fpga/` untouched; Nexys route not touched.

## 2026-12-13 — S0 golden corpus and frozen-checkpoint CI (Brief K2)

Cloud agent (FCCM plan §12.1 Brief K2): added `model/s0_golden_corpus.py` (`write_s0_corpus` skips when training smoke overwrote `model/checkpoint/`, so main `ci` can still run `gen_test_vectors` after `train_real`), committed `fpga/test_vectors/s0_corpus.json` (32-prompt S0 §11.5 workload: **measured_software** counts 2,606 processed positions and 83,392 signed logit comparisons per prescribed pass), sequence scenarios, CRC/SHA bindings, `eval/test_s0_goldens.py`, and `.github/workflows/frozen-checkpoint.yml` (immutable `model/checkpoint/` without training overwrite). Tightened `model/golden_bind.py` and regression golden isolation (ADR-064). Touched `fpga/gen_test_vectors.py` and `fpga/test_vectors/manifest.json` only under `fpga/` (no RTL). No box or heavy EDA.
## 2026-12-13 — Brief C2: independent S0 oracle (W04/W15)

Cloud agent added `eval/s0_oracle.py`, `eval/s0_scoreboard.py`, unit and mutation tests, and [specs/S0-oracle.md](specs/S0-oracle.md). Primary checkpoint digests match S0 §2.6 anchors (**measured_software**). Reference arithmetic and scoreboard checks are **simulated**. No `fpga/` edits; no EDA. Documented float-scale vs Q16 dequant discrepancy with `fpga/fixed.py` (ADR-053, L-52).

## 2026-12-13 — FCCM 2027 plan and Brief Q execution controls (W00/W03)

Merged [plans/fccm-2027-plan.md](../plans/fccm-2027-plan.md) (PR #40) retargeting venue to FCCM 2027 long paper with accelerated gate calendar and §12 cloud briefs. Cursor cloud agent Brief Q added proposed numbered amendment [specs/S0-fccm-execution.md](specs/S0-fccm-execution.md) (nine amendments, Appendix R Q1–Q21 checklist), orchestration [fccm-dashboard.md](fccm-dashboard.md), AGENTS.md proposed FPGA/box isolation pending G0, README index links, ADR-055. Reconciles ADR-026 direct-`main` PR workflow vs permanent branch as a G0 decision (Q7); preserves strict AGENTS.md:57 until owner accepts isolated-cloud rule. No box access, no EDA, no `fpga/` edits; protected Nexys reservation not inspected.

## 2026-12-13 — Brief D (W05): explicit INIT-P / INIT-S emitter

Cloud agent implemented S0 word-packed explicit storage generation on branch `cursor/fccm-explicit-init-bb19` (FCCM plan §12.1 Brief D): `fpga/p_storage/layout.py`, `explicit_init.py`, refactored `emit.py` API, `lut6_bit_plane` for INIT-S, and **simulated** regressions in `eval/test_explicit_init.py` (exhaustive aligned words through 32,768 coefficients). Replaces per-lane replicated `weight_lut_macro_0` readers; box `lut` sweep file list now uses `weight_lut_read_P{P}.sv`. Merged Brief C `weight_unit_p` req/rsp on branch for clean OOC emit; ADR-058 (ADR-057 is Brief C). No heavy EDA; Nexys route not inspected. PR labelled `hold-until-route-exits`; merge deferred while `fpga/` is frozen.

## 2026-12-20 — Nexys Video full-chip openXC7 on Cursor Cloud VM (in flight)

Cloud agent on `main` (`1c9e666`) installed openXC7 toolchain-nix `68a64b21…` on the cloud VM (`fpga/cloud_nexys_toolchain_install.sh`), synthesized `chip_top_nexys_video` with lean Yosys (no ABC9 on weight ROM), **measured** INIT gate `964fe29f…` / 20,480 `LUT6_2`, placed on `xc7a200tsbg484` (**measured** nextpnr-timed pre-route `core_clk` 32.09 MHz at 25 MHz constraint). **`exps_mem` did not map to LUTRAM** in this Yosys 0.72 run (53,310 `FDRE`, 0 DRAM). Router2 **in progress** (`runs/cloud_nexys_video/`); receipt `results/cloud_nexys_video_openxc7_cloud.json`. ADR-081 cloud flow scripts; elaboration closure per ADR-066 (`nexys_synth.inc.sh`, `xilinx_libs.sh`); measured synth used optional `NEXYS_USE_LEGACY_UART=1`.

## 2026-12-21 — Cloud Nexys full-chip router2 iter 5 (in flight)

**Measured** from `runs/cloud_nexys_video/nextpnr-route.log`: router2 **iter 5**, overuse **22495** (was 26637 at iter 4). No `chip_routed.json` / bitstream yet.

## 2026-12-28 — Cloud VM recycle; full-chip route artifacts lost

Cursor Cloud agent VM replaced (ephemeral disk). `runs/cloud_nexys_video/` (placed JSON, logs, in-flight router2) and `taalas-ws` toolchain (`openxc7.sh`, swapfile) **absent** on new VM; **unverified** whether the Dec 21 route finished before teardown. No `chip.bit` in git. Reinstall via `fpga/cloud_nexys_toolchain_install.sh` and re-run `fpga/cloud_nexys_full_flow.sh` (L-89, ADR-084).

## 2026-12-29 — Cloud Nexys Yosys stopped at fourth memcap kill (ADR-095)

Lean Yosys under **28 GiB** `NEXYS_MEMCAP_KIB` ran ~**81 min** (**unverified**), peak **measured** tree RSS+swap **29370512** KiB, then `run_memcap.sh` TERM — still no `chip.json`. Campaign **memcap_kills_measured_kib** now **4** entries; **`cloud_nexys_stop_check.sh` exit 3** — no further full-chip restarts on this VM unless owner overrides ADR-095.

## 2026-12-28 — ADR-095 cloud full-chip campaign budget (PR #67 review; was ADR-085 pre–Track C merge)

Owner review caps ADR-084 cloud Nexys effort at **36 VM-hours** or **31 Dec 2026 23:59 IST**; early stop on repeated memcap OOM, five-iteration route stagnation, or invalid pin clock. Helpers: `fpga/cloud_nexys_campaign_budget.sh`, `fpga/cloud_nexys_stop_check.sh`. Success requires legal route + nextpnr-timed 25 MHz core reporting + `chip.bit` (not board-measured). Reduced-board BRAM vs INIT-S fallback tracked elsewhere.

## 2026-12-28 — Cloud Nexys re-run: merge `main` (#82 PILOT7 clean); Yosys memcap retry

Merged `origin/main` `6f48d8e` into `cursor/nexys-cloud-openxc7-flow-2704` (PR #67). Post-reset `cloud_nexys_full_flow.sh`: INIT gate pass, then **`run_memcap.sh` TERM** at 12 GiB and again at 16 GiB (**measured** `16807504` KiB peak, no `chip.json`). Expanded cloud swapfile to **16 GiB**, `NEXYS_MEMCAP_KIB` to **20 GiB**, relaunched (L-88).

## 2026-12-13 — Brief F (W07): experiment runner, timing and receipts

Cloud agent corrected the OOC P-storage runner and receipt pipeline per [fccm-2027-plan.md](../plans/fccm-2027-plan.md) §12.1 Brief F and S0 §§7–10: `taalas-experiment-v2` writer, MHz manifest (`1000.0/period_ns`), nextpnr `router2` / `--timing-allow-fail` / seed, route/timing parsers, distributed-RAM cell inventory in `parse_xilinx_stat.py`, `eval/s0_matrix.py` planned-matrix generator, `eval/migrate_historical_p_sweep.py` (16 completed routes → 5 timing pass, 11 `timing_miss`, 4 BRAM `mapping_failure` on committed v1 JSON), and fixture tests in `eval/test_receipts.py`. No box EDA, no Nexys route inspection. ADR-059; L-59.

## 2026-12-20 — Yosys 0.72 Nexys RTL and INIT gate (ADR-066, L-67)

Cloud agent on `cursor/yosys-nexys-compat-550c`: Yosys-oriented fixes for `taalas_protocol_v2.sv`, `uart_axis.sv`, and `nexys_clk_shell.sv`; Nexys synthesis now sources the full integrated closure (`fpga/nexys_synth.inc.sh`) and reads Xilinx `cells_sim.v` plus `cells_xtra.v` (`fpga/yosys/xilinx_libs.sh`, `fpga/box_queue/run_nexys_video.sh`). `fpga/init_decode.py` collects weight-ROM `LUT6_2` `INIT` parameters from flattened JSON cell names. **Simulated:** `make compile`, `fpga/test_chip.py`, `eval/test_init_decode.py`, and related pytest targets on the cloud VM with Verilator 5.020 and Yosys 0.33 elaboration smoke (`fpga/yosys/check_nexys_elab.sh`; **not** Yosys 0.72 on that VM). **Synthesis estimate only** for shell/protocol elaboration; no box P&R or bitstream in this PR.

## 2026-12-20 — Parallel `proj_op` trit latency (#57)

Merged squash commit `574559b`: registered trit hold in `proj_op_engine`, `PROJ_STORAGE_STYLE` exposure in `chip_core`, Verilator `proj_op_tb` updates, and `eval/test_proj_op_sim.py` skip when Verilator is absent (ADR-063, L-64). **Simulated** software oracle unchanged in `eval/test_proj_op.py`. No box EDA.

## 2026-12-20 — S0 paired Q16 BPC and experiment receipt integrity (#58)

Merged squash commit `557e120`: `experiment_paths.py` canonical layout, `write_receipt.py` / `run_storage_width.sh` integrity fields, `eval/test_experiment_receipt_integrity.py`, FREE Vivado fileset via `weight_free_read_p` + `_free_ooc_top_sv`, and CI wiring. Fixture tests **measured_software**. No box EDA.

## 2026-12-20 — Matched six-family OOC benchmark (Codex P0 #2, #65)

Merged PR #65 (`cursor/p0-matched-ooc-six-family-f9c5`): registered PILOT7 independent 33%-zero seed-7 image (`fpga/p_storage/memory.py`, default `emit.py --image pilot7`, digest `15f26362393a12a59224b9b66a600d7f9ed3c118c9e3c867d9438e7a30f9a9a2`); trit-linear two-word wrappers for INIT-P/S/LOGIC; OOC tops expose `rst_n` and share non-canceling `weight_unit_p` probe closure (FREE no longer XOR-cancels lanes); `weight_free_read_p` per-lane legal trits. **Simulated:** exhaustive P=8 MAC/trit match across BRAM/LUTRAM/INIT-P/INIT-S/LOGIC (`fpga/sim/weight_unit_matched_families_tb.sv`) plus FREE nonzero check; Verilator skipped when package absent on cloud VM (CI gate). ADR-071; L-72.

## 2026-12-21 — PILOT7 P=8 OOC seeds 7/13/29 on cloud openXC7 (`pilot7_c6`, ADR-076)

Cloud agent on `cursor/pilot7-p8-c6-seeds-0f43` from `main` `b65e4cc`: restored openXC7 (`fpga/restore_box_toolchain.sh`, Nix `68a64b21…`, `taalas-research/yosys-nix`, `xc7a200tsbg484.bin`); ran `IMPLEMENTATION_ATTEMPT=pilot7_c6 SEEDS="7 13 29" fpga/p_storage/run_pilot7_p8_seed_sweep.sh` for all six matched families at P=8. **Measured_eda (nextpnr-timed):** every **18** point passes `verify_ooc_datapath.py`, INIT-P/S pass `verify_ooc_init.py`, and **nextpnr_routed** (e.g. seed 7 INIT-P **186.43 MHz**, INIT-S **211.95 MHz**, LUTRAM/BRAM **149.66 MHz** on `u_unit.clk`, 100 MHz OOC constraint). FREE routes with `fit_eligible: false`. Committed receipts `results/p_storage_P8_*_s{7,13,29}_pilot7_c6.json` and `results/pilot7_p8_ooc_summary_s*_pilot7_c6.json` (~15 min wall from receipt timestamps; per-step peak RSS **unverified** — cloud VM has no `/usr/bin/time`). CI: `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`, `eval/test_ooc_datapath.py`, `eval/test_p_storage_synth_ys.py`. Box **unverified**.

## 2026-12-21 — PILOT7 P=8 OOC seeds 7/13/29 on cloud openXC7 (`pilot7_p8_main`)

Cloud agent on `cursor/pilot7-p8-seeds-sweep-bb8d` from `main` `24bcf55`: restored openXC7 via `fpga/restore_box_toolchain.sh` (Nix `68a64b21…`, `/home/ubuntu/taalas-research/yosys-nix`, `xc7a200tsbg484.bin`); ran `fpga/p_storage/run_pilot7_p8_seed_sweep.sh` for implementation seeds **7, 13, 29** × six families at P=8. **Measured_eda (nextpnr-timed):** INIT-P and INIT-S on all three seeds pass `verify_ooc_datapath.py` and `verify_ooc_init.py`, route cleanly (e.g. seed 7 INIT-P **200.84 MHz**, INIT-S **212.90 MHz**; 64 `weight_init_leaves` each). **Failed (honest receipts):** LOGIC, LUTRAM, BRAM, FREE fail the post-synth datapath gate or Yosys BRAM mapping (constant-folded probe tops under `flatten+abc9`; BRAM `no valid mapping found for memory` at P=8). Committed 18 receipts under `results/p_storage_P8_*_s{7,13,29}_pilot7_p8_main.json` and per-seed summaries `results/pilot7_p8_ooc_summary_s*_pilot7_p8_main.json`. RTL fix: trit-linear wrapper Yosys parse (`explicit_init.py` L-76). CI: `eval/test_ooc_datapath.py`, `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`.

## 2026-12-21 — OOC post-synth datapath gate (Codex P0 #3, PR #64, ADR-074, L-75)

Added `fpga/p_storage/verify_ooc_datapath.py` (handshake/RAM/MAC/INIT-leaf checks on Yosys JSON), wired into `run_storage_width.sh` and `write_receipt.py`, fixed `pilot7_summary.py` to use `weight_init_leaves` instead of total `LUT6` for INIT-S; `eval/test_ooc_datapath.py` in CI. **Simulated** fixtures only; no box re-sweep in this change.

## 2026-12-20 — PILOT7 P=8 INIT-P/S OOC primitive fix (ADR-070, L-71)

Cloud agent remeasured PILOT7 on openXC7 (Yosys 0.72, `xc7a200tsbg484.bin`): `write_synth_ys.py` uses `read_verilog` + `WEIGHT_STORAGE_YOSYS_OOC`/`WEIGHT_STORAGE_YOSYS_PRIM`, dual Xilinx libs, and Nexys `begin:map_luts` / `abc -lut 6`; post-synth `verify_ooc_init.py` checks macro-slice `weights.hex` digest. **Measured_eda:** INIT-P **64** `LUT6_2` leaves (236.41 MHz nextpnr on `u_unit.clk`), INIT-S **112** `LUT6` leaves (226.35 MHz); LUTRAM/BRAM/LOGIC unchanged from PR #62; FREE still `timing_unverified` (no interior paths). Committed receipts `results/p_storage_P8_*_s1_pilot7_c6.json` and `results/pilot7_p8_ooc_summary.json`.

## 2026-12-20 — Cloud PILOT7 P=8 openXC7 six-family OOC (measured_eda subset)

Cloud agent on `cursor/pilot7-ooc-sweep-7658`: installed openXC7 via `fpga/restore_box_toolchain.sh` (Nix pin `68a64b21…`, Yosys 0.72 `read_slang`, `xc7a200tsbg484.bin`); passed `fpga/p_storage/pilot7_preflight.sh` (RAMB18E1 on M0 macro slice); ran PILOT7 `run_storage_width.sh` for `init_p`, `init_s`, `logic_inferred`, `dist`, `bram`, `free` at P=8 with receipts under `results/p_storage_P8_*_s1_pilot7_c6.json` and summary `results/pilot7_p8_ooc_summary.json`. **Measured_eda:** LUTRAM, BRAM, LOGIC, and INIT-S routed (nextpnr post-route fmax on `u_unit.clk`); FREE routed after `weight_free_read_p` addr-width fix. **Failed / censored:** INIT-P (and INIT-S leaf inventory) **mapping_failure** — Yosys `flatten+abc9` collapsed explicit INIT storage to ~3 LUTs (expected 64+ LUT6_2 for INIT-P); follow-up uses Nexys-style `begin:map_luts` in `write_synth_ys.py` (ADR-069, L-70). Scratch under `runs/fpga/` gitignored.

## 2026-12-20 — Codex P0 defects A+B (streaming MAC + six-family OOC) (#59)

Cloud agent fixed `weight_unit_p` in-flight `req_ready` gating (defect A; L-68), added `weight_unit_b2b_tb` CI at P=8, extended `emit.py` / `weight_unit_p` `STYLE` for `init_s`, `logic_inferred`, and `free` (using `weight_free_read_p`), cleaned INIT primitive emission nets, corrected `pilot7_preflight.sh` source closure, and mapped PILOT7 C6 to `free` in `eval/s0_matrix.py`. **Simulated** evidence: `eval/test_weight_storage_p.py` (Verilator back-to-back + `--lint-only` on all six OOC families). ADR-067. No box EDA.

## 2026-12-20 — S0 E15 `model_accuracy_s0.json` refresh after paired Q16 fix (#58)

Cloud agent re-ran `python model/s0_evaluation.py` on the frozen TinyStories revision `f54c09fd…`, manifest digest `90e0b40c…`, and primary checkpoint `ead5edb…` / `weights.hex` digest `964fe29f…`. Committed `results/model_accuracy_s0.json` now reports **measured_software** paired Q16−integer ΔBPC −0.0004285 on 32 strided windows (replacing the stale unpooled −0.0863 headline), plus story-grouped bootstrap seed 9001 with 10 000 draws. `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`, and `model/test_s0_evaluation.py` pass locally. No `fpga/` edits; no box EDA.

## 2026-12-21 — Codex P0 #4 protocol v2 Yosys + multi-token UART (ADR-077)

Cloud agent on `cursor/protocol-v2-yosys-uart-084a`: refactored `taalas_protocol_v2.sv` for Yosys-friendly task packing, combinational multi-token `P_FEED`, `argmax_vec_last`, `REC_GENID` on generation vectors, Nexys `UART_CPB`, and `chip_core` counter/AXI hooks; expanded `fpga/test_protocol_v2_uart.py` (physical `uart_tx`, prompt lengths 1/2/8/32, `n_gen>0`, lane-31 logits, counters). **Simulated:** `fpga/test_protocol_v2_uart.py`, `eval/test_protocol_v2.py` (includes argmax-last reference), `eval/test_nexys_board_constraints.py`, `eval/test_box_queue.py`; Yosys 0.33 elaboration of `taalas_protocol_v2` on the cloud VM. No box EDA.

## 2026-12-20 — Protocol v2 UART Verilator CI (#61, ADR-068)

Cloud agent merged `origin/main` (#57–#60) into `cursor/protocol-v2-complete-605b`, finished `taalas_protocol_v2` multi-record TX, and closed Codex P0 defect D: `SIM_TX_TAP` FIFO + harness frame assembly, `P_TX` pending-frame queueing, and a second VERIFY→BENCHMARK exchange in one sim session without reset. **Simulated** (cloud VM): `fpga/test_protocol_v2_uart.py`, `eval/test_protocol_v2.py`, `eval/test_nexys_board_constraints.py`. No box EDA; Nexys route not inspected.

## 2026-12-20 — Codex P0 #5 receipt integrity and Track C freeze (ADR-072, L-73)

Cloud agent on `cursor/receipt-integrity-track-c-3a17`: added `eval/experiment_integrity.py` (`config_digest`, hashed tools/inputs, computed `fit_eligible`, PILOT7 pruned-arm rejection); split `pack_completed` from synthesis in `fpga/p_storage/write_receipt.py`; immutable receipt destinations; fixed `fpga/vivado/s0_filesets.py` (**LOGIC→`logic_inferred`**, **INIT-S→`p_storage_init_s_P*`** tops, non-null `clock_constraints`); frozen Track C matrix + fixture figure templates under `eval/track_c/` and `paper/figures/track_c_templates/`. Re-stamped `results/p_storage_P8_*_s1_pilot7_c6.json` (INIT-P/S `fit_eligible: true`; LOGIC/LUTRAM/BRAM/FREE diagnostic-only) and `results/pilot7_p8_ooc_summary.json`. **Simulated** tests: `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`. No box EDA.

## 2026-12-20 — Codex P0 #1 streaming MAC II=1 (ADR-073, L-74)

Refactored `weight_unit_p` to a single `always_ff` driver set (fixes Yosys multi-driver on `fatal_error` that constant-folded the MAC). Restored true **II=1** accepts under global `advance` via a pipelined ROM/MAC shift register (replacing PR #59 single-in-flight gating). **Simulated** (cloud VM, Verilator): `weight_unit_b2b_tb` 10 000 back-to-back accepts with random `rsp_ready` stalls and reset recovery; smoke P=8 unchanged; static `fpga/p_storage/check_weight_unit_p.sh` (Verilator lint pass; Yosys `check -assert` limited by `read_verilog` on `weight_storage_mem_p.sv` in this image). Scoreboard harness tweaks in `weight_unit_tb.sv` for handshake-aligned queue push.

## 2026-12-21 — Cloud PILOT7 P=4/P=64 openXC7 six-family OOC (implementation seed 7)

Cloud agent installed openXC7 on the VM (`fpga/restore_box_toolchain.sh`, Nix pin `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`), fixed OOC Yosys closure for all six families (ADR-076, L-78), and ran `run_storage_width.sh` for **LOGIC**, **INIT-P**, **INIT-S**, **LUTRAM** (`dist`), **BRAM**, and **FREE** at **P=4** and **P=64** with receipts `results/p_storage_P{4,64}_*_s7_pilot7_c6.json`. **Measured_eda:** every point passed `verify_ooc_datapath.py` (and `verify_ooc_init.py` on INIT arms); all **12** **nextpnr_routed** on `XC7A200T-1SBG484C` (routed fmax **nextpnr-timed** on `u_unit.clk`, 100 MHz OOC constraint). FREE receipts record `fit_eligible: false` (`pilot7_free_timing_unverified`) per ADR-072. Tests: `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`, `eval/test_ooc_datapath.py`, `eval/test_p_storage_synth_ys.py`. Box **unverified**.

## 2026-12-21 — Codex P0 #1 ROM pipeline + E04 streaming regression (ADR-081, L-84)

Cloud agent on `cursor/e04-streaming-regression-7654`: fixed `weight_unit_p` II=1 ROM/MAC alignment (`rom_s2`, `rom_addr` from `rom_s1` only); hardened `weight_unit_b2b_tb` (per-phase failure checks before `bad` reset, stall loop holds requests until accept, `SCHEDULE_IP` scoreboard on `rsp_partial_ip`, E04 parameters); added `weight_unit_ii1_directed_tb` and `eval/test_e04_streaming.py` (Verilator matrix over five PILOT7 families and P∈{4,8,16,32,64}). **Simulated** on cloud VM (Verilator 5.054 via Nix): directed II=1, `weight_unit_b2b_tb` 10k, E04 quick matrix (256 txn, stream phase). No box EDA.

## 2026-12-21 — PILOT7 P=8 RAM primitive gate (`pilot7_ramgate`, seed 7)

Cloud agent on `cursor/pilot7-ram-primitives-5941` fixed Codex P0 #2: OOC `bram`/`dist` no longer synthesize to identical LUT-only netlists. RTL: `weight_storage_bram_aligned_p` for block ROM; `weight_storage_dist_ooc_p` (exps-style distributed 256×32-bit words, word-hex init). Yosys: RAM-preserving `abc` select in `write_synth_ys.py`; dist `-nosrl -widemux 0`. Gate: `verify_ooc_datapath.py` primitive floors + per-cell live-address check on multi-port RAM. **Measured_eda:** `IMPLEMENTATION_ATTEMPT=pilot7_ramgate` at **P=8** seed **7** — all six families pass synth/datapath (INIT arms pass `verify_ooc_init.py`); **nextpnr-timed** route with overuse 0 after SBG484 `CHIPDB` fix (`results/p_storage_P8_*_s7_pilot7_ramgate.json`; e.g. dist **24× RAM64M**, **245.34 MHz**; bram **1× RAMB18E1**, **250.63 MHz**). Tests: `eval/test_ooc_datapath.py`, `eval/test_p_storage_synth_ys.py`, `eval/test_receipts.py`. ADR-080; L-83. Box **unverified**.

## 2026-12-21 — Cloud PILOT7 P=16/P=32 openXC7 six-family OOC (implementation seed 7)

Cloud agent from `main` `b65e4cc`: restored openXC7 via `fpga/restore_box_toolchain.sh` (`/home/ubuntu/taalas-research`, Nix `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`); ran `fpga/p_storage/run_pilot7_p16_p32_sweep.sh` (ADR-076 closure) for six matched families at **P=16** and **P=32**, implementation seed **7**, attempt `pilot7_c6`. **Measured_eda:** all **12** points passed `verify_ooc_datapath.py`, INIT-P/S passed `verify_ooc_init.py`, and **nextpnr-timed** route on `XC7A200T-1SBG484C` (e.g. P=16 INIT-P **195.12 MHz**, P=32 LUTRAM/BRAM **122.31 MHz** on `u_unit.clk`). Receipts `results/p_storage_P{16,32}_*_s7_pilot7_c6.json`. FREE `fit_eligible: false`. `run_storage_width.sh` now runs `emit.py` before the weight-slice hex copy. Tests: `eval/test_receipts.py`, `eval/test_experiment_receipt_integrity.py`, `eval/test_ooc_datapath.py`, `eval/test_p_storage_synth_ys.py`. Tool wall/RSS in receipts **unverified** (no `/usr/bin/time` on cloud VM). Box **unverified**.

## 2026-12-21 — Codex P0 #3/#5 clock XDC and receipt provenance (ADR-078)

Cloud agent fixed `fpga/box_queue/clock_manifest.py` to write `create_clock -period` in nanoseconds (not seconds), taught `fpga/box_queue/route_log.py` to recover `constraint_mhz` from manifest when nextpnr logs `FAIL at inf MHz`, added per-attempt `fpga/p_storage/synthesis_manifest.json` from `write_synth_ys.py` (parsed Yosys RTL paths, live sha256, `git_dirty`), and stopped `run_pilot7_p8_seed_sweep.sh` from forcing receipt overwrites unless `--allow-overwrite`. Corrected ADR-076 width tally (**24** points = 4 widths × 6 families, not 48). **Simulated:** `eval/test_clock_manifest.py`, `eval/test_synthesis_provenance.py`, plus existing receipt integrity tests. No box EDA re-run; committed PILOT7 receipts may retain null per-clock `constraint_mhz` until re-measured (L-80).

## 2026-12-29 — Merge `main` `3236033` (#94/#97) into PR #99; fold ADR-098 into paper

Cloud agent merged `origin/main` after **#94** (E06 Verilator) and **#97** (size-aware ridge **ADR-098**); resolved `docs/status.md`, `docs/decisions.md`. **Paper:** multi-image **29**-row fit, LOO-size CV (**51.99** / **3150** / **22.84** MHz MAE), **7**-workload tournament (mapper still loses to \texttt{always\_bram}), sealed **T32** predictions; \todo PR **#98** reconciled model. **Simulated:** `eval/lint_paper_numbers.py`, `make track-c-pipeline`. Box **unverified**.

## 2026-12-29 — Merge `main` `a8572af` (#90) into PR #99 T16 paper branch

Cloud agent merged `origin/main` after **#90** (E12 Vivado cross-check tooling); resolved `docs/status.md` and `docs/history.md`. **Simulated:** `eval/lint_paper_numbers.py` pending CI.

## 2026-12-29 — Paper clarifies OOC tops as storage+MAC integrated units

Manuscript `paper/track_c/main.tex`: every `*_clean_v1` cohort uses top `p_storage_{family}_P{p}` (`weight_unit_p` + `ternary_mac_p`); threats reframed vs storage-only OOC; T16 P=8 BRAM critical path **4.39** ns (**~54%** routing, unit→MAC) from receipt census; nextpnr re-place determinism noted (**measured_eda**).

## 2026-12-29 — Track C long paper T16 + ten-seed fold (post #86 `38dde22`)

Cloud agent on `cursor/t16-paper-fold-58b9` from `main` **`38dde22`** (#86 squash): folded PR **#93** seed10 tooling/receipts (ADR-097, **50/50** measured\_eda corners) and T16 **`t16_clean_v1`** narrative into `paper/track_c/main.tex` — routed fmax table, ridge blind extrapolation (BRAM fmax MAE **~18.5** MHz vs **71–112** MHz other families on **25** holdout rows), `table_seed10_replication.tex` (PILOT7 P=8 BRAM **173.4–243.4** MHz, median **220.8** MHz). Removed T16 `\todo{}`; T32 / T2 seeds 13/29 / Nexys todos remain. **Did not** cite PR **#94** consumer-integration numbers (honesty review). **Simulated:** `eval/lint_paper_numbers.py`, `eval/test_track_c.py`, `eval/test_seed_replication.py`, `make track-c-pipeline`. Box **unverified**.

## 2026-12-29 — Ten-seed near-crossover fmax replication (ADR-097, L-135–L-136)

Cloud agent on `cursor/seed10-replication-ecbe` from `main` `b73e252`: restored openXC7 on cloud VM; ran `fpga/p_storage/run_seed10_replication_sweep.sh` for seeds **1/2/3/5/11/17/23** plus **13/29** T2 top-up on five near-crossover corners (`eval/track_c/near_crossover.py`). **Measured_eda (nextpnr-timed):** **50/50** receipts, `wire_overuse==0`; PILOT7 P=8 BRAM ten-seed min/median/max **173.40/220.80/243.37** MHz; report `results/seed_replication_report.json`. **Simulated:** `eval/test_seed_replication.py`. Folded into T16 paper PR on branch `cursor/t16-paper-fold-58b9` before #93 merge.

## 2026-12-29 — Rebase PR #90 onto `main` `38dde22` (PR #86 paper + Vivado E12)

Merged `docs/status.md` / `docs/history.md` with long-paper **#86** pointers and E12 Vivado docs; no Vivado install retry.

## 2026-12-29 — Merge main into PR #86 (post #67/#87; pre-T16 paper fold)

Cloud agent merged `origin/main` (`b5fc3ad`, T16 receipts + ADR-095 Nexys cap) into `cursor/fccm-paper-draft-58b9`; resolved `status.md`, `decisions.md`, `lessons-learned.md`, `tournament.py` (LaTeX `\%` escapes), `main.tex` (kept structured tournament sections). T16 manuscript narrative deferred to follow-up after #86 lands.

## 2026-12-29 — PR #86 long paper merge main (audit b0b095c) + tournament reframe

Cloud agent on `cursor/fccm-paper-draft-58b9`: merged `origin/main` (ADR-096, audit doc); folded `eval/track_c/tournament.py` and pipeline hook from open PR #87. **Paper** (`paper/track_c/main.tex`): T2 **29/30** @ 100 MHz OOC, **14**-row calibration fit, nine-scenario blind tournament---mapper does **not** beat `always_bram` on median bounded loss (e.g.\ **16.5\%** vs.\ **0\%** mapper regret at 200 MHz / 0\% BRAM preconsume on holdout); contribution reframed as characterization + calibrated predictor, not mapper superiority. **Simulated:** `eval/test_track_c.py` (10 cases), `eval/lint_paper_numbers.py`, `make track-c-pipeline`. Box **unverified**.

## 2026-12-29 — Rebase PR #90 onto `main` `b5fc3ad` (PR #95 T16 + Vivado E12)

Merged `docs/status.md` / `docs/lessons-learned.md` (**L-95** T16 LOGIC + **L-125** Vivado installer); no Vivado install retry.

## 2026-12-29 — Rebase PR #90 onto `main` `19a71c3` (PR #67 Nexys + Vivado E12)

Merged `docs/status.md` with cloud Nexys **ADR-084**/**ADR-095** stop state (**L-88**/**L-89**) and E12 Vivado pointers; stripped accidental merge markers from `fpga/cloud_nexys_toolchain_install.sh` on main. No Vivado install retry.

## 2026-12-29 — Rebase PR #90 onto `main` `1818a75` (#87 tournament + #89/#92 + Vivado E12)

Merged doc pointers for ADR-089/093/094/096 and L-105/125/130/131 in `docs/status.md`, `docs/decisions.md`, and `docs/history.md`; no Vivado install retry (AMD auth unchanged).

## 2026-12-29 — Rebase PR #90 onto `main` `b0b095c` (#89 + #92 + Vivado E12)

Merged doc pointers for ADR-093/094/096 and L-125/130 in `docs/status.md` and `docs/decisions.md`; no Vivado install retry (AMD auth unchanged).

## 2026-12-28 — Adversarial artifact audit (Track C / `t2_clean_v1` / `pilot7_clean_v1`)

Cloud agent on `cursor/adversarial-artifact-audit-3cce`: [docs/audit/2026-12-audit.md](audit/2026-12-audit.md). **Pass:** `weights.hex` digest `964fe29f…`, S0 integer BPC 1.57312, receipt integrity + Track C pipeline + paper lint on fresh VM. **Blocking:** T2 P64 logic `timing_miss` vs “30/30 @ 100 MHz” status; Verilator 5.020 II/streaming tests fail off-CI. **Incomplete:** measured-EDA receipt replay (openXC7 Nix build in progress). Track C gate now drops `timing_met=false` from calibration (14 rows). ADR-096, L-140–L-142. Added `scripts/audit_static_checks.sh`.

## 2026-12-28 — E12 Vivado cross-check pilot tooling (ADR-093, L-125)

Cloud agent on `cursor/vivado-crosscheck-e12-a5bc` from `main` `637e7df`: added headless Vivado install script (`fpga/vivado/install_vivado_standard.sh`, Artix-7-trimmed config), E12 OOC batch driver (`fpga/vivado/run_e12_ooc_crosscheck.sh`), report parser, `eval/vivado_crosscheck.py` + tests, T16 openXC7 subset driver `fpga/p_storage/run_t16_clean_p8_p32.sh`, and manifest `--image` for T2/T16. **Blocked:** AMD unified web installer `.bin` requires authenticated download; no `vivado` binary on VM this pass. **Simulated:** `eval/test_vivado_crosscheck.py`. openXC7 **T16** P8/P32 receipts **unverified** (toolchain not restored on this pass). Comparison table: `results/vivado_e12_crosscheck_summary.json` (openXC7-only rows until Vivado runs).

## 2026-12-28 — PILOT7 clean six-family OOC width sweep (`pilot7_clean_v1`, seed 7)

Cloud agent from `main` `e196bbb`: restored openXC7 via `fpga/restore_box_toolchain.sh` (`/home/ubuntu/taalas-research`, Nix `68a64b21…`, Yosys 0.72, `xc7a200tsbg484.bin`); ran **30** OOC corners (P∈{4,8,16,32,64} × six matched families) with `S0_IMAGE_ID=PILOT7`, `S0_PARTITION=development`, `IMPLEMENTATION_SEED=7`, `IMPLEMENTATION_ATTEMPT=pilot7_clean_v1`, `CLK_NS=10`, parallelising by P on the cloud VM (3-wide). **Measured_eda (nextpnr-timed):** every point passed `verify_ooc_datapath.py`, INIT-P/S passed `verify_ooc_init.py`, real RAMB on `bram` and distributed RAM on `dist`, `wire_overuse=0`, `period_ns=10.0`, and ADR-079 census fields on committed receipts. FREE routes with `fit_eligible: false`. Driver added: `fpga/p_storage/run_pilot7_clean_sweep.sh`. Receipts: `results/p_storage_P{4,8,16,32,64}_*_s7_pilot7_clean_v1.json`. Box **unverified**.

## 2026-12-28 — PILOT7 clean OOC replication seeds 13 and 29 (`pilot7_clean_v1`)

Cloud agent on `cursor/pilot7-clean-seeds-9502` from `main` `e196bbb`: restored openXC7 (`fpga/restore_box_toolchain.sh`, Nix `68a64b21…`, `/home/ubuntu/taalas-research/yosys-nix`, 16 GiB swapfile); ran `SEEDS="13 29" PARALLEL_JOBS=2 fpga/p_storage/run_pilot7_clean_v1_sweep.sh` for six matched families at P∈{8,16,32} (`S0_IMAGE_ID=PILOT7`, `S0_PARTITION=development`, `IMPLEMENTATION_ATTEMPT=pilot7_clean_v1`, `CLK_NS=10`). **Measured_eda (nextpnr-timed):** all **36** receipts pass `verify_ooc_datapath.py`, INIT-P/S pass `verify_ooc_init.py`, `eval/test_experiment_receipt_integrity.py`, `wire_overuse == 0`, ADR-079 census fields, ADR-080 RAM primitives, ADR-078 clock/provenance. FREE `fit_eligible: false`. Committed `results/p_storage_P{8,16,32}_*_s{13,29}_pilot7_clean_v1.json` and P=8 summaries `results/pilot7_p8_ooc_summary_s{13,29}_pilot7_clean_v1.json`. Sweep log wall **unverified** (~42 min end-to-end on cloud VM; per-step peak RSS **unverified**). Box **unverified**.

## 2026-12-29 — S0 T16 `t16_clean_v1` OOC sweep + Track C blind size holdout (ADR-087, L-95)

Cloud agent on `cursor/t16-clean-sweep-0bb6` from `main` `637e7df`: restored openXC7 (`fpga/cloud_nexys_toolchain_install.sh`, Nix `68a64b21…`, `/home/ubuntu/taalas-research/yosys-nix`, 16 GiB swap); `PARALLEL_JOBS=2 fpga/p_storage/run_t16_clean_sweep.sh` for **T16** `b0_q` 128×128 (`logical_trits_sha256` `858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8`). **Measured_eda (nextpnr-timed):** **30/30** receipts `results/p_storage_P{4,8,16,32,64}_{family}_s7_t16_clean_v1.json` — `partition=holdout_size`, `wire_overuse=0`, INIT/datapath gates, ADR-080 RAM on `bram`/`dist`; LOGIC fixed mid-run via readmemh ROM (L-95). Receipt span **~1.93 h** wall (2026-12-29T00:13:17Z–02:09:16Z); full cloud VM session including Nix toolchain build **unverified** (~3–4 h wall). **Projected:** Track C ridge (T2 calibration **15** rows) blind on **25** T16 non-FREE rows — per-family MAE (observed **measured_eda**, predicted **projected**): `init_p` LUT/FF/BRAM/Fmax **154/1757/0.73/197**; `init_s` **1208/1757/0.73/174**; `logic_inferred` **576/1753/0.72/187**; `dist` **2084/2195/0.67/163**; `bram` **89/88/0.23/23** (LUTX / slice_ffx / ramb36_equiv / MHz). Output `paper/track_c/generated/t16_holdout_size_blind.json`. **Simulated:** `eval/test_track_c.py`, receipt integrity tests. Box **unverified**.

## 2026-12-29 — T16 E06 Verilator (slim PR; ADR-091, L-115–L-119)

Cloud agent on `cursor/t16-consumer-integration-d387`: **simulated** `eval/test_t16_consumer.py` (Verilator, P∈{8,32,64}, seed 7). Dropped redundant **18** `t16_consumer_v1` measured_eda receipts (duplicate netlist of `t16_clean_v1` on `main`, L-118). Added `physical_census.critical_path_owner` → `critical_path_breakdown.cp_owner` on routed receipts (**142** backfilled). Documented **O-01** LOGIC datapath gate flake (L-119). Box **unverified**.

## 2026-12-28 — S0 T2/T16 trained images and first `t2_clean_v1` OOC sweep (ADR-083, L-86)

Cloud agent on `cursor/s0-t2-calibration-acf9` rebased onto `main` `59e1b7f`: trained-image slices in `fpga/p_storage/memory.py` (`emit.py --image t2|t16`; T2 primary `b0_k` 16×128, `logical_trits_sha256` `0bc84773c25f990ad19e742083b28ccc638ab65ca353af1106e979f144f7adf2`, trained zero fraction **0.314** from checkpoint decode — **measured_software**, not synthetic 0.33); `eval/s0_matrix.py` partition helpers; INIT gate uses image trit hex; driver `fpga/p_storage/run_t2_clean_sweep.sh`. **Measured_eda** (cloud openXC7, Yosys 0.72 Nix, `xc7a200tsbg484`, seed **7**, `CLK_NS=10`, attempt `t2_clean_v1`): **30/30** receipts `results/p_storage_P{4,8,16,32,64}_{family}_s7_t2_clean_v1.json` — datapath + INIT gates, `wire_overuse=0`, **nextpnr-timed** fmax on `u_unit.clk`; `fit_eligible=true` only for calibration widths P∈{8,32,64} (15 rows). Tool wall/RSS in receipts **unverified** (no `/usr/bin/time` on cloud VM). **Simulated:** `eval/test_s0_images.py`, existing receipt tests. Box **unverified**.

## 2026-12-28 — Nexys fallback board flow for FCCM Track B (ADR-092, L-120)

Cloud agent on `cursor/nexys-fallback-board-evidence-99fd` from `main` `637e7df`: added `fpga/nexys_fallback/` (T16/P16 primary, T2/P8 shrink contract) with `nexys_fallback_board` + on-chip golden MAC checker, `fpga/constraints/nexys_fallback.xdc`, `fpga/cloud_nexys_toolchain_install.sh`, host `nexys_fallback_program.sh` / `nexys_fallback_uart_check.py`, and **simulated** `eval/test_nexys_fallback.py`. OpenXC7 place/route/bitgen on this VM **unverified** unless `restore_box_toolchain.sh` completes; no **measured_board** UART capture.

## 2026-12-29 — Nexys fallback T16 P=16 storage OOC routes + bitstreams (ADR-092, L-121)

Cloud agent on `cursor/nexys-fallback-board-evidence-99fd`: openXC7 install completed on VM (`yosys-nix` + SBG484 chipdb). **Measured_eda** T16 P=16 seed **7**, `CLK_NS=40`: OOC `p_storage_{bram,init_s}_P16` legal routes (`wire_overuse=0`), nextpnr-timed fmax **198.29 MHz** (BRAM) and **140.61 MHz** (INIT-S), bitstreams sha256 `69c97de5…` / `c3f3d8e7…` from `routed.fasm` (storage tops only). Receipts `results/nexys_fallback_t16_p16_{bram,init_s}.json` labelled **storage-only** with `storage_reference` to `results/p_storage_P16_*_s7_nexys_fb.json`. Driver `fpga/nexys_fallback/run_ooc_storage.sh`. No **measured_board** UART capture.

## 2026-12-29 — L-121 checker JSON export fix + checker P&R started (ADR-092)

Merged `main` into `cursor/nexys-fallback-board-evidence-99fd`. **L-121 fix:** drop OOC `top_*` from checker Yosys closure; `chparam` before `hierarchy -check`; single-pass `hierarchy -purge_lib` + `write_json -noscopeinfo` (no `write_verilog` re-import); `verify_checker_netlist.py`; LED pins on `status_led[7:0]` in `nexys_fallback.xdc`. **Simulated:** `eval/test_nexys_fallback.py`. **Measured_eda:** T16 P=16 BRAM checker synth+JSON gate pass (`chip.json` **22,992,555** bytes, 17 modules); nextpnr router2 seed **7** legal route **in progress** (`runs/fpga/nexys_fallback/t16_p16_bram/`). INIT-S checker **unverified** pending BRAM completion.

## 2026-12-29 — T32 sealed OOC grid implementation seed **13** (`t32_clean_v1`)

Cloud agent on `cursor/t32-seed13-sweep-da50` from `cursor/t32-sealed-holdout-6209`: **30/30** **measured_eda** receipts under `sealed/t32_clean_v1/seed13/` (`manifest_sha256` `9f6f66f68b179927498aae159f02e6de2ca9d7baf23c7d23b6087a7ad04056f5`); driver `RECEIPT_DIR=sealed/t32_clean_v1/seed13 SEEDS=13 PARALLEL_JOBS=2 fpga/p_storage/run_t32_clean_v1_sweep.sh` after `fpga/restore_box_toolchain.sh` (openXC7 `68a64b21…`, Yosys 0.72 Nix, `xc7a200tsbg484`, `CLK_NS=10`). **25** corners **nextpnr-timed** route with `wire_overuse=0`; **5** `logic_inferred` **datapath_pruned** at every P (Yosys BRAM inference; failure receipts per gate, no scoring). `logical_trits_sha256` `a9775f6…` on all rows; partition `holdout_size`. Sweep script: optional `RECEIPT_DIR` override + `xargs -P` when GNU `parallel` is absent. Wall/RSS **unverified** on cloud VM. **Simulated:** `eval/test_experiment_receipt_integrity.py`. No Track C scoring.

## 2026-12-28 — T32 `b1_gate` emitter and sealed `t32_clean_v1` holdout drivers (ADR-090, L-110)

Cloud agent on `cursor/t32-sealed-holdout-6209`: **T32** trained slice `b1_gate` 128×256 (N=32 768, `logical_trits_sha256` `a9775f6ba8390dd8eb3251345cebb8b626084ca629af54b6e907a926969172fa`, controller `weights.hex` `964fe29f…`) in `fpga/p_storage/memory.py` with `emit.py --image t32`; partition **`holdout_size`** for all widths; receipts directory `sealed/t32_clean_v1/` + `write_sealed_manifest.py`; drivers `run_t32_pilot_routes.sh` (six corners) and `run_t32_clean_v1_sweep.sh` (P grid × seeds 7/13/29); `fpga/cloud_nexys_toolchain_install.sh` (openXC7 pin `68a64b21…`). **Measured_eda** pilot (six corners, seed **7**): **5/6** routed (`wire_overuse=0`, **nextpnr-timed**); **1/6** `P32` `logic_inferred` **datapath_pruned** (Yosys mapped behavioral ROM to **RAMB36**, gate rejects). Receipts + `manifest_sha256` `7e1bf95a171bb554…` in `sealed/t32_clean_v1/`. After pilot: **12** sealed receipts (seed **7** through P=4/P=8 pilot corners plus P=4 grid); manifest `b4ec0dc8…`; **2** LOGIC datapath failures. Full **90**-corner sweep **running** on cloud (VM-hours **unverified**, no GNU `time`). **Simulated:** `eval/test_s0_images.py`. No model scoring on sealed cohort.

## 2026-12-29 — T32 seed-7 parallel sweep + per-seed sealed layout (ADR-090 amend, L-111)

Same branch/PR **#91**: restricted cloud sweep to **seed 7** only (`run_t32_seed7_sweep.sh`, `PARALLEL_JOBS=4` from `t32_parallel_jobs.sh` at ~14.7 GiB MemAvailable); seeds **13**/**29** documented for `sealed/t32_clean_v1/seed13/` and `seed29/` on sibling VMs. `write_sealed_manifest.py` gains per-subdir manifests and `--combine`; `commit_sealed_seed7.sh` auto-commits new receipts. **LOGIC** `datapath_pruned` recorded as infeasible/excluded (no synthesis hacks). **Measured_eda** seed **7** grid complete: **30/30** receipts, **25** routed, **5** `logic_inferred` `datapath_pruned` (every P); manifest `70ae109b…`.

## 2026-12-29 — Merge `main` into T32 holdout PR #91; uniform `seed7/` layout

Reconciled PR **#91** with `main` after PRs **#96**/**#100** landed seeds **13**/**29**; moved seed **7** receipts from cohort root to `sealed/t32_clean_v1/seed7/`; combined manifest **90/90** (`manifest_sha256` `e327b64a…`). Seed **7**: **25** routed, **5** `datapath_pruned`. No Track C scoring on sealed JSON.

## 2026-12-29 — Merge `main` **`689f7f7`** (PR **#99** paper fold) into PR #91

Merged current `main` into `cursor/t32-sealed-holdout-6209`; resolved docs conflicts (T32 **90/90** sealed + Track C **ADR-099**); kept `paper/track_c/main.tex` from `main`. No scoring on `sealed/t32_clean_v1/` receipts.

## 2026-12-29 — T32 sealed holdout OOC seed **29** grid (`t32_clean_v1`, ADR-090, L-112)

Cloud agent on `cursor/t32-seed29-sweep-8efd` → PR **#100** into `cursor/t32-sealed-holdout-6209`: `fpga/restore_box_toolchain.sh` then `fpga/p_storage/run_t32_seed29_sweep.sh` (`RECEIPT_DIR=sealed/t32_clean_v1/seed29`, `PARALLEL_JOBS=1`). **Measured_eda** **30/30** receipts; **24** routed (`wire_overuse=0`), **1** `P64` INIT-P `timing_miss`, **5** `logic_inferred` **datapath_pruned**. `manifest_sha256` `07938cfcb9a6169a…`. **L-112**: `${RECEIPT_DIR:-…}` override; GNU `parallel` column bug at `-j1` avoided via `xargs -P`. No Track C scoring. Peak RSS **unverified**.

## 2026-12-29 — T2 t2_clean_v1 seeds 13/29 + Track C trimmed ridge (ADR-086, L-90)

Cloud agent on `cursor/t2-seeds-track-c-trim-acf9` from `main` `637e7df`, rebased onto current `main`: ran `PARALLEL_JOBS=3 fpga/p_storage/run_t2_clean_v1_sweep.sh` for seeds **13** and **29** (full P∈{4,8,16,32,64}×six families). **Measured_eda (nextpnr-timed):** **60** new receipts + **30** seed **7** → **90/90** `results/p_storage_P{4,8,16,32,64}_{family}_s{7,13,29}_t2_clean_v1.json`; datapath + INIT gates, `wire_overuse=0`. Track C forward grouped-CV feature selection on **45** calibration rows (5 non-FREE families ×3 seeds ×3 widths); refit trimmed **6**-feature ridge; blind **projected** pooled MAE LUT **85.8** vs full **353.8**, fmax **12.42** vs **13.24** MHz on **30** holdout rows. T2 seed fmax swing table `paper/track_c/generated/seed_variance_t2_clean_v1.json`. **Simulated:** `eval/test_track_c.py` (11 cases). Tool wall/RSS **unverified**. Box **unverified**.

## 2026-12-29 — Merge `main` into PR #88 (Nexys fallback + paper fold)

Cloud agent merged `origin/main` (`689f7f7`, PR **#99** paper fold + T32 PR **#91** sealed **90/90**) into `cursor/nexys-fallback-board-evidence-99fd`; union docs (T32, Track C ADR-099, Nexys Track B). BRAM checker nextpnr on VM left running. **Simulated:** `eval/test_nexys_fallback.py`.

## 2026-12-28 — Track C mechanism census, regime figure, modeled reservations (ADR-094, L-130)

Merged on `main` as PR **#89** (`b73e252`): `eval/track_c/mechanism.py` (physical rows, $\mathrm{DF}_{\max}$ regime map, BRAM/SLICEM **modeled** reservation sweeps), regime figure + mechanism/reservation LaTeX tables. **Measured_eda:** BRAM minimizes $\mathrm{DF}_{\max}$ at every $P\in\{4,\ldots,64\}$ on merged policy pool; **no** baseline crossover. **Simulated:** `eval/test_track_c.py` (10 cases).

## 2026-12-28 — FCCM Track C long-paper draft and anon CI (ADR-088, L-100)

Cloud agent on `cursor/fccm-paper-draft-58b9`: expanded `paper/track_c/main.tex` to submission-quality first draft; `tools/make_anon_mirror.sh`, `tools/check_track_c_anon_pdf.sh`, CI job `track-c-anon`. **Simulated:** `eval/lint_paper_numbers.py`, `eval/test_track_c.py`.

## 2026-12-29 — Merge main (PR #89) into Track C paper draft PR #86

Cloud agent merged `origin/main` (`b73e252`) into `cursor/fccm-paper-draft-58b9`: integrated mechanism/reservation generated tables and regime figure; manuscript states **no** $\mathrm{DF}_{\max}$ crossover on T2 and that reservations are **modeled** only. Verified arXiv **2611.32288** (`hybrid_bram_lut` in `refs.bib`) against primary listing. **Simulated:** `make track-c-pipeline`, `eval/lint_paper_numbers.py`.

## 2026-12-29 — Ten-seed near-crossover fmax replication (ADR-097, L-135–L-136)

Cloud agent on `cursor/seed10-replication-ecbe`: restored openXC7 on cloud VM; ran `fpga/p_storage/run_seed10_replication_sweep.sh` for seeds **1/2/3/5/11/17/23** plus **13/29** T2 top-up on five near-crossover corners (`eval/track_c/near_crossover.py`). **Measured_eda (nextpnr-timed):** **50/50** receipts, `wire_overuse==0`; PILOT7 P=8 BRAM ten-seed min/median/max **173.40/220.80/243.37** MHz; report `results/seed_replication_report.json`. **Simulated:** `eval/test_seed_replication.py`. PR **#93**.

## 2026-12-28 — Track C blind mapper tournament (ADR-089, L-105)

Cloud agent on `cursor/track-c-tournament-76c8` from `main`: added `eval/track_c/tournament.py` (freeze `tournament_predictions_frozen.json` then score holdout), wired into `make track-c-pipeline` and `paper/track_c/main.tex` tournament tables. **Measured_eda** on **t2_clean_v1** holdout: **15** calibration + **10** blind receipts → **2** workloads (T2 P=4, P=16); λ=**0.1** ridge; mapper picks **bram** on both (oracle **bram**, regret **0**); **does not** strictly beat strongest heuristic (`always_bram`, tied median bounded loss **0**); feasible-recommendation rate **100%**, false-feasible **0%**; seed swing from **pilot7_clean_v1** replication applied to projected fmax feasibility. **Simulated:** `eval/test_track_c.py` (10 cases). No box EDA.

## 2026-12-29 — Tournament refit on 14-row calibration post audit (ADR-096, ADR-089)

Cloud agent on `cursor/track-c-tournament-76c8` merged `main` `b0b095c` (PR #92 audit, ADR-096): calibration excludes T2 P64 `logic_inferred` `timing_miss`; ridge λ=**1.0** on **14** rows (was **0.1** on **15**). Re-ran frozen-bundle tournament. **Measured_eda** baseline (100 MHz / 0% BRAM): mapper median regret **16.48%** (P=4 picks **logic_inferred** vs oracle **bram**, regret **32.95%**); `always_bram` still **0** — mapper **does not** beat strongest heuristic. **225 MHz** scenarios: mapper feasible-rec **0%** (both workloads fail fmax feasibility on mapper pick). **Simulated:** `eval/test_track_c.py`. No box EDA.

## 2026-12-29 — Tournament BRAM-budget and high-fmax scenarios (ADR-089 amend, L-131)

Cloud agent on `cursor/track-c-tournament-76c8` merged `main` `b73e252` (ADR-094 mechanism) and extended tournament with **9** scored scenarios (100/200/225 MHz × 0/25/50% modeled BRAM preconsume) on the same frozen prediction bundle. **Measured_eda** holdout (**2** workloads): plain 100 MHz / 0% — mapper ties `always_bram` (regret **0**, does not beat); 200 MHz / 0% — mapper median regret **7.39%** (P=4 picks **dist** vs oracle **bram**); 200 MHz / 25–50% — feasible-rec rate **50%** (P=16 infeasible for mapper **dist**); 225 MHz — only P=4 has a feasible oracle (**1** workload). Mapper **does not** beat strongest heuristic in any scenario. **Simulated:** `eval/test_track_c.py` (10 cases). No box EDA.

## 2026-12-28 — Track C ridge fit on t2_clean_v1 + PILOT7 seed variance (ADR-085, L-87)

Cloud agent on `cursor/track-c-t2-fit-d58c` from `main` `972b98f`: after PRs **#82–#84** (`pilot7_clean_v1` seeds 7/13/29, `t2_clean_v1` 30 receipts), ran `make track-c-pipeline` — grouped ridge λ=**0.1** on **15** T2 calibration rows (P∈{8,32,64}×5 families); blind holdout **10** rows at P∈{4,16}; `eval/track_c/seed_variance.py` table/figure for PILOT7 replication (measured_eda nextpnr-timed). Fixed holdout receipt gate and prediction denormalization. **Simulated:** `eval/test_track_c.py` (9 cases). No box EDA.

## 2026-12-21 — Track C predictive model, BEL attribution, FCCM figure pipeline (ADR-082, L-85)

Cloud agent on `cursor/track-c-predictive-model-d58c` from `main` `e196bbb`: added `eval/track_c/{receipt_gate,model,attribution,tables,figures,pipeline}.py` with fail-closed calibration fitting (rejects `development`/PILOT7, `historical`, `FREE`, pre-ADR-080 zero-RAMB `bram`/`dist`, and rows without verified `synthesis_manifest` + `routed_physical_bels`); grouped ridge residual estimator and blind evaluator; mapper policy + storage/overhead decomposition from `routed_physical_bels` / `critical_path_breakdown`; `paper/track_c/main.tex` four-page FCCM short with generated tables/figures under `paper/track_c/generated/` (pending banner until `pilot7_clean_v1` and `t2_clean_v1` receipts exist). **Simulated:** `eval/test_track_c.py` (7 cases); `make -C paper anon` and `eval/lint_paper_numbers.py` pass on cloud VM. `make artifact-quick` **unverified** here (missing `python3-venv` / ankhdjet install on this image). No box EDA.

## 2026-12-21 — OOC post-route physical census in receipts (Codex P0 #6, ADR-079)

Added `fpga/p_storage/physical_census.py` and wired `fpga/p_storage/write_receipt.py` so new OOC runs record `resources.yosys_synth_cells`, `resources.routed_physical_bels` (nextpnr utilisation + `routed.json` BEL bindings), and `resources.critical_path_breakdown` alongside legacy `resources.cells_by_type` (L-82). Regression: `eval/test_physical_census.py`, `eval/test_receipts.py`. Committed PILOT7 JSON receipts were not rewritten. Box re-run of `run_storage_width.sh` with census fields is **unverified** on cloud this pass.

## 2026-12-29 — Track C size-aware ridge + T16 tournament (ADR-098)

Cloud agent on `cursor/track-c-size-aware-76c8` from `main` `b5fc3ad` (post–PR #95 T16 **30/30** `t16_clean_v1`): `track_c_ridge_residual_v2` (**13** features ≪ **29** fit rows); multi-image calibration (**14** T2 + **15** T16 @ P∈{8,32,64}); `loo_image_size_cv.json`; preregistered `sealed/t32_clean_v1.json` and `tournament_predictions_t32_sealed.json` (auto-merge scoring when `t32_clean_v1` receipts land). Re-ran 9-scenario tournament on **7** workloads (**35** holdout family receipts): baseline 100 MHz mapper median regret **0** (worst **14.77%** on T2 P=4); **225 MHz** median **7.39%**; mapper does not beat `always_bram`. **Measured_eda** T16 P=64: **init_s 152.18** vs **bram 116.1** MHz. **Simulated:** `eval/test_track_c.py`.

## 2026-12-29 — PR #94 merge with `main` `a8572af`

Rebased `cursor/t16-consumer-integration-d387` onto `main` `a8572af`; single conflict in `docs/status.md` — appended PR **#94** E06 Verilator / `cp_owner` note to `main` **Last updated** line; retained **O-01** open-issues table. No EDA run.

## 2026-12-29 — Track C reconcile PR #97 + #98 on `main` (ADR-099)

Merged `origin/main` (PR **#97** Track C v2) into `cursor/t2-seeds-track-c-trim-acf9` (PR **#98**): single production model with forward grouped-CV feature selection on **64** multi-image calibration rows; **6** features vs **30** blind holdout rows. Re-ran `make track-c-pipeline` on cloud VM — blind pooled MAE (selected) **324.9** LUT / **13.53** MHz fmax; LOO-size both directions; **T32** sealed predictions re-hashed; tournament **7** workloads (`t32_receipt_count=0`). **Simulated:** `eval/test_track_c.py`. ADR numbering: kept **ADR-097** (seed-10 replication) and **ADR-098** (v2); reconciliation is **ADR-099**.

## 2026-12-29 — PR #99 paper fold: `main` ce734aa (ADR-099 reconciled model)

Cloud agent on `cursor/t16-paper-fold-58b9`: merged `main` **`ce734aa`** (PR **#98** landed). Resolved merge conflicts in `docs/status.md`, `docs/decisions.md`, `eval/track_c/{pipeline,tables}.py`. Replaced PR **#98** `\todo{}` in `paper/track_c/main.tex` with ADR-099 numbers (**64**-row fit, **6** features, T2 blind **n=30** MAE **324.9** / **13.53** MHz, LOO **39.42** / **24.42** MHz, T32 bundle **9ad4d4f6…** unscored, 100 MHz tournament median regret **0**); documented honest **45**-row trim (**86.6** LUT MAE, not size-robust). **Simulated:** `make track-c-pipeline`, `eval/lint_paper_numbers.py`, `eval/test_track_c.py`. No box EDA.

## 2026-12-29 — T32 unseal and score (ADR-101, branch `cursor/t32-unseal-score-6209`)

After PR **#91** merged T32 receipts to `main` **`d26ba41`**: committed freeze JSON (`bundle_sha256` `ad7e0db…`, fit anchor `ce734aa`, **zero** T32 calibration rows) and **load-only** scoring (no refit). Honesty fix on PR **#101**: freeze commit follows receipts on `main`; blinding documented as **ce734aa replay** (`eval/track_c/verify_t32_freeze_replay.py` in CI); ephemeral `9ad4d4f…` withdrawn. Scoring: **59** routed `timing_met` rows — LUT **1304.6**, fmax **28.85** MHz; exclusions **15** LOGIC `datapath_pruned`, **1** `timing_miss`, **15** FREE; tournament **12** workloads. **Simulated:** `verify_t32_freeze_replay.py`, `lint_paper_numbers.py`, `eval/test_track_c.py`.

## 2026-12-29 — T32 replay CI hardening (PR #101)

`verify_t32_freeze_replay.py`: fit anchor worktree supplies both `eval/` at `ce734aa` and pinned `results/` at that commit; isolated `PYTHONPATH` / single-thread BLAS; asserts **64**-row calibration pool bytes hash and model digest before bundle check. CI runs the gate immediately after venv install (before train smoke). **CI green** at `4f33837` (7/7).

## 2026-12-29 — Merge `main` **#101** into Nexys fallback PR **#88**

Cloud agent merged `origin/main` **`90bc9c7`** (ADR-101 T32 unseal/replay) into `cursor/nexys-fallback-board-evidence-99fd`; union `docs/status.md` last-updated line. BRAM checker nextpnr left running on VM. **Simulated:** `eval/test_nexys_fallback.py`.

## 2026-12-30 — T16 P=64 INIT-S vs BRAM ten-seed paired replication (ADR-115)

Cloud agent on `cursor/t16-p64-paired-replication-549b`: Codex review §4 experiment **#2** — matched **INIT-S** vs **BRAM** at T16 `b0_q` 128×128, **P=64**, `t16_clean_v1`, ten implementation seeds (ADR-097 set). `fpga/cloud_nexys_toolchain_install.sh` + `run_t16_p64_init_s_bram_seed10.sh` (`PARALLEL_JOBS=2`); **18** new receipts + seed **7** pair unchanged (`858d7fd5…` digest). **Measured_eda:** paired nextpnr-timed $f_{\max}$ median Δ **+2.55** MHz; INIT-S wins **5/10**; Wilcoxon **p≈0.96**; bootstrap 95% CI **[−17.76, +16.34]** MHz — seed-**7** **+36.1** MHz advantage **not** replicated. **Simulated:** `eval/test_t16_p64_paired_replication.py`. L-155 (joblist `sort -u -k3` dropped BRAM jobs on first pass).

## 2026-12-31 — PR #126 merge `main` **8cb89f0** + prospective seal audit (L-156)

Merged `origin/main` **`8cb89f0`** into `cursor/t16-p64-paired-replication-549b` for **#126** (docs conflict union; CI adds `eval/test_t16_p64_paired_replication.py` to `ci/test` storage step). **Prospective v1 seal gate** (`verify_prospective_v1.py`) still fails locally: `slice_lutx` on `('PR16', 4, 'bram', 7)` **1272.24** vs frozen **1152.03** — not stale branch (`41811b1`); **cause:** ADR-115 adds **18** `p_storage_P64_{init_s,bram}_s{seed}_t16_clean_v1.json` files picked up by `load_t16_calibration_fit_rows` → `load_multi_image_calibration_pool` (**82** rows vs freeze-era **64**), refitting ridge before comparing to frozen `predictions_production.json`. No overwrite of PR16 receipts; no gate edit. **Follow-up:** frozen production loader (T16 seed **7** only + **64**-row/`c3e7ef55…` assert in `analysis.py`; `eval/test_frozen_calibration_pool.py`; prospective seal **ok** locally.
## 2026-12-30 — Codex review tournament + balanced model (ADR-102, `main` **13a2097** / PR **#104**)

Cloud agent on `cursor/codex-review-actions-5-6-09de`: implemented codex_fullreview actions **#5–#6** — tournament matched seeds **7/13/29**, bounded-loss denominator repair (missing/infeasible/abstain → loss **1.0**), expanded policy accounting in TeX tables; ridge equation text matches implementation; **57**-row balanced-seed fit with fold-local inner-CV (`balanced_model_sensitivity.json`) beside unchanged historical **64**-row production model and **ad7e0db** T32 freeze. **Measured_eda** tournament baseline: mapper/`always_bram` median bounded loss and regret **0.0** (was **7.4%** finite regret at 225 MHz under all-seed min-fmax). Balanced T2 blind MAE **333.8** / **13.07** MHz vs historical **324.9** / **13.53**; T32 post-hoc diagnostic **1109.4** / **26.34** MHz vs freeze replay **1304.6** / **28.85**. **Simulated:** `eval/test_track_c.py` (14 cases), `make track-c-pipeline`, `lint_paper_numbers.py`, `lint_track_c_manifest.py`.

## 2026-12-30 — Track C prospective_v1 phase-2 seed 13 receipts (ADR-112)

Cloud agent on `cursor/prospective-v1-seed13-a4c4` merged `origin/main` **ef4f6d2**: `fpga/cloud_nexys_toolchain_install.sh` (openXC7 pin `68a64b21…`, `xc7a200tsbg484`); `PARALLEL_JOBS=3` `fpga/p_storage/run_prospective_v1_sweep.sh` with P64 SELECT_FAMILIES deferred (`SKIP_P64_FAMILIES=1`); **P64** `free` only after aborting overlapping P64 routes (L-154). **Measured_eda:** **25/30** receipts under `sealed/prospective_v1/seed13/`; all **25** routed `wire_overuse=0`, partition `holdout_content`, digest `5a00a0a1…032f`; sealed `manifest_sha256` `d26efb9ba91e18055bd29006dd958a1db3873b405991c9f36e9b9d6dabe27cfce5`; `preregistered_manifest_sha256` `5d15413eaaa20cd60e2304ef9e1ba8c0a2f5e6c977aa413f46ddf811e9c6f1f4`. **No scoring.** **Simulated:** `eval/test_experiment_receipt_integrity.py`, `eval/test_s0_images.py`. Remaining **5** P64 family corners: sibling agent.

## 2026-12-30 — PR #119 merge `main` (prospective seed7 + upstream ADR-108/113)

Merged `origin/main` into `cursor/prospective-v1-phase2-seed7-64b5` for **#119**: union docs (`status`, `decisions`, `fpga-flow`); PR16 emitter checks from `main`; regenerated `sealed/prospective_v1/seed7/manifest.json` + `manifest.sha256` via `write_sealed_manifest.py` (**24** receipts unchanged). **#120** may add P64 to the same tree — second lander must rerun the manifest tool for seed **7**.

## 2026-12-30 — Track C prospective_v1 phase-2 seed7 OOC (ADR-112)

Cloud agent on `cursor/prospective-v1-phase2-seed7-64b5` (merge `main` at PR time): openXC7 **PR16** `b1_q` content holdout (`attempt_tag` `pr16_prospective_v1`, `partition=holdout_content`, `CLK_NS=10`, mirror `t16_clean_v1`). Drivers `run_prospective_v1_seed7_sweep.sh` / `run_prospective_v1_seed7_resume.sh` (`SKIP_WIDTHS_P=64`). Sealed **24** receipts under `sealed/prospective_v1/seed7/` + `manifest.json`, `manifest.sha256`, `preregistered_manifest.sha256` (`5d15413e…1f4`). Rollup: **routed=24**, **timing_met=24**, **scoring_denominator_eligible=12**, **excluded=12** (`storage_style_not_select`×4, `datapath_gate`×8). **P64** six corners farmed to helper. Logs `logs/prospective_v1_seed7*.log` (wall/RSS **unverified**). **No prediction read; no MAE.**


## 2026-12-30 — LOGIC diagnosis, exclusion sensitivity, equiv matrix (ADR-103)

Cloud agent on `cursor/logic-diagnosis-equiv-678b`: closed **O-01** — T16 LOGIC flake was pre-L-95 inline case ROM **RAMB36** inference, not seed variance; `results/logic_synth_diagnosis.json` lists **45** T32 LOGIC `datapath_pruned` receipts (**4× RAMB36E1** in Yosys) vs **5** routed T16 LOGIC rows with **datapath_gate_ok`. Banked LOGIC emitter (**1024** words/bank) + shallow-$D_w$ case ROM (ADR-103); probe cohort `t32_logic_banked_v1` **pending** openXC7 replay. `logic_exclusion_sensitivity.json`: T32 MAE **1304.6** / **28.85** MHz unchanged excl. LOGIC (never in **59** scored rows). `functional_equivalence_coverage.json`; `eval/test_t32_consumer.py`. **Simulated:** `eval/test_logic_bank_emit.py`.

## 2026-12-30 — PILOT7 P=8 BRAM vs LUTRAM paired replication (ADR-104)

Cloud agent on `cursor/pilot7-p8-bram-lutram-paired-77ea`: Codex review §4 matched-family experiment — ten implementation seeds (**1/2/3/5/7/11/13/17/23/29**) on PILOT7 P=8 **BRAM** (existing `pilot7_clean_v1` peers) vs **LUTRAM** (`dist`). Restored openXC7 via `fpga/cloud_nexys_toolchain_install.sh` (pin `68a64b21…`); driver `fpga/p_storage/run_pilot7_p8_bram_lutram_paired.sh` (`PARALLEL_JOBS=2`). **Measured_eda (nextpnr-timed):** **7/7** new LUTRAM receipts, **10/10** pairs; `wire_overuse==0`, `timing_met=true`. Median paired Δ (LUTRAM−BRAM) **+6.88** MHz (bootstrap 95% CI **[-1.80, +24.93]**); Wilcoxon **p≈0.074**; LUTRAM faster **7/10** seeds. Report `results/pilot7_p8_bram_lutram_paired.{json,md}`; stats `eval/track_c/paired_family_replication.py`. **Simulated:** `eval/test_seed_replication.py`. Paper `main.tex` untouched (fold agent). Tool wall/RSS **unverified**.

## 2026-12-30 — LOGIC follow-up: counts, headline sensitivity, banked cohort driver (ADR-105)

Cloud agent on `cursor/logic-sensitivity-banked-cohort-678b` (post-PR **#108**): fixed T32 LOGIC count narrative to **15** total LOGIC `datapath_pruned` rows (**5** $P$ widths per seed × **3** seeds, **90** receipts) in `logic_synth_diagnosis.json` / `eval/logic_synth_diagnosis.py`. Expanded `logic_exclusion_sensitivity.json` — zero fmax/$DF_{\max}$/tournament baseline changes with vs without LOGIC on committed receipts (mapper and `always_bram` median bounded loss **0.0** both arms). Added `run_t32_logic_banked_v1_sweep.sh` + `eval/t32_logic_banked_inventory.py` for post-hoc **`t32_logic_banked_v1`** under `results/` (full **90**-corner grid launched on cloud openXC7; first routed banked LOGIC **P=8** seed **7**: `datapath_gate_ok`, **0** RAMB36, **127.47** MHz nextpnr-timed). **Simulated:** `eval/test_logic_bank_emit.py`.

## 2026-12-30 — prospective_v1 seed 13 manifest regen (**#120** merge **`d65f201`** / **#116**)

Cloud agent on `cursor/prospective-v1-eda-p64-f3e9`: merged `origin/main` (**#116** seed **13** **25** receipts); regenerated all three seed dirs with `write_sealed_manifest.py --preregistered-manifest` (seed **13** **30** receipts; seeds **7**/**29** **29** unchanged file count). `verify_prospective_v1.py` **ok**.

## 2026-12-30 — prospective_v1 seed 7/29 manifest regen (**#120** merge **#119** / **#112**)

Cloud agent on `cursor/prospective-v1-eda-p64-f3e9`: merged `origin/main` at **`5db1ce0`** (**#119** seed **7** partial grid); regenerated `sealed/prospective_v1/seed{7,29}/manifest.json` + `manifest.sha256` (**29** receipts each) and seed **13** (**5** receipts) via `write_sealed_manifest.py`. **No** receipt byte edits.

## 2026-12-30 — prospective_v1 seed 29 manifest regen (**#120** merge **#112**)

Cloud agent on `cursor/prospective-v1-eda-p64-f3e9`: merged `origin/main` after **#112**; regenerated `sealed/prospective_v1/seed{7,13,29}/manifest.json` + `manifest.sha256` with `fpga/p_storage/write_sealed_manifest.py` (seed **29** **29** receipts; seeds **7/13** **5** each). **No** receipt byte edits; `eval/track_c/verify_prospective_v1.py` **ok**.

## 2026-12-30 — Prospective_v1 phase-2 EDA P=64 receipts (ADR-112)

Cloud agent on `cursor/prospective-v1-eda-p64-f3e9` from `main` `38c06af`: openXC7 Nix pin `68a64b2137d6229599ae149f43c8dfa43235cd26`; **PR16** holdout grid **P=64** × five families × implementation seeds **7/13/29** (**15** corners, no FREE). **Measured_eda:** **15/15** `route_completed`, **15/15** `timing_met`, `wire_overuse=0`; sealed paths `sealed/prospective_v1/seed{7,13,29}/`. Wall **4789** s (`PARALLEL_JOBS=4`). Summary `logs/prospective_v1_p64_summary.md`. PR #112 check: seed 29 had no `P64` filenames before this run. **No** preregistered prediction edits; **no** integrity-gate changes.

## 2026-12-30 — Track C prospective_v1 phase-2 scorer (ADR-113)

Cloud agent on `cursor/score-prospective-v1-14ae` from `main` `472fa8b`: added `eval/score_prospective_v1.py` — verifies frozen bundle `ecb0b0c2…`, loads `results/` cohort receipts for **PR16** `pr16_prospective_v1`, reports LUT/fmax MAE (bootstrap 95% CI), per-family MAE, $DF_{\max}$ winner agreement, mapper calibrated bounded regret; `timing_miss` and route failures in `exclusion_reason_counts` (never silently dropped). Makefile target `prospective-v1-score`; CI `eval/test_score_prospective_v1.py` uses **SYNTH_** fixtures only. **No** preregistered bytes changed; **no** real EDA receipts committed. Follow-up: T32 replay gate on GHA (`8886a342…` digest drift, L-147) — prediction-payload equality is the blind contract; `verify_t32_freeze_replay.py` no longer hard-fails digest alone when cells match.

## 2026-12-30 — Track C prospective_v1 phase-1 seal (ADR-106)

Cloud agent on `cursor/prospective-v1-phase1-81b1` from `main` `13a2097`: selected untouched trained projection **PR16** `b1_q` 128×128 (`logical_trits_sha256` `5a00a0a1…032f`, distinct from T16 `858d7fd5…`) under primary `weights.hex` `964fe29f…`; verified zero prior receipts/`git log -S`. **Projected** production + balanced ridge predictions (**75** rows/model) and mapper policy grid (**15** cells, P∈{4,8,16,32,64} × seeds 7/13/29) sealed under `paper/track_c/preregistered/prospective_v1/` (`prospective_bundle_sha256` `ecb0b0c2a186140239bbf895648177d86b97c4c1c95d2a1f9d5d634dfffe3744`). **No EDA** this pass. **Simulated:** `eval/track_c/verify_prospective_v1.py`, `eval/test_track_c.py`.

## 2026-12-30 — ADR-116 prospective_v1 replay atol + explicit compares (PR **#117**)

Extended ADR-116: `verify_prospective_v1.py` uses `compare_production_predictions_to_replay` (exact bundle/manifest/identifiers/cardinality; numeric **`atol=2e-12`** only). Negative test **`eval/test_prospective_v1_verify.py`**. **Simulated:** pytest **2/2**.

## 2026-12-30 — T32 replay: ADR-116 numerically equivalent cross-host contract (PR **#117**)

Merged `origin/main` **4db18d9** (**#120** prospective_v1 receipts). Codex policy: committed freeze stays canonical **c6cfb23b…** / **ad7e0db…** (bundle recomputed from payload); cross-host replay accepts only paired digests **(c6cfb…, ad7e0db…)** or **(8886a342…, 80d22d51…)** with shared rounded-model digest **7da22608…**, all **25** predictions within **2e-12** abs (max observed **1.8189894035458565e-12**), identical baseline policy selections; negative tests + pinned `t32_replay_reference.json`. **Simulated:** `eval/test_t32_replay_contract.py`, `eval/test_track_c.py` (`T32_REPLAY_STRICT_CI=1`). **Measured_ci (matrix run 52857054906 @ `1ce3455`):** **20/20** `contract_ok`; variants **14** canonical / **6** alternate (shards **3,7,9,10,17,18** alternate; **EPYC 7763** on **3,9,10,18**). `ci/test` failed unrelated prospective verify until **145c37f** (L-154).

## 2026-12-30 — T32 replay: parallel matrix + OpenBLAS pin (ADR-116, PR **#117**)

Strict **#118** gate restored (no **#114** relaxation). **Measured_ci (parallel `bookworm`, separate GHA runners):** unpinned **7/20** fail digest **8886a342…** (shards **2,3,6,10,14,18,19**, run **52817425054**); **Haswell** pin **20/20** → **8886…** (**52826187131**); NPY AVX-512 off **15/20** **c6cfb…** with **5/5** fails on **AMD EPYC 7763** (**52828851018**, shards **5,6,8,9,15** logged); **Zen3**+NPY **16/20** **c6cfb…**, **4/4** fails still **EPYC 7763** (**52832400993**, shards **5,11,13,15**). Passing shards use other Azure SKUs (EPYC 9V45/9V74, Xeon 6975P/8370C/8573C). **Honest limit:** committed **c6cfb23b…** not reproduced on EPYC 7763 with pins tried; **20/20 parallel canonical** not guaranteed on `ubuntu-latest` pool. CI: **20** parallel shards, probes + `matrix-summary`; pins in `deterministic_replay_env()` + subprocess. Merged `main` **274e0c8** (**#111**/**#112**). **Simulated:** `eval/test_track_c.py`.

## 2026-12-30 — Mechanism, Pareto, matched-seed timing (ADR-107, PR **#105**)

Merged `main` at **`4db18d9`** into PR **#113**; union docs with **ADR-110** v1 receipts. Codex review **#3**, **#7**, **#8** (**ADR-107**, **#105**): storage-vs-MAC $\mathrm{DF}_{\max}$ decomposition, Pareto slices, matched-seed tables; `paper/track_c/sections/mechanism.tex`. T32 replay gate: **no retries**, single-thread BLAS + `taskset` on CI where applicable. **Simulated:** `eval/test_track_c.py`, `make track-c-pipeline`, `lint_paper_numbers.py`. No box EDA.

## 2026-12-30 — T32 banked LOGIC receipts (`t32_logic_banked_v1`, ADR-110)

Cloud agent on `cursor/t32-banked-logic-receipts-678b`: scoped post-hoc cohort to **15** LOGIC corners (banked emitter alters only `logic_inferred`); aborted mistaken six-family grid. **Measured_eda (openXC7, cloud VM):** **6/15** routed+`timing_met` at **P∈{4,8}** (all seeds); **9/15** honest `datapath_pruned` at **P∈{16,32,64}** (case-ROM path still infers **RAMB36**, L-160). Routed banked LOGIC $f_{\max}$ **106.71–127.47** MHz; LUT **743–5769** vs sealed monolithic LOGIC (**0/15** routed). Receipts `results/p_storage_P{4,8,16,32,64}_logic_inferred_s{7,13,29}_t32_logic_banked_v1.json`; `results/t32_logic_banked_v1_cohort_report.json`. Tool wall/RSS **unverified**.

## 2026-12-30 — T32 banked LOGIC v2 high-P cohort complete (ADR-111)

Cloud agent on `cursor/t32-logic-banked-v2-678b`: readmemh-only LOGIC emitter for $N{>}2048$; **9/9** corners **routed** + **`timing_met`** (**nextpnr-timed**); synth **RAMB36E1=0** on all rows after sequential retries (parallel `PARALLEL_JOBS=4` first pass had emit races — L-159). $f_{\max}$ **107.04–132.29** MHz; `SLICE_LUTX` **6373** / **8415** / **12322** at P=16/32/64. Receipts `results/p_storage_P{16,32,64}_logic_inferred_s{7,13,29}_t32_logic_banked_v2.json`. Tool wall/RSS **unverified**.

## 2026-12-31 — #106 merge `main` **41811b1** (ADR-116 replay contract)

Cloud agent on `cursor/codex-integrity-a1-a5-28e1`: merged **`origin/main`** after **#117** (T32 replay **ADR-116**, dual allowed digest pairs + prospective_v1 **`atol=2e-12`**); docs union with **ADR-109** population corrections; replay gate from `main` only (no local edits).

## 2026-12-31 — Track C population corrections merge `main` **4db18d9** (ADR-109, PR **#106**)

Cloud agent on `cursor/codex-integrity-a1-a5-28e1`: merged **`origin/main`** (**4db18d9**, prospective_v1 receipts union + ADR-112/113); preserved `population_manifest.py`, LOO `train_t2_test_t16` asserts (**n_train=49**, **n_test=25**, zero T16 in fit; BRAM fmax MAE **10.98** MHz, **n=5**), mapper census T2 seed **7**, $\mathrm{DF}_{\max}$ BRAM **365**, tournament **9+3**. Documented that **64**/**57** denominators use `receipt_gate` on committed rows (INIT-P/S included when routed/`timing_met` per pool; no MAE-time re-gate); aligns with **ADR-118** synth INIT **N** fix (#122) without contradicting on-disk receipt status. LOO `train_t2_test_t16` holds **n_test=25** by scoring T16 seed **7** holdout only (excludes ADR-108 P16 paired extra seeds in `holdout_size`). **Simulated:** `eval/test_track_c.py`. T32 freeze untouched (**ad7e0db…**).

## 2026-12-30 — T16 P=16 matched BRAM vs LUTRAM ten-seed replication (ADR-108)

Cloud agent on `cursor/t16-p16-bram-lutram-seed10-d332`: codex_fullreview §4 paired competing-family experiment — **T16** `b0_q` 128×128, **P=16**, `t16_clean_v1`, implementation seeds **1,2,3,5,7,11,13,17,23,29** (ADR-097 set). openXC7 OOC (`fpga/cloud_nexys_toolchain_install.sh`, pin `68a64b21…`, `xc7a200tsbg484`), driver `fpga/p_storage/run_t16_p16_bram_lutram_seed10.sh` (`PARALLEL_JOBS=3`, pre-emit, skip existing seed **7** on `main`). **Measured_eda** **20/20** receipts + paired report (`eval/track_c/paired_family_replication_report.py`). Seed **7** trits match `main` (`logical_trits_sha256` `858d7fd5…`, BRAM fmax **198.29** / LUTRAM **192.72** MHz). Paired Δ (BRAM−LUTRAM) median **+31.22** MHz (bootstrap 95% CI **15.46–47.86** MHz); Wilcoxon **p=0.001953**; BRAM faster on all **10** seeds. Resources seed-invariant (**2049** vs **2910** `SLICE_LUTX`; **1.0** `ramb36_equiv` vs **176** distributed RAM). Sweep wall **3154** s (cloud log); peak RSS **unverified**. **Simulated:** `eval/test_seed_replication.py`, `eval/test_experiment_receipt_integrity.py`. No `paper/track_c/main.tex` edit.

## 2026-12-31 — Merge `origin/main` (**#129**, **#123**) into geometry audit **PR #130**

Merged `origin/main` at **`3427c1c`** into `cursor/geometry-invariance-analysis-5162`; resolved `docs/status.md` (union **Last updated**), kept **ADR-121** geometry work with **ADR-117** / **#123** related-work / **#129** Nexys bash fix from `main`. **Simulated:** CI on push.

## 2026-12-31 — Geometry invariance and copy baseline audit (ADR-121)

Cloud agent on `cursor/geometry-invariance-analysis-5162`: Codex review N5/N8 response — `eval/track_c/geometry_invariance.py` pairs T16 `t16_clean_v1` vs sealed PR16 receipts; post-hoc copy-T16-seed-7 predictor; `explicit_init_attribution()` for INIT-P/S mechanism table. **Measured_eda:** **24/24** non-\texttt{logic\_inferred} exact routed-coordinate matches across seeds **7/13/29** where both images have receipts; P8 INIT-S **2575** LUTX / **166.53** MHz identical T16 vs PR16 seed **7**. **Post-hoc** copy baseline at T16 cal widths reproduces Codex MAE (**27** and **45** row scenarios). **Simulated:** `eval/test_geometry_invariance.py`, `make track-c-pipeline`. No `main.tex` / preregistered / sealed edits.

## 2026-12-31 — Nexys full-flow bash helper fix (**#129**)

Merged on `main`: `fpga/cloud_nexys_full_flow.sh` invokes bash helper scripts with `bash` (not `sh`) so `set -o pipefail` works under Ubuntu dash (ADR footnote in history from **#129**).

## 2026-12-30 — prospective_v1 phase-2 score on sealed cohort (ADR-117)
## 2026-12-31 — Merge `main` **c974295** (**#123**) into **PR #122** (ADR-118)

Union `docs/status.md` after **#123** paper related-work landed on `main`; no code conflict beyond docs. Push to unblock merge once CI green.

## 2026-12-31 — ADR-118 referee scope: T16/T32 uniform INIT sensitivity + clustered bootstrap (PR **#122**)
Cloud agent on `cursor/init-datapath-gate-n-14ae` (stacked on **#121** + `main` **41811b1**): `eval/score_t16_t32_datapath_sensitivity.py` documents historical vs corrected-flag uniform gates — **6** T16 cal-fit INIT rows and **29** T32 holdout INIT scored under `datapath_gate_ok=false` historically; sensitivities at corrected census match row counts (**43** T16 blind, **59** T32 freeze). Prospective scorer: workload-clustered bootstrap CIs (**15** clusters) as primary, row bootstrap secondary; explicit winner denominator **5×3** workloads × up to **5** families. Regenerated `prospective_v1_score*` and sensitivity artifacts. Merged **`main` 8cb89f0** after **#121** landed. **Simulated:** `eval/test_bootstrap_clustered.py`, `eval/test_score_prospective_v1.py`.

## 2026-12-30 — INIT datapath gate N-trits fix + census reeval (ADR-118)

Cloud agent on `cursor/init-datapath-gate-n-14ae`: `write_receipt.py` passes `macro_trits` into `analyze_ooc_datapath`; `eval/datapath_reeval.py` sidecar over PILOT7/T2/T16/T32/prospective (**424** receipts, **70** INIT flips, PILOT7/T2 **0**); POST-HOC `prospective_v1_score_sensitivity_initfix` (**75** scored vs primary **45**). No sealed receipt byte edits. **Simulated:** `eval/test_init_datapath_n_trits.py`.

## 2026-12-30 — prospective_v1 phase-2 score on sealed cohort (ADR-117, merged PR **#121**)

Cloud agent on `cursor/prospective-v1-scorer-sealed-14ae` from **`main` 4db18d9** (post-#112/#116/#119/#120): fixed `eval/score_prospective_v1.py` default receipt discovery (`sealed/prospective_v1/seed{7,13,29}/`, manifest pin verification, **88**-file guard). **ADR-117 amendment:** INIT exclusions are receipt-stamped `datapath_gate_ok=false` (gate bookkeeping at default **N=2048**, not pruned INIT); frozen ADR-113 eligibility unchanged. **Measured_eda** vs **frozen** predictions: **45** scored rows, LUT MAE **434.6**, fmax MAE **23.46** MHz. **Simulated:** `eval/test_score_prospective_v1.py`. Merged to `main` as **8cb89f0**.

## 2026-12-31 — Track C evaluation membership freeze (ADR-119)

Codex 2026-12-30 referee fixes on analysis/generators only (`eval/track_c/`): merged **#106** ADR-109 then layered ADR-119 `evaluation_membership.json` (path+sha256) on the same loaders — seed-**7** T16 LOO **25** rows per `sec:t16-blind`; **`t16_holdout_all_seeds`** secondary (**43** rows when fully swept). T2 mapper via `load_t2_seed7_mapper_census_pool`; exact Wilcoxon; **DF_max** (**365** RAMB36); balanced **fold_local** λ fit. **Simulated:** `eval/test_track_c.py`, `python3 -m eval.track_c.pipeline` on cloud VM (**measured_eda** receipts unchanged). Regenerated `results/*_paired*` reports.

## 2026-12-30 — prospective_v1 seed **13** PR **#116** merge `main` **5db1ce0**

Merged `origin/main` (**5db1ce0**, **#119** seed **7** receipts) into `cursor/prospective-v1-seed13-a4c4`; union docs (seeds **7** / **13** / **29** narratives). No seed13 manifest regen (`main` has no `seed13` tree). PR stays **25/30** sealed receipts + **ADR-112** docs only; no gate/workflow/preregistered edits.

## 2026-12-30 — FCCM anonymised export toolchain (ADR-114)

Standalone `tools/make_anon_export.sh` on `main` (no merge of closed PR **#103**; **#115** superseded anon TeX): fail-closed whole-tree leak scan including scrubbed `anon_snapshots/t32_fit_anchor_ce734aa/`; maintainer `tools/anon_fit_anchor_hash_map.json` (not exported) maps pool bytes `c3e7ef55…` → `e8fa965d…`. **Dry run (PR #124):** **0** scan hits; **19** MB / **3.4** MB `.tgz`; **45** scored — LUT MAE **434.65**, fmax **23.46** MHz; T32 **`ad7e0db…`**. **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-30 — prospective_v1 phase-2 EDA seed 29 partial (ADR-112)

Cloud agent on `cursor/prospective-v1-phase2-seed29-fcf4`: installed openXC7 via `fpga/cloud_nexys_toolchain_install.sh` (Nix `68a64b21…`, `taalas-ws/yosys-nix`, `xc7a200tsbg484.bin`); added **PR16** emitter (`memory.py`/`emit.py --image pr16`, partition `holdout_content`). Ran `PARALLEL_JOBS=2` sweep for implementation seed **29**; stopped before **P=64** (parallel agent owns five SELECT families at P=64). **Measured_eda:** **24/24** committed receipts `sealed/prospective_v1/seed29/p_storage_P{4,8,16,32}_*_s29_pr16_prospective_v1.json` — `logical_trits_sha256` matches frozen manifest, all `route_completed` with `wire_overuse=0`, `timing_met=true` (**nextpnr-timed**); receipt manifest `09963942b11eb87d…`; preregistered manifest pin `79187e16…`. **No scoring.** **Simulated:** `eval/test_s0_images.py`, `eval/track_c/verify_prospective_v1.py`. Box **unverified**.

## 2026-12-31 — PR **#125** merge `main` **8cb89f0** (ADR-117 prospective_v1 score)

Merged `origin/main` (**8cb89f0**, PR **#121**). Union `docs/decisions.md` (**ADR-111** + **ADR-117**); v2 **9/9** receipts unchanged.

## 2026-12-31 — Hash-pinned export bytes skip scrub (PR **#124**)

After **#124** merged `main` (**#117**), **anon-export** failed `make prospective-v1-score` (seed7 receipt digest mismatch) because scrub rewrote `/home/…` inside sealed receipts. `tools/anon_hash_pinned_paths.py` excludes `sealed/`, `paper/track_c/preregistered/`, `anon_snapshots/`, manifest-listed `results/` receipts, and the calibration pool from scrub; leak scan skips the same paths; identity audit (`tools/audit_anon_hash_pinned_identity.py`) reported **0** author/email/IIT hits in export (**measured**). Fit-anchor export pool hash reverted to archive bytes `c3e7ef55…`. **Simulated:** `eval/test_anon_tools.py` (12 tests).

## 2026-12-31 — anon-export re-scrub broke PDF gate script (PR **#124**)

Post-rebuild `scrub_anon_mirror` mangled `tools/check_track_c_anon_pdf.sh` (`/workspace/;` → redaction, **`;` lost**). Exclude PDF gate scripts from scrub (**L-161**). **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-31 — anon-export page-count root cause (PR **#124**)

**Measured (cloud VM, TeX live):** PR **#115** head `eb852e9` — in-repo and export-rebuild anon PDF both **8** total / **7** body (same as **#115** `track-c-anon`). Branch `#124` pre-#115 paper — `paper.yml` path **10** / **9**; export rebuild **11** / **8** (extra page from re-running `track-c-pipeline` on export `results/` mirror, not from `refs.bib` scrub alone). **Decision:** keep `TRACK_C_SKIP_TOTAL_PAGE_CAP=1` only in `verify_anon_paper_rebuild.sh` with TODO until **#115** merges; **paper.yml** keeps fatal **10**-page cap. Scrub adds `.bbl` text suffix. **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-31 — anon-export rebuild skips total page cap (PR **#124**)

`verify_anon_paper_rebuild.sh` sets `TRACK_C_SKIP_TOTAL_PAGE_CAP=1` (see entry above). **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-31 — BibTeX-safe URL scrub (PR **#124** anon-export CI)

Scrub patterns stop before ``}`` so `paper/refs.bib` stays valid after GitHub URL redaction (**L-159**). **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-31 — Codex review **2026-12-31b** §6 anon mirror (PR **#124**)

`tools/anon_mirror_manifest.txt` adds paper rebuild closure (`paper/track_c/`, `paper/refs.bib`, `paper/sections/`, lint tools); `verify_anon_paper_rebuild.sh` runs in GHA **anon-export** (pipeline + `make -C paper/track_c anon`, re-scrub, PDF check). Scrub/scan cover `/agent/repos/`, `/workspace/`, `/home/…`. **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-31 — `TRACK_C_ENFORCE_BODY_PAGES` report-only default (PR **#124**)

Body over **8** pages from `\\label{lastbodypage}` logs **WARNING** when `TRACK_C_ENFORCE_BODY_PAGES=0` (CI default on **#124**); total **10**-page cap stays fatal. PR **#115** will trim and set enforcement to **1**.

## 2026-12-31 — anon PDF body gate via `\\label{lastbodypage}` (PR **#124**)

`tools/check_track_c_anon_pdf.sh` reads the last manuscript page from `main_anon.aux` (`\\label{lastbodypage}` before `\\bibliography` in `paper/track_c/main.tex`); pdftotext bibliography heuristics warn only on disagreement. **Measured_ci:** GHA **track-c-anon** body count reported in job log after merge.

## 2026-12-31 — Codex anonymity/compliance follow-ups on PR **#124**

Scrub moved to `tools/scrub_anon_content.py` / `scrub_anon_mirror.py` (fixes `re.sub` `bad escape \\I` on IIT/institution strings; adds IIT Bombay / IITB). `tools/check_track_c_anon_pdf.sh` enforces **8** manuscript pages before the **References** heading while keeping **10** total pages. **Simulated:** `eval/test_anon_tools.py`.

## 2026-12-30 — PR **#124** merge **#117** (ADR-116) into anonymised export

Merged `origin/main` at **`41811b1`** (**#117**, ADR-116 T32 replay contract: two allowed digest pairs, predictions `atol=2e-12`, rounded-model digest **`7da22608…`**). `eval/track_c/verify_t32_freeze_replay_export.py` now calls `verify_replay_contract()` from `verify_t32_freeze_replay` (export-only scrubbed pool hash `e8fa965d…`). CI `anon-export` keeps main’s `t32-freeze-replay` job; repro step uses same BLAS/NumPy pin env. **Dry run (cloud VM, simulated):** leak scan **0** hits; **19** MB / **3.4** MB `.tgz`; **45** scored LUT MAE **434.65**; T32 export replay **canonical** variant bundle **`ad7e0db…`**, rounded digest **`7da22608…`**. **Simulated:** `eval/test_anon_tools.py`, `eval/test_t32_replay_contract.py`.
## 2026-12-31 — PR **#113** merge `main` **41811b1** (ADR-116 replay contract)

Merged `origin/main` (**41811b1**, PR **#117** T32 freeze replay container gate). Union `docs/status.md`; no change to v1 **6/15** LOGIC receipts (**ADR-110**).

## 2026-12-31 — PR **#113** merge `main` **8cb89f0** (ADR-117 prospective_v1 score)

Merged `origin/main` (**8cb89f0**, PR **#121**). Union `docs/decisions.md` (**ADR-110** + **ADR-117**); v1 receipts unchanged.

## 2026-12-31 — PR **#125** merge `main` **29d24e5** (#113 ADR-110 on `main`)

Merged `origin/main` (**29d24e5**, T32 banked LOGIC v1 receipts **#113** / **ADR-110**). Union `docs/status.md`, `docs/decisions.md`, `docs/history.md`, `docs/lessons-learned.md`; retain **ADR-111** v2 **9/9** receipts and readmemh-only emitter. **Simulated:** marker grep + CI on push.

- 2026-12-31: `fpga/cloud_nexys_full_flow.sh` invoked bash scripts (`set -o pipefail`) with `sh`, which fails under dash on Ubuntu (Azure full-chip run, flow rc=2). Now invoked with `bash`.

- 2026-12-31 (ADR-122): Azure fresh clone at `41811b1` failed before synth (`missing …/b0_q/r0_c0.wmat`; rc=1). Added `fpga/cloud_nexys_prepare.sh` (venv, `requirements.txt`, `compile/compile_tiny.py`, wmat digest) and `cloud_nexys_verify_weights.sh` (`weights.hex` `964fe29f…`); wired into full flow. Follow-up: `ensure_venv` auto-installs `python3-venv` via `sudo -n apt` when `python3 -m venv` fails (L-160).
## 2026-12-30 — Track C related-work additions (Codex full review)

Cloud agent on `cursor/track-c-related-work-ac90`: addressed `docs/reviews/codex_fullreview_2026-12-30.md` missing related-work table — verified bibliographic records (publisher pages / DOI) for Tessier et al. (TCAD 2007 RAM mapping), Kroes et al. (GECCO 2020 bin packing), Petrica et al. (ICFPT 2020 FCMP / FINN packing), Rahimifar et al. (rule4ml, *Mach. Learn.: Sci. Technol.* 2025), and AMD manuals UG474, DS180, UG953; compact BibTeX in `paper/refs.bib`; Codex positioning prose in `paper/track_c/sections/related_work_additions.tex` included via `\input` at end of positioning in `paper/sections/fccm_related_work.tex` (no `main.tex` body change; local anon build **10/10** pages). **Simulated:** `eval/test_track_c.py` on PR CI. No EDA, no preregistered/sealed/gate edits.

## 2026-12-31 — Merge `main` **8cb89f0** (**#121**) into Track~C related-work **PR #123**

Merged `origin/main` (prospective_v1 phase-2 scorer **#121** / ADR-117) into `cursor/track-c-related-work-ac90`; resolved `docs/status.md` conflict (union **Last updated**). Dropped duplicate `\input{sections/related_work_additions}` from `paper/track_c/main.tex` after merge (**#121** had re-added it; prose already included via `fccm_related_work.tex`). Local anon PDF **10/10** pages re-checked. **Simulated:** CI on push.

## 2026-12-31 — #106 merge `main` **8cb89f0** (ADR-117 #121 prospective sealed score)

Cloud agent on `cursor/codex-integrity-a1-a5-28e1`: merged **`origin/main`** after **#121** (**ADR-117** sealed `prospective_v1` scorer + generated score artifacts from `main`); docs union kept **ADR-109** (#106) with **ADR-113**/**ADR-117**; no edits to replay gate, preregistered bundle, or `sealed/` receipt bytes.

## 2026-12-31 — #106 anon page gate + ADR-109 LOO protocol cite

Reverted `tools/check_track_c_anon_pdf.sh` **`TRACK_C_MAX_PAGES` default to 10** (copy trim on **#115**; **#124** owns further script edits). **ADR-109** documents LOO `t16_blind` seed-7 filter against frozen `paper/track_c/main.tex` **§`sec:t16-blind`** (T16 blind grid at implementation seed **7**, **25**-row `train_t2_test_t16` fold).

## 2026-12-31 — Merge `main` **c974295** (post **#123**) into T16 P64 replication **PR #126**

Merged `origin/main` into `cursor/t16-p64-paired-replication-549b` after **#123** landed; union `docs/status.md` / `docs/history.md`. Retained frozen production calibration loader (T16 seed **7** only; **64**-row + **`c3e7ef55…`** assert on committed `results/`). **Simulated:** `eval/test_frozen_calibration_pool.py`, `verify_prospective_v1.py` locally before push.

## 2026-12-31 — Merge `main` **e12a311** (post **#122**) into T16 P64 replication **PR #126**

Merged `origin/main` after **#122** / ADR-118 (INIT datapath `n_trits` emission fix, clustered bootstrap CIs); union `docs/status.md` / `docs/decisions.md` (ADR-117/118 + ADR-115 frozen-pool note). Frozen production calibration loader unchanged. **Simulated:** local tests before push.

## 2026-12-31 — Codex referee tournament populations + figure bundle (ADR-120)

Cloud agent on `cursor/codex-tournament-figures-030b` from `main` **41811b1**: Codex 31 Dec referee fixes on **generated** Track C tournament tables and FCCM figures only (`eval/track_c/tournament.py`, `figures.py`, `tables.py`, `pipeline.py`). Tournament report now scores **PRIMARY** (**9** fit-disjoint groups) and **RETROSPECTIVE** (**12** groups, **3** T16 calibration-width overlaps) with per-scenario `$n_{\mathrm{oracle}}$`, mapper/`always_bram`/best-fixed median bounded loss, and strict win/tie/loss vs both comparators; **225 MHz** flagged insufficient-$n$. **Measured_eda** (`make track-c-pipeline` on committed `results/`): e.g. RETROSPECTIVE 100 MHz / 25% BRAM — mapper median **0** vs `always_bram` **0.01644**, **12/0/0** strict workload wins. Figure bundle: per-image Fig.2 panels, Fig.3 three-seed PILOT7 spread (not ten-seed), Fig.4 `n/a` hatch for missing MAE. **Simulated:** `eval/test_track_c.py` (**17** cases). No edits to `preregistered/`, sealed trees, or T32 replay gates.

Follow-up on PR **#127**: restored `track_c_lut_vs_p.png` and `track_c_crossover_regime.png` emission alongside the four-panel bundle so `paper/track_c/main.tex` `\includegraphics` paths resolve in CI `track-c-anon`; compacted generated `table_tournament_scenarios.tex` (one row per scenario, PRI+RET columns, `\resizebox`) and shorter legacy figure heights for the **10-page** anon gate (**measured** locally: **9** pages, `check_track_c_anon_pdf.sh` ok).

## 2026-12-31 — Merge `main` **e12a311** (ADR-118 **#122**) into **PR #127**

Merged latest `origin/main` (INIT datapath gate fix, clustered prospective bootstrap, sensitivity artifacts) into `cursor/codex-tournament-figures-030b`; union `docs/status.md` / `docs/history.md` / `docs/lessons-learned.md`; kept `prospective_v1_score.{json,md}` from `main`; tournament TeX brace fix retained.

**2026-12-31 (Codex 31b, PR #127):** merged `origin/main`; tournament generator pass 2 (`table_tournament_populations.tex`, `table_tournament_wtl_bram.tex`, W/T/L vs LUTRAM/INIT-S, physical-clamp sensitivity table); Fig.4 cohort colours. **Measured_eda** W/T/L vs `always_bram` matches Codex §4.4 (e.g. PRI 200 MHz / 25% BRAM **1/0/4**; POST clamp **0/0/5**). Restored committed `prospective_v1_score.{json,md}` byte-identical to `main` (**ADR-117**). Fixed `table_tournament_scenarios.tex` `\resizebox` brace pairing for CI `track-c-anon` (**10** pages at limit).

## 2026-12-31 — Merge `main` (**#124**/**#131**/**#125**) into PR **#128**

Merged **`origin/main`** (**a6c0b9e**) into `cursor/evaluation-membership-freeze-8b6c`; **`paper.yml`** and workflow files from `main` (snapshot JSON removes shallow-clone `git ls-tree` dependency); union docs; **L-163**–**L-166** for #128-only lessons (main already uses **L-159**/**L-160**). **Simulated:** `eval/test_track_c.py` (**22** cases), `verify_prospective_v1.py`, frozen pool **`c3e7ef55…`**.

## 2026-12-31 — Merge `main` (**#126** ADR-115) into PR **#124**

Merged `origin/main` after **#126**; union `docs/status.md` / `docs/decisions.md` (retain **ADR-114** hash-pinned export + **ADR-115** frozen calibration pool). Pinned-byte identity audit: **0** author/email/github/IIT hits; box host paths remain in sealed receipts (unchanged bytes).

## 2026-12-31 — PR **#128** frozen **64**-row calibration pool (ADR-115 isolation)

Merged ADR-115 T16 P64 paired replication into **#128**; fixed `load_t16_calibration_fit_rows` to P∈{8,32,64} and implementation seed **7** only (ADR-115 P64 ten-seed files no longer enter production fit). **`eval/track_c/calibration_pool.py`** pins bytes hash **`c3e7ef55…`**; **`evaluation_membership.json`** asserts on build; **`pipeline.py`** fits via **`load_membership_docs("multi_image_calibration")`**. Before: **82** rows after P64 merge; after: **64** rows, hash matches T32 freeze gate. **Simulated:** `eval/test_track_c.py` (incl. `test_frozen_calibration_pool_hash`).

## 2026-12-31 — PR **#128** Codex N6/N9/N10 + tournament accounting (ADR-119)

Cloud agent on `cursor/evaluation-membership-freeze-8b6c`: **N10** width-cluster bootstrap in `eval/bootstrap_track_c.py` surfaced in `score_prospective_v1.py` md/json + estimand text; **N6** `size_descriptor_sensitivity.py` wired in `pipeline.py` and constant-feature drop in `select_calibration_features`; **N9** PILOT7 cost margins use seeds **7/13/29** (`write_cost_decomposition_bundle`), `seed_variance` three-seed median for P8 BRAM, `seed_replication_table.md` T2 P=16/P=32 winners on three seeds (BRAM **2/3** at P16, INIT-S **2/3** at P32). Tournament primary seed **7** + matched-seed sensitivity in `tournament.py`; membership documents scorer **130** (**70**+**60**). **Simulated:** `eval/test_track_c.py`. Frozen prediction bytes untouched.

## 2026-12-31 — PR **#128** tournament **130** authority + generated path stripping (ADR-119)

`eval/track_c/tournament_accounting.py`: **133** was **`41811b1`** results holdout **73** + T32 **60** (mislabeled `holdout_receipt_count`); authority **130** = **70**+**60** after matched-seed policy (net **−3** = **14** T16 P16 ten-seed rows excluded, **11** added — bytes still in `results/`). HF `taalas-sim-runs` private (not restored). `write_generated_json` strips VM prefixes on Track C generated JSON; manifest CI requires tournament scorer **130**.

## 2026-12-31 — PR **#128** prospective verify atol (L-166)

CI `verify_prospective_v1` replay vs committed production JSON: `('PR16', 64, 'dist', 7)` `slice_ffx` differed by **~3.55×10⁻¹²** on `ubuntu-latest` (above **2×10⁻¹²** gate). **`PREDICTION_NUMERIC_ATOL=4e-12`** in `verify_prospective_v1.py` only; preregistered bytes unchanged. **Simulated:** `eval/test_prospective_v1_verify.py`.

## 2026-12-31 — PR **#128** merge `origin/main` after **#122** / **#123**

Merged **`origin/main`** into `cursor/evaluation-membership-freeze-8b6c`; resolved docs + `eval/bootstrap_track_c.py` / `eval/score_prospective_v1.py` (union ADR-118 sidecar/sensitivity with ADR-119 width-cluster bootstrap and generated JSON path stripping). **Simulated:** `eval/test_track_c.py`, `eval/track_c/verify_prospective_v1.py`, frozen calibration pool hash assert.

## 2026-12-31 — PR **#128** anon page trim (10-page gate)

Tightened `related_work_additions.tex` and footnotesize wrapper in `fccm_related_work.tex` after ADR-119 prose expansion (CI reported 11 pages).

## 2026-12-31 — PR **#128** tournament snapshot (no pipeline git)

`paper/track_c/preregistered/tournament_holdout_41811b1_snapshot.json` pins **73** holdout rows (+ sha256) at commit **41811b1**; `tournament_accounting.py` reads snapshot only (fixes shallow-clone / anon-mirror `make track-c-pipeline` failures; **L-163**). **Simulated:** `eval/test_track_c.py` (`test_tournament_holdout_accounting_snapshot`), local `make track-c-pipeline`.

## 2026-12-31 — PR **#128** merge `origin/main` post **#113** (**ADR-110**)

Merged **`origin/main`** (**29d24e5**, incl. **#113** T32 LOGIC v1 receipts + **#127** ADR-120 tournament populations) into `cursor/evaluation-membership-freeze-8b6c`; union docs; kept **#128** snapshot + membership + frozen pool assert; `eval/test_track_c.py` runs **19** cases incl. tournament population/WTL from **#127** and `test_frozen_calibration_pool.py` from **#126**. **Simulated:** `eval/test_track_c.py`, `verify_prospective_v1.py`, frozen hash **`c3e7ef55…`**.
## 2026-12-31 — WP03 matched runner + WP02 fileset wiring (PR **#146**)

`fpga/matched_v2/runner/run_matched_cell.sh` consumes WP02 `synthesis_manifest.json` / `cell_meta.json`; default `run-single` closure is `matched_v2`, `--legacy` keeps `run_legacy_cell.sh`. Generator runs on coordinator root (`requirements.txt`); Yosys `readmemh` uses absolute hex paths in `word_hex.svh` (L-167). **Measured_eda** pre-acceptance: T16 P8 seed **7**, all five families **qualified**, `nextpnr_timed` receipts, label `pre-acceptance candidate` (`preacceptance_summary.json`). Manifest `--seeds-wp08` → **300** cells; **43 s/cell** planning estimates (~**3.58 h** on 1 VM, ~**0.72 h** on 5 VMs). **Simulated:** `test_runner_acceptance.py`. No 90-cell sweep launched.
## 2027-01-01 — WP02 Codex INIT/LOGIC ROM replay + checklist (PR **#147**)

Merged `codex/wp02-init-rom-replay` (`1266d14`): `matched_weight_unit.sv` replays `s2` on frozen edges, 2-entry output skid, latency **7→6** (**simulated**; see `docs/matched_v2/codex_wp02_skid_review.md`). Closed Codex harness items: **L-171** `oracle_cosim.py` `accepted_fifo` (scoreboard unchanged); **L-172** legal packed words in `test_addr_domain.py`; `test_full_matrix.py` gates continuous stress for all families + latency **6**; OOC **dynamic-ready** top + `run_synth_matrix.py` rollup. Repro driver: `eval/matched_v2/qualification/wp02_stress_sweep_240.py`. Acceptance SHA when CI green.

## 2026-12-31 — WP02 matched_v2 RC (PR **#147**, cloud)

**Simulated:** `fpga/matched_v2/sim/test_full_matrix.py` — **40/40** (5 families × P8/16/32/64 × T16/PR16), exhaustive legal words + WP01 `eval/matched_v2/oracle` scoreboard (stalls, reset, bubbles, -128/127 activations); latency **6** cycles all probe addresses per config (`runs/matched_v2/matrix/sim_matrix_results.json`). **Measured EDA:** openXC7 Nix **68a64b21…** on Cursor VM (`fpga/cloud_nexys_toolchain_install.sh`); `fpga/matched_v2/sim/run_synth_matrix.py` — **20/20** OOC synth cells (`results/matched_v2/synth/synth_matrix_results.json`); LUTRAM **RAM256X1S** at P8; BRAM **RAMB36E1**; INIT-P **512× LUT6_2**; LOGIC LUT counts image-dependent (readmemh content). Docs: `docs/matched_v2/wp02.md`.

## 2027-01-01 — Merge `origin/main` into PR **#150** (`cursor/fccm-matched-v2-wp11-device`)

Integrated **`main`** (WP02/#147, WP03/#146, prospective **#144** sealed scorer) with WP11 100T device replication (**#184**): preserved **byte-identical** `b2q_target/`, `t16_reference/`, exploratory score JSON; union ADRs **ADR-129**–**ADR-138** + **ADR-131**–**ADR-136** from **`main`**; exploratory score unchanged **H1 24/24**, **H2 6/6**.

## 2027-01-01 — 100T exploratory B2Q vs T16 score (post 200T seal `8911dea5`)

After geometry PR **#144** sealed 200T scorer (**H1 23/23**, **H2 6/6**), routed **T16** `geometry_reuse_corrected_v1` reference **30/30** on **`xc7a100t-csg324-1`** (`t16_reference/`, ADR-130 bound publish). Exploratory score (`score_b2q_vs_t16_100t_exploratory.py`, not preregistered): **H1 24/24** exact packed triplets, **H2 6/6** logic any-difference vs same-cell B2Q receipts; **0** mismatches.

## 2027-01-01 — B2Q device: log-derived toolchain attestation (PR #144 `4ef0deb2`)

Merged `toolchain_parity.py` hard gate; republished **30/30** `device_replication/b2q_target` receipts from attempt `nextpnr.log` via `republish_b2q_device_targets.py` (`toolchain_verification.nextpnr_log_device=xc7a100tcsg324`, evidence `nextpnr_log_parse`); **30/30** attested, **0** reruns (all logs present).

## 2027-01-01 — B2Q device receipts: memory-closure fields (PR #144 `e77452eb+`)

Enriched all **30** `device_replication/b2q_target` receipts with `b2q_memory_closure` + top-level `loaded_memory_sha256` (geometry emitter/gate pin **`e77452eb`**, import **`28992aac`**, Codex audit digests, `model/checkpoint/model.safetensors` sha). Report: `memory_closure_report.json`; backfill: `enrich_b2q_device_receipts.py`. **30/30** `target_loaded_memory_gate_ok` after gen-dir fingerprint refresh; no EDA rerun required.

## 2027-01-01 — B2Q prospective target, XC7A100T device replication (`device_replication/b2q_target`)

Second-device replication of geometry PR **#144** prospective B2Q test (scripts/digests from `cursor/geometry-reuse-v1-d574` @ **`28992aac`+**, wired via selective checkout + `run_b2q_bound_cell_device.sh`). Same **30** corners: **P8/P64** × five families × seeds **7/13/29** on **`xc7a100t-csg324-1`** with chipdb sha **`d7a971466674d07680e9cc9d476aa5e0b336f7aa9a2c81942a5ee565715beb00`** and worktree Nexys XDC **`1d8e7c3682ff421d…`**. Label **`measured_eda` / `nextpnr_timed`**; every cell passes **`validate_bound_core_receipt`** and **`target_loaded_memory_gate`** (B2Q op-stream/hex digests, T16 rejection). Published under `results/matched_v2/device_replication/b2q_target/` (not scored vs 200T predictions). Proof cell P8 BRAM s7: `op_stream_digest` **`a242315882c3f03792b31f1f8e54d27eebd7f149877639107ecdecb747ace93c`**, weight_words hex **`09ba87651a8647141e078708538dba88dfbaad7c25e1158d4c905793e451655b`**. Batch validator: `{"validated":30,"failed":0,"total":30}`.

## 2027-01-01 — WP11 bound device matrix closure fix (invalidate `966dcf4` batch)

Orchestrator audit: prior **30/30 clean** claim was wrong — `validate_bound_core_receipt` (**#144** latest) failed on coordinator-absolute Nexys XDC in `resolved_sources.abs_path`, `inputs.git_dirty_paths` from coordinator `write_receipt`, and hardcoded `device=xc7a200t-sbg484-1` despite `xc7a100tcsg324.bin` chipdb. Fix: copy `p_storage_nexys_a7_ooc.xdc` (`1d8e7c36…`) into worktree `.matched_v2_gen`, `--inputs-root` worktree, empty `git_dirty_paths`, receipt `routing_target`. **Measured_eda:** rerun **30/30** qualified; validator `{"validated":30,"failed":0}`; archive `wp02_accepted_0a5d430_bound_invalid_v966dcf4/`. Routing proof: `routing_proof.json` (nextpnr log `xc7a100tcsg324`, chipdb sha `d7a971…`).

## 2027-01-01 — WP11 bound device matrix @ 0a5d430 (PR #179 runner, superseded)

**Measured_eda:** XC7A100T **30/30** qualified with `run_bound_cell_device.sh` (first bound batch at commit `966dcf4` — **failed** orchestrator `validate_bound_core_receipt`; see closure-fix entry above).

## 2027-01-01 — WP02 acceptance pin + WP11 100T device matrix @ 0a5d430

Recorded acceptance at **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** (PR **#147**): `results/matched_v2/qualification/wp02_acceptance_record.json` (240/240 stress + 40/40 sim per record; 20/20 synth). **Measured_eda:** XC7A100T **30/30** qualified under `runs/wp02_accepted_0a5d430/` with label `matched_v2_accepted (rtl_commit 0a5d430)`. **Carry-over:** **0/30** from `5ac4cf6` single-slot matrix — generator `top_*_P8.sv` mismatch vs acceptance `emit_ooc.py` (`wp02_carryover_5ac4cf6.json`). Device runner fixes: Yosys `cwd=gen` for `readmemh`, coordinator paths for patch script + absolute `PYTHON` (L-179).

## 2026-12-31 — WP02 review gaps: stall qualification + INIT-S netlist proof (PR **#147**)

**Simulated:** cosim `POLLSTALL`/`SNAP` (`rsp_first`/`rsp_last`); `oracle_cosim.py --stall-suite` per matrix cell (directed in-flight + randomized backpressure; no issue while `rsp_valid`); `test_full_matrix.py` requires `stall_qualification: pass`. **Measured EDA:** `analyze_synth_netlist.py` + `lut_breakdown` in `synth_matrix_results.json` — INIT-S **512** named `u_s*_g*_p*` leaves (688 LUT6 in `weight_init_s_read_p` incl. mux); T16 vs PR16 INIT-S storage fingerprint match at P8/P64; LOGIC ROM LUT6 content-dependent.

## 2026-12-31 — WP02 Gap 1 L-167 (continuous `req_valid`, PR **#147** / WP05 **#151** probe)

WP05 confirmed `ef77d4d` fails `python3 -m eval.matched_v2.qualification.continuous_req_stress --p 8` on all five families (LUTRAM first CEX tag `0xE001` vs `0xE000`, hundreds of payload mismatches). On branch `cursor/fccm-matched-v2-wp02`: RTL `advance = (!rsp_valid || rsp_ready)` + `mac_line_in` capture (weight_unit_p pattern); WP05 stress harness integrated (`continuous_req_stress_tb.sv` with MAC `trit_val`); **`lost_rsp_pulse=0`**; **0** stress errors when `rsp_ready=1` always; **18** errors remain with seeded random `rsp_ready` on T16 P8 LUTRAM/BRAM (**simulated**, deterministic first CEX tag+1). Full **40**-config stress gate + matrix/synth re-run **pending**.

## 2026-12-31 — Nexys fallback-board checker campaign closed (ADR-092, L-163)

Cloud VM openXC7: **T16 P=16** BRAM checker router2 seed **7** hard-capped **2026-12-31T06:30Z** (iter **8**, `overuse=13183`, no `chip.fasm`) → `results/nexys_fallback_t16_p16_bram_checker.json`. **T16 P=8** BRAM checker killed **2026-12-31T08:01Z** for **route stagnation** (iter **5**, `overuse=12193`; `nextpnr-route.log` last progressed **04:09Z**, ~4 h stale while PID lived) → `results/nexys_fallback_t16_p8_bram_checker.json`. Both `stage=nexys_fallback_checker`, `route_failure=route_incomplete`, **no** bitstream/**nextpnr-timed** fmax, `board_measured=false`. Storage OOC `results/nexys_fallback_t16_p16_{bram,init_s}.json` unchanged. **No further** checker place/route on this campaign.

## 2027-01-01 — Merge `main` + INIT-P receipt honesty (PR **#178**)

Merged **`origin/main`** (**`1ea08a6d`**, **#171**/**#188**); **ADR-140**: \texttt{init\_p} \texttt{overall\_pass=false} (pipeline smoke exit **77**); paper splits decode/negatives (\emph{measured\_eda}) from **#198** cosim. **No merge**.

## 2027-01-01 — Codex evidence audit applied to Track C draft (PR #177, ADR-124)

Branch **`cursor/codex-evidence-audit-track-c-7dba`** from `main` **e0d3450**: vendored `docs/matched_v2/audits/codex_audit_receipts_20270101.md` (+ receipt pins from **PR #177** tip); retracted matched functional ranking, LOGIC intervention effect, Vivado **6**/**10** claims, EXT2 reuse savings; corrected T32 stage accounting (**90** attempts / **75** routed / **74** met / **59** scored); labeled historical `*_clean_v1` cohorts **historical linear-layout microbenchmarks**; `eval/track_c/claim_register_audit_20270101.py` → `paper/track_c/generated/track_c_claim_register_20270101.{md,json}` and docs copy. **No merge** (user instruction).

## 2027-01-01 — PR **#178** anon-export CI (LaTeX `DF_max`)

`table_tournament_populations.tex` reserve note used raw `DF_max` underscores; `eval/track_c/tournament.py` `_tex_plain()` escapes reservation narrative for text mode (fixes `anon-export` PDF rebuild).

## 2027-01-01 — PR **#178** track-c-anon lint

Func-equiv table caption gains \textbf{Descriptive} evidence keyword; tournament populations summary dropped from PDF body (prose + generated TeX still in claim register).

## 2027-01-01 — FCCM page gate (ADR-125, PR **#178**)

Verified CFP: long **≤8 pages excluding references** (fccm.org/call-for-papers-2027); no appendix category. `lint_track_c_anon_pages.py` + enforced body cap in `lint-paper`; restored populations table in body for honest overflow measurement.

## 2027-01-01 — FCCM trim plan (PR **#178**, no trim yet)

`paper/track_c/generated/fccm_trim_plan.md`: 8-page body section budget, anonymised artifact appendix map, compression tactics, claim-supported vs retracted tables, placeholder for weight-dependent synthesis blocking B2Q in-place EXT2 patch (T16→PR16 reuse contrast).

## 2027-01-01 — anon-export page gate report-only (PR **#178**)

`verify_anon_paper_rebuild.sh` measures body overflow via `lint_track_c_anon_pages.py` with `TRACK_C_ENFORCE_BODY_PAGES=0`; `make lint-paper` / `paper.yml` track-c-anon stay fatal until trim.

## 2027-01-01 — B2Q prospective results in Track C draft (PR **#178**, score #144)

`\S\ref{sec:b2q-geometry-reuse}` + `table_b2q_geometry_reuse.tex`: H1 **23/23**, H2 **6/6**, eight effective family×width comparisons, post-observation analysis disclosure; dropped populations + blind-compare tables (**ADR-126**).

## 2027-01-01 — B2Q 100T exploratory replication (PR **#178**, cite #184)

Table footnote + one sentence: **xc7a100t-csg324-1** H1 **24/24** / H2 **6/6**; exploratory, amendment **073000Z**.

## 2027-01-01 — Codex PC reframe Track C draft (PR **#178**, ADR-128)

Rebuilt `paper/track_c/main.tex` per Codex PC plan: title ``When Can Ternary FPGA Weights Change Without Rerouting?''; implementation-study framing (B2Q inventory + EXT2 boundary); restored `fccm_related_work.tex` with SMatch/UpdateMEM/Table~I; measured anon body **8**/8; AI disclosure in anon acknowledgment (owner sign-off flagged). **No merge**.

## 2027-01-01 — FCCM ≤8-page body trim executed (PR **#178**, ADR-127)

`paper/track_c/main.tex` restructured: lead B2Q + EXT2; merged Methods; cohort summary tables only; `sections/ext2_weight_swap_placeholder.tex` (60-row **PLACEHOLDER**); `generated/fccm_deferred_artifact_index.md`. Measured anon PDF body **3**/8 (`lint_track_c_anon_pages.py`); `lint_paper_numbers` ok. **No merge**.

## 2027-01-01 — Expand Track C to ~8 pages + PR #194 consistency (PR **#178**)

Fast-forward merged `cursor/fccm-consistency-facts-1c3c` (`docs/paper/fccm_consistency_facts.md`). Restored substance: Table~I pointer, experimental-contract + LUTRAM lane figures, frame audit, verified + legacy/template tables, PILOT7 margin table (caption fix), WP02 unit-scheduling cost, threats **8d**, boxed pending slots. Measured anon body **7**/8. **No merge**.

## 2027-01-01 — Codex rescore layout + PR #192 physical update (PR **#178**)

Removed forced column breaks and duplicate census/Pareto/ridge tables; stripped raw paths from body (export bundle only). Replaced EXT2 placeholder with `verified_independent_update` Table~IV–V (LUTRAM pass; INIT-P fail). Abstract leads update question + effective B2Q comparisons. Measured anon body **5**/8; page PNG inspection clean. Parallel PRs pending: `fccm_consistency_facts.md`, `related_work_positioning.tex`. **No merge**.

## 2027-01-01 — FCCM consistency fact sheet (audit branch companion)

Cloud agent on `cursor/fccm-consistency-facts-1c3c` (base `cursor/codex-evidence-audit-track-c-7dba`): added [docs/paper/fccm_consistency_facts.md](paper/fccm_consistency_facts.md) — eight Codex-audit items with path+commit sources (PILOT7/T2 margin table generator, B2Q `routed_physical_bels` vs “post-synth” prose, T32 **90/75/74/59**, tournament **9+3**, WP02 **`0a5d430`** vs **`bfaa8c9`**, exact-path **13+2** @ **`8e186da9`**, unlabeled/withdrawn numerics, WP03 **L-170** T16 P8 fmax **142.78** vs preroute **178.16** vs seed **~172**). **No** `.tex` edits. PR **#194** targets audit branch only.

## 2027-01-01 — BRAM verified update P64 pass (PR **#178**, cite **#196** @ **56d9218b**)

All four explicit-storage families pass verified independent update at $P{\in}\{8,64\}$; BRAM $P{=}64$ dual RAMB36 RW72, decode **0/16384**, incr.\ **18.7**\,s. **No merge**.

## 2027-01-01 — BRAM verified update P8 pass (PR **#178**, cite **#196** @ **8dabfd5**)

\texttt{verified\_independent\_update.json}: \texttt{bram} $P{=}8$ template/decode **0/16384**, negatives + smoke pass, incr.\ **29.3**\,s; $P{=}64$ \textbf{open} (dual RAMB36). Table~VI row; no $P{=}64$ claim. **No merge**.

## 2027-01-01 — Patched-path RTL cosim pass (PR **#178**, cite **#198**)

\texttt{patched\_implementation\_sim.json}: \texttt{lutram}/\texttt{init\_p} P8/P64 decode **16384** pass, exhaustive MAC, stall 3-way calibration, negative swap detected; \emph{simulated} \texttt{decoded\_content\_rtl\_cosimulation}; \texttt{fasm2bels} unavailable (cloud VM). Table in Sec.~V; body **8/8**. **No merge**.

## 2027-01-01 — INIT-S verified update pass (PR **#178**, cite **#196** @ `0107a1bf`)

\texttt{init\_s} joins \texttt{lutram}/\texttt{init\_p}: P8/P64, **512** FASM writes, decode **0/16384** (\emph{measured\_eda}), Verilator smoke **pass** (\emph{simulated}). Table~V and Sec.~V updated; \texttt{bram} decode still open; \texttt{logic\_inferred} non-reusable by design. **No merge**.

## 2027-01-01 — Paired incremental benefit (PR **#178**, cite **#199**)

Task C `incremental_benefit_measure.json` / `incremental_benefit_table.md`: LUTRAM B2Q seed **7**, **3** reps, same cloud VM, openXC7 **68a64b2**, \texttt{xc7a200tsbg484}. Full rebuild **73.3** / **261.3**\,s ($P{=}8$/64); incremental **0.51** / **2.66**\,s; template **75.9** / **295.0**\,s; break-even **2** updates; peak RSS **$\sim$2.27** / **2.41**\,GiB. Paper Table incremental benefit replaces sub-phase **0.16/0.31**\,s headlines. **No merge**.

## 2027-01-01 — INIT-P verify pass + manuscript retract (PR **#178**, cite **#197**)

Receipts `init_p_boundary_P{8,64}_s7.json` and merged `verified_independent_update.json` (LUTRAM + INIT-P rows): BEL→FASM **1024/1024**, pin-perm **512/512**, **512** INIT writes, decode **0/16384**, negative controls (flip **1** trit; swapped pair **44** trits, distinct INIT). Prior **1410** INIT-P decode count retracted as packed-vs-flat scoreboard bug (L-184). Track C TeX: abstract, reuse boundary, Sec.~V/VI, Table~V, threats/discussion/pending; pin-perm calibration table; **#198** LUTRAM exhaustive MAC co-sim **pass**, stall/`fasm2bels` pending. **Simulated:** `make -C paper/track_c anon`, paper lints. **No merge** (superseded by **ADR-140** pipeline-smoke wording).

## 2027-01-01 — INIT-P bound T16 prospective core (PR **#173**, runner **#179**)

Six flat T16 receipts at WP02 **`0a5d430…`** re-run with bound `resolved_sources` (`run_bound_cell.sh`, validator `validate_bound_core_receipt` @ geometry **`5d7a012`**). **6/6** qualified; provisional unbound JSON under `T16/provisional_unbound/`. Summary: `results/matched_v2/core/init_p/bound_rerun/bound_publish_summary.json`. **Δslice_lutx = 0** vs provisional on all cells (cloud openXC7, SBG484 CHIPDB).

## 2027-01-01 — INIT-P bound `matched_v2_accepted` matrix (23 cells, PR **#173**)

Rerun remaining **23** cells (PR16 P8/P32/P64, T16 P32, WP08 P16×10, WP09 intervention) with bound runner; **23/23** pass `validate_bound_core_receipt`; prior unbound publish JSON under `provisional_unbound/`. With earlier T16 P8/P64 bound prospective (**6/6**), audit-qualified INIT-P `matched_v2_accepted` is **29/29**. Summary: `results/matched_v2/core/init_p/bound_accepted/bound_accepted_summary.json`. WP03 delta: `fpga/matched_v2/runner/BOUND_RUNNER_EXTENSIONS.md` (**ADR-170**).

## 2027-01-01 — WP09 INIT-P bound rerun (PR **#173**, fix **#181** / merged on `main`)

Rerun `rearranged_synthetic` T16 P8 s7 via `wp09_emit` + bound runner @ WP02 **`0a5d430…`**. Pre-fix receipts archived to `intervention_runs/init_p/invalid_wp09_original_rom/`. **Qualified:** `validate_bound_core_receipt` + `validate_intervention_receipts`; `word_hex.svh` **`62af2fee…`** ≠ control **`22478b26…`**; loaded packed **`e04a1c39…`**.

## 2027-01-01 — WP03 bound `resolved_sources` (evidence closure, ADR-132)

Merged on `main` with PR **#146** (**#179**): WP02 worktree at `0a5d4304530…`; qualified receipts pass `validate_bound_core_receipt`. **Measured_eda** proof T16 P8 `logic` seed **7**: **1719** `SLICE_LUTX`, **142.78** MHz nextpnr-timed. **Simulated:** `eval/test_matched_v2_runner_publish.py`, `eval/test_matched_v2_prospective.py`.
## 2026-12-31 — WP02 L-167 rsp skid iteration (PR **#147**, base **2350e89**)

Continued on critical-path RC **2350e89**: experimented with **2-entry rsp fifo / output register** and handshake-clear presentations in `matched_weight_unit.sv`. Root issue under pre-edge BEAT scoring: updating `rsp_*` on `rsp_valid&&rsp_ready` while `mac_out_valid` still reflects the retiring beat causes double-counted handshakes; clear-on-fire without a skid loses completions (**86/128** drained, timeout). WIP commit: rsp clears on handshake and loads only when `!rsp_valid`; stress TB keeps pre-`posedge` `rsp_valid&&rsp_ready` check; `continuous_req_stress.py` tolerates `TIMEOUT` display lines. Acceptance (**0** errors, all **40** configs, matrix+synth gate) **open** — background worker on **2-entry skid**.

## 2026-12-31 — WP02 L-167 closed on lutram/bram (PR **#147**, `cursor/fccm-matched-v2-wp02`)

**Simulated:** `matched_weight_unit_p` — **2-entry packed `rsp_beat_t` fifo**, **`rsp_hold`** drives `rsp_*` until handshake; **`pending_mac_beat`** absorbs MAC completions when fifo is full; **`advance`** allows drain when `rsp_hold_valid&&rsp_ready` even under MAC push pressure. WP05 `continuous_stress_harness.cpp` tick matches cosim **BEAT** (eval low, eval high); `continuous_req_stress_tb.sv` scores on **`negedge clk`**. **`continuous_req_stress`**: lutram+bram **16** matrix cells × seeds **41/7/99** → **0** errors, **`lost_rsp_pulse=0`**. `test_full_matrix.py` hard-gates continuous stress on lutram/bram. INIT-P/S/LOGIC: pass with `rsp_ready=1`; random `rsp_ready` payload mismatches (**open**, not handshake). **Measured EDA:** `run_synth_matrix.py` **not run** on cloud VM (no Yosys). See ADR-125, `docs/matched_v2/wp02.md`.

## 2027-01-01 — WP02 generated ROM stalls and response latency

Reproduced the L-167 payload failure at `8095c4c`. Applied [ADR-126](decisions.md) locally and verified the cause by disabling replay alone in a temporary copy. The pre-edge stress harness and scoreboards were unchanged. [Simulation results and open qualification failures](fpga-flow.md#wp02-stall-replay-2027-01-01) cover the original RTL, patched RTL and control. Synthesis remains unverified for this patch.

## 2027-01-01 — WP02 skid acceptance superseded (ADR-127)

Skid acceptance **`5cd2a1a`** / CI **`7cbab38`** reopened after area regression (L-173–L-174). Ported `codex/wp02-single-slot` single-clock response register onto checklist branch; record **`a270789`** 8-bit-tag wrapper vs **TAG_W=16** RTL mismatch in lessons (L-174). Re-qualify stress/matrix/synth/**nextpnr_timed** before new acceptance SHA.

## 2027-01-01 — WP02 shadow LUT attribution and single-slot experiment

Replayed the hierarchical shadow flow locally on three revisions and isolated the wide response data and reset logic. The old receipts match the earlier tag width. Tested single-slot replacement with ROM replay, fixed low-phase BEAT sampling and reran continuous stress sweep. [Run ledger](fpga-flow.md#wp02-area-2027-01-01) and ADR-127.

## 2027-01-01 — WP02 EXT2 OOC `TAG_W=16` (PR **#158** → PR **#147**)

Ported `emit_ooc.py` fix from **`6d3a52b`** / **`2695791ee42873f8f78767280a7fa6a16dd966e9`**: `localparam TAG_W = 16`, full-width tag fields, `req_tag[TAG_W-2:0]` shift, `.TAG_W(TAG_W)` on the unit; added `test_emit_ooc_tagw.py` to `make test` (**simulated**). Regenerated **20/20** OOC synth cells (**measured_eda**, Yosys **0.72**, wall **415** s, peak RSS **308 812** KiB). Acceptance record pins SHA-256 of `matched_weight_unit.sv` and `emit_ooc.py` at `results/matched_v2/qualification/wp02_acceptance_record.json` (**ADR-128**, L-178). **nextpnr_timed** T16 P8 seed **7** (dynamic-ready tops): **5/5** exit **125** — combinational loop `req_ready`↔`rsp_ready` (STA blocked; route phase reached before timing failure). **Simulated:** fresh `test_full_matrix.py` **40/40** (wall **1043** s) at acceptance **`bb8a562`**.

## 2027-01-01 — WP02 Codex adversarial RTL audit (PR **#176**, frozen `0a5d430`)

Codex audit of **`5ac4cf6`** datapath (same as acceptance **`0a5d430`**). Owner **freezes** acceptance RTL; document scoped limitations **L-179**–**L-182** (**ADR-129**) in `wp02.md` and `wp02_acceptance_record.json`. PR **#175** closes L-171/L-172 test bugs (**40/40** sim). Prototype **(1)+(3)** on `cursor/wp02-fatal-tag-illegal-read-222f` only (no merge).

## 2027-01-01 — Merge `origin/main` into PR **#151** (WP02 **#147**, WP04 **#145**, **#170**)

Merged post-**#170** `main` into WP05 branch; kept **`main`** WP02/WP04/LOGIC-owned trees and sealed receipt bytes; retained WP05 qualification harness + post-merge pytest/**`run_matrix --p8-verdict --skip-netlist`**. WP05 gate since **ADR-151**; harness **L-215**–**L-218**.

## 2027-01-01 — WP05 independent qualification on WP02 acceptance **`0a5d4304…`** (PR **#151**, **simulated**)

Pinned **`WP02_RTL_SHA`** at acceptance tip; independent **`continuous_req_stress`** **120/120** (40 configs × seeds **41/7/99**); T16 P8 and full **40**-cell **`run_matrix`** **`functional_verdict=pass`** (latency **6**, inflight cosim). Receipts under `results/matched_v2/qualification/`; **ADR-151**. Harness fixes **L-215**–**L-218**.

## 2027-01-01 — PR **#167** merge `main` post **#146** (`dfa4338`)

Merged **`origin/main`** at **`dfa43380992a091dad0c9e6b92da3a5f823d088d`** (WP03 **#146**). Took **`main`** for `eval/matched_v2/prospective/*` validators and geometry seal protocol; union ADRs **ADR-131**–**ADR-138**. LUTRAM **7** receipt JSON **sha256** verified unchanged.

## 2027-01-01 — PR **#167** merge `main` post **#170** (`fd9239f`)

Took **`main`** LOGIC T16 **6/6** flats (`attempt_id` **2e4f014ac5c5**, clean tree) and full bound runner stack (**#170**/**#147**/**#145**). Dropped branch LOGIC duplicates (**8947aacbb75a**, `git_dirty`). LUTRAM T16 **6/6** + WP09 lutram **1/1** receipt JSON **sha256** unchanged.

## 2027-01-01 — Bound remaining 23 matched_v2_accepted LOGIC cells

Cloud VM: `run_bound_cell.sh` with `IMAGE=PR16|T16`, `OUT_ROOT` per image (`core/.../PR16`, replication `P16/logic/s*/T16`), plus `run_bound_intervention_cell.sh` (rearranged `.codes`, `MATCHED_SKIP_GENERATE`, manifest re-home under WP02 worktree). Flat exports + `provisional_unbound/`; summary `bound_logic_remaining_summary.json`. With prior T16 P8/P64 batch → **29/29** after PR **#181** memory gate (LOGIC WP09 flat passes `validate_intervention_receipts` + `validate_bound_core_receipt`).

## 2027-01-01 — Bound T16 LOGIC core receipts (WP03 / PR **#144** seal)

Cloud VM: vendored `fpga/matched_v2/runner` from **`cursor/matched-v2-evidence-closure-e3a2`** (**2598777**) + `eval/matched_v2/{receipt_check,prospective}`; RTL/generator at WP02 **`0a5d430`**. Six parallel `run_bound_cell.sh` invocations (P8/P64 × seeds **7/13/29**). **6/6** flat receipts pass `validate_bound_core_receipt` → **[]**; metrics match provisional exports (LUT/fmax deltas **0**). Failed probes archived (`bound_logic_P8_s7_reprobe/publish_blocked.json`, early nextpnr/chipdb attempts). Summary: `results/matched_v2/core/logic/bound_t16_rerun_summary.json`. Branch `cursor/fccm-matched-v2-wp02-acceptance-logic-4250` (PR **#170**).

## 2027-01-01 — WP02 acceptance LOGIC T16 exports for geometry prospective (WP10)

Cloud VM (openXC7 `68a64b2`, Yosys 0.72): reran full **29/29** LOGIC matrix at WP02 acceptance **`0a5d430`** (`matched_v2_accepted`, exec **faa61a6**). **6/6** T16 core exports for WP10 at P8/P64 remain under `core/logic/.../T16/`. Summary: `wp02_accepted_logic_summary.json`.

Previously same pass: reran **6/6** T16 LOGIC cells at WP02 acceptance **`0a5d430`** (`matched_v2_accepted`, exec overlay **faa61a6** on runner **fda3e11**). Published `taalas-experiment-v2` receipts under `results/matched_v2/core/logic/P{8,64}/s{7,13,29}/T16/` with `inputs.git_head` pinned to acceptance SHA for agent E (`cursor/geometry-reuse-v1-d574`). Carry-over from `single_slot_shadow`: **0/29** (gen not byte-identical: `emit_ooc` **37436edc** vs patch **2279071e**). Qualification record vendored + `wp02_acceptance_carryover_logic.json`.

## 2026-12-31 — Nexys fallback-board checker campaign closed (ADR-092, L-163)

Cloud VM openXC7: **T16 P=16** BRAM checker router2 seed **7** hard-capped **2026-12-31T06:30Z** (iter **8**, `overuse=13183`, no `chip.fasm`) → `results/nexys_fallback_t16_p16_bram_checker.json`. **T16 P=8** BRAM checker killed **2026-12-31T08:01Z** for **route stagnation** (iter **5**, `overuse=12193`; `nextpnr-route.log` last progressed **04:09Z**, ~4 h stale while PID lived) → `results/nexys_fallback_t16_p8_bram_checker.json`. Both `stage=nexys_fallback_checker`, `route_failure=route_incomplete`, **no** bitstream/**nextpnr-timed** fmax, `board_measured=false`. Storage OOC `results/nexys_fallback_t16_p16_{bram,init_s}.json` unchanged. **No further** checker place/route on this campaign.

## 2027-01-01 — WP09 LOGIC bound rerun (PR **#181** `cc04e109` cherry-pick)

Cherry-picked **`cc04e109`** (PR **#181**); reran LOGIC `rearranged_synthetic` WP09 at WP02 **`0a5d430`**. Flat `intervention_runs/logic/T16_OP_logic_P8__seed7/p_storage_P8_logic_inferred_s7.json` (`word_hex.svh` **62af2fee…** ≠ control **22478b26…**; `weight_words_P8.hex` **e04a1c39…**). Prior bound archived under `invalid_wp09_pre_memory_gate/`.

## 2027-01-01 — PR **#167**: LUTRAM bound core **6/6** + WP09 LUTRAM **1/1**

Cloud VM **`run_bound_cell.sh`** @ WP02 **`0a5d430`**: **6** LUTRAM T16 cells (P8/P64 × seeds 7/13/29); flat receipts under `results/matched_v2/core/lutram/…/T16/p_storage_*.json`; provisionals under `provisional_unbound/`. WP09 **`rearranged_synthetic`** T16 lutram P8 s7 → `intervention_runs/lutram/T16_P8_s7_rearranged/p_storage_P8_dist_s7_bound_lutram_wp09.json` (invalid pre-gate archive under `invalid_wp09_original_rom/`).

## 2027-01-01 — `matched_v2_accepted` bound scope 20/20 (PR **#171**)

Cloud VM: **`run_bound_accepted_cell.py`** / **`run_bound_cell.sh`** with `SERIES` + `IMAGE=PR16|T16`, WP09 `--scheduled-codes-file` (coordinator-side generator), `source_closure` manifest remap via `COORDINATOR_ROOT`. **20/20** cells pass `validate_bound_core_receipt` (9× PR16, 3× T16 P32, 7× WP08 replication, 1× WP09 intervention). Prior unbound `p_storage` moved to `provisional_unbound/` per cell. WP09 checks: treatment `op_stream_digest` ≠ control; `word_digest` matches rearranged manifest. Log: `/home/ubuntu/taalas-ws/matched-v2-bound-accepted.log`.

## 2027-01-01 — Bound INIT-S T16 core rerun (PR **#171** / evidence **#179**)

Cloud VM: **`run_bound_cell.sh`** @ WP02 `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea` for **6** cells (`init_s`, P8/P64 × seeds 7/13/29). All **qualified** on first attempt; `validate_bound_core_receipt` **[]** per cell. Routed BELs unchanged vs provisional unbound receipts (LUTX deltas **0**); fmax deltas **0** vs prior flat publish. Provisionals archived under `T16/provisional_unbound/`. Summary: `results/matched_v2/core/init_s/bound_rerun_summary.json`. One aborted parallel wave (missing `.venv` `PYTHON`) preserved under `results/matched_v2/runner_tests/bound_cells/`.

## 2027-01-01 — `matched_v2_accepted` INIT-S batch started (PR **#171**)

Cloud VM: detached **`matched_v2_accepted`** campaign at RTL **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** (**26** cells: 18 core + 7 WP08 replication + WP09 intervention). Generator: `--scheduled-codes-file` for WP04 rearranged stream (`c841bf5`); `write_synth_ys` absolute `netlist.json`. Orchestration: `/tmp/shadow_run_matched_v2_accepted.py`, `/tmp/matched_v2_accepted_batch.sh`; summary `results/matched_v2/core/init_s/matched_v2_accepted/campaign_summary.json`. **unverified** until batch completes.

## 2027-01-01 — Canonical T16 publish dirs (agent E / validator #144)

Relocated non-canonical artifacts out of `results/matched_v2/core/<family>/P*/s*/T16/`: **only** `p_storage_P{P}_{style}_s{seed}.json` at WP02 acceptance `0a5d430…` remains in `T16/`; acceptance run support → `wp02_accepted_support/T16/`; removed stray `*_shadow*` publish JSON from `T16/`. `validate_core_receipts.py` aligned with PR **#144** (`_shadow` filter + warning on shadow siblings).

## 2027-01-01 — INIT-S shadow: `single_slot_shadow` + WP02 acceptance T16 receipts

Cloud VM (openXC7 `68a64b2`, `xc7a200tsbg484`, PAR=2): full INIT-S shadow at RTL **`5ac4cf6`** (**26/26** qualified including WP09 intervention; `TAG_W=16` OOC). WP02 acceptance **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** — carry-over **denied** (OOC top differs from acceptance `emit_ooc.py`); **6/6** T16 INIT-S core cells (P8/P64 × seeds 7/13/29) rerun and published flat at `results/matched_v2/core/init_s/.../T16/p_storage_P*_init_s_s*.json` with `inputs.git_head` pinned to acceptance. Validator: `validate_core_receipts.py --dry-run-finalize` → **6** canonical receipts (24/30 families pending). Docs: `docs/matched_v2/shadow_init_s.md`.

## 2027-01-01 — WP09 bound proof published (PR **#181**)

Cloud bound `run_bound_accepted_cell.py T16 8 7 matched_v2_intervention` qualified on attempt **a1** (~47 s wall, peak RSS ~2.2 GiB): `results/matched_v2/intervention_runs/init_s/matched_v2_accepted/rearranged_synthetic/p_storage_P8_init_s_s7_matched_v2_accepted__intervention.json` (INIT-S campaign receipt body **`7f17ff42…`** retained on PR **#171**). Passes `validate_intervention_receipts.py` with loaded-memory gates and `runner_attestation` at generator **`5b477da`**.

## 2027-01-01 — WP09 canonical loaded-memory gate (PR **#181**, **L-185**)

Folded `generator/loaded_memory.py`: fingerprint INIT/readmemh payloads, regenerated-control compare in `post_synth_gates.py`, receipt `image_sha256` from `loaded_memory_sha256`. Manifest `loaded_memory_sha256` pins for init_s_P8 (`4ccb469c…` / `8a876510…`).

## 2027-01-01 — WP09 intervention loader + receipt gate (WP04/WP09, **L-185**)

Bound WP09 **rearranged_synthetic** T16 P8 `init_s` seed **7**: generator uses WP04 `eval/matched_v2/intervention/manifest_io.load_variant_scheduled_stream()` (stream **`6e4f0c74b285…`**, packed **`e04a1c396bf4…`**) for `emit_init_*` and copies frozen `t16_p8_op_rearranged_synthetic_packed.hex`. Prior receipts archived under `intervention_runs/init_s/invalid_wp09_original_rom/`. **Proof receipt** passes `validate_intervention_receipts.py` and `eval/test_matched_v2_intervention.py`: `results/matched_v2/intervention_runs/init_s/matched_v2_accepted/rearranged_synthetic/p_storage_P8_init_s_s7_matched_v2_accepted__intervention.json`.

## 2027-01-01 — PR **#181** retarget **`main`** after **#146** merge **`dfa4338`**

Merged **`origin/main`** into `cursor/wp09-intervention-memory-gate-e3a2`; kept **`main`** runner/WP02/WP04 closures; retained WP09 loaded-memory generator, proof receipt, and `runner_attestation`.

## 2027-01-01 — Merge `origin/main` into PR **#170** (WP02 **#147**, WP04 **#145**)

Merged post-**#147**/**#145** `main`; WP02/WP04 generator + qualification manifests from **`main`**. Sealed LOGIC T16 **6/6** flat receipts verified byte-identical (sha256 unchanged). Bound runner + **29/29** LOGIC results retained. PR **#170** merged to **`main`** as **`fd9239f`**.

## 2027-01-01 — Prospective multi-image v2 preregistration (agent E)

Branch `cursor/prospective-multi-image-v2-d574` off **`main`**: **ADR-137** cohort `prospective_multi_image_v2` — five holdout images (trained `b0_k`/`b3_q`, sparse `b0_q`, synthetic block, degenerate zero), **50**-cell grid, T16 `t16_clean_v1` copy predictions, frozen scorer `eval/matched_v2/prospective_v2/score.py` validated on synthetic pass/fail fixtures; prior-routing git pickaxe audit; mandatory memory-file archive rule. Seals under `results/matched_v2/prospective_v2/seals/`. **No** target EDA. **Simulated:** `eval/test_prospective_multi_image_v2.py`.

## 2027-01-01 — Prospective v2 disclosure amendment **`2027-01-01T11:45:00Z`** (post-**`aba561f1`**)

Disclosure-only amendment for WP02-bound runner fixes after preregistration seal **`796ca554`**. Verified on disk: `protocol_sha256` **`d07f246b…`**, `analysis_script_sha256` **`5824116d…`**, `predictions_sha256` unchanged vs freeze. No edits to frozen protocol/predictions/scorer bytes.

## 2027-01-01 — Prospective multi-image v2 stage-2 routing started (**#191**, seal **`796ca554`**)

After seal push **`796ca554`**, cloud VM launched **50** bound cells (`scripts/launch_prospective_v2_50.sh`, `MAX_PARALLEL=4`, WP02 **`0a5d430`**, `xc7a200tsbg484`, ADR-130 `toolchain_parity` + `publish_target_receipt.py` memory archives). Seals verified byte-identical to **`796ca554`**; scorer pin **`5824116d…`** unchanged. **Blinded** until **50/50** gated target receipts; no `score.py` on partial cohort.

## 2027-01-01 — Prospective v2 gated hash ledger (**ADR-142**, **#191**)

VM-only routing artifacts mitigated: each successful publish appends receipt + `.nextpnr.log` SHA256 to `prospective_multi_image_v2_gated_hash_ledger.json` (no metrics); `scripts/commit_prospective_v2_gated_ledger.sh` commits after each new row. At **50/50**, `scripts/commit_prospective_v2_routing_artifacts.sh` bulk-commits receipts, audits, `.nextpnr.log`, and `memory_archives/` (not `logs/` or `_attempts/`). First routing wave had fast `nextpnr` failures under **4-wide** startup contention; launcher now runs one **extra pass** for unpublished cells (**L-196**); ledger push uses fetch/rebase retry (**`8dd1e97c`**).

## 2027-01-01 — Prospective v2 four-shard relaunch + failure diagnosis (**ADR-143**)

**Root cause (not CHIPDB / not “cold start”):** `runner_stderr.log` on failed cells (e.g. `MI2_B3Q_OP_bram_P8__seed7`, `MI2_B0K_OP_logic_P64__seed7`) — `run checkout dirty (1 paths); refusing synthesis: weight_words.hex`. `assert_clean_tree` ran before Yosys; hence **no `nextpnr.log`** and misleading `nextpnr exit 1`. Disclosure amendment **`2027-01-01T12:00:00Z`**. Routing relaunch: **`SHARD=1..4` / `SHARD_TOTAL=4`**, partition by sorted `cell_key` (shard 1: `MI2_B0K/P64/s7/bram` … `MI2_B3Q/P64/s7/init_p`, **13** cells).

## 2027-01-01 — Prospective v2 receipt archive branch (**ADR-145**)

Coordinator VM lost all `runs/MI2_*` canonical files when an agent **`git add -A`** (646 paths, incl. receipts) then **`git reset --hard 4045246d`** — briefly-tracked trees are removed from the worktree (**L-199**). Policy: after each gated publish, **`scripts/push_prospective_v2_receipt_archive.sh`** pushes receipt + log + memory audit + `memory_archives/` to append-only **`cursor/prospective-v2-receipt-archive`**; routing branch keeps hash ledger only; **`guard_prospective_v2_routing_branch_tree.sh`** blocks accidental receipt commits. Disclosure **`2027-01-01T13:00:00Z`**.

## 2027-01-01 — Prospective v2 bram P64 ledger correction + republish gate (**ADR-144**)

`MI2_B0K/P64/s7/bram`: ledger row at git **`35747372`** (2027-01-01T11:43:58Z) recorded receipt **`9811029d…`** before the qualified run finished (**11:45:16Z**); those bytes are not on disk. Canonical rule: first post-**`aba561f1`** qualified, toolchain-stamped publish → **`f80e9473…`** (log **`42b1fbd9…`**). Bound `receipt_publish` **`9c504083…`** archived under `superseded_gated_receipts/`. Append-only `corrections[]`; full ledger audit **9/9** other rows OK vs disk. Launcher + `publish_target_receipt.py` refuse republish when ledger sha256 ≠ canonical path. Disclosure **`2027-01-01T12:30:00Z`**.

## 2027-01-01 — Prospective v2 three orphan ledger retractions + scorer re-route flags (**ADR-146**)

`MI2_B3Q/P64/s7/init_s`, `MI2_B3Q/P8/s7/dist`, `MI2_B3Q/P8/s7/init_s`: ledger rows committed before durable archive copies existed; receipt bytes not recovered. Append-only `retract_orphan_ledger_row` corrections retain prior receipt/log SHA256; additional `reroute_disclosure` block lists each key with **`receipt lost before archive existed, no metrics inspected`**. At **50/50**, `score.py` emits `rerouted_cells` and per-row `rerouted` from ledger only (no metrics inspection for disclosure). Amendment **`2027-01-01T13:30:00Z`**.

## 2027-01-01 — Prospective v2 CI flood mitigation (**ADR-147**)

Four-shard ledger/archive pushes queued full `ci` + `frozen-checkpoint` on every cell. **`[skip ci]`** on `commit_prospective_v2_gated_ledger.sh` and `push_prospective_v2_receipt_archive.sh`; workflows ignore **`cursor/prospective-v2-receipt-archive`** pushes; **`concurrency`** `cancel-in-progress` on `ci`, `frozen-checkpoint`, `artifact`.

## 2027-01-01 — Prospective v2 B3Q orphan retraction reversed (shard 2 restore)

Shard 2 (**bc-15d5d346**) had gated receipts on-VM; archive push **`fc483ae4`** + ledger backfill **`b525c358`**. Verified: `cursor/prospective-v2-receipt-archive` receipt+log SHA256 **match** `prior_ledger_*` in `retract_orphan_ledger_row`. Appended `restore_original_receipt` + `supersede_reroute_disclosure`; amendment **`2027-01-01T14:00:00Z`** withdraws re-route wording; `ledger_publish_gate` **skips** ledger rows without local files so shards do not re-run EDA.

## 2027-01-01 — Prospective v2 scorer pin + confound disclosure (**ADR-148**)

Codex rescore blocked on `analysis_script_sha256` mismatch (`d3c7df51…` vs frozen **`5824116d…`**). Restored `eval/matched_v2/prospective_v2/score.py` from **`796ca554`**; moved reroute/`MI2_DEG_Z` boundary annotations to **`score_integrity_sidecar.py`**; amendment **`2027-01-01T15:00:00Z`**. Primary scoring still uses sealed **`t16_clean_v1`** predictions while targets run WP02 **`0a5d430`** — supplementary **`score_supplementary_wp02_matched_reference.py`** + [prospective_v2_prediction_reference_mismatch.md](matched_v2/prospective_v2_prediction_reference_mismatch.md). **`reconcile_gated_memory_archives.py`** + richer INIT/logic memory publish. **`eval/test_prospective_multi_image_v2.py`**: **6** passed. Routing **25/50** continues.

## 2027-01-01 — Geometry #144 Table III + timing label (amendment **`100000Z`**)

Scorer **`score_geometry_reuse_corrected.py`**: `table_iii.caption` **`2/2 primary + 1/1 exploratory`** (replaces erroneous **`2/3 exact`**); `timing_label` **`nextpnr_timed measured_eda (routed placement)`**; `scorer_history_disclosure` (original stub, **xc7a100t** before primary **200T**). Rescored **`geometry_reuse_corrected_v1_score.json`**.

## 2027-01-01 — Prospective v2 resume shards S5–S9 (25 missing cells)

Prior routing shards finished idle at **25/50**. Owner launched **five** shards with disjoint cell lists (manifest **`routing_shard_manifest_2027-01-01T160000Z.json`**); `verify_routing_shard_manifest.py` confirms **25/25** coverage vs ledger gaps. Cloud coordinator policy: **no local routing**; ledger/archive integrity only;

## 2027-01-01 — Spurious routing_attempt_failed invalidated (**161000Z**)

Coordinator **tmux `prospective-v2-missing-s1`** (`ONLY_MISSING` + `launch_prospective_v2_50.sh`) appended **10** bogus `routing_attempt_failed` rows (`exit_code` **0**, null/empty logs). Causes: bash **`if run_cell; then`** left **`$?==0`**, missing **`/usr/bin/time`** (first three SYN_BLK), log redirect failures. **`wait_score`** / reconcile **did not** call `record_routing_failure`. Launcher stopped; script + recorder hardened; **`invalid_failure_record`** appended for all ten ids. **`wait_score_prospective_v2_at_50.sh`** / **`score_prospective_v2_cohort.sh`** after **50/50**.

## 2027-01-01 — Missing shard 3 (+3 gated); LOGIC publish fingerprint fix

[Routing shard 3](bc-170bedc3-050a-5b23-a25b-110b08a4cc93) gated **`MI2_SPQ/P8/s7/dist`**, **`MI2_SPQ/P8/s7/bram`**, **`MI2_SPQ/P8/s7/init_p`** → remote ledger **28/50**. One real failure each on **`MI2_SPQ/P64/s7/logic_inferred`** (`loaded_memory_parts empty` at publish), **`MI2_SPQ/P8/s7/init_s`**, **`MI2_SPQ/P8/s7/logic_inferred`**, **`MI2_SYN_BLK/P64/s7/bram`** (intervention threshold **not** reached). Coordinator: **`loaded_memory.py`** LOGIC **`.sv`** fallback fingerprint (**L-204**); manifest verifier tolerates manifest cells already gated while other gaps route on non-S5–S9 shards.

## 2027-01-01 — Resume shard S8 P64 LOGIC (+3 gated)

Routing shard (**bc-5b0d**, branch `cursor/prospective-multi-image-v2-d574`) parallel nextpnr for **`MI2_B0K`**, **`MI2_B3Q`**, **`MI2_SPQ`** **`P64`/`logic_inferred`/`s7`** (~**3** min wall each). First attempt failed pre-nextpnr (`safetensors` missing on cloud VM); **no** `routing_attempt_failed` rows. Publish fix **L-205** (`readmemh` path resolve); archive **`61dbfc05`**, **`492a6d5a`**, **`f1b0c126`** on `cursor/prospective-v2-receipt-archive`; ledger **`857cac74`** (+ SPQ row on **`117f3973`**). Remote ledger **41/50**.

## 2027-01-01 — Integrity: S7 invalidations, DEG_Z logic duplicate, B3Q archive gap

**S7:** six **`invalid_failure_record`** rows (misleading **`routing_attempt_failed`**, amendment **`164500Z`**). **`MI2_DEG_Z/P64/s7/logic_inferred`:** ledger canonical **`3ff2dd6f…`** (16:26:21Z); superseded **`7eea83f…`** under **`superseded_gated_receipts/…/manifest.json`**; archive HEAD already canonical; **route metrics match** (5296/7930/0 LUT/FF/BRAM, fmax **141.94** MHz). **`duplicate_qualified_archive_report.json`:** six cells with >1 qualified archive hash; **no route metric material diffs**. **`MI2_B3Q/P8/s7/bram`:** ledger **`929cd63c…`** without archive bytes (**ADR-145** disclosure **`b3q_p8_bram_archive_integrity_2027-01-01.json`**; recovery run **`a70b9333…`** differs).

## 2027-01-01 — Prospective v2 50/50: DEG_Z BRAM boundaries + cohort score

Closed **`MI2_DEG_Z/P8/s7/bram`** and **`MI2_DEG_Z/P64/s7/bram`** with preregistered **yosys-boundary** receipts (RAMB18/36=0, `family_primitive_check` failed, `falsification_boundary: true`, nextpnr skipped; amendments **`164500Z`/`164800Z`**). Runner fix: allow expected post-synth gate failure under **`MATCHED_V2_DEGENERATE_BRAM_BOUNDARY`**. **B3Q P8 bram** ledger correction to archived recovery **`a70b9333…`**. **`score_prospective_v2_cohort.sh`**: restore full archive bundle + audit backfill hook; **`score.py` unchanged** — primary **`scored_cohort_complete`**, H1 non-boundary **32/32** mismatches vs frozen preds, H2 **10/10** any-difference, H1 boundary degenerate **8** cells (all **`MI2_DEG_Z`** non-logic). WP02 supplementary **0/50** `holdout_matches_wp02_t16_geometry` on scored rows (reference mismatch disclosure).

## 2027-01-01 — Prospective v2 integrity + supplementary (frozen primary untouched)

Owner accepted frozen primary at **`6f9d3650`**. **No `score.py` / no re-score.** **`MI2_SPQ/P64/s7/bram`:** nextpnr reports **3× RAMB18E1, 0× RAMB36E1** at LUT/FF **5298/7922** (not identical packing vs **2× RAMB36** on other images); frozen primary **`ramb36_equiv=0.0`** from **`packed_triplet`** (counts **`ramb36e1` only**). Sidecar discloses **`ramb36_equiv_post_hoc=1.5`**. **`h1_boundary_degenerate.count=8`** vs sidecar **`all_mi2_deg_z_scored_rows=10`**: **8** = H1 boundary non-logic; **+2** = **`MI2_DEG_Z` `logic_inferred`**. **DEG_Z bram:** ledger utilization amendment **`180000Z`** (synth-only, not routed). WP02 supplementary: vendored **10** WP02 **`0a5d430`** T16 s7 core receipts; **50/50** reference **`ok`**. POST-HOC table: `prospective_multi_image_v2_posthoc_observed_geometry.json`.

## 2027-01-01 — Merge `origin/main` into PR **#151** (WP03 **#146**)

Merged post-**#146** `main` (**`dfa4338`**) into WP05 branch; kept **`main`** WP03 runner/generator/ADR **131**–**136** and sealed receipts; WP05 gate renumbered **ADR-137** (collision with WP03 **ADR-132**).

## 2027-01-01 — Merge `origin/main` into PR **#151** (WP09 **#181**)

Merged post-**#181** `main` (**`4491f50`**) into WP05 branch; kept **`main`** **ADR-137** loaded-memory gate and runner closures; WP05 acceptance gate renumbered **ADR-138** (later **ADR-151**).

## 2027-01-01 — PR **#173** merge `origin/main` (queue post **#171**/**#188**)

Merged latest **`main`** into `cursor/fccm-single-slot-shadow-init-p-3fc7`; INIT-P bound receipt bytes unchanged (WP09 json sha256 **`2c97603c…`**); **23/23** qualified. **ADR-170**.

## 2027-01-01 — PR **#171** merge to **`main`** (**`8a515164`**)

INIT-S shadow campaign (**#171**) landed on **`main`** atop WP03 **#146** and WP09 **#181** closures. **ADR-139**.

## 2027-01-01 — WP02 prototype decision evidence (ADR-138)

Branch `cursor/wp02-prototype-decision-222f` (**PR #188**): WP03 bound runner replays **30** T16 core cells at **`bfaa8c9`** into `results/matched_v2/prototype_decision/` with prototype pin overrides on `validate_bound_core_receipt`; baseline **`0a5d430`** from the same runner. **Measured_eda / nextpnr_timed:** prototype **30/30** qualified; pooled ΔLUTX **+22.5**, ΔFFX **+2**, mean Δfmax **−17.9 MHz**. **Simulated:** Icarus formal audit **PASS**. Report: [matched_v2/wp02_prototype_decision.md](matched_v2/wp02_prototype_decision.md). **No merge** of prototype into acceptance seal.

## 2027-01-01 — Merge `origin/main` into PR **#151** (**#188**/**#171**, **`1ea08a6`**)

Merged post-**#188** `main` into WP05 branch; retained **`main`** **ADR-138**/**ADR-139** and receipt bytes; WP05 acceptance gate later **ADR-151**.

Orchestrator (1 Jan): acceptance stays **`0a5d430`**; **`bfaa8c9`** documented as evaluated alternative (+22.5 LUTX, −17.9 MHz mean fmax) and threat-to-validity in `wp02_acceptance_record.json` + [wp02_prototype_decision.md](matched_v2/wp02_prototype_decision.md). **Simulated:** `test_full_matrix.py` **40/40** at acceptance RTL (`WP02_MATRIX_SHA=0a5d430…`, worktree via `resolve_rtl_dirs`) → `results/matched_v2/prototype_decision/wp02_sim_matrix_summary.json`. PR **#188** merged to **`main`** as **`1ea08a6d`**.

## 2027-01-01 — PR **#167** merge `main` post **#188** (`1ea08a6d`)

Merged **`origin/main`** at **`1ea08a6dd09594d887ab49e5f40ade4fcae919db`**. Took **`main`** WP02 prototype decision docs/evidence; LUTRAM **7** receipt JSON **sha256** verified unchanged. **ADR-144**.

## 2027-01-01 — PR **#167** merge `main` post **#171** (`8a515164`)

Merged **`origin/main`** at **`8a515164`**. Took **`main`** INIT-S bound receipts and runner/docs closures; LUTRAM **7** receipt JSON **sha256** verified unchanged. **ADR-143**.

## 2027-01-01 — PR **#191** prospective multi-image v2 → **`main`** (`b141641`)

Merged **`origin/main`** at **`b14164148ae54ec5db384138a8097bff59e2fc67`** (**#191** v2 after **#167**). Took **`main`** frozen primary **`6f9d3650`**, score pin **`5824116d…`**, and prospective v2 artifacts; WP05 qualification receipt JSON **sha256** unchanged on branch.

## 2027-01-02 — P64 arbiter shard merge + gap fill (PR #202 / #208)

Stacked branch **`cursor/p64-arbiter-shards-8ec6`** (PR **#208**) landed group manifests + per-tile shard JSON under `p64_arbiter_full/`; e.g. group **8** (**INIT_40** / **INITP_08**) and **13** (**INIT_68** / **INITP_0D**) **1024/1024** agree **learned**. Probe branch: extended **`merge_p64_arbiter_full.py`** (ingest `groups/group_*.json`, `BRAM_R_*` shards, dedupe); **`bram_ramb36_loc_for_tile`** + **`pmap`** on routed probes (**L-229**). Interim merge **50/64** cases on probe after group **1** ingest (**SHA `272743a7…`**). Gap groups **9–12+0** on coordinator/helpers at **`sample_y_step=1`**.

## 2027-01-02 — P64 arbiter group 1 + helper split (PR #202)

Worker group **1** on shards **`335f92cd`**: **INIT_08** / **INITP_01** × both tiles, **1024/1024** `agree_learned` (`g01_*.json`); ingested on probe @ **`d08158ab`**. Coordinator runs **group 9** (`p64-arbiter-g09`); **groups 10–11** and **12+0** delegated to helper VMs (PRs with shard JSON only, base **`fa8bb0dd`**).

## 2027-01-02 — P64 BRAM physical map arbiter + bitstreams (PR #202)

## 2027-01-01 — Merge `origin/main` into PR **#151** (**#191**/**#167**, **`b141641`**)

Merged post-**#191** `main` into WP05 branch; WP05 gate later **ADR-153**; qualification + prospective score hashes intact.

## 2027-01-01 — PR **#173** INIT-P → **`main`** (`0fec584`)

**#173** landed on **`main`** after **#191**/**#167**; INIT-P **23/23** bound (**ADR-170**).

## 2027-01-01 — PR **#151** `ci / test`: prospective subprocess interpreter (**L-222**)

Fixed `eval/test_prospective_multi_image_v2.py` subprocesses that called host `python3` without venv deps or repo `PYTHONPATH` (aligned with **#192** `99598246`). WP05 qualification receipt **sha256** unchanged.

## 2027-01-01 — Merge `origin/main` into PR **#151** (**#173**, **`0fec584`**)

Merged post-**#173** `main` into WP05 branch; kept **`main`** **ADR-170** and frozen score pin **`5824116d…`**; WP05 qualification receipt **sha256** bytes unchanged.

Merged **`origin/main`** at **`86bf27f6`** (post **#167** LUTRAM/single-slot) into **`cursor/prospective-multi-image-v2-d574`** after integrity **#203** @ **`1f3080f1`**. **Frozen primary** remains @ **`6f9d3650`** (owner **50/50**): **H1** holdout **0/32**; **H1 boundary (MI2_DEG_Z non-logic)** **0/8**; **H2** **10/10** `any_difference`. Sidecar/supplementary/post-hoc from **#203** retained.

## 2027-01-02 — PR **#178**: merge **`main`** **`7ab4cf76`** (**#150** 100T)

Merged **`origin/main`** at **`7ab4cf76`** into **`cursor/codex-evidence-audit-track-c-7dba`** for mergeability after **#150** landed 100T device replication on **`main`**.

## 2027-01-02 — PR **#178**: Codex re-score 3 manuscript hygiene

Per owner box note `codex_rescore_0102.md`: INIT-P stall **fail/fail/pass**; outer incremental **0.572**/**2.872**\,s; no cold break-even claim; v2 **48**+**2** synth-only; **ADR-148**/**ADR-153**. **Simulated:** `make -C paper/track_c anon`, lints.

## 2027-01-02 — PR **#178**: CI `push` trigger + prospective v2 subprocess tests

**`916bf529`**: fix invalid `branches`+`branches-ignore` in `ci.yml` (**L-222**). **`eval/test_prospective_multi_image_v2.py`**: child processes use `sys.executable` and `PYTHONPATH` so `ci` `test` job subprocess gates see the venv.

## 2027-01-02 — PR **#178**: anon-export scrub for v2 `nextpnr.log` paths

**L-223:** mirror manifest `results/matched_v2/prospective_v2/runs/` left Cloud Agent `/agent/repos/…` in unstripped `.log` files; add `.log` to `scrub_anon_mirror.py` text suffixes.

## 2027-01-01 — PR **#150** merge **`origin/main`** (**`0fec584`**, **#173**)

After **`d194361`** CI green, **`main`** advanced with **#173** INIT-P shadow. Merged into `cursor/fccm-matched-v2-wp11-device`; device ADRs **151**/**152**; 100T score JSON sha256 unchanged (**H1 24/24**, **H2 6/6**).

## 2027-01-01 — Merge `origin/main` into PR **#151** (**#150**/**#173**, **`7ab4cf7`**)

Merged post-**#150** `main` into WP05 branch; **ADR-153**; harness **L-218**–**L-221**; qualification receipt bytes unchanged.

## 2027-01-02 — PR **#178**: merge **`origin/main`** **`db6b5a0f`** after anon-export fix

Re-merge **`main`** after **`b303fe22`** (**L-223** `.log` scrub); keep negated `ci.yml` push filter.

## 2027-01-02 — Full P64 BRAM arbiter sweep (PR **#202** / **#208**, in progress)

**Measured_eda:** `run_all_p64_arbiter_shards.sh` on cloud coordinator (openXC7); **16** parallel workers on dedicated VMs; representative INIT bands + **INITP_00…0F** × **BRAM_R_X51Y130/Y125**; **256** Y, step **1**. Interim receipt `p64_routed_map_arbiter_full.json` via `merge_p64_arbiter_full.py` when shard campaign completes. Completed shards to date: **agree_learned / n_probes = 100%** on dense groups. **ADR-158**.

## 2027-01-02 — P64 full arbiter shard campaign (PR **#208**, merge `main`)

Branch `cursor/p64-arbiter-shards-8ec6`: merged **`origin/main`** and remote shard branch; parallel cloud groups from `shard_plan.json` via `p64_arbiter_shard_group.py` (**`sample_y_step=1`**). **Measured_eda:** manifests **`group_02.json`–`group_15.json`** (14 groups); **group 6** (**INIT_30** + **INITP_06**, dual **BRAM_R** tiles) **1024/1024** → **`learned_greedy_subseq`**, wall **~2718** s, manifest SHA prefix **`b1f8689e…`**. **ADR-154**.

## 2027-01-02 — P64 full BRAM arbiter shard **group 11** (measured_eda)

**Worker group 11** (`cursor/p64-arbiter-group11-a0c1` into `cursor/independent-physical-bram-probe-8ec6`): four parallel `bram_p64_full_arbiter` shards at **`sample_y_step=1`** on **INIT_58** / **INITP_0B** × **BRAM_R_X51Y130** + **BRAM_R_X51Y125** (**256** Y per tile-key). Artifacts: `results/matched_v2/reuse/p64_arbiter_full/shards/g11_*.json`, manifest `groups/group_11.json`. **Probe_count totals:** **1024** probes; **agree_learned 1024**; **agree_indep_routed_convention 64**; **agree_indep_internal 64**; wall **~5038** s; per-shard peak RSS **~2241** MiB (cloud openXC7, 4-way parallel).

## 2027-01-02 — P64 arbiter groups **0–1** **BRAM_R_X51Y130** identity rerun (measured_eda)

**L-224** audit: legacy **Y130** shard JSON / rollups for groups **0** and **1** carried **Y125** `tile` or FASM. Cloud VM reran only the four **Y130** tile-keys from **`shard_plan.json`** (**INIT_00**, **INITP_00**, **INIT_08**, **INITP_01**) with `bram_p64_full_arbiter --sample-y-step 1` (four parallel jobs). **Per-shard:** **agree_learned 256/256** each; **256/256** `routed.fasm` files cite **BRAM_R_X51Y130**; peak RSS **2240832–2240928** KiB. Rebuilt **`groups/group_00.json`** and **`group_01.json`** (**1024/1024** **`agree_learned`**); **`verify_p64_arbiter_groups --expect 0 1`** pass. **`rebuild_p64_arbiter_group_manifest.py`** + stricter **`p64_arbiter_shard_identity`** FASM walk.

## 2027-01-02 — P64 full BRAM arbiter shard **group 01** (measured_eda)

**Worker group 1:** `python3 -m fpga.matched_v2.reuse.bram_p64_full_arbiter` with **`--sample-y-step 1`** on **INIT_08** / **INITP_01** × **BRAM_R_X51Y130** + **BRAM_R_X51Y125** (**256** Y per tile-key). Artifacts: `results/matched_v2/reuse/p64_arbiter_full/shards/g01_*.json`, rollup `shards/group_01.json`. **Probe_count totals:** **1024** probes; **agree_learned 1024**; **agree_indep_routed_convention 512**; **agree_indep_internal 64**; wall **~11545** s (cloud openXC7; probe workdirs gitignored).

## 2027-01-02 — P64 arbiter closeout ownership (groups 9–11)

Owner: **group 0** already **1024/1024** on probe — Helper B cancelled; coordinator disarmed **group-0** timer fallback. **Group 9** coordinator VM (`run_group9_local.sh`); prefer merge from worker **bc-11996c39** if its probe PR passes verifier first (stop local). **Group 10** original worker **bc-65b1ccf1** finishes **step=1** PR into probe; spare g10 VM cancelled. **Group 11** worker **bc-ac2a4e16** at **step=1**. Final **`merge_p64_arbiter_full`** + **`READY`** on **#202** when **0–15** verify and CI green.

## 2027-01-02 — P64 arbiter **group 9** on probe (worker **bc-11996c39**)

Cherried **`29876c59`** artifacts onto **`cursor/independent-physical-bram-probe-8ec6`**: **`groups/group_09.json`** SHA **`6fa655797bb359fcb34bcf1774e556c6d94ca81b975bbaf3afc4d3c05f5ba258`**, four shard JSONs; **`verify_p64_arbiter_groups --expect 9`** OK (**1024**, step **1**). Worker PR **#214** targets **`main`**; probe integration is direct on **#202** branch. Local coordinator **`run_group9_local`** stopped.

## 2027-01-02 — P64 arbiter group 9 L-224 metadata repair

**FASM** on `work/BRAM_R_X51Y130_{INIT_48,INITP_09}` shows **`BRAM_R_X51Y130.`** only; **`routed_probe_tile`** repaired to **Y130** on shard JSON + **`group_09.json`** `per_key` (**ADR-163**). Helper VMs rerunning Y130 keys groups **0–1**, **2+12**; coordinator **Y130/INIT_50** + group **10** tmux.

## 2027-01-02 — P64 arbiter L-224 identity audit (groups 0–15)

**`verify_p64_arbiter_groups`** now checks filename tile/key vs document and optional **`work/*/routed.fasm`** `BRAM_R_*` site (**`p64_arbiter_shard_identity.py`**). **`BRAM_R_X51Y130_INIT_50.json`** removed: inner **`tile`** and FASM were **Y125** only (mis-copied `s_` shard). Real **Y130/INIT_50** rerun in tmux **`p64-arbiter-y130-init50`**. Remaining identity failures: metadata-only **L-224** on groups **0–1**, **2** (`routed_probe_tile`), **12** (`per_key.tile`); group **9** FASM **Y130** OK with stale `routed_probe_tile`.

## 2027-01-02 — Integration **#192** on **`main`** (`9268f750`)

**PR #202** closeout (**ADR-162**): after groups **10–11** measured_eda, final arbiter merge, retarget **#202** to base **`main`**, merge **`origin/main`**, resolve conflicts, keep **`main`** Track C gates (**8-page** body enforce, **`eval/track_c/fccm_committed_tables.py`** vs committed receipts), then **`READY`** on green CI.

## 2027-01-02 — P64 arbiter **groups 2 & 12** Y130 identity rerun (**L-224**, measured_eda)

On **`cursor/independent-physical-bram-probe-8ec6`**: reran **`bram_p64_full_arbiter`** with **`--tile BRAM_R_X51Y130`**, **`--sample-y-step 1`** (256 probes each) for shard-plan **group 2** (**INIT_10**, **INITP_02**) and **group 12** (**INIT_60**, **INITP_0C**). **Y125** shards for **group 12** split out of the prior manifest into `shards/BRAM_R_X51Y125_INIT_{60}.json` / **INITP_0C** (unchanged probe counts). **FASM:** **256/256** probes per Y130 shard carry **BRAM_R_X51Y130** lines in `routed.fasm`. **`verify_p64_arbiter_groups --expect 2 12`** pass with identity + FASM gate. Per-shard **agree_learned:** **256** each (**1024** per group). Peak RSS **~2241** MiB (cloud openXC7; parallel pairs).

## 2027-01-02 — Y130/INIT_50 parallel shard + cleanup guard (**L-233**)

**Group 10:** coordinator **`run_y130_init50_parallel.sh`** (four **y** chunks × **`P64_PROBE_WORKERS=4`**, merge via **`merge_p64_arbiter_shard_partials.py`**) races owner backup VM; **`try_install_p64_shard.sh`** installs the first passing **`BRAM_R_X51Y130_INIT_50.json`**. **`p64_arbiter_work_guard`** + **`cleanup_stale_l224_probe_trees.py`** — no **`rm -rf`** on active **`work/`** or locked trees.

## 2027-01-02 — Codex rescore 5 closeout artifacts on **#202** (groups-only merge)

**`merge_p64_arbiter_full --groups-only`** replaced the stale **12 576**-probe aggregate with **15/16**-group totals (**15 360** walks, **`verdict=learned_greedy_subseq`**, **`arbiter_complete: false`** until group **10**). Receipt includes **`coverage_attestation`** (walks ≠ model trits). Committed **`p64_adjudicated_bram_map.json`** (+ **`sha256`**) and **`p64_arbiter_fasm_attestation.json`** (per-probe FASM hashes on disk; full **`tar.xz`** optional). Removed stale top-level **`BRAM_R_X51Y130_INIT_48`** tree shadowing **`work/work/`**; **`verify_p64_arbiter_groups --expect 9`** OK. **ADR-164**, **L-234**.

## 2027-01-02 — Backup runner **Y130/INIT_50** shard (**measured_eda**, group **10**)

Cloud backup VM on **`cursor/independent-physical-bram-probe-8ec6` @ `9deae546`**: **`openXC7`** install via **`fpga/cloud_nexys_toolchain_install.sh`**, then four **y** partials **`192:256`**, **`128:192`**, **`64:128`**, **`0:64`** (reverse launch order) with **`bram_p64_full_arbiter --probe-workers 4`**, merge **`merge_p64_arbiter_shard_partials.py`** → **`shards/BRAM_R_X51Y130_INIT_50.json`**. **FASM:** **256/256** `routed.fasm` cite **`BRAM_R_X51Y130`**; **`verify_p64_arbiter_groups --expect 10`** OK (**1024/1024** **`agree_learned`** group rollup). Per-shard **agree_learned 256/256**; per-chunk peak RSS **~2241** MiB (**`2240552`–`2240620` KiB**). **L-235:** partial retry scoped to chunk **Y**; worktree prewarm in **`run_y130_init50_parallel.sh`**.

## 2027-01-02 — Full P64 arbiter receipt **closed** (**#202**, PR **#224**)

Installed backup **`BRAM_R_X51Y130_INIT_50`**, rebuilt **`group_10`**, **`verify_p64_arbiter_groups --expect 0–15`** OK (stale top-level **Y130** probe trees removed per **L-224**). **`merge_p64_arbiter_full --groups-only`**: **`arbiter_complete: true`**, **16 384/16 384** **`agree_learned`**, **`ARBITER_FULL_SHA256=20020bacce9893eca14d0031e8d5170379ddea6a2363bd56b89e2a272e6729b3`**. **`p64_adjudicated_bram_map.json`** **64** cases, **`sha256=e9785941e0a9e72bd60828369526faad64e577860d0ce3dcdde463665094a694`** (feeds **#223** primitive-decode work). Coordinator parallel **INIT_50** run stopped.
