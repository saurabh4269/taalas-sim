# Status

**Last updated: 2026-12-03 23:50 IST** (by the docs-handoff pass; update this line on every change, see [../AGENTS.md](../AGENTS.md)).

## One-line summary

ASIC (SKY130, `proj_ctrl`) is final and signoff-clean (`proj3r`). ECP5 FPGA blocks are built with bitstreams. The full model fits an Artix-7 xc7a200t at synthesis (92.8% LUT) but has **no place-and-route, fmax or bitstream yet**: the openXC7 toolchain is installed, and the P&R attempt failed at its first step on a Python environment bug (below).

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
| ECP5 pipelined `proj_ctrl` (45F) | **abandoned** | nextpnr ran ~7.5 h (about 8:51 wall in the `.time` file, which records the wrapper, not a clean finish), still ~20k overused wires, killed (exit 143). The unpipelined 54.5 MHz result stands. Do not retry unchanged. |
| xc7a200t full model synthesis | done | 124,966 LUT (92.8%), 53,720 FF, 170.5 BRAM36, 70 DSP, Yosys 0.33 |
| openXC7 install | **done 2026-12-03 23:36 IST** | 7:27 wall, peak RSS 6.4 GB; paths in the gitignored `env/openxc7.sh`; chipdb `chipdb-xc7a200t.bin` |
| xc7a200t P&R, fmax, bitstream | **failed to start, 2026-12-03 23:44 IST** | `fpga/run_xc7_box.sh` exited 1 after 0.12 s: `gen_model.py` imports `numpy`, which the Nix devshell `python3` lacks (box has no `.venv`). Not a design problem. Fix: run with `PYTHON=` pointing at a venv with `requirements.txt` installed (`run_full.sh` honours `$PYTHON`), but `run_xc7_box.sh` sources `env/eda.sh` first, so check `PYTHONPATH` order. Then relaunch. A fix landed on the branch after this was observed (commit `76af246` "Point xc7 synth at a Python with numpy"; `63c83e3` token handling); whether the relaunch has run or succeeded: unverified, check `logs/fpga_driver.log`. |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga` |

Driver artifacts: `/workspace/taalas-research/logs/fpga_driver.log` (ALL_DONE 23:44), `fpga_driver.pid`, `results/fpga_box_status.json` (untracked at the time of writing: `openxc7_install` exit 0, `xc7a200t_full` exit 1), per-step `fpga_*.log` / `.time`.

## Box state

- Swapfile `/workspace/taalas-research/swapfile` (16 GB) is still enabled. Remove after FPGA work.
- No nextpnr or Yosys job from this project was running at the last check.
- Reference checkouts on the box: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}`.

## Next steps

1. Fix the `numpy` environment for `fpga/run_xc7_box.sh` (see above), relaunch detached with `/usr/bin/time -v`. Expect Yosys ~7 min, then `nextpnr-xilinx` for a long time (no estimate; unverified).
2. If nextpnr does not pack at 92.8% LUT: shrink (fewer BRAM/DSP, simpler macro mux) or target a bigger part; record as an ADR.
3. Produce `chip.bit`, record utilization and fmax in [fpga-flow.md](fpga-flow.md), update this file.
4. Remove the swapfile; commit `results/fpga_box_status.json` if wanted.
5. Optional: ECP5 pipelined `proj_ctrl` only with a changed approach (looser target, different seed, split the ROM).
