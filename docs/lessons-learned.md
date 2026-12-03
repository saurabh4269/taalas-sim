# Lessons learned

Format: symptom, cause, fix. Add new items at the bottom.

| ID | Symptom | Cause | Fix |
|---|---|---|---|
| L-01 | PDK download failed (HTTP 500 / rate limit on the box IP) | ciel's default fossi mirror was down or the box IP was rate-limited | Pull the PDK from GitHub releases with the `gh` token already on the box (token never stored in docs). PDK at `/home/box/.ciel`. The owner approved using that login (t21u) and said routine steps need no confirmation |
| L-02 | First `proj_ctrl` Yosys run was `Killed`; later OpenROAD jobs also hit memory limits | The box has about 15 GB RAM. The first attempt had only about 2 GB free because other jobs were running. `proj_ctrl` Yosys/OpenROAD peak near 12 GB | One job at a time, `free -g` first, then a temporary 16 GB swapfile at `/workspace/taalas-research/swapfile`. Remove it when FPGA work is done |
| L-03 | `proj2` OOM-killed in post-GPL `repair_design` after 25 min | 40% slew/cap margins with all corners | `proj3`: 20% post-GPL margins, 30% post-GRT, fanout 10 |
| L-04 | Repair memory/time high | Resizer loaded every corner | Limit `RSZ_CORNERS` to tt plus three ss (nom, max, min) |
| L-05 | After `proj3`, max-slew 13,280 / max-cap 59 at worst ss | Wires too long for the slow corner | `proj3r`: resume at `OpenROAD.RepairDesignPostGRT` with max wire 500, 40% margins: cap 0, slew 7,123, 4.35 GB peak. Remaining slew accepted as a warning |
| L-06 | Executors/foreground tools interrupted mid-run | Tool-call lifetime | Run detached (`setsid nohup`), PID file, `/usr/bin/time -v`, 30-min watcher routine on the PID |
| L-07 | Cloud VM could not do FPGA P&R or the SKY130 flow | No `nextpnr-xilinx`, no persistent PDK/toolchain; `proj` Yosys needs ~12 GB; a fresh cloud machine would reinstall multi-GB tools | Cloud writes code; the box runs heavy builds. First considered (t14u) and then required (t17u) |
| L-08 | `openxc7_install` and `xc7a200t_full` exit 127 instantly | `/usr/bin/time` cannot exec a bash function | Time real script files (fixed in `0e953c0`) |
| L-09 | Pipelined ECP5 `proj_ctrl` ran ~7.5 h, ~20k overused wires, never converged | Large ROM with deep routing demand on the 45F | Killed; driver skips it; unpipelined 54.5 MHz stands. Retry only with a changed approach (looser target, different seed, or a split ROM; which of those would work is still untried) |
| L-10 | `xc7a200t_full` exit 1 in 0.12 s: `No module named 'numpy'` (23:44 IST) | `source env/eda.sh` puts LibreLane's Nix Python first; that interpreter has no numpy; the box had no project `.venv` on PATH | `76af246` points synth at a venv Python that has numpy, safetensors and ankhdjet (`run_full.sh` honours `$PYTHON`). Relaunched 23:49 IST; gen_model and Yosys started successfully |
| L-11 | Ankhdjet CLI would not take 8-bit activations or `--total-weights` | CLI hardcodes 4-bit | `compile/compile_tiny.py` calls `emit_design_bundle(act_w=8, acc_w=16, ...)` directly |
| L-12 | 8-bit activation does not fit the TinyTapeout tile pin contract | `ui` port packs two 4-bit values | Tile uses `ACT_W=4`; the 8-bit bit-exact path is `slice_ctrl` |
| L-13 | BitNet 2B block 0 cannot be bit-exact on the int16 controller | `6912*127=877,824` wraps 16 bits | Reported as "labelled, not bit-exact" |
| L-14 | JSON device said `LFE5U-25K` but the part is 25F | Summarizer uppercases the `25k` flag | Documented; nextpnr got `LFE5U-25F` |
| L-15 | Two ROM modules named `weight_rom` | Verilator vs synthesis variants | Never compile both |
| L-16 | Tile LibreLane exited non-zero | 2 deferred OpenROAD PSM power-grid violations after final views | Recorded; views and DRC/LVS were clean. LibreLane said they are fine to ignore because LVS passed |
| L-17 | Delete of the watcher routine was not allowed | Platform limit | Paused and repurposed it; the owner may remove it from the routines list |
| L-18 | Relaunched `fpga/install_openxc7.sh` at 23:49 IST exited 1 in 0.01 s: `sudo: nix: command not found`, then `PATHS[0]: unbound variable` | The script invokes `sudo nix`, and nix is not on sudo's PATH. `605fe95` had just fixed install syntax, but not this PATH issue | Do not treat this as a missing toolchain: the 23:36 install already wrote `env/openxc7.sh` and the chipdb. The driver continues on failure. A lasting fix is to call nix without a bare `sudo nix` (absolute path, or a sudoers-safe PATH). Not applied at the time of writing |
| L-19 | Risk of leaking a GitHub token into process argv | An earlier install path passed the token to Nix via `sudo` arguments | `63c83e3` / `76af246`: pass the token through a Nix config file, not sudo argv. Never commit the token |
| L-20 | Early plan mentioned cocotb; `make fpga-test` does not use it | cocotb is not installed in this environment | Verilator 5.020 C++ harness (`fpga/sim/chip_harness.cpp`). Do not assume cocotb is available |
| L-21 | Kanagawa / OpenTaalas would have been a days-long setup for a first trial | Extra Haskell compiler, Docker pin, machine-generated SystemVerilog that is hard to debug, and no full-chip P&R | Not chosen as the primary codebase (ADR-015). Ankhdjet is plain SystemVerilog plus LibreLane |
| L-22 | A 2B-class or full-Llama mask-ROM chip cannot be placed as one job on this box | Ankhdjet estimates BitNet 2B at about 14,000 mm² on SKY130; a whole-model ROM would exhaust RAM | Estimate the full chip; P&R one representative block (`proj_ctrl`, tile, `slice_ctrl`). Same rule as Ankhdjet itself |
