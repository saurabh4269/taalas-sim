# Status

**Last updated: 2026-12-04 01:11 IST** (no `-compat-int` on the xc7 netlist; update this line on every change, see [../AGENTS.md](../AGENTS.md)).

## One-line summary

ASIC (SKY130, `proj_ctrl`) is final and signoff-clean (`proj3r`). ECP5 FPGA blocks are built with bitstreams. The full model fits an Artix-7 xc7a200t at synthesis (92.8% LUT, Yosys 0.33; 130,044 LUT sites on the Yosys 0.62 IO-buffered run). The 00:18 IST relaunch synthesized `chip_top_fpga_io` with IO buffers and then exited 1 at 00:30 IST before nextpnr. `runs/fpga/full/chip.json` from that run is truncated and cannot be placed. There is still no fmax or bitstream.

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
| xc7a200t P&R, fmax, bitstream | **synth ok 00:30 IST; netlist truncated; nextpnr not started** | Relaunch 2026-12-04 00:18 IST, `xc7a200t_full` exit 1 at 00:30 IST. Yosys 0.62 finished (`End of script`, peak 2,680 MB, 840 warnings). Cell counts from that log, parsed as `text-0.62`: LUT6 58,687, LUT6_2 20,480, IBUF 3, OBUF 1, flip-flops about 53,725, RAMB36E1 164, RAMB18E1 13, DSP48E1 70, lut_sites 130,044 / 134,600, `fits_lut` true. `results/fpga_full_pnr_synth.json` was written on the box from that log. `chip.json` is 319,057,920 bytes and ends mid-attribute (`unexpected end of input`); do not reuse it (L-27). `yosys.time`, `stat.json`, `synth.stamp`, and the outer `.time` files were empty (L-26). `nextpnr.log` is still the 23:55 IST `dbg_cyc` failure. No fmax, no bitstream. The Yosys 0.33 row in `results/fpga_full_synth.json` is unchanged |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga`. The P&R wrapper does not change that top |

Driver artifacts: `/workspace/taalas-research/logs/fpga_driver.log`, `fpga_xc7a200t_full.log` (4,096 bytes, cut off mid-warning; not the Yosys log), `runs/fpga/full/yosys.log` (5.2 MB, the log to trust), `runs/fpga/full/chip.json` (truncated). The step log is now also `runs/fpga/step_*.log`.

## Box state

- Swapfile `/workspace/taalas-research/swapfile` (16 GB) is still enabled. Remove after FPGA work.
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

1. On the box, from the checkout that already has `env/openxc7.sh`, pull `20a5a2e` or later and resynthesize. That commit does not pass `write_json -compat-int` (nextpnr-xilinx rejected 1,208 `LUT5.INIT` integers >= 2^31 within 4 s, L-28). The 00:30 `chip.json` does not parse; this command writes a new one and then runs nextpnr. The log is under `runs/`, not the 4,096-byte `logs/` copy. The Yosys 0.33 area synth was 7:21. The 00:18–00:30 window included model emit and synth, and `yosys.time` is empty, so that Yosys wall is not measured. nextpnr duration is unknown.

```bash
git pull origin cursor/ternary-mask-rom-asic-1e3b
setsid nohup fpga/run_xc7_box.sh > runs/fpga/full/box.log 2>&1 &
echo $! > runs/fpga/full/box.pid
```

2. If nextpnr does not pack: the Yosys 0.62 IO-buffered count is 130,044 / 134,600 LUT sites (96.6%). Shrink (fewer BRAM/DSP, simpler macro mux) or target a bigger part, and record an ADR. Do not treat the truncated `chip.json` as a netlist.
3. Record utilization, fmax and `chip.bit` in [fpga-flow.md](fpga-flow.md), and update this file. Keep the Yosys 0.33 numbers in `results/fpga_full_synth.json`.
4. Remove the swapfile; commit `results/fpga_box_status.json` if wanted.
5. Optional: ECP5 pipelined `proj_ctrl` only with a changed approach (looser target, different seed, split the ROM).
