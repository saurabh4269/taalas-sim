# FPGA flow

Deep technical notes (packing, token interface, pipelined ROM rationale, bit-exact test list) stay in [fpga.md](fpga.md). Output-parallel projection integration (Brief N): [fpga-op-engine.md](fpga-op-engine.md). This file is the operating guide and run log.

Nexys Video clock cohorts, D1 smoke shell, UART protocol v2, and volatile-only programming (`openFPGALoader -m`) are documented in [fpga-board-shell.md](fpga-board-shell.md) (W12; no board timing or bitstream results claimed from this doc).

## Tools

| Flow | Tools |
|---|---|
| ECP5 | Yosys `synth_ecp5`, nextpnr-ecp5 0.8 (published bitstreams, nix store `nextpnr-0.8`) and 0.6 (apt, local pipelined comparisons, Yosys 0.33), Project Trellis `ecppack` |
| Artix-7 xc7a200t | Area synth: Yosys 0.33 `synth_xilinx -family xc7 -noiopad`, top `chip_top_fpga`. P&R synth: Yosys without `-noiopad`, top `chip_top_fpga_io`. openXC7 (nextpnr-xilinx 1.0.0, prjxray 0.9.2, chipdb file `xc7a200tfbg676.bin`, `fasm2frames`, `xc7frames2bit`) installed by `fpga/install_openxc7.sh` into the Nix store, paths written to `env/openxc7.sh`. The generic `chipdb-xc7a200t.bin` name aborts in nextpnr ([L-29](lessons-learned.md)). Package-named files `xc7a200tfbg676.bin` and `xc7a200tsbg484.bin` are both symlinks to that same 59 MiB database; nextpnr-himbaechel takes the package from `--device`. A later install is a no-op when that env file and its chipdb are still present. The Nexys Video bring-up smoke image was packed through this flow on 2026-12-06; see `results/nexys_bringup_openxc7.json` |

## Commands

```bash
fpga/run_fpga.sh slice 25k 150            # ECP5 (also tile, proj 45k 100); PIPE=1 for rom_lut_pipe
fpga/run_ecp5_local.sh slice 150          # local apt nextpnr 0.6 comparison
fpga/run_full.sh                          # xc7a200t area synth, -noiopad, top chip_top_fpga
fpga/run_full.sh stat                     # re-read yosys.log (0.33 text or 0.62 text/JSON)
CHIPDB=... fpga/run_full.sh pack          # resynth, nextpnr --pack-only, stop after SLICE_LUTX
CHIPDB=... fpga/run_full.sh pnr           # place and route (only after pack is under 100%)
LAYERS=1 fpga/run_full.sh pnr             # first layer only, runs/fpga/slice1
fpga/install_openxc7.sh                   # writes env/openxc7.sh, or exits 0 if it is already valid
fpga/run_xc7_box.sh pack                  # the box command: resynth and pack, no place
fpga/run_xc7_box.sh                       # full model: place, route, bitstream
fpga/run_xc7_box.sh slice                 # 1 layer (80 macros); LAYERS=2 for 160
fpga/run_box_builds.sh                    # driver: install, then pack (not place)
make fpga-test                            # Verilator of chip_top_fpga, needs make compile
fpga/cloud_nexys_toolchain_install.sh     # cloud VM: openXC7/Yosys restore (wraps restore_box_toolchain.sh)
fpga/cloud_nexys_prepare.sh               # fresh clone: venv + requirements.txt, make compile path, wmat digest gate
fpga/cloud_nexys_full_flow.sh             # full Nexys chip (calls prepare + verify_weights; needs openXC7 env)
fpga/p_storage/pilot7_preflight.sh        # staged P=8 BRAM Yosys preflight (PILOT7); RAMB audit on box only
fpga/p_storage/pilot7_summary.py          # aggregate PILOT7 OOC receipts → results/pilot7_p8_ooc_summary.json
fpga/p_storage/run_pilot7_p8_seed_sweep.sh # PILOT7 P=8 six-family OOC on xc7a200tsbg484 (SEEDS / IMPLEMENTATION_ATTEMPT env)
fpga/p_storage/run_pilot7_p16_p32_sweep.sh # PILOT7 P=16 and P=32 six-family OOC (seed 7, attempt pilot7_c6)
fpga/p_storage/run_pilot7_clean_sweep.sh     # PILOT7 P=4,8,16,32,64 six-family OOC (seed 7, attempt pilot7_clean_v1)
fpga/p_storage/run_pilot7_clean_v1_sweep.sh  # PILOT7 P∈{8,16,32} six-family OOC (SEEDS, PARALLEL_JOBS; attempt pilot7_clean_v1)
fpga/p_storage/run_t16_clean_sweep.sh      # T16 b0_q 128×128 holdout_size OOC (seed 7, attempt t16_clean_v1; ADR-087)
fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh  # T16 P=64 INIT-S vs BRAM ten-seed paired replication (ADR-115)
fpga/p_storage/run_pr16_prospective_v1_sweep.sh    # PR16 prospective_v1 multi-seed OOC wrapper (ADR-112)
fpga/p_storage/run_prospective_v1_seed7_sweep.sh   # PR16 holdout_content OOC grid (seed 7, pr16_prospective_v1; ADR-112)
fpga/p_storage/run_prospective_v1_seed7_resume.sh  # resume/skip-P64 parallel sweep for prospective_v1 seed 7
fpga/p_storage/run_prospective_v1_seed29_sweep.sh  # PR16 prospective_v1 OOC → sealed/prospective_v1/seed29/ (ADR-112)
fpga/p_storage/run_prospective_v1_sweep.sh         # PR16 b1_q holdout_content OOC → sealed/prospective_v1/seed{N}/ (ADR-112)
fpga/p_storage/run_seed10_replication_sweep.sh  # Ten-seed near-crossover replication (ADR-097; EXTRA_SEEDS, TOPUP_SEEDS, pre-emit)
fpga/p_storage/run_t16_p16_bram_lutram_seed10.sh  # T16 P=16 BRAM vs LUTRAM paired ten-seed (ADR-108; ADR-097 seeds)
fpga/p_storage/run_pilot7_p8_bram_lutram_paired.sh  # PILOT7 P=8 BRAM vs LUTRAM paired ten seeds (ADR-104)
fpga/p_storage/run_t32_logic_banked_v1_sweep.sh   # T32 LOGIC-only post-hoc 15 corners (ADR-110)
fpga/p_storage/run_t32_logic_banked_v2_sweep.sh   # T32 LOGIC high-P retry 9 corners (ADR-111)
fpga/p_storage/write_synth_ys.py          # per-family Yosys script writer for run_storage_width.sh
fpga/p_storage/verify_ooc_datapath.py     # post-synth datapath + INIT leaf-count gate (before nextpnr)
fpga/p_storage/physical_census.py       # routed BEL census + critical-path breakdown for receipts (ADR-079)
```

