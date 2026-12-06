# Status

**Last updated: 2026-12-07** (box reset recovery; storage model ADR-048 / PR #25; pack factorial ADR-046; FCCM artifact ADR-047; INIT gate ADR-042; see [../AGENTS.md](../AGENTS.md)).

## Box resets, 6 Dec 2026, and the lost FBG676 route

Two box replacements on 6 Dec 2026 killed the live FBG676 `nextpnr-xilinx` route and then wiped the first recovery toolchain.

**Measured (from the archived logs):** static placement had finished. The place-stage wrapper exited 0 at 08:48:33 IST on 6 Dec with the line "placed JSON is chip_placed.json. Route it with STAGE=route (no bitstream yet)." That exit is only the place stage, not a successful place-and-route. Route started immediately after and never wrote a final wrapper exit. `nextpnr-route.log` ends mid-router2 with no "Routing complete". Overuse fell 281,531 → 109,146 → 53,730 → 35,809 at iterations 1–4 (`overuse` 366,115 → 117,151 → 58,538 → 39,927). The last lines also show 248/20761 nets not multi-threadable. The last status heartbeat is 2026-12-06 20:34:10 IST, still "nextpnr still running stage=route placer=static router=router2 cap=40h layers=4". Then the box reset. There is no routed netlist, no bitstream (`chip.bit` was never written), and no routed or board-measured fmax. The 29.22 MHz figure (FAIL at 90.00 MHz) is a **pre-route place estimate** from `nextpnr-place.log` only, against a 90 MHz target — not a routed or board-measured frequency.

The netlist was synthesized from the **pre-TinyStories** checkpoint (`model_sha256` 250efb0f…), on device `xc7a200tfbg676`, so it is **routability evidence only**, not a result for the shipped TinyStories weights (`ead5edb…`) or the Nexys Video SBG484 package. The files that survived the restore (logs, status, `chip.json`, `chip_placed.json`, `chip_route_in.json`) were archived untouched on 2026-12-07 to `runs/fpga/full_fbg676_pretinystories/` (gitignored). That route is not resumed and is not restarted.

A first recovery after the ~20:40 IST reset (PR #26 as originally opened) rebuilt single-user nix and Yosys, and described a bind-mount of `/workspace/taalas-research/nix-store` onto `/nix`. A second replacement, with the box coming back around 23:51 IST on 6 Dec (workspace restore finished; uptime ~23 min at 00:14 IST on 7 Dec), left `/nix` absent, no `/workspace/taalas-research/nix-store`, and no `/workspace/taalas-research/yosys-nix`. The checkout was still the stale branch at `3d29e3e`; `origin/main` had moved to `ea15b2b` (PR #25). The 8 GB swapfile at `/workspace/taalas-research/swapfile` survived but was inactive (`/proc/swaps` empty) and was re-enabled on 2026-12-07; it is kept. PID 3065472 from `logs/fpga_driver.pid` was not alive. This update records the second reset, rebases the recovery branch onto current `main`, and leaves the one-at-a-time queue (`fpga/box_queue/run_reset_queue.sh`) to run after the toolchain is rebuilt on this box. Nix is reinstalled as single-user on `/nix` on the root disk (systemd is offline, so a multi-user daemon install will not start). A full bind-mount of `/workspace/taalas-research/nix-store` onto `/nix` is not used on this restore: `/workspace` had about 18 G free, and the 8 GB swapfile also lives there, so filling that filesystem would be unsafe.

New queue (starts only after openXC7, Yosys with `read_slang`, and the SBG484 chipdb are verified): `fpga/box_queue/run_reset_queue.sh` runs one 200T job at a time (storage-width sweep, pack factorial corners, then the full Nexys Video SBG484 place and route behind the INIT gate). It writes `logs/fpga_driver.pid`, `runs/fpga/full/build.pid` and `runs/fpga/full/status.log`, and symlinks `runs/fpga/full/nextpnr-route.log` to the live route log in `runs/box_queue/nexys_video/`. `env/openxc7.sh` may default `CHIPDB` to FBG676; the queue overrides it to `xc7a200tsbg484.bin` for Nexys Video (XC7A200T-1SBG484C). `NEXYS_PNR_ONLY=1` skips the board-smoke gate for place and route only; bitstream packing and programming stay gated.

**P-storage:** Verilator at P∈{1,8,32,64,128} is **simulated (bit-exact vs integer reference)**. **Measured** pack receipts come from the box running `fpga/box_queue/run_storage_width.sh` after `runs/fpga/full` is free. Cost model: `eval/storage_model.py` (`P_SWEEP_BOX` = anchors; model document also sweeps 16…1024).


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
| Metrics | **done** | Train/test BPC, logit agreement — `results/model_accuracy.json` |
| RTL logit CI | **done** | Multi-prompt, 159/160 context, UART vector-count rearm (no harness reset between frames), multi-vector `n_new`, golden vectors — `fpga/test_chip.py` |
| Export fidelity | **done** | `model/export_infer.py`, `results/export_diagnostic.json`, Q16 metrics scaled by `ONE` |

## One-line summary

ASIC (SKY130, `proj3r`) is a routed projection controller with the ROM off the die. It is not a weight-bearing ASIC. ECP5 FPGA blocks are built with bitstreams. The sequential-divider full-model pack at 02:11 IST fitted: `SLICE_LUTX` 100,787 / 134,600 (74.9%), FF 54,626 / 269,200 (20%), RAMB36 164 / 365 (44%), DSP48E1 59 / 740 (7%). The 01:37 IST combinational pack (208%, [L-30](lessons-learned.md)) is superseded. Place of that netlist started at 02:40 IST and was killed at 20:07 IST on 5 Dec after 41 h stuck in HeAP ([L-32](lessons-learned.md), [ADR-027](decisions.md)). The 20:35 IST static runs (commit `5019f4c`, 10 h cap) both placed. Pre-route estimates were 29.28 MHz (1 layer) and 29.22 MHz (4 layers) at a 90 MHz target. The router hit the cap with no bitstream ([L-33](lessons-learned.md)). At 08:13 IST on 6 Dec the full model was relaunched alone with `PN_TIMEOUT=40h`. As of this preprint it is still routing. Do not touch that job. There is still no routed fmax and no bitstream. An IEEEtran preprint is in [../paper/main.pdf](../paper/main.pdf) ([ADR-029](decisions.md), [ADR-030](decisions.md)). It now cites the closest works from [../paper/related_work_scite.md](../paper/related_work_scite.md): TOM, the DCiROM line, PENSA, TerEffic, TeLLMe v2, PolyLUT, and Table-Lookup MAC. It still does not claim Ankhdjet's compiler, a whole-model ASIC place-and-route, or a routed Artix fmax. The full-model build is still routing. PR #1 merged into `main` at 03:02 IST (`1ace2a8`); the branch stays ([ADR-026](decisions.md)).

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
| P-storage RTL + Verilator | **done (simulated)** | Four styles, `ternary_mac_p`, P∈{1,8,32,64,128}; `fpga/p_storage/emit.py`, CI tests (ADR-044) |
| LUT/BRAM cost model | **done (projected)** | UG474/UG473 geometry; dominance/sign-change JSON (no P=1 “crossover”); macro: BRAM lower LUT-site total at all box P; `make paper-figs` ([ADR-043](decisions.md), [ADR-048](decisions.md), PR #25) |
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
| xc7a200t P&R, fmax, bitstream | **placed; router hit the 10 h cap; full model still routing** | Pack `SLICE_LUTX` 100,787 / 134,600 in `results/fpga_full_pack_seqdiv.json`. The 20:35 IST static runs are in `results/fpga_slice1_static_10h.json` and `results/fpga_full_static_10h.json`. Pre-route 29.28 / 29.22 MHz, no routed fmax, no bitstream ([L-33](lessons-learned.md)). Relaunched at 08:13 IST with `PN_TIMEOUT=40h` (PID in `logs/fpga_driver.pid`) and still routing as of the preprint. Leave it alone. The Yosys 0.33 row in `results/fpga_full_synth.json` is unchanged. **Routability note:** the live FBG676 `runs/fpga/full/chip.json` was synthesized **4 Dec 2026** (stamp `iopad-seqdiv`), **before** the TinyStories checkpoint merge; treat packed utilization as routability evidence only until INIT/LUT decode on the box confirms which weight image that netlist holds (box check in progress) |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga`. The P&R wrapper does not change that top |
| Nexys Video bring-up bit | **open-flow bit built 19:22 IST (Asia/Calcutta)** | `nexys_bringup_board` on `xc7a200tsbg484-1`: Yosys 0.62 + slang → nextpnr-himbaechel → fasm2frames → xc7frames2bit. Routed fmax 887.31 MHz on the 100 MHz pin (PASS); core_clk 306.65 MHz fmax (timed at nextpnr's default 12 MHz because `create_generated_clock` is ignored; intended 25 MHz would still pass). Utilisation 345/134600 LUT (0%). Bit is gitignored under `runs/fpga/nexys_bringup/` and copied to `/workspace/taalas-research/board-ready/`. Receipt: `results/nexys_bringup_openxc7.json`. In-repo XDC had Nexys A7 pins (C12, J13, A16/A17, 16× LVCMOS33 LEDs); now Digilent master pins, active-low `cpu_resetn` on G4, 8× LVCMOS25 LEDs. Host UART mock tests passed. The smoke **gate still fails** until a board UART receipt with `BOARD_CAPTURE_ID` exists. Full `chip_top_nexys_video` P&R is not started while the FBG676 router is running. Vivado is not installed on the box. |

The 01:37 IST netlist packed at 208% and must stay unplaced. The 02:11 IST sequential-divider pack is the full-model netlist to place. The 02:40 IST process is dead. Older logs (the truncated json, the 4,096-byte wrapper log) are in [fpga-flow.md](fpga-flow.md#runs). Step logs are `runs/fpga/step_*.log`.

## Box state

- The 16 GB swapfile was removed at 01:40 IST. `/workspace` had about 22 GB free after that.
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

1. Leave the 08:13 IST full-model job alone (`PN_TIMEOUT=40h`, PID in `logs/fpga_driver.pid`). Do not start a second nextpnr beside it.
2. After that job exits, the slice rerun is `CLK_NS=40 ROUTER=router1 STAGE=place` then `STAGE=route` on `fpga/run_xc7_box.sh slice`. Commands are in [fpga-flow.md](fpga-flow.md). A slice fmax is not the 4-layer fmax. Do not place the 01:37 IST 208% netlist.
3. When a run exits, record the log outcome here, in [history.md](history.md), and in [fpga-flow.md](fpga-flow.md).
4. The preprint is `make -C paper` (output `paper/main.pdf`). When the full-model route exits, replace the two Artix `\TODO` marks from the log. Do not fill them in before that.
5. After the Artix job exits, the hierarchical ASIC run is a second worktree, not this checkout: `git worktree add /workspace/taalas-research/hier-asic main` then `bash physical/run_hier_box.sh proj`. `slice` is the smaller one-macro run. Do not start either beside the Artix route.
6. GitHub ([ADR-026](decisions.md)): push `cursor/ternary-mask-rom-asic-1e3b`, open or reuse a pull request into `main`, merge with a merge commit once CI is green, and leave the branch in place.

