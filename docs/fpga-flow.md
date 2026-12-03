# FPGA flow

Deep technical notes (packing, token interface, pipelined ROM rationale, bit-exact test list) stay in [fpga.md](fpga.md). This file is the operating guide and run log.

## Tools

| Flow | Tools |
|---|---|
| ECP5 | Yosys `synth_ecp5`, nextpnr-ecp5 0.8 (published bitstreams, nix store `nextpnr-0.8`) and 0.6 (apt, local pipelined comparisons, Yosys 0.33), Project Trellis `ecppack` |
| Artix-7 xc7a200t | Yosys 0.33/0.62 `synth_xilinx -family xc7 -noiopad`; openXC7 (nextpnr-xilinx 1.0.0, prjxray 0.9.2, chipdb `chipdb-xc7a200t.bin`, `fasm2frames`, `xc7frames2bit`) installed by `fpga/install_openxc7.sh` into the Nix store, paths written to `env/openxc7.sh` |

## Commands

```bash
fpga/run_fpga.sh slice 25k 150            # ECP5 (also tile, proj 45k 100); PIPE=1 for rom_lut_pipe
fpga/run_ecp5_local.sh slice 150          # local apt nextpnr 0.6 comparison
fpga/run_full.sh                          # xc7a200t synth only
CHIPDB=... fpga/run_full.sh pnr           # xc7a200t P&R
fpga/install_openxc7.sh                   # writes env/openxc7.sh
fpga/run_xc7_box.sh                       # synth + P&R + fasm2frames + xc7frames2bit
fpga/run_box_builds.sh                    # driver: install then xc7a200t_full, writes results/fpga_box_status.json
make fpga-test                            # Verilator, needs make compile
```

Run heavy ones detached: `setsid nohup /usr/bin/time -v -o ... fpga/run_box_builds.sh &` ([../AGENTS.md](../AGENTS.md)). Scripts need `numpy`: `gen_model.py` imports `model.reference`; the Nix devshell Python has none, so set `PYTHON` to a venv python (see [status.md](status.md)).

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
| full model synth + P&R attempt 2 | xc7a200t, Yosys 0.62 then nextpnr-xilinx | **in progress 23:49 IST–**: numpy fixed (`76af246`); `gen_model.py` emitted 320 macros; Yosys 0.62 synthesizing as of 23:52 IST. P&R not started. Published cell counts remain the Yosys 0.33 synth | started; not finished |

JSON per build: `results/fpga_*.json`; driver status `results/fpga_box_status.json`. Unconstrained I/O, no board; fmax is nextpnr's report at the given target with timing failure allowed, not a sweep. `fpga/constraints/chip.xdc` is a 20 ns clock only.
