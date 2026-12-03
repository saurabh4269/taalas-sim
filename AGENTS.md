# AGENTS.md: read this first

Taalas-style ternary "weights in the chip" trial. A 4-layer character model (655,360 ternary weights) is compiled by [Ankhdjet](https://github.com/mpai17/ankhdjet) into mask-ROM macros, verified bit-exact in Verilator, then pushed through SKY130 ASIC place-and-route (LibreLane) and FPGA flows (ECP5, Artix-7). Owner: Saurabh Gupta. Repo is private. Docs index: [docs/README.md](docs/README.md). Current state: [docs/status.md](docs/status.md).

## Docs upkeep (mandatory, every change)

**Any agent that changes code, runs a flow, gets a result, hits a failure, or makes a decision MUST update the docs in the same commit or PR:**

1. [docs/status.md](docs/status.md): update the state tables, next steps, and the `Last updated` line at the top.
2. [docs/history.md](docs/history.md): append a dated entry (never rewrite old entries).
3. [docs/lessons-learned.md](docs/lessons-learned.md): add every new problem as symptom, cause, fix.
4. [docs/decisions.md](docs/decisions.md): add every new choice as a numbered ADR.
5. Record new run results (config, wall time, peak RSS, metrics) in [docs/asic-flow.md](docs/asic-flow.md) or [docs/fpga-flow.md](docs/fpga-flow.md). One fact lives in one place; link, don't copy.

Never invent numbers. If you could not verify something, write `unverified`. A PR without doc updates is incomplete (see `.github/pull_request_template.md`). No secrets, tokens or raw transcript dumps in docs.

## Operating rules

- **Heavy EDA runs on the box** (the persistent Linux machine with Yosys, OpenROAD, LibreLane, nextpnr). Box: about 15 GB RAM, plus a temporary 16 GB swapfile at `/workspace/taalas-research/swapfile` (still on; remove with `sudo swapoff` then `sudo rm` when FPGA work is done). `proj_ctrl` Yosys and OpenROAD peak near 12 GB.
- **Cursor Cloud writes code.** Its VM has no `nextpnr-xilinx` and cannot hold the 12 GB `proj_ctrl` Yosys run. Anything needing those goes to the box.
- **Run long jobs detached and timed:**
  `setsid nohup /usr/bin/time -v -o logs/NAME.time <real executable> > logs/NAME.log 2>&1 &`
  `/usr/bin/time` cannot exec a bash function (exit 127). Wrap in a script file. Foreground tool calls and executors get interrupted; detached jobs survive. Record the PID and watch it (`kill -0`).
- **Memory:** one big job at a time. Check `free -g` first. OOM kills show as `Killed` / exit 137.
- Box logs live in `/workspace/taalas-research/logs` (`*.time` has wall time and peak RSS). They are not in git.
- **GitHub ([ADR-026](docs/decisions.md)):** After every change, push `cursor/ternary-mask-rom-asic-1e3b`, open a pull request into `main` (or reuse the open one), and merge with a merge commit once CI is green. Leave that branch in place: the box builds run from it. Pull before pushing; other agents push here too. Use `gh` auth on the box.
- No timing constraints beyond a single clock were requested; fmax is "slack-implied", not a sweep.

## Architecture in one paragraph

Weights are the mask program of a ROM (no multipliers; activations are added or subtracted). `cirom_grid_ctrl` accumulates one 64x32 macro; signed int8 is two unsigned passes. Hierarchy: tile -> `slice_ctrl` -> `proj_ctrl` -> `chip_top_fpga`. Details: [docs/architecture.md](docs/architecture.md).

## Build, test, run

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
make test            # integer contract
make train compile sim estimate     # or: make all-light
make fpga-test       # Verilator of chip_top_fpga (needs make compile)
bash physical/run_box.sh            # ASIC P&R on the box (slice, proj synth, tile)
fpga/run_fpga.sh <slice|tile|proj> <25k|45k|85k> <MHz>   # ECP5
fpga/run_box_builds.sh              # openXC7 install + xc7a200t full model
```

Flow details and exact LibreLane commands: [docs/asic-flow.md](docs/asic-flow.md), [docs/fpga-flow.md](docs/fpga-flow.md). The `env/eda.sh` file sets `PDK_ROOT=/home/box/.ciel`; `env/openxc7.sh` is generated and gitignored.

## What not to do

- Do not edit Ankhdjet RTL; it is pinned at `b9e3643...` and copied at run time. FPGA-only RTL lives in `fpga/rtl`.
- Do not run `proj_ctrl` ASIC or Yosys on the cloud VM or alongside another 12 GB job.
- Do not re-launch the pipelined ECP5 `proj_ctrl` build as is (7.5 h without converging; see [lessons-learned](docs/lessons-learned.md)).
- Do not use `proj2`'s 40% post-GPL repair margins (OOM). Do not load all four sky130 `ss`/`ff` corners into repair (`RSZ_CORNERS` stays at tt plus ss).
- Do not call `/usr/bin/time` on a shell function; do not `nohup` without `setsid`.
- Do not commit tokens, `env/openxc7.sh`, `runs/`, GDS, or generated ROM files.
- Do not state fmax/area for a flow that was not run.
- Do not delete `cursor/ternary-mask-rom-asic-1e3b`.
- Do not edit `fpga/` while a box place-and-route of the current netlist is running.