### Softmax `exps` LUTRAM (ADR-065)

`chip_core` softmax exponentials use `(* ram_style = "distributed" *) exps_mem[0:159]` (1W1R, no reset). Reference pattern: `fpga/rtl/exps_lutram.sv`. **Simulated:** Verilator logit agreement unchanged (`fpga/test_chip.py`, `model/test_rtl_logit_match.py`). **Synthesis/pre-route estimate (Yosys 0.33, isolated module):** 30× `RAM32M`, 342 cells vs **measured** **2720** `FDRE` on full-chip placed `u_core.exps` before this fix (box `chip_placed.json`; full-chip resynth **unverified** from cloud).

### S0 matched memory (W06, ADR-062)

Aligned family A lives in `fpga/rtl/weight_storage_mem_p.sv` (`weight_storage_bram_aligned_p`, `weight_storage_lutram_p`): packed `N/P` words, one useful register stage, no dummy write and no aligned padding word. Family U is `fpga/rtl/weight_storage_unaligned.sv` (even/odd banks, `Lr=2`). Packing scripts: `fpga/p_storage/memory.py` and `emit.py` (default `--image pilot7` seed-7 digest `15f26362393a12a59224b9b66a600d7f9ed3c118c9e3c867d9438e7a30f9a9a2`; trained **T2**/`--image t2`; **T16**/`--image t16`; blind **T32**/`--image t32` for `b1_gate` 128×256, controller ROM bind `964fe29f…`; even/odd bank hex; `pilot7_bram_plan.json` is **projected**). T16 **`t16_clean_v1`** (ADR-087): `results/p_storage_P{4,8,16,32,64}_*_s7_t16_clean_v1.json`. T2 **`t2_clean_v1`**: **90/90** `results/…_s{7,13,29}_t2_clean_v1.json` (ADR-083/086/099). T32 sealed **`t32_clean_v1`**: `sealed/t32_clean_v1/seed{7,13,29}/` (**90/90 measured_eda**, 2026-12-29); `write_sealed_manifest.py --combine`; partition `holdout_size`; **15** LOGIC **`datapath_pruned`** total (**5** $P$ × **3** seeds; L-111/L-122). Post-hoc **`t32_logic_banked_v1`** (**ADR-110**): `fpga/p_storage/run_t32_logic_banked_v1_sweep.sh` writes `results/p_storage_*_t32_logic_banked_v1.json` (not sealed; inventory `eval/t32_logic_banked_inventory.py`; **measured_eda (2026-12-30):** **15** LOGIC receipts **6/15** routed at P=4,8 — `results/t32_logic_banked_v1_cohort_report.json`). Drivers `run_t32_seed{7,29}_sweep.sh`, `t32_parallel_jobs.sh`; toolchain `fpga/restore_box_toolchain.sh` / `cloud_nexys_toolchain_install.sh` (ADR-090). All **`{pilot7,t2,t16,t32}_clean_v1`** OOC tops use `emit._ooc_top_sv` → **`weight_unit_p` + `ternary_mac_p`**. E06 **simulated:** `eval/test_t16_consumer.py` (ADR-091). Receipts record `critical_path_breakdown.cp_owner`. Matched six-family OOC tops share `rst_n`, trit-linear addressing, and `weight_unit_p` probe closure (ADR-071). `eval/test_weight_storage_p.py` exhaustive P=8 family equivalence is **simulated**. OOC **LUTRAM** (`dist`) uses `weight_storage_dist_ooc_p` (same inference pattern as `exps_lutram.sv`, 32-bit padded words, word-hex `$readmemh`); OOC **BRAM** uses `weight_storage_bram_aligned_p` with `-DWEIGHT_STORAGE_FORCE_BLOCK_RAM` (ADR-080). All six PILOT7 matched families on cloud openXC7 use `write_synth_ys.py` with `read_verilog -sv`, `-DWEIGHT_STORAGE_YOSYS_OOC`, Nexys-style `begin:map_luts` + RAM-aware `abc -lut 6` + Xilinx `techmap` (no `flatten+abc9`; ADR-076). `verify_ooc_datapath.py` rejects LUT fallback on `bram`/`dist` (zero `RAMB*` / zero distributed-RAM primitives). RAM primitive gate receipts: `results/p_storage_P8_*_s7_pilot7_ramgate.json` (**measured_eda**, 2026-12-21). After Yosys, `verify_ooc_datapath.py` runs on every family; `verify_ooc_init.py` on INIT-P/S. **measured_eda** P=8 seed **1** aggregate: `results/pilot7_p8_ooc_summary.json` (ADR-070). P=8 implementation seeds **7, 13, 29** (ADR-076 closure): `results/p_storage_P8_{family}_s{7,13,29}_pilot7_c6.json` and per-seed `results/pilot7_p8_ooc_summary_s{seed}_pilot7_c6.json` (cloud 2026-12-21; ~15 min wall for 18 corners from receipt timestamps, peak RSS **unverified** on cloud VM). Superseded pre-ADR-076 attempt: `*_pilot7_p8_main.json`. P=4, P=16, P=32, and P=64 implementation seed **7** receipts: `results/p_storage_P{4,16,32,64}_{family}_s7_pilot7_c6.json` (cloud 2026-12-21). Under ADR-076 all **48** corners across those widths pass datapath gate and **nextpnr-timed** route on `xc7a200tsbg484` except where noted for FREE (`fit_eligible: false`, ADR-072). Routed fmax values are **nextpnr-timed**, not board-measured. FREE arms remain `fit_eligible: false` (`pilot7_free_timing_unverified`) by PILOT7 C6 policy (ADR-072). Cloud VM runs may leave `wall_s` / `peak_rss_kib` null when `/usr/bin/time` is absent. Box BRAM port audit beyond synthesis inference still required.

