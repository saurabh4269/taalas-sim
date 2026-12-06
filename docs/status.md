# Status

**Last updated: 2026-12-06** (Nexys Video bring-up open-flow smoke bitstream and SBG484 pin fixes; storage cost model ADR-043 / PR #19; INIT digest gate ADR-042 still in force for the full-model bit; see [../AGENTS.md](../AGENTS.md)).

## Agent work split (coordinate here)

| Owner | Scope | Branch naming |
|---|---|---|
| **Codex box worker** | P-parameterized storage RTL, Verilator P proofs, OOC P×style sweep recipes; `parse_bel.py` / BEL attribution; divider×I5 pack factorial | `codex/*` (own PRs) |
| **Cloud agent** | UART + PR #14 follow-ups; Nexys wrapper/XDC/smoke/Vivado fallback; `chip_uart_host` / `taalas_board.sh`; digest-bound goldens; `efficiency.json` labels; stage receipts; paper/docs; analytical storage model + `make paper-figs` | `cursor/*` |

**Handoff:** a minimal P-wide storage baseline merged in PR #16 (`weight_storage_*_p.sv`, `eval/test_weight_storage_p.py` on `main`). Codex extends on `codex/p-storage-pr16-baseline` — cloud agent added `eval/storage_model.py` and receipt schema, not box `run_storage_width.sh`.

**INIT digest (TinyStories):** intended `weights_hex_sha256` is `964fe29f…` (`manifest.json`, checkpoint `model_sha256` `ead5edb…`). Box `scripts/decode_init.py` on the live FBG676 `chip.json` reportedly decodes to the **old** `250efb0f…` weight image — **do not** run `xc7frames2bit` or `program` until decode matches intended. Gate: `fpga/bitstream_init_gate.sh`, `fpga/run_xc7_box.sh` (before `.bit`), host `program` (use `--skip-init-check` only for Nexys bringup smoke).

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
| Packing 2×2 | **partial** | Four LUT6_2 cells: kept VCC and literal `1'b1` both pack to SLICE_LUTX 10, with all four cells split (`results/pack_study.json`). The full-chip 2×2 is not run while nextpnr is on `runs/fpga/full` ([L-39](lessons-learned.md), [ADR-034](decisions.md)) |
| Box queue | **not started** | Scripts for the latency-matched ROM comparison, the divider × I5 matrix, isolated layer runs, the real `b0_gate` ECP5 projection, the divided board clock, Nexys Video SBG484 P&R, P×style out-of-context pack (`run_storage_width.sh`), and the one-macro SKY130 probe. Order: [box-run-queue.md](box-run-queue.md) ([L-41](lessons-learned.md), [ADR-036](decisions.md), [ADR-038](decisions.md)) |
| LUT/BRAM cost model | **done (estimated)** | `eval/storage_model.py`, [storage-cost-model.md](storage-cost-model.md), [specs/crossover-hypothesis.md](specs/crossover-hypothesis.md), [specs/p-sweep-storage.md](specs/p-sweep-storage.md). `make storage-model` → `results/storage_model.json`. `make paper-figs` regenerates Fig. A crossover + scaling/util/block. Measured falsification: `results/p_storage_P*_*.json` (not on disk yet) |
| Paper evidence lint | **done** | `make lint-paper` / CI; captions, abstract, and scoped `% evidence-label:` rules ([ADR-043](decisions.md)) |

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

