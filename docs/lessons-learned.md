# Lessons learned

Format: symptom, cause, fix. Add new items at the bottom.

| ID | Symptom | Cause | Fix |
|---|---|---|---|
| L-01 | PDK download failed with HTTP 500 | ciel's default fossi mirror down | Pull the PDK from GitHub releases using the `gh` token (token never stored in docs). PDK at `/home/box/.ciel`, `ciel-enable*.log` |
| L-02 | Yosys on `proj_ctrl` and OpenROAD got `Killed` (also `run_box.log`) | 15 GB box, `proj_ctrl` needs ~12 GB | Free RAM, one job at a time, add a temporary 16 GB swapfile; check `free -g` first |
| L-03 | `proj2` OOM-killed in post-GPL `repair_design` after 25 min | 40% slew/cap margins with all corners | `proj3`: 20% post-GPL margins, 30% post-GRT, fanout 10 |
| L-04 | Repair memory/time high | Resizer loaded every corner | Limit `RSZ_CORNERS` to tt plus three ss (nom, max, min) |
| L-05 | After `proj3`, max-slew 13,280 / max-cap 59 at worst ss | Wires too long for slow corner | `proj3r`: resume at `OpenROAD.RepairDesignPostGRT` with max wire 500, 40% margins: cap 0, slew 7,123, 4.35 GB peak. Remaining slew accepted as warning |
| L-06 | Executors/foreground tools interrupted mid-run | Tool-call lifetime | Run detached (`setsid nohup`), PID file, `/usr/bin/time -v`, 30-min watcher routine on the PID |
| L-07 | Cloud VM could not do the FPGA P&R | No `nextpnr-xilinx`; `proj` Yosys needs ~12 GB | Cloud writes code, the box runs heavy builds |
| L-08 | `openxc7_install` and `xc7a200t_full` exit 127 instantly | `/usr/bin/time` cannot exec a bash function | Time real script files (fixed in `0e953c0`) |
| L-09 | Pipelined ECP5 `proj_ctrl` ran ~7.5 h, ~20k overused wires, never converged | Large ROM with deep routing demand on 45F | Killed; driver skips it; unpipelined 54.5 MHz stands. Retry only with a changed approach (unverified which would work) |
| L-10 | `xc7a200t_full` exit 1 in 0.12 s: `No module named 'numpy'` | `env/eda.sh` devshell Python has no numpy; no `.venv` on the box | Fix pushed in `76af246` (point xc7 synth at a Python with numpy); relaunch result unverified |
| L-11 | Ankhdjet CLI would not take 8-bit activations or `--total-weights` | CLI hardcodes 4-bit | `compile/compile_tiny.py` calls `emit_design_bundle(act_w=8, acc_w=16, ...)` directly |
| L-12 | 8-bit activation does not fit the TinyTapeout tile pin contract | `ui` port packs two 4-bit values | Tile uses `ACT_W=4`; the 8-bit bit-exact path is `slice_ctrl` |
| L-13 | BitNet 2B block 0 cannot be bit-exact on the int16 controller | `6912*127=877,824` wraps 16 bits | Reported as "labelled, not bit-exact" |
| L-14 | JSON device said `LFE5U-25K` but part is 25F | Summarizer uppercases the `25k` flag | Documented; nextpnr got `LFE5U-25F` |
| L-15 | Two ROM modules named `weight_rom` | Verilator vs synthesis variants | Never compile both |
| L-16 | Tile LibreLane exited non-zero | 2 deferred OpenROAD PSM power-grid violations after final views | Recorded; views and DRC/LVS were clean |
| L-17 | Delete of the watcher routine was not allowed | Platform limit | Paused and repurposed it; user may remove from the routines list |

Earlier chat lessons not recoverable from the repo: unverified.