`fpga/run_full.sh pnr` writes `results/fpga_full_pnr_synth.json` from `yosys.log`. `fpga/run_full.sh pack` writes `results/fpga_full_shrunk_synth.json` and `runs/fpga/full/pack_util.json`, and does not place. The area number stays in `results/fpga_full_synth.json`. `REUSE_SYNTH=1` reuses `chip.json` only when `runs/fpga/full/synth.stamp` is `chip_top_fpga_io iopad-seqdiv` and `python3` can `json.load` the file. The 01:37 IST stamp (`iopad` without `seqdiv`) does not match, so that 208% netlist is not reused. The 02:11 IST pack is in `results/fpga_full_pack_seqdiv.json` (`SLICE_LUTX` 100,787 / 134,600, 74.9%). The 02:40 IST place of that netlist was killed at 20:07 IST on 5 Dec (L-32). A `-noiopad` netlist is never reused. A file that does not end with `}` is not stamped. Q16 division in the full model is `q16_div` ([L-31](lessons-learned.md)).

`PLACER` is `sa`, `heap`, or `static` (nextpnr 1.0.0; default `static`). `PN_TIMEOUT` (default `10h`) is GNU `timeout` around nextpnr. Exit 124 is written to `status.log` and `nextpnr.log` and the step fails. `-v` is always on. `NEXTPNR_DEBUG=placer`, `router`, or `all` adds that debug flag. Heap also gets `--placer-heap-cell-placement-timeout` (`PLACER_HEAP_TIMEOUT`, default `300000`). The wrapper appends a line to `status.log` every 5 minutes while nextpnr is running.

`fpga/run_xc7_box.sh slice` (or `LAYERS=2 fpga/run_xc7_box.sh slice`) synthesizes the first 1–3 layers into `runs/fpga/sliceN`. One layer is 80 of the 320 ROM macros. The stamp is `chip_top_fpga_io iopad-seqdiv-LN`, so it cannot reuse the 4-layer json. A slice fmax is not the 4-layer fmax. The full-model command is still `fpga/run_xc7_box.sh`.

