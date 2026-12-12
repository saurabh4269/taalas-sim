# taalas-sim

A small Taalas-style chip: ternary weights are the mask program of a ROM, and the matrix-vector product is fixed digital logic. The compiler, the grid RTL, and the SKY130 estimators are [Ankhdjet](https://github.com/mpai17/ankhdjet) (Apache-2.0, © Mohnish Pai, arXiv 2608.26206), pinned at `b9e364327afff441051560daf61434af6e3d95b2`. The installed package reports version **0.1.1**. That pin is what this repo and the EDA box both build against. Ankhdjet's RTL is copied out of that checkout at run time and is not vendored here.

The network is a 4-layer character model: width 128, 4 heads, MLP width 256. That is **655,360** ternary weights. Attention, RMSNorm, RoPE, and the squared ReLU stay in Python, the same split as Ankhdjet's `tools/twin/run_twin.py`. Only the ternary matmul is the fabric.

## Arithmetic

`cirom_grid_ctrl` takes one unsigned activation per write and accumulates into a signed 16-bit register. Signed int8 is two passes:

```
q_pos = max(q, 0)    q_neg = max(-q, 0)    y = W @ q_pos - W @ q_neg
```

Activations are clamped to [-127, 127], so each pass is at most `fan_in * 127`. That fits in int16 for fan-in ≤ 258. This model's widest projection has fan-in 256 (`256 * 127 = 32512`). The Python reference is `model/reference.py`. A Verilator process per projection is the fabric; the two numbers are compared column by column.

`ankhdjet compile` does not accept an activation width (the CLI hardcodes 4-bit) and does not take `--total-weights`. `compile/compile_tiny.py` calls `emit_design_bundle(..., act_w=8, acc_w=16, macro_rows=64, macro_cols=32)` and points `snapshot_download` at `model/checkpoint`. On this pin, `ankhdjet estimate -- --total-weights` does exist and requires `--weight-bits`. The estimates below use the model config, not that shortcut.

## Results

Training runs and SKY130/ECP5/Artix EDA jobs below were executed in the cloud VM or on the EDA box (`results/physical_status.json`). Verilator cycle counts and grid checks are **simulated**. LibreLane STA slack-implied fmax and tool power are **measured** OpenROAD/OpenSTA at the stated constraint, not board-measured. ECP5 fmax rows are **nextpnr-timed** post-route. LibreLane areas are µm².

| What | Value | Kind |
|---|---|---|
| Training | TinyStories (`make train-real`), 2500 steps, seed 42. **Legacy** train-stream val CE 1.045 (not held-out). **Held-out** official validation: see `official_validation_mass_eval` in `results/model_accuracy.json` and [docs/model-evaluation.md](docs/model-evaluation.md) | measured (software) |
| Float training forward vs integer reference | max abs logit 5.7e-6 on 96 teacher-forced tokens, argmax agreement 1.000 | measured |
| Compile | 320 macros of 64×32, 655,360 weights, 0 padding, `act_w=8`, `acc_w=16`. `lm_head` is tied to the embedding and skipped | measured |
| Verilator 5.020 | 28/28 projections bit-exact against `signed_mvm` / `unsigned_mvm`. Generated text matches the integer model and the corpus prefix | simulated |
| Grid cycles (one pass) | 1408 for 128×128, 1664 for 128×256, 2560 for 256×128 | simulated (RTL cycle counts) |
| Tiny chip, `sky130_v4` | 20.47 mm², 1039 cycles/token, throughput bracket 192,123 / 192,493 / 192,864 tok/s at 200 MHz. The estimator's 20 mm² die budget is exceeded (102.4%) | **estimate** |
| Tiny chip, `sky130_biroma_bound` | 18.77 mm². This pack is a 0.325 µm²/weight density bound. Ankhdjet marks that encoding NO-GO at 130 nm | **estimate, bound** |
| BitNet b1.58 2B, block 0 | 69,468,160 ternary weights, 33,920 macros of 64×32, 0 padding. Snapshot `04c3b9ad9361b824064a1f25ea60a8be9599b127` | measured emission |
| BitNet block 0 as an int16 MVM | The emitted grid uses `acc_w=16`. Every block-0 projection has fan-in 2560 or 6912, and `6912 * 127 = 877824`, which wraps a 16-bit accumulator. The masks are the weight program. A 64-row subcolumn (`64 * 127 = 8128`) would fit; this controller adds the whole activation in one cycle | labelled, not bit-exact |
| BitNet full chip, `sky130_v4` | 2.084 B fabric weights, 13,981.40 mm², 1091 cycles/token, bracket 182,983 / 183,318 / 183,655 tok/s. 815 mm² is the estimator die budget, and the total is 1715% of it. `lm_head` (328.3 M) is off-fabric | **estimate** |
| BitNet full chip, `sky130_biroma_bound` | 8,560.18 mm² | **estimate, bound** |
| `slice_ctrl` place-and-route | Die 500×500 µm (250,000 µm²), 45,540 instances, instance area 209,991 µm². Clock constraint 25 ns. Worst setup slack −3.988 ns (fails ss 100°C 1.60 V), hold slack +0.108 ns. Slack-implied fmax 34.5 MHz. Power 19.3 mW. Magic DRC 0, KLayout DRC 0, LVS 0, antenna 0. GDS render: `results/slice_ctrl.png` | measured (LibreLane layout/STA; slack-implied fmax) |
| `tiny_cirom_tile` place-and-route | Die 36,347 µm² (the 161×225.76 µm 1×2 tile), 5,828 instances, instance area 32,932 µm². Clock constraint 50 ns. Setup slack +29.18 ns, hold slack +0.114 ns. Slack-implied fmax 48.0 MHz. Power 1.44 mW. Magic DRC 0, KLayout DRC 0, LVS 0, antenna 0. LibreLane then exited non-zero on 2 deferred OpenROAD PSM power-grid violations, after the final views were written. GDS render: `results/tile.png` | measured (LibreLane layout/STA; slack-implied fmax) |
| `proj_ctrl` place-and-route (`proj1`) | Die 1,440,000 µm² (1.440000 mm², 1200×1200 µm), core 1,340,570 µm², util 0.57223. 128,033 stdcells (299,359 instances). Clock 25 ns. Worst setup WNS/TNS −9.458500028699266 / −19437.44664861962 ns at `max_ss_100C_1v60` (also fails nom/min ss). `nom_tt_025C_1v80` setup slack +6.609349699057387 ns. Hold WNS 0, worst hold slack +0.10836842840932015 ns. Power 0.1397770196199417 W. DRC/LVS/antenna 0. Max-slew 47,541 / max-cap 164 at worst corner. Routed wirelength 3,660,777. Slack-implied fmax 29.020415838389237 MHz. LibreLane wall 4:31:00, `/usr/bin/time -v` peak RSS 12,336,980 kB. GDS render: `results/proj_ctrl.png`. Snapshot: `results/physical_proj_proj1.json` | measured (LibreLane layout/STA; slack-implied fmax) |
| `proj_ctrl` place-and-route (`proj3`) | Die 1,690,000 µm² (1.69 mm², 1300×1300 µm), core 1,582,710 µm², util 0.483504. 135,343 stdcells (373,819 instances). Clock 40 ns. Setup WNS/TNS 0 / 0 at every corner (closes all `ss_100C_1v60`). Worst setup slack +3.629612269030583 ns at `max_ss_100C_1v60`; typical `nom_tt_025C_1v80` setup slack +19.41406024225733 ns. Hold WNS 0, worst hold slack +0.03131450742900207 ns at `min_ff_n40C_1v95`. Power 0.08677681535482407 W. DRC/LVS/antenna 0. Max-slew 13,280 / max-cap 59 at worst corner (`max_ss`); typical slew/cap 35 / 27 at `nom_tt`. Routed wirelength 3,782,788. Slack-implied fmax 27.494895226219956 MHz. LibreLane wall 2:30:21, `/usr/bin/time -v` peak RSS 12,297,956 kB. GDS render: `results/proj_ctrl_proj3.png`. Metrics: `results/physical_proj.json`. Not fully clean: slew/cap remain (see below) | measured (LibreLane layout/STA; slack-implied fmax) |
| `proj_ctrl` place-and-route (`proj3r`, final) | Same 1300×1300 µm die and 40 ns clock as `proj3`, rerun from post-GRT repair with max wire length 500 and 40% slew/cap margins through full signoff. 137,107 stdcells (373,132 instances), util 0.489964. Setup WNS/TNS 0 at every corner, worst slack +4.380 ns (`max_ss`), typical +19.360 ns. Hold worst +0.031 ns. Power 0.08765 W. DRC/LVS/antenna 0 (Passed). Max-cap **0** (proj3: 59). Max-slew 7,123 worst / 13 typical (proj3: 13,280 / 35). Max routed wire 1,302 µm. Wirelength 3,784,472. Slack-implied fmax 28.0 MHz. Wall 2:15:21, peak RSS 4,349,652 kB. Layout `results/proj_ctrl_proj3r.png`, metrics `results/physical_proj_proj3r.json`. Remaining slew is a slow-corner signoff warning | measured (LibreLane layout/STA; slack-implied fmax) |
| FPGA `slice_ctrl` (ECP5 LFE5U-25F, nextpnr) | 3,251 / 24,288 LUT4 (13.4%; 2,201 logic + 1,050 carry), 1,114 FF, 0 BRAM, 23 I/O. Fmax 79.60 MHz (150 MHz target, fails; 25 MHz target passes). Bitstream 152,480 B. nextpnr 16.7 s | nextpnr-timed post-route; bitstream measured |
| FPGA `tiny_cirom_tile` digital controller (LFE5U-25F) | 1,494 / 24,288 LUT4 (6.2%), 144 FF. Fmax 103.68 MHz. Bitstream 119,643 B | nextpnr-timed post-route; bitstream measured |
| FPGA `proj_ctrl` + 128×256 LUT ROM (LFE5U-45F) | 26,440 / 43,848 LUT4 (60.3%; does not fit the 25F), 5,670 FF. Fmax 54.50 MHz (100 MHz target, fails). Bitstream 599,470 B. nextpnr 9:37, Yosys peak RSS ~11.8 GB | nextpnr-timed post-route; bitstream measured |
| FPGA full model, `chip_top_fpga` (xc7a200t, Yosys 0.33 `synth_xilinx`) | 124,966 / 134,600 synthesized LUT cells (92.8%), including 20,480 `LUT6_2` for all 320 real macros (32 ternary weights each). 53,720 FF, 164 RAMB36 + 13 RAMB18, 70 DSP. Yosys 7:21, peak RSS 4,185,128 kB. Synthesis only: later sequential pack 100,787 `SLICE_LUTX` cells (74.9%); the 01:37 combinational pack was 208%. No routed fmax or bitstream. `results/fpga_full_synth.json` | measured (Yosys synthesis cell count) |

The integer model, prompted with "The mask holds every weight.", continues:

```
The mask holds every weight.
A weight is minus one, zero, or plus one.
The wordline wakes a single row of the array.
A plus cell pulls the positive bitline down.
A minus cell pulls the negative bitline down.
A zero cell leaves both bitlines high.
The sampler sees which line fell and adds
```

The Verilator run uses the same weights and the same two-pass multiply. Its captured text is `results/sim_generation.txt` (120 new characters; it is the corpus prefix, ending mid-word because that is where the token budget lands).

The slice is the 8-bit controller with the ROM left outside the die. The right edge of the GDS is the pin column.

![slice_ctrl GDS](results/slice_ctrl.png)

The tile is the mask-programmed 64×32 array (the regular block on the right) plus the 4-bit digital MAC in standard cells.

![tiny_cirom_tile GDS](results/tile.png)

`proj_ctrl` after the `proj3` rerun (1300×1300 µm, 40 ns clock). Setup and hold close at every corner; DRC/LVS/antenna are clean. Max-slew is 13,280 at `max_ss_100C_1v60` (47,541 in `proj1`) and 35 at typical `nom_tt_025C_1v80` (7,003 in `proj1`). Max-cap is 59 worst / 27 typical (164 / 19 in `proj1`). The FPGA flows, including the xc7a200t synthesis of the whole model, are in [docs/fpga.md](docs/fpga.md).

![proj_ctrl GDS (proj3)](results/proj_ctrl_proj3.png)

Final ASIC result, `proj3r` (post-GRT repair rerun; max-cap 0, max-slew 7,123 at `max_ss`):

![proj_ctrl GDS (proj3r)](results/proj_ctrl_proj3r.png)

## Reproduce

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
make test          # integer contract, no checkpoint required
make train-real    # TinyStories training -> model/checkpoint + results/model_accuracy.json
make train         # toy corpus (legacy)
make compile       # runs/tiny/bundle  (gitignored) and results/compile_tiny.json
make sim           # results/sim_bitexact.json and results/sim_generation.txt
make estimate      # results/estimate_tiny.txt
make estimate-bitnet
make compile-bitnet
make fpga-test     # Verilator of chip_top_fpga; needs make compile
```

`make all-light` is test, train, compile, sim, and the tiny estimate. The committed checkpoint matches `results/model_accuracy.json`; `make compile`, `make sim`, and `model/test_rtl_logit_match.py` can run without retraining. `make fpga-test` is separate from `make test`.

## Place-and-route on the EDA box

The box sources `env/eda.sh` (LibreLane 3.0.3 devshell: Yosys 0.62, OpenROAD, OpenSTA 2.7.0, Magic, netgen, KLayout 0.30.7, Verilator 5.044). `physical/run_box.sh` sources that file itself. Netgen is invoked with `-batch` inside Ankhdjet's `gen_macro.sh`. KLayout is invoked with `-b -zz` (or `-b` if that build rejects `-zz`).

```bash
bash physical/run_box.sh
```

What that does, in order:

1. Builds `build/openroad-wrap` and `build/yosys-wrap` inside the Ankhdjet checkout so the tile flow finds them. The wrappers exec the binaries that were on `PATH` after `env/eda.sh`. `NIX_PYTHONPATH` is applied inside OpenROAD, not globally.
2. Checks out Ankhdjet at `b9e3643` under `third_party/ankhdjet` unless `ANKHDJET_ROOT` already points at that tree.
3. Stdcell place-and-route of `slice_ctrl`: one 64×32 grid controller, `ACT_W=8`, `ACC_W=16`, ROM left outside. Die 500×500 µm, clock constraint 25 ns. Metrics land in `results/physical_slice.json`. A PNG is `results/slice_ctrl.png` when KLayout can read the GDS. Implied fmax is `1000 / (period_ns - setup_slack_ns)` at that constraint. It is not a frequency sweep.
4. Yosys synthesis of `proj_ctrl`, the controller for one gate projection (128×256, bitline buses are ports). Liberty-mapped synth used 12,323,316 kB (`/usr/bin/time -v`) and printed 40,959 cells (`results/physical_proj_synth.json`). Place-and-route: `proj1` (1200×1200 µm, 25 ns) is in `results/physical_proj_proj1.json` and `results/proj_ctrl.png`. The later `proj3` run (1300×1300 µm, 40 ns, tighter repair than the OOM-killed `proj2`) is in `results/physical_proj.json` and `results/proj_ctrl_proj3.png`. Setup and hold close at every corner and DRC/LVS/antenna pass; max-slew/max-cap are reduced but not cleared (13,280 / 59 at `max_ss` vs 47,541 / 164 in `proj1`).
5. `tools/gen_cells.sh`, then `tools/gen_macro.sh 64 32 tinychunk <wmat>` on `runs/tiny/bundle/b0_down/r0_c0.wmat` (override with `CHUNK=`), then Ankhdjet's `tt_digital` tile. The tile that fits the 1×2 die is `N_ROWS=64`, `N_COLS=32`, `N_ACC=4`, `ACC_W=12`, `ACT_W=4`, `STORE_ACTS=0`. The TinyTapeout `ui` port packs two activations into 8 bits, so an 8-bit activation does not fit that pin contract. The tile is the mask-ROM vehicle programmed with a real 64×32 chunk of this model. The 8-bit bit-exact path is `slice_ctrl` / `cirom_grid_ctrl`.

Full-chip area stays the `ankhdjet estimate` table above. Three hundred and twenty custom macros are outside the 15 GB box budget, so this repo does not place-and-route the whole model.

`PHYSICAL_JOBS` and `OMP_NUM_THREADS` default to 4. `env/eda.sh` sets `PDK_ROOT` to `/home/box/.ciel` (sky130A, `sky130_fd_sc_hd`). The script puts a `uv` shim on `PATH` so `gen_macro.sh` does not sync Ankhdjet's lockfile.

## FPGA

Two flows. The tables, the fmax comparison, and the limits are in [docs/fpga.md](docs/fpga.md).

The whole model is `chip_top_fpga`: all 320 compiled macros, packed 32 ternary weights per `LUT6_2`, plus Q16.16 attention, RMSNorm, RoPE, and the squared ReLU so tokens in and logits out match the fixed-point twin. Yosys `synth_xilinx -noiopad` maps it to 124,966 of 134,600 LUT sites on an xc7a200t (92.8%). That is synthesis. The 01:37 IST pack was 208% `SLICE_LUTX` because the Q16 divisions were combinational ([L-30](docs/lessons-learned.md)). Those divisions are now sequential ([L-31](docs/lessons-learned.md)). Pack again with `fpga/run_xc7_box.sh pack` and do not place unless that count is under 100%. The command is in [docs/status.md](docs/status.md#next-steps).

```bash
fpga/run_full.sh
fpga/run_xc7_box.sh pack
```

The ECP5 builds are the ASIC controllers with one real 64×32 chunk rolled across the grid. They are the area and fmax vehicle. Chain, on the box: Yosys `synth_ecp5` -> `nextpnr-ecp5` 0.8 -> `ecppack`. `LFE5U-25F` for slice and tile, `LFE5U-45F` for `proj_ctrl`. nextpnr and Trellis come from nixpkgs 25.05 (store paths are in `fpga/run_fpga.sh`). The script sources `env/eda.sh`.

```bash
fpga/run_fpga.sh slice 25k 150     # also: tile 25k, proj 45k 100  (REUSE_SYNTH=1 skips the long proj Yosys run)
python3 fpga/summarize.py slice 25k    # -> results/fpga_slice.json
PIPE=1 fpga/run_fpga.sh proj 45k 100   # pipelined ROM; box only, Yosys peaks near 12 GB
```

A local nextpnr 0.6 rebuild (`fpga/run_ecp5_local.sh`) registers the wordline and splits the bitline OR. Slice fmax moves from 48.49 MHz to 89.69 MHz and the tile from 72.45 MHz to 95.1 MHz, both still missing a 150 MHz target. Those numbers are not the published 0.8 bitstreams. Splitting only the accumulator did not raise fmax. The ASIC controllers are untouched.

## Layout

```
model/          train the ternary net, integer reference, checkpoint
compile/        8-bit bundle, BitNet block 0, estimates
sim/            Verilator harness (one persistent process per projection)
fpga/           chip_top_fpga, packed LUT6 ROM, ECP5 block flow
docs/fpga.md    how to run each flow, resource and fmax tables, limits
physical/       LibreLane configs staged into runs/physical by run_box.sh
results/        measured json/txt (committed)
runs/           bundles, obj_dir, wmat (gitignored)
```

## License

Training, the integer reference, the harness, and the flow scripts in this repo are original. Ankhdjet is Apache-2.0, © Mohnish Pai. Do not strip that notice from files the flow copies out of the Ankhdjet tree.
