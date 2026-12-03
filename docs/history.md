# History

Append new entries at the bottom, dated, never rewrite. Times are IST unless marked UTC. The very first chat turns (research on Taalas, first simulations) are only partly recoverable: the original transcript was not readable when this file was written, so Phase 0 is reconstructed from the repo, box directory timestamps, and README. Gaps are marked `unverified`.

## Phase 0: research and first model (before 2026-12-03 ~02:00)

- Requirement set by the owner: build a first-trial chip like Taalas (model weights hardwired in silicon) with open-source tools only; ASIC first, FPGA second; no timing constraints. (Owner messages t9u, t16u; paraphrased.)
- Reference projects surveyed and cloned on the box (directory mtimes 01:40 to 01:43 on 2026-12-03): `MiniTaalas` (BitNet micro-Llama on an Arty A7-100T FPGA, weights in BRAM/LUT), `kev-gpt`, and `ankhdjet`. Why `kev-gpt` was looked at: unverified. Python venvs `venv-ank`, `venv-kev`, `venv-mini` and apt installs were set up then.
- Chose Ankhdjet (Apache-2.0, arXiv 2608.26206) as the single codebase: compiler, grid RTL, SKY130 estimators, tile flow. See [decisions.md](decisions.md) ADR-001.
- Trained a 4-layer character model (width 128, 4 heads, MLP 256, 655,360 ternary weights): 300 steps, cross-entropy 0.0036, 39 s CPU (README).
- Compiled it to 320 macros of 64x32 and proved 28/28 projections bit-exact in Verilator; produced SKY130 area estimates. Commits `510b6f4` scaffold (2026-12-03 02:06), `38d3b72` compile + grid proof (2026-12-02 21:10 UTC).

## Phase 1: ASIC place-and-route on the box (2026-12-03 ~02:00 to 12:15)

- Installed LibreLane 3.0.3 via Nix devshell; PDK fetch via fossi mirror failed with HTTP 500, fixed with GitHub releases and a `gh` token (see [lessons-learned.md](lessons-learned.md) L-01). Smoke runs: `librelane-smoke*.log`.
- `673d77a`, `d263558`: `slice_ctrl` and `tiny_cirom_tile` P&R, measured and clean.
- `6bcd62e` `proj1`: `proj_ctrl` 1200x1200 um at 25 ns, 4:31 wall, 12.3 GB peak. Setup -9.46 ns at ss, slew/cap violations 47,541 / 164.
- `b529e4f` `proj2`: relaxed to 40 ns with 40% repair margins: OOM-killed after 25 min (`Killed` during post-GPL repair).
- `479a5f8` `proj3`: lighter repair, 20% margins, 4 corners, fanout 10: closed setup, 13,280 slew / 59 cap left. `c68fa3c`.
- `af36a6b` `proj3r`: resumed from post-GRT with max wire 500 and 40% margins: max-cap 0, max-slew 7,123. **ASIC declared final.**
- Owner moved to "go to fpga".

## Phase 2: FPGA (2026-12-03 ~12:15 onward)

- `5d4cedb` (12:52): ECP5 flow (Yosys `synth_ecp5`, nextpnr 0.8, ecppack): slice 79.6 MHz, tile 103.7 MHz, `proj_ctrl` 54.5 MHz on 45F.
- `12ff2f3` (09:03 UTC = 14:33): whole model on xc7a200t via `LUT6_2` packing (32 weights per LUT), synth only: 92.8% LUT; Verilator bit-exact 16-token generation; pipelined `rom_lut_pipe` on ECP5 (local nextpnr 0.6): slice 48.5 -> 89.7 MHz, tile 72.5 -> 95.1 MHz.
- `2579857` (14:42): `fpga/run_box_builds.sh` sequential box driver.
- Executors kept being interrupted; long jobs detached with `setsid nohup`, plus a 30-minute watcher routine on the driver PID.
- Pipelined ECP5 `proj_ctrl` ran ~7.5 h without converging; stopped manually.
- First driver run: openxc7 install and xc7a200t step both exited 127 (`/usr/bin/time` cannot exec a bash function).

## Phase 3: handoff (2026-12-03 evening)

- `0e953c0` (23:36): driver fixed to time real scripts and skip the stuck ECP5 step.
- 23:29 to 23:36: openXC7 install succeeded (7:27).
- 23:44: `xc7a200t_full` failed in 0.12 s: `ModuleNotFoundError: numpy` in `gen_model.py` under the devshell Python. Not yet fixed at the time of writing.
- Owner asked (t28u, t29u) for full handoff docs and a standing docs-upkeep practice; this doc set and `AGENTS.md` were written.
- Cloud agent `bc-73761573-648a-5a93-a94a-954732b21e3b` (Cursor Cloud) wrote the code on PR #1 and reviewed the driver fix; its transcript was not available to the doc author; its work is read from the commits.