Box, from the repo root, after `git pull` of `cursor/ternary-mask-rom-asic-1e3b`. Do not wrap these in `/usr/bin/time`. The full model was relaunched at 08:13 IST on 6 Dec with `PN_TIMEOUT=40h` (PID in `logs/fpga_driver.pid`). Do not start it again, and do not start the slice until that process has exited. The slice commands are below. Do not launch the full model again.

`LAYERS=2 fpga/run_xc7_box.sh slice` is the two-layer run (`runs/fpga/slice2`, 160 macros). `PLACER=heap` or `PLACER=sa` overrides the default. `ROUTER=router1` or `router2` (default `router2`, which is what a run with no `--router` already used). `STAGE=place` writes `runs/fpga/<run>/chip_placed.json` and does not route. `STAGE=route` loads that file with `--no-pack --no-place`. `CLK_NS=40` rewrites the clock to 40 ns (25 MHz) for that run; the committed XDC stays 11.111 ns. A run that hits the cap says `nextpnr hit the 10h wall-clock cap` in `runs/fpga/<run>/status.log`.

The 20:35 IST runs both placed and then lost the placement when the router hit 10 h, because nextpnr writes its JSON at the end. Do not start the slice while the 08:13 IST full-model job (`PN_TIMEOUT=40h`) is still running. After it exits, from the repo root:

```bash
# Place once. 40 ns is under the 29.28 MHz pre-route estimate. router1 is the
# router the 10 h runs did not use (those were router2).
mkdir -p runs/fpga/slice1 logs
CLK_NS=40 ROUTER=router1 STAGE=place PN_TIMEOUT=8h \
  setsid nohup fpga/run_xc7_box.sh slice \
  > runs/fpga/slice1/place.log 2>&1 < /dev/null &
echo $! > logs/fpga_slice_place.pid

# After that exits 0, route the placed JSON. This does not place again.
# CLK_NS here would not change the clock: the placed JSON keeps target_freq.
# The copy used for routing drops the saved router setting, so ROUTER applies.
# This step does not rebuild the measured delay matrix.
ROUTER=router1 STAGE=route PN_TIMEOUT=10h \
  setsid nohup fpga/run_xc7_box.sh slice \
  > runs/fpga/slice1/route.log 2>&1 < /dev/null &
echo $! > logs/fpga_slice_route.pid
```

`STAGE=all CLK_NS=40 ROUTER=router1 fpga/run_xc7_box.sh slice` is one nextpnr. That one builds the measured delay matrix and reads the XDC clock. It does not keep the placement if the router is killed. A slice result is not the 4-layer fmax.

Before `write_json`, the script runs `hierarchy -purge_lib` and `setattr -unset src`, then `write_json` with `-noscopeinfo` when that Yosys lists it. It does not pass `-compat-int`: nextpnr-xilinx rejected 1,208 `LUT5.INIT` integers at or above 2^31 within 4 s (L-28). The partial file is `runs/fpga/full/chip.json.partial` until it parses. An empty `yosys.time` or `stat.json` is a warning; the step follows the Yosys log. Status lines go to `runs/fpga/full/status.log`. The driver also writes `runs/fpga/step_*.log` (line-buffered) and copies it to `logs/` after the step. Nothing in these scripts stops a log at 4,096 bytes.

