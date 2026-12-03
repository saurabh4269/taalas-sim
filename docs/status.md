# Status

**Last updated: 2026-12-04 00:07 IST** (xc7a200t P&R failure fix; update this line on every change, see [../AGENTS.md](../AGENTS.md)).

## One-line summary

ASIC (SKY130, `proj_ctrl`) is final and signoff-clean (`proj3r`). ECP5 FPGA blocks are built with bitstreams. The full model fits an Artix-7 xc7a200t at synthesis (92.8% LUT, Yosys 0.33). The 23:49 IST place-and-route relaunch (PID 1077712) finished at 23:55 IST without a route: nextpnr-xilinx rejected `dbg_cyc[30]` for a missing IO buffer, and the Yosys 0.62 stat summary printed zeros. The code fix is in the tree. It has not been re-run. There is still no fmax or bitstream.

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
| openXC7 install | **done 23:36 IST** | First install: 7:27 wall, peak RSS 6.4 GB, paths in gitignored `env/openxc7.sh`, chipdb present. The 23:49 relaunch of `install_openxc7.sh` failed in 0.01 s (`sudo: nix: command not found`, then `PATHS[0]` unbound, L-18). The script now skips the nix build when that env file and its chipdb are still there, and otherwise calls nix by absolute path (L-23). Not re-run on the box |
| numpy / Python for xc7 synth | **fixed** | 23:44 fail was L-10. `76af246` points synth at a venv with numpy. The 23:49 relaunch got past `gen_model.py` |
| xc7a200t P&R, fmax, bitstream | **failed 23:55 IST; fix not re-run** | PID 1077712, `ALL_DONE` 2026-12-03 23:55 IST. nextpnr-xilinx: `IO port 'dbg_cyc[30]' is missing an IO buffer` because `synth_xilinx -noiopad` left every top port without IBUF/OBUF (L-24). The printed summary was `lut_sites` / `lut6_2` / `ff` / `bram36_equiv` 0 and `fits_lut` null; that is a parser miss on Yosys 0.62, not a measured cell count (L-25). No fmax, no bitstream. The published 0.33 row in `results/fpga_full_synth.json` is unchanged |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga`. The P&R wrapper does not change that top |

Driver artifacts from the failed run: `/workspace/taalas-research/logs/fpga_driver.log`, `fpga_driver.pid`, `results/fpga_box_status.json`, per-step `fpga_*.log` / `.time`. The zero summary was not committed.

## Box state

- Swapfile `/workspace/taalas-research/swapfile` (16 GB) is still enabled. Remove after FPGA work.
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

1. On the box, from the checkout that already has `env/openxc7.sh` (the 23:49 run used its `.venv`), pull this commit and relaunch. Install should exit immediately. The xc7 step resynthesizes `chip_top_fpga_io` with IO buffers, then runs nextpnr. Yosys on the 0.33 run was 7:21; nextpnr duration is unknown.

```bash
git pull origin cursor/ternary-mask-rom-asic-1e3b
setsid nohup /usr/bin/time -v -o /workspace/taalas-research/logs/fpga_driver.time \
  fpga/run_box_builds.sh \
  > /workspace/taalas-research/logs/fpga_driver.log 2>&1 &
echo $! > /workspace/taalas-research/logs/fpga_driver.pid
```

2. If nextpnr does not pack at ~93% LUT: shrink (fewer BRAM/DSP, simpler macro mux) or target a bigger part; record as an ADR. The 0.33 figure is the only measured LUT count. The 0.62 count from PID 1077712 was not parsed.
3. Record utilization, fmax and `chip.bit` in [fpga-flow.md](fpga-flow.md), and update this file. `results/fpga_full_pnr_synth.json` is the P&R synth summary; do not overwrite `results/fpga_full_synth.json`.
4. Remove the swapfile; commit `results/fpga_box_status.json` if wanted.
5. Optional: ECP5 pipelined `proj_ctrl` only with a changed approach (looser target, different seed, split the ROM).
