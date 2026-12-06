# ASIC flow (SKY130, LibreLane)

## Tools and environment

LibreLane 3.0.3 devshell (Nix) on the box: Yosys 0.62, OpenROAD, OpenSTA 2.7.0, Magic, netgen, KLayout 0.30.7 (`-b -zz`), Verilator 5.044 (5.020 for the committed sim results). PDK sky130A / `sky130_fd_sc_hd` via ciel at `PDK_ROOT=/home/box/.ciel` (`env/eda.sh` exports it). Ankhdjet pinned `b9e364327afff441051560daf61434af6e3d95b2` (box checkout `/workspace/taalas-research/ankhdjet`, or `ANKHDJET_ROOT`). `PHYSICAL_JOBS`, `OMP_NUM_THREADS` default 4.

## Commands

```bash
bash physical/run_box.sh        # slice_ctrl P&R, proj_ctrl Yosys, tile flow; writes results/physical_*.json and PNGs
```

`proj_ctrl` runs (config `runs/physical/proj/config.json`, gitignored; regenerate with `physical/prepare.py`):

```bash
/usr/bin/time -v -o logs/proj3_librelane.time python3 -m librelane --pdk-root /home/box/.ciel \
  --pdk sky130A --run-tag proj3 runs/physical/proj/config.json
# proj3r: resume from proj3 after global routing repair
python3 -m librelane --pdk-root /home/box/.ciel --pdk sky130A --run-tag proj3r \
  --with-initial-state runs/physical/proj/runs/proj3/40-openroad-checkantennas/state_out.json \
  --from OpenROAD.RepairDesignPostGRT --to OpenROAD.STAMidPNR \
  -c GRT_DESIGN_REPAIR_MAX_WIRE_LENGTH=500 -c GRT_DESIGN_REPAIR_MAX_SLEW_PCT=40 -c GRT_DESIGN_REPAIR_MAX_CAP_PCT=40 \
  runs/physical/proj/config.json
```

Metrics are extracted by `physical/extract_results.py`; GDS images by `physical/render_gds.py`.

## Runs

Full metric rows are in [../README.md](../README.md#results) (source of truth). Summary:

| Run | Clock | Die | Wall | Peak RSS | Result |
|---|---|---|---|---|---|
| tile (`tiny_cirom_tile`) | 50 ns | 36,347 um^2 | n/a | n/a | setup +29.18 ns, ~48 MHz, 1.44 mW, DRC/LVS/antenna 0; LibreLane exit non-zero on 2 deferred PSM power-grid violations after final views |
| `slice_ctrl` | 25 ns | 500x500 um | n/a | n/a | worst setup -3.988 ns (ss), 34.5 MHz, 19.3 mW, clean |
| `proj_ctrl` Yosys only | n/a | n/a | 5:22 | 12.3 GB | 40,959 cells (`results/physical_proj_synth.json`) |
| `proj1` | 25 ns | 1200x1200 um | 4:31:00 | 12.34 GB | setup -9.46 ns at ss; slew/cap 47,541 / 164; 128,033 stdcells |
| `proj2` | 40 ns | 1200? (config not preserved: unverified) | 25:03 | 13.88 GB | **exit 1, OOM-killed** in post-GPL repair with 40% margins |
| `proj3` | 40 ns | 1300x1300 um | 2:30:21 | 12.30 GB | setup +3.63 ns ss; slew/cap 13,280 / 59; 135,343 stdcells |
| `proj3r` (final) | 40 ns | 1300x1300 um | 2:15:21 | 4.35 GB | max-cap 0; slew 7,123 ss / 13 tt; setup +4.38 ss; hold +0.031; 87.7 mW; 137,107 stdcells; DRC/LVS/antenna 0 |

Times come from `/workspace/taalas-research/logs/*.time`. The `proj_ctrl` config knobs: die 1300 um, `PL_TARGET_DENSITY_PCT` 14, `MAX_FANOUT_CONSTRAINT` 10, post-GPL repair 20%, post-GRT repair 30% (initial) then 40% in `proj3r`, `RSZ_CORNERS` = tt + three ss corners, `GRT_ALLOW_CONGESTION` true, `ERROR_ON_*` DRC/LVS flags false (results are still read and reported).

Slack-implied fmax = `1000 / (period - setup_slack)`, not a sweep. Remaining `proj3r` slew is a slow-corner signoff warning, accepted.

## Hierarchical run (not placed)

`make hier` writes `results/hier_extrapolation.json` and `results/hier_floorplan.pdf`. The full-model figure there is 320 times the template LEF (54.6 × 97.9 µm), zero channel: 1.7105 mm², 383,137 weights/mm². That is an extrapolation. The tile's measured density is lower (56,345 weights/mm²) because the 36,347 µm² die includes the 4-bit MAC and the TinyTapeout frame. `proj3r` has macro area 0. Do not add the two areas (L-36, ADR-031).

The cloud VM at 15:48 IST on 6 Dec had Magic and KLayout, 7.3 GB MemAvailable, and no OpenROAD or `sky130A.magicrc`. `physical/run_hier_box.sh slice` exited 2 without placing (`results/hier_status.json`).

After the Artix route has exited, in a second worktree so that job's checkout is not switched:

```bash
git worktree add /workspace/taalas-research/hier-asic main
cd /workspace/taalas-research/hier-asic
bash physical/run_hier_box.sh slice   # 1 macro, 2048 weights, MemAvailable >= 4 GB
bash physical/run_hier_box.sh proj    # b0_gate, 16 macros, 32768 weights, MemAvailable >= 8 GB
```

`slice` and `proj` are the only targets the script starts. A layer (7 controllers) and the full model (28) are refused. The die in `config.json` is a starting floorplan. Read `results/hier_<target>.json` after a run; do not quote the starting die. KLayout writes `results/hier_<target>.png` from the GDS when the run finishes.

## Efficiency

`make efficiency` reads the Verilator cycle counts in `results/sim_bitexact.json` and the `proj3r` power in `results/physical_proj_proj3r.json`. It does not run place-and-route. One signed gate matmul is 3,328 cycles and 11.67 µJ at 40 ns. The 28 projections are 92,160 cycles. That is not a full token: attention is still in Python. Detail is [efficiency.md](efficiency.md).
