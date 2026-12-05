# Status

**Last updated: 2026-12-05 20:10 IST** (HeAP place killed after 41 h; placer cap and slice run; update this line on every change, see [../AGENTS.md](../AGENTS.md)).

## One-line summary

ASIC (SKY130, `proj_ctrl`) is final and signoff-clean (`proj3r`). ECP5 FPGA blocks are built with bitstreams. The sequential-divider full-model pack at 02:11 IST fitted: `SLICE_LUTX` 100,787 / 134,600 (74.9%), FF 54,626 / 269,200 (20%), RAMB36 164 / 365 (44%), DSP48E1 59 / 740 (7%). The 01:37 IST combinational pack (208%, [L-30](lessons-learned.md)) is superseded. Place of that netlist started at 02:40 IST and was killed at 20:07 IST on 5 Dec after 41 h stuck in HeAP ([L-32](lessons-learned.md), [ADR-027](decisions.md)). There is still no routed fmax and no bitstream. The next box runs are a 1-layer slice and a full-model place with `--placer static` and a 10 h cap. PR #1 merged into `main` at 03:02 IST (`1ace2a8`); the branch stays ([ADR-026](decisions.md)).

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
| xc7a200t P&R, fmax, bitstream | **packed 74.9% at 02:11 IST; place killed 20:07 IST 5 Dec** | `SLICE_LUTX` 100,787 / 134,600 in `results/fpga_full_pack_seqdiv.json`. Synth row `results/fpga_full_shrunk_synth.json`. The 02:40 IST place stopped on the HeAP line `max placement attempts per cell = 2147483646` ([L-32](lessons-learned.md)). No routed fmax, no bitstream. Default placer is now `static`, with `PN_TIMEOUT=10h`. `fpga/run_xc7_box.sh slice` is the reduced run (80 macros). The Yosys 0.33 row in `results/fpga_full_synth.json` is unchanged |
| Full-model Verilator | done | bit-exact 16-token generation through `chip_top_fpga`. The P&R wrapper does not change that top |

The 01:37 IST netlist packed at 208% and must stay unplaced. The 02:11 IST sequential-divider pack is the full-model netlist to place. The 02:40 IST process is dead. Older logs (the truncated json, the 4,096-byte wrapper log) are in [fpga-flow.md](fpga-flow.md#runs). Step logs are `runs/fpga/step_*.log`.

## Box state

- The 16 GB swapfile was removed at 01:40 IST. `/workspace` had about 22 GB free after that.
- Research checkouts on the box, not in this repo: `/workspace/taalas-research/{ankhdjet,MiniTaalas,kev-gpt}` (why they are there: [history.md](history.md#phase-0-origin-research-and-the-stack-choice-01310206), [decisions.md](decisions.md) ADR-018).
- The exported main-chat transcript is at `/workspace/taalas-research/chat-transcript/` (outside the repo). Do not commit it.

## Next steps

1. On the box, from this branch after pulling: one-layer slice first (`fpga/run_xc7_box.sh slice`, 80 of 320 macros, `runs/fpga/slice1`), then the full model (`REUSE_SYNTH=1 fpga/run_xc7_box.sh`, stamp `chip_top_fpga_io iopad-seqdiv`). Both default to `PLACER=static` and `PN_TIMEOUT=10h`. Exact commands are in [fpga-flow.md](fpga-flow.md). Do not place the 01:37 IST 208% netlist.
2. When a run exits, record the log outcome here, in [history.md](history.md), and in [fpga-flow.md](fpga-flow.md). A slice fmax is not the 4-layer fmax.
3. GitHub ([ADR-026](decisions.md)): push `cursor/ternary-mask-rom-asic-1e3b`, open or reuse a pull request into `main`, merge with a merge commit once CI is green, and leave the branch in place.

