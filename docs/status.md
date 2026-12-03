# Status

**Last updated: 2026-12-03 23:52 IST** (transcript-fill pass; update this line on every change, see [../AGENTS.md](../AGENTS.md)).

## One-line summary

ASIC (SKY130, `proj_ctrl`) is final and signoff-clean (`proj3r`). ECP5 FPGA blocks are built with bitstreams. The full model fits an Artix-7 xc7a200t at synthesis (92.8% LUT, Yosys 0.33). A relaunch of place-and-route is in progress: Yosys 0.62 is synthesizing `chip_top_fpga` now (started 23:49 IST). There is still no fmax or bitstream.

## ASIC (final)

| Item | State | Detail |
|---|---|---|
| Sim | done | 28/28 projections bit-exact; see [../README.md](../README.md) |
| `tiny_cirom_tile` | done, clean | [asic-flow.md](asic-flow.md#runs) |
| `slice_ctrl` | done, clean | ss setup fails at the 25 ns constraint; fmax 34.5 MHz slack-implied |
| `proj_ctrl` `proj3r` | **final** | max-cap 0; max-slew 7,123 at worst ss corner (13 at tt), recorded as a warning; setup +4.38 ns ss; DRC/LVS/antenna 0; GDS `results/proj_ctrl_proj3r.png`, metrics `results/physical_proj_proj3r.json` |
| Whole model P&R | not done | 320 macros exceed the 15 GB box; area is the Ankhdjet estimate only |

## FPGA

| Item | State | Detail |
|---|---|---|
| ECP5 `slice_ctrl`, tile, `proj_ctrl` (nextpnr 0.8, bitstreams) | done | [fpga-flow.md](fpga-flow.md#runs) |
| ECP5 pipelined `rom_lut_pipe` slice and tile (nextpnr 0.6, no bitstream) | done | fmax 89.7 / 95.1 MHz |
| ECP5 pipelined `proj_ctrl` (45F) | **abandoned** | nextpnr ran ~7.5 h (the `.time` file shows about 8:51 wall for the wrapper, exit status 0; the log shows nextpnr killed, exit 143) with ~20k overused wires. The unpipelined 54.5 MHz result stands. Do not retry unchanged |
| xc7a200t full model synthesis (published) | done | 124,966 LUT (92.8%), 53,720 FF, 170.5 BRAM36, 70 DSP, Yosys 0.33. `results/fpga_full_synth.json` |
| openXC7 install | **done 23:36 IST; relaunch step failed 23:49 IST** | First install: 7:27 wall, peak RSS 6.4 GB, paths in gitignored `env/openxc7.sh`, chipdb present. A second `install_openxc7.sh` at 23:49 (right after `605fe95`) failed in 0.01 s: `sudo: nix: command not found`, then `PATHS[0]` unbound (L-18). The 23:36 install is still on the box |
| numpy / Python for xc7 synth | **fixed, then relaunched** | 23:44 fail was L-10. `76af246` (23:47) points synth at a venv with numpy. Relaunch of `fpga/run_box_builds.sh` at 23:49:08 IST, PID **1077712** (also in `logs/fpga_driver.pid`) |
| xc7a200t P&R, fmax, bitstream | **in progress (synth)** | At 23:52 IST, `run_xc7_box.sh` is in `fpga/run_full.sh synth`. `gen_model.py --lut` succeeded (320 macros, 655,360 weights, `PYTHON=.../taalas-sim/.venv/bin/python`). Yosys **0.62** (not 0.33) is running at 100% CPU, about 2.4 GB RSS after 2m46s, log `runs/fpga/full/yosys.log`. Place-and-route has not started. A later Yosys 0.62 netlist may not match the published 0.33 cell counts until it is summarized |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga` |

Driver artifacts: `/workspace/taalas-research/logs/fpga_driver.log`, `fpga_driver.pid`, `results/fpga_box_status.json` (untracked; at 23:49 it had only `openxc7_install` exit 1, because the xc7 step was still running), per-step `fpga_*.log` / `.time`.

## Box state

- Swapfile `/workspace/taalas-research/swapfile` (16 GB) is still enabled. Remove after FPGA work.
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

1. Let the current Yosys 0.62 synth finish, then `nextpnr-xilinx` P&R and bitstream (`CHIPDB` from `env/openxc7.sh`). Expect synth on the order of several minutes (the 0.33 run was 7:21); P&R duration is unknown.
2. If nextpnr does not pack at ~93% LUT: shrink (fewer BRAM/DSP, simpler macro mux) or target a bigger part; record as an ADR.
3. Record utilization, fmax and `chip.bit` in [fpga-flow.md](fpga-flow.md), and update this file.
4. Remove the swapfile; commit `results/fpga_box_status.json` if wanted.
5. Optional: ECP5 pipelined `proj_ctrl` only with a changed approach (looser target, different seed, split the ROM).
6. Optional: fix L-18 so a future `install_openxc7.sh` does not call `sudo nix` without nix on sudo's PATH.