Run heavy ones detached. For the resynth, do not wrap the script in `/usr/bin/time` (see [status.md](status.md#next-steps)). Scripts need `numpy`: `gen_model.py` imports `model.reference`; the Nix devshell Python has none, so set `PYTHON` to a venv python (see [status.md](status.md)).

## P&R pins

`fpga/constraints/chip.xdc` constrains the four ports of `chip_top_fpga_io`. The balls are the AC701 (XC7A200T-FBG676) assignments in Xilinx UG952 v1.4, which is this package. This repo has not been run on that board.

| Port | Ball | Net (UG952) | IOSTANDARD | Source |
|---|---|---|---|---|
| `clk` | P16 | `FPGA_EMCCLK` | LVCMOS33 | Table 1-8, SiT8103 90 MHz single-ended |
| `rst` | U4 | `CPU_RESET` | SSTL15 | Table 1-24, active-high pushbutton |
| `uart_rx` | T19 | `USB_UART_TX` | LVCMOS18 | Table 1-18, FPGA data in |
| `uart_tx` | U19 | `USB_UART_RX` | LVCMOS18 | Table 1-18, FPGA data out |

The clock constraint is 11.111 ns, the EMCCLK period from that table, not a measured fmax. The wrapper inverts `rst` because the button is active-high and `chip_top_fpga` reset is active-low. Board polarity is unverified. AXI-stream and `dbg_*` stay on `chip_top_fpga` and are tied off inside the wrapper. Whether nextpnr accepts `SSTL15` on U4, and whether P16 can drive the fabric clock, is unverified until the box run.

## Runs

| Build | Device / tool | Result | Cost |
|---|---|---|---|
| `slice_ctrl` | ECP5 25F, nextpnr 0.8 | 3,251 LUT4 (13.4%), 1,114 FF, 79.60 MHz at 150 target (25 MHz target passes), bitstream 152,480 B | nextpnr 16.7 s |
| tile controller | 25F, 0.8 | 1,494 LUT4 (6.2%), 144 FF, 103.68 MHz, 119,643 B | n/a |
| `proj_ctrl` + 128x256 ROM | 45F, 0.8 | 26,440 LUT4 (60.3%), 5,670 FF, 54.50 MHz at 100 target, 599,470 B | nextpnr 9:37, Yosys ~11.8 GB |
| slice local, combo / acc split / pipe | 25F, nextpnr 0.6 | 48.49 / 48.7 / 89.69 MHz | n/a |
| tile local, combo / acc split / pipe | 25F, 0.6 | 72.45 / 69.86 / 95.1 MHz | n/a |
| `proj_ctrl` pipelined | 45F, `PIPE=1 fpga/run_fpga.sh proj 45k 100` | **no result**: nextpnr stopped (exit 143) at iteration ~898,000 with ~20k overused wires | `.time` shows 8:51:18 wall, 12.38 GB peak |
| full model synth | xc7a200t, Yosys 0.33 | 124,966 LUT (92.8%), 20,480 LUT6_2, 53,720 FF, 164 RAMB36 + 13 RAMB18, 70 DSP | Yosys 7:21.78, 4.19 GB |
| openXC7 install (first) | Nix | success, exit 0 (2026-12-03 23:36 IST); `env/openxc7.sh` and `chipdb-xc7a200t.bin` | 7:27, 6.40 GB |
| openXC7 install (relaunch) | Nix | **fail**, exit 1 in 0.01 s at 23:49 IST: `sudo: nix: command not found` (L-18). Previous install left in place | n/a |
| full model P&R attempt 1 | xc7a200t | **did not start**: 23:44 IST, 0.12 s, missing numpy (L-10) | n/a |
| full model synth + P&R attempt 2 | xc7a200t, Yosys 0.62, nextpnr-xilinx, PID 1077712 | **failed** 2026-12-03 23:55 IST (`ALL_DONE`). Install step exit 1 in 0.01 s (`sudo nix`, L-18). Synth ran; the summary printed all zeros (`fits_lut` null) because that parser did not read Yosys 0.62 stat (L-25). That zero row is not a measurement and was not committed. nextpnr: `IO port 'dbg_cyc[30]' is missing an IO buffer` (L-24). No route, no fmax, no bitstream | wall time of the Yosys 0.62 run was not recorded here |
| full model P&R retry | `chip_top_fpga_io`, Yosys 0.62, IO buffers on | **synth finished, place did not.** 2026-12-04 00:18–00:30 IST, exit 1. Log counts: 130,044 LUT sites (96.6%), 20,480 LUT6_2, IBUF 3, OBUF 1, flip-flops about 53,725, 164 RAMB36 + 13 RAMB18, 70 DSP, `fits_lut` true. Peak 2,680 MB, 840 warnings. `chip.json` truncated at 319,057,920 bytes. nextpnr not started; a manual start reported `unexpected end of input` (L-26, L-27) | Yosys wall not in `.time` (that file is empty) |
| full model P&R resynth | same top, purged sim library, validated JSON | **superseded.** The 01:17–01:37 IST run wrote a complete json and packed at 208% `SLICE_LUTX` ([L-30](lessons-learned.md), `results/fpga_full_pack.json`). Do not place that netlist | Yosys 0.62 wall 5:42.51, peak RSS 2,776,344 kB, in `results/fpga_full_pnr_synth.json` |
| full model pack after the divider shrink | `q16_div`, `LUT6_2` I5 from `VCC`, `fpga/run_xc7_box.sh pack`, Yosys 0.62, nextpnr-xilinx | **packed 02:11 IST.** `SLICE_LUTX` 100,787 / 134,600 (74.9%), `results/fpga_full_pack_seqdiv.json`. Synth `results/fpga_full_shrunk_synth.json` | pack about 6 minutes. Yosys wall 5:58.25, peak RSS 2,333,940 kB |
| full model place | same netlist, `REUSE_SYNTH=1`, default HeAP | **killed.** Log stopped at `max placement attempts per cell = 2147483646` (02:40 IST 4 Dec). Killed 20:07 IST 5 Dec. No fmax, no bitstream (L-32) | about 41 h, then killed |
| slice1 static, 10 h | 1 layer, 80 macros, `5019f4c`, router2 (the default), 11.111 ns | **placed, no bitstream.** Pre-route 29.28 MHz at the 90 MHz target. Overuse 5023 / 4771 / 4596 at iters 6–8. Cap 08:11 IST 6 Dec. `results/fpga_slice1_static_10h.json` | 10 h cap. Ran beside the full model; 5 GB swap in use |
| full static, 10 h | 4 layers, same commit and placer | **placed, no bitstream.** Pre-route 29.22 MHz. Overuse 203134 / 92862 / 39858 at iters 1–3. Cap 08:06 IST. Relaunched alone 08:13 IST with `PN_TIMEOUT=40h`, placing again. `results/fpga_full_static_10h.json` | 10 h cap, then relaunched |
| Nexys Video full chip (cloud VM) | `xc7a200tsbg484`, Yosys 0.72 lean synth, nextpnr static + router2; 16 GiB swap + `NEXYS_MEMCAP_KIB=29360128` (L-88) | **Prior run (Dec 20–21):** synth + place **measured**; router2 **iter 5** then ephemeral reset. **Re-run (2026-12-28):** Yosys memcap kills at 12/16 GiB (peak **16807504** KiB **measured**); **in flight** after 20 GiB cap. Receipt `results/cloud_nexys_video_openxc7_cloud.json` | Dec 21 route wall **unverified**; bitstream **none** |

JSON per build: `results/fpga_*.json`; driver status `results/fpga_box_status.json`. ECP5 fmax is nextpnr's report at the given target with timing failure allowed, not a sweep. The xc7a200t full model has no fmax.

## Cycle counts (not an fmax)

On 6 Dec the already-built `runs/fpga/chip_obj/chip_sim` was run with AXI, `n_new=0`, and prompt bytes `0x54`. One prompt token took 792,993 cycles. Prompt lengths 1, 2, 4, 8, 16, and 32 are in `results/efficiency.json`. The vocabulary is 32. This is RTL Verilator, not a gate-level simulation, and it is not a routed fmax. ECP5 has no power report, so it has no energy/token. The Artix pre-route 29.22 MHz is not used as a tokens/s result.

## 2-layer route, after the full job

`sh eval/slice2_box.sh` prints the commands and does not start nextpnr. There is no `runs/fpga/slice2/chip_placed.json` in this repo, so a route-only launch stops before nextpnr. `STAGE=route` keeps the clock stored at place time. `CLK_NS=40` has to be on the place step. `ROUTER=router1` is untried. Use a second worktree, after the 08:13 IST full-model job has exited:

```bash
git worktree add /workspace/taalas-research/slice2 main
cd /workspace/taalas-research/slice2
LAYERS=2 STAGE=place CLK_NS=40 PLACER=static fpga/run_xc7_box.sh slice
LAYERS=2 STAGE=route CLK_NS=40 ROUTER=router1 fpga/run_xc7_box.sh slice
```

The second `CLK_NS=40` does not rewrite the period. The placed JSON already has it. A 2-layer bitstream would not be the 4-layer result.

## OOC P-storage sweep (box queue)

`fpga/box_queue/run_storage_width.sh` (20 corners: P ∈ {1,8,32,64,128} × {lut,dist,bram,const}) writes `results/p_storage_P{P}_{style}.json`. New runs use `taalas-experiment-v2` ([specs/p-sweep-storage.md](specs/p-sweep-storage.md)): per-run `ooc.xdc` from `fpga/box_queue/clock_manifest.py` with `create_clock -period` in **nanoseconds** (`target_mhz = 1000.0/period_ns`; e.g. 10.0 ns for 100 MHz, not `1e-8` seconds), nextpnr with `--timing-allow-fail`, `--placer static`, `--router router2`, `--write runs/.../routed.json`, and `--seed`. `fpga/p_storage/write_synth_ys.py` emits `synthesis_manifest.json` beside `synth.ys` (parsed RTL paths + sha256, `git_dirty`); receipts digest that closure. Receipt writer: `fpga/p_storage/write_receipt.py`; timing/route parser: `fpga/box_queue/route_log.py` (fills per-clock `constraint_mhz` from manifest when the log says `inf MHz`); physical census: `fpga/p_storage/physical_census.py` (ADR-079). When `route_completed`, receipts add `resources.yosys_synth_cells`, `resources.routed_physical_bels` (utilisation + `NEXTPNR_BEL` census; `occupied_lut_positions` distinct from packed `SLICE_LUTX`), and `resources.critical_path_breakdown`. Legacy `resources.cells_by_type` is unchanged. Routed fmax is **nextpnr_timed**, not board-measured. A legal route that misses the constraint is `timing_miss`, not `tooling_failure`. `fpga/p_storage/run_pilot7_p8_seed_sweep.sh` keeps immutable receipts unless passed `--allow-overwrite`.

## Packing study, after the full route

`fpga/pack_study/run_study.sh` exits immediately if a Yosys or nextpnr process still has `runs/fpga/full` in its command line. It does not write that directory. The four-cell result is already in `results/pack_study.json`: both I5 ties pack to SLICE_LUTX 10. The remaining modes, in order, once the route has exited:

```bash
fpga/pack_study/run_study.sh rom
fpga/pack_study/run_study.sh mem
fpga/pack_study/run_study.sh chip
```

`chip` synthesizes the combinational RTL of commit `12ff2f3` and the current sequential RTL, each with literal `1'b1` and with a kept VCC, then runs nextpnr `--pack-only`. It does not place and it does not route.

## Nexys fallback board (FCCM Track B, ADR-092)

Full-chip `chip_top_nexys_video` (PR #67) is separate. The fallback flow builds **two** device images of one trained projection (**T16** `b0_q` 128×128 via `emit.py --image t16`; shrink **T2** at **P=8** if T16/P16 fails to route by 1 Jan 2027):

```bash
fpga/cloud_nexys_toolchain_install.sh   # cloud VM: openXC7 + Yosys 0.72 + SBG484 chipdb
IMAGE=t16 P=16 IMPLEMENTATION_SEED=7 CLK_NS=40 fpga/nexys_fallback/run_ooc_storage.sh  # storage OOC P&R (proven)
# Full checker top (MMCM + golden MAC + UART); omit OOC probe tops from Yosys closure
STORAGE=bram IMAGE=t16 P=16 IMPLEMENTATION_SEED=7 CLK_NS=40 fpga/nexys_fallback/run_build.sh
```

**2026-12-30 measured_eda** (ADR-115): T16 `t16_clean_v1` **P=64** paired **INIT-S** vs **BRAM**, implementation seeds **1, 2, 3, 5, 7, 11, 13, 17, 23, 29** on `xc7a200tsbg484`, `CLK_NS=10`. Driver `fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh` + report `eval/track_c/t16_p64_paired_replication.py`. Receipts `results/p_storage_P64_{init_s,bram}_s{seed}_t16_clean_v1.json`; paired summary `results/t16_p64_init_s_bram_paired_seed10.json`. Cloud VM wall **unverified** ~**4.96 h** (INIT-S sweep) + ~**1.87 h** (BRAM top-up after L-155); `/usr/bin/time` peak RSS **~2.41 GiB** per route. All **20** corners `wire_overuse=0`.

**2026-12-29 measured_eda** (seed 7, 40 ns core clock): T16 P=16 **storage-only** OOC routes — `results/nexys_fallback_t16_p16_*.json` (`stage=nexys_fallback_storage_ooc`, `storage_reference` → `results/p_storage_P16_*_s7_nexys_fb.json`). **Checker top** (`run_build.sh`): L-121 fixed via single-pass `write_json -noscopeinfo` after `synth_xilinx -flatten` (no `write_verilog` re-import; `chparam` before `hierarchy -check`; exclude `top_*` OOC probes); gate `fpga/nexys_fallback/verify_checker_netlist.py`. **2026-12-31:** T16 P=16/P=8 BRAM checker campaign **closed** (**L-163**) — `results/nexys_fallback_t16_p{16,8}_bram_checker.json` (`stage=nexys_fallback_checker`, `route_failure=route_incomplete`; P=16 iter **8** `overuse=13183` hard cap; P=8 iter **5** `overuse=12193` stagnation kill, route log stale **~4 h**). No checker bitstream; **nextpnr-timed** fmax **not** claimed. **No further** checker routes scheduled.

Pins and clocks: `fpga/constraints/nexys_fallback.xdc` (R4/G4/V18/AA19; board 100 MHz, core 25 MHz projected). Golden vectors: `fpga/nexys_fallback/gen_golden.py` → `fpga/gen/nexys_fallback/golden_params.svh`. Host: `fpga/host/nexys_fallback_program.sh`, `fpga/host/nexys_fallback_uart_check.py`. Routed fmax is **nextpnr-timed**, not board-measured.

## Queue after that route

The ordered commands, including the latency-matched ROM comparison, the divider × I5 matrix, the one-knob layer runs, the real `b0_gate` ECP5 projection, the divided board clock, and the one-macro SKY130 probe, are in [box-run-queue.md](box-run-queue.md). They are not started while `runs/fpga/full` is in use.

## Vivado cross-check (S0 E12, external host only)

The open-tool primary flow stays Yosys plus nextpnr. A **manifest-driven** Vivado implementation path lives under `fpga/vivado/` for independent cross-checks (S0 E12/E22/E24). It is **not** installed on the build box.

| Artifact | Role |
|---|---|
| `fpga/vivado/s0_manifest.py` | Projected E12 inventory (**182** native configs, **569** primary external attempts with strategies/smoke/netlist) |
| `fpga/vivado/run_manifest.tcl` | Synth, impl, `open_run`, reports; bitstream gated |
| `fpga/vivado/generate_manifests.py` | Write manifests and partition indices |
| `eval/test_s0_vivado.py` | Static tests (no Vivado execution) |

Primary part is `xc7a200tsbg484-1`. The old `p_storage_ooc.tcl` FBG676 default is withdrawn. Host qualification and commands: [vivado-host.md](vivado-host.md).

**E12 pilot (cloud VM, Dec 2026):** `fpga/vivado/install_vivado_standard.sh` (AMD unified web installer + `AuthTokenGen` + batch Install, Artix-7-trimmed `install_config_artix7_ooc.txt`), `fpga/vivado/run_e12_ooc_crosscheck.sh` (T2/T16 emitters, P∈{8,32}, five families, 10 ns OOC clock), and `eval/vivado_crosscheck.py` (openXC7 receipt diff + Spearman LUT/fmax ranks). Vivado post-route fmax is **vivado_timed** `measured_eda` (`measurement_kind=vivado_postroute_sta`); openXC7 peers stay **nextpnr-timed**. Matching openXC7 attempts: `t2_clean_v1`, `t16_clean_v1` (`fpga/p_storage/run_t16_clean_p8_p32.sh`). Summary JSON: `results/vivado_e12_crosscheck_summary.json`. AMD installer download requires account login (no anonymous CDN); see ADR-093 / L-125.

## Prospective_v1 blind receipts (PR16, ADR-112)

Content holdout (**PR16** `b1_q`, partition `holdout_content`, `attempt_tag` `pr16_prospective_v1`). Cloud openXC7: `fpga/cloud_nexys_toolchain_install.sh` (pin `68a64b2137d6229599ae149f43c8dfa43235cd26`), `xc7a200tsbg484`, `CLK_NS=10` OOC via `fpga/box_queue/run_storage_width.sh` plumbing on the receipt-driver branches (e.g. `fpga/p_storage/run_pr16_prospective_v1_sweep.sh`).

**2026-12-30 measured_eda:** **Seeds 7/29** — **29** receipts each; **seed 13** — **30** (`#116` **25** + **#120** P=64 five scoring families). Manifests: `write_sealed_manifest.py --attempt pr16_prospective_v1 --image-id PR16 --preregistered-manifest paper/track_c/preregistered/prospective_v1/manifest.json` → `c06735f6f38c8a17…` (seed **7**), `2525d0338d743050…` (seed **13**), `0b1b9d81120fb680…` (seed **29**). **P=64** batch wall **4789** s (`PARALLEL_JOBS=4`). Summary: [logs/prospective_v1_p64_summary.md](../logs/prospective_v1_p64_summary.md). Do not open preregistered prediction bytes under `paper/track_c/preregistered/prospective_v1/` during EDA.

## Protocol v2 Yosys elaboration (simulated, 2026-12-21)

Cloud VM: `yosys -p 'read_verilog -sv fpga/rtl/{uart_phy,taalas_counters,taalas_protocol_v2}.sv; hierarchy -check -top taalas_protocol_v2'` — exit **0**, wall ~120 s, Yosys **0.33** (`yosys -V`). Box Yosys **0.72** re-check via `fpga/yosys/check_nexys_elab.sh` remains **unverified** this pass. Evidence label: **simulated** (parse/elab only, not P&R).

## WP02 stall replay (2027-01-01)

Local RTL on `8095c4c`, ADR-126. **Simulated** with Verilator 5.032 and Icarus 12.0. The matrix spans T16 and PR16, P8/16/32/64, LUTRAM, BRAM, INIT-P, INIT-S and LOGIC. Wall time and peak RSS are GNU time values for each driver including its children. RSS is the largest reported process peak, not a sum across workers. Local log stems are `codexwp02_<run>`.

| Run | Configuration and result | Wall (s) | Peak RSS (KiB) |
|---|---|---:|---:|
| baseline | Original T16 P8 seed 41, 128 accepted and drained per family. LUTRAM and BRAM had 0 errors, each generated reader had 119. INIT-P LAT 7. | 15.59 | 270668 |
| control | Patched T16 P8 seed 41 with replay alone removed in a temporary copy. INIT-P, INIT-S and LOGIC each returned to 119 errors. | 4.69 | 236952 |
| stress | Direct `continuous_req_stress.run_one`, 40 cells × SEED 41/7/99. Each binary also reran with matching `+verilator+seed+`. All 240 runs had 128 accepted, 128 drained, 0 errors and no lost pulse. | 158.85 | 302744 |
| cosims | WP01 exhaustive legal words and LAT probes on all 40 cells passed, 6 cycles throughout. Separate T16 P8 INIT-P stall suite failed on both revisions with `PYTHONHASHSEED=0` (699 original, 269 patched scoreboard mismatches, 0 hold failures each). See L-171. | 46.59 | 291052 |
| extra | Local Icarus pre-edge monitor, 5,000 cycles per T16 P8 family plus LUTRAM depth 1500. All six passed full response, bubble, stall, II and reset checks. Each accepted 2,311, drained 2,295 and flushed 16 on reset. The last case included 959 illegal requests. | 2.50 | 21604 |
| acceptance | `test_matched_acceptance.py` passed 4/4. | 33.31 | 301976 |
| addr | `test_addr_domain.py` passed 2/3 on each revision. Word 999 contains 0x0bb5 and triggers fatal. See L-172. | 2.25 | 151080 |
| check | Derived source check, 20/20 T16 and PR16 generated fileset pairs match after normalizing INIT literals and cell directory paths. Distinct hex payloads confirmed. | 0.15 | 34448 |

The Python full-matrix runner gates continuous stress only for LUTRAM and BRAM. Invoke the stress function directly for the other families. The full runner is unqualified. Post-synthesis topology, area and timing are **unverified**. The OOC generator ties ready high, so the stall logic also needs a dynamic-ready top for implementation checks.
