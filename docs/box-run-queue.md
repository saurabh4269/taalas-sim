# Box run queue

The live one-at-a-time box driver is `fpga/box_queue/run_reset_queue.sh` (storage-width, pack factorial, then the Nexys Video SBG484 TinyStories route). `QUEUE_FROM=nexys` (or `pack`) skips earlier jobs; `QUEUE_FROM=route` routes the existing `chip_placed.json` only (no `--xdc`, because the placed JSON already carries the pin constraints); `QUEUE_UNTIL=pack` skips the Nexys route. `fpga/box_queue/run_after_pid.sh <pid>` waits for a live driver without touching pid files, then starts the next queue on the same `logs/fpga_driver.pid` and `runs/fpga/full/` status paths. Each job is `setsid`'d and a wall-clock cap sends `TERM` then `KILL` to the negative pgid so a timeout or memcap cannot leave Yosys/abc behind. `run_memcap.sh` stays in that group (it must not `setsid`). A leftover `P_SWEEP` cannot shrink the storage sweep unless `P_SWEEP_FORCE=1`; the default is `P_SWEEP_BOX` `{1, 8, 32, 64, 128}`. Nexys synth stops `synth_xilinx` before the default ABC9 `map_luts` step, leaves kept LUT6_2 INIT cells in `wmacro_*` untouched, and maps remaining gates with plain `abc -lut 6` (no `-dff`). The Nexys job may use `NEXYS_MEMCAP_KIB=12582912` (12 GiB) only after the previous driver has exited and no other Yosys/nextpnr is running; storage and pack stay on the 9 GiB cap. After a box replace, restore the toolchain first: [box-toolchain-restore.md](box-toolchain-restore.md) and `fpga/restore_box_toolchain.sh`. Do not start a second Yosys or nextpnr beside a 200T job that is still running.

Each Yosys and nextpnr invocation runs under `fpga/box_queue/run_memcap.sh` (default 9 GiB of RSS+swap for the process tree, plus a 24 GiB `RLIMIT_AS` backstop). Linux does not enforce `RLIMIT_RSS`; a 9 GiB `ulimit -v` would also be the wrong cap, because Yosys can reserve a large virtual size while RSS is still modest. A cap kill exits 152 and must be written as a `tooling_failure` receipt, not a measured storage result. `run_storage_width.sh` and `run_pack_matrix.sh` keep a pre-set `CHIPDB` after sourcing `env/openxc7.sh` (the installer template uses `${CHIPDB:-…}` so a default FBG676 path does not clobber an SBG484 override). The P-storage OOC tops expose only `clk`, `stim`, and an 8-bit `probe`, constrained in `fpga/constraints/p_storage_ooc.xdc` (Nexys Video SBG484 pins). Wide core ports are not board pins; nextpnr-himbaechel rejects unconstrained IO.

The incomplete FBG676 pre-TinyStories route was archived at `runs/fpga/full_fbg676_pretinystories/` and is not resumed. On 15 Dec 2026 that local directory was removed to free disk space; it is kept in the private HF dataset `saurabh4269/taalas-sim-runs` (curated archive under `taalas-sim/runs/fpga/full/`, plus `archive/2026-12-15/physical-intermediates-and-fbg676-archive-20261215.tar.zst`). `runs/fpga/full/` is reserved for the new queue's `status.log`, pid files, and log symlinks. Do not delete the archive.

The older worktree instructions below still describe individual steps. Prefer `run_reset_queue.sh` on the main checkout unless you have a reason to isolate a step.

```bash
git worktree add /workspace/taalas-research/box-queue main
cd /workspace/taalas-research/box-queue
```

Every EDA script exits immediately if a tool command line still contains `runs/fpga/full`. Every report JSON embeds `fpga/box_queue/manifest.py`: sha256 of the checkpoint, vocab, weight image, and `b0_gate` wmats when those files are present, plus the tool version strings and the process exit code. A missing file is `present: false`, not a guessed hash.

The manifest itself does not start EDA. It can be refreshed before the queue:

```bash
python3 fpga/box_queue/manifest.py --write results/artifact_manifest.json
```

## Order

The 40 ns clock in (a) and (c) is a timing constraint on that run. It is not the AC701 oscillator. The board wrapper in (e) divides the 90 MHz pin by 4 and runs the core at 22.5 MHz (44.444 ns). `q16_div` is eight restoring cycles plus the start cycle in the RTL; these steps do not re-simulate that.

### (a) Latency-matched full core

LUT6_2, distributed ROM, and block ROM all register `trit` and use `S_MVM_LAT`, so each weight is two core clocks. The weight image is the same file. The constraint is 40 ns.

```bash
fpga/box_queue/run_artix_rom.sh lut place
fpga/box_queue/run_artix_rom.sh lut route
fpga/box_queue/run_artix_rom.sh dist place
fpga/box_queue/run_artix_rom.sh dist route
fpga/box_queue/run_artix_rom.sh bram place
fpga/box_queue/run_artix_rom.sh bram route
```

Reports: `results/artix_rom_lut.json`, `results/artix_rom_dist.json`, `results/artix_rom_bram.json`. Route keeps the clock stored at place. `CLK` on the route line would not retarget it, and these scripts do not pass a second period.

### (b) Divider × I5, with controls

Eight pack-only corners (**builder bc-1f76feff** owns factorial automation and BEL rollups). `seq` is the current restoring divider. `combo` is `chip_core.sv` at `12ff2f3`. `vcc` and `literal` are the two I5 ties. `rom_*` is the ROM module alone. `weightless_*` ties the trit to 0. Chip corners on the SBG484 box queue use `fpga/constraints/chip_sbg484.xdc` (Nexys Video balls R4/G4/V18/AA19), not the AC701 `chip.xdc` (U19 is missing on SBG484). `write_xdc.py` for ROM-only corners picks the package CSV that matches `CHIPDB`. Each corner writes `pack.exit` and, when nextpnr emits it, paired-BEL and unique-site counts. A non-zero pack exit is the report's exit code.

```bash
fpga/box_queue/run_pack_matrix.sh seq_vcc
fpga/box_queue/run_pack_matrix.sh seq_literal
fpga/box_queue/run_pack_matrix.sh combo_vcc
fpga/box_queue/run_pack_matrix.sh combo_literal
fpga/box_queue/run_pack_matrix.sh rom_vcc
fpga/box_queue/run_pack_matrix.sh rom_literal
fpga/box_queue/run_pack_matrix.sh weightless_seq
fpga/box_queue/run_pack_matrix.sh weightless_combo
fpga/box_queue/run_pack_matrix.sh banklocal_seq_vcc
fpga/box_queue/run_pack_matrix.sh banklocal_seq_literal
```

Each corner writes `results/pack_matrix_<corner>.json` via `fpga/box_queue/pack_receipt.py` (cells, BEL/sites, hierarchy attribution, pack util, router overuse when present, timings, manifest). After all eight full-chip corners finish on the box:

```bash
python3 fpga/box_queue/analyze_pack_factorial.py
```

Spec: [specs/pack-factorial.md](specs/pack-factorial.md).

Yosys on this machine may be 0.33. That does not replace the archived Yosys 0.62 counts 130,044 and 281,221. The 281,221 → 100,787 drop changed **both** the restoring divider and the I5 tie in one commit; interpret it only together with corners in (b), receipts above, and BEL summaries from `fpga/box_queue/parse_bel.py`:

```bash
python3 fpga/box_queue/parse_bel.py runs/box_queue/pack/seq_vcc/chip.json results/pack_seq_vcc_bel.json
```

Repeat per corner after a successful pack. (a) writes matched-latency LUT, distributed, and BRAM variants from the **same** `fpga/gen/weights.hex`; run `python3 fpga/rom_integrity.py` before each synth to catch zero-tied ROM macros.

### (h) Nexys bring-up bitstream

Smoke image before full `chip_top_nexys_video` route: heartbeat LED, UART banner/echo, ROM signature on the 8 user LEDs. Optional board temperature via Vivado XADC ILA is **not** in-repo yet.

The open flow produced a bitstream on this box on 2026-12-06 at 19:22 IST (Asia/Calcutta): Yosys 0.62 with the slang frontend, nextpnr-himbaechel for `xc7a200tsbg484-1`, `fasm2frames`, `xc7frames2bit`. Receipt: `results/nexys_bringup_openxc7.json`. The `.bit` is not in git; a copy lives at `runs/fpga/nexys_bringup/nexys_bringup.bit` on the box. `create_generated_clock` is ignored by nextpnr; the /4 divider stays, and routed core fmax is 306.65 MHz against an intended 25 MHz.

The first nextpnr attempt failed because the checked-in XDC used Nexys A7 pins that do not exist on the SBG484 package (including J13 and C12). Constraints now follow the [Digilent Nexys Video master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc): clock R4, `cpu_resetn` G4 (active low), UART V18/AA19, eight LVCMOS25 LEDs. `nexys_bringup_board` inverts reset and exposes those eight LEDs. `chip_top_nexys_video` now uses `cpu_resetn` the same way.

`env/openxc7.sh` still defaults `CHIPDB` to the FBG676 symlink; override it with `xc7a200tsbg484.bin` (same 59 MiB `chipdb-xc7a200t.bin`, package taken from `--device`). The nix `fasm2frames` wrapper needs Cython, simplejson, intervaltree, PyYAML and numpy on `PYTHONPATH`.

Vivado ML Standard is **not** installed on this box. It is the fallback if the open flow cannot pack a bit: a free AMD account install, typically 70–100+ GB disk, then `vivado -mode batch -source fpga/vivado/nexys_bringup.tcl`.

```bash
# Open-flow bit (already built on the box):
openFPGALoader -b nexysVideo -f runs/fpga/nexys_bringup/nexys_bringup.bit
# Vivado fallback, if installed:
# vivado -mode batch -source fpga/vivado/nexys_bringup.tcl
# openFPGALoader -b nexysVideo -f runs/fpga/nexys_bringup_vivado/nexys_bringup.bit
```

Full chip host flow: `fpga/host/taalas_board.sh mock-test` (CI) or `program` / `test` / `benchmark` on hardware. Set `BOARD_CAPTURE_ID` when capturing board logs; receipts land in `results/stage_receipts/`.

### (i) Bank-local macro selector (prototype)

RTL `macro_index_banked.sv` and behavioral `weight_rom_bank_local.sv`; CI algebra in `eval/test_bank_local_sel.py`. A routed xc7a200t experiment substituting the bank-local ROM for the flat `macro_i` mux is queued after step (a).

### (c) One layer setting at a time

`fpga/box_queue/run_layers.sh list` prints the same order. Baseline is 1 layer, 40 ns, static placer, router2, place then route, `NEXTPNR_DEBUG=router`, 10 h cap. Layer 2, 3, and 4 repeat that baseline. The four runs after that change one knob on layer 1: clock 11.111 ns, router1, HeAP, or `STAGE=all` (the measured delay matrix, instead of place-then-route). Directories are `runs/fpga/boxq_*`. A 10 h exit is a censored run. The parser leaves per-iteration seconds, overuse, net class, and path endpoints null when the log does not contain them.

```bash
fpga/box_queue/run_layers.sh L1_base_place
fpga/box_queue/run_layers.sh L1_base_route
fpga/box_queue/run_layers.sh L2_base_place
fpga/box_queue/run_layers.sh L2_base_route
fpga/box_queue/run_layers.sh L3_base_place
fpga/box_queue/run_layers.sh L3_base_route
fpga/box_queue/run_layers.sh L4_base_place
fpga/box_queue/run_layers.sh L4_base_route
fpga/box_queue/run_layers.sh L1_clk11_place
fpga/box_queue/run_layers.sh L1_clk11_route
fpga/box_queue/run_layers.sh L1_router1_place
fpga/box_queue/run_layers.sh L1_router1_route
fpga/box_queue/run_layers.sh L1_heap_place
fpga/box_queue/run_layers.sh L1_heap_route
fpga/box_queue/run_layers.sh L1_matrix_all
```

`L4_*` sets `FPGA_RUN=boxq_L4_base`. It does not write `runs/fpga/full`.

### (d) Trained b0_gate on ECP5, and a block ROM

`fpga/gen_rom.py --real-gate` reads `runs/tiny/bundle/b0_gate/r*_c*.wmat` (2×8 chunks). The no-flag write remains the rolled `b0_down/r0_c0` proxy, which is the 54.5 MHz result in `results/fpga_proj.json`. These three runs use the pipelined controller and the 2-cycle bitline sample. They write `runs/box_queue/ecp5_*` and do not rewrite `fpga/gen`.

```bash
fpga/box_queue/run_ecp5_gate.sh real
fpga/box_queue/run_ecp5_gate.sh roll
fpga/box_queue/run_ecp5_gate.sh bram
```

### (e) Board clock

`chip_top_fpga_board` clocks `chip_core` and `uart_axis_rearm` from `core_clk`. The pin stays at 11.111 ns in `fpga/constraints/chip_board.xdc`, with a generated clock divided by 4. The UART divisor is 195. `m_axis_tlast` marks the last lane of each logit vector; the UART bridge counts `n_prompt + n_new` vectors before returning to `W_A5`. If nextpnr rejects `create_generated_clock`, keep that exit. Do not point the core at the pin to make the warning go away.

```bash
fpga/box_queue/run_board.sh place
```

### (g) Nexys Video (SBG484)

Digilent Nexys Video (`XC7A200T-1SBG484C`). Core at 25 MHz from the 100 MHz pin. The SBG484 chipdb is already in the nix store as `xc7a200tsbg484.bin` (a symlink to the same 200T database as FBG676). `env/openxc7.sh` still exports the FBG676 filename; override `CHIPDB` before a Nexys run, and do not start a full SBG484 route while the live FBG676 router is still using several gigabytes and swap is nearly full. Vivado fallback: `vivado -mode batch -source fpga/vivado/nexys_video.tcl` (Vivado is not installed on this box).

`run_nexys_video.sh` calls `check_nexys_smoke_gate.sh` first (bringup bit + pass receipt). Do not skip.

```bash
fpga/box_queue/check_nexys_smoke_gate.sh
fpga/box_queue/run_nexys_video.sh place
fpga/box_queue/run_nexys_video.sh route
fpga/host/taalas_board.sh mock-test
openFPGALoader -b nexysVideo -f runs/fpga/nexys_video_vivado/nexys_video.bit
fpga/host/taalas_board.sh test --repeats 2
```

Host script logs wall time to `results/nexys_video_host.log`. Bitstream path defaults to `runs/fpga/nexys_video_vivado/nexys_video.bit` when Vivado is used.

### (j) Out-of-context read-width sweep (P × style) — **builder bc-2d6be89e**

`chip_core` today reads **P=1** trit per cycle; a P=1 LUT-vs-BRAM study is unfair to LUT-INIT. Baseline RTL `weight_storage_*_p.sv` landed in PR #16; extend via `codex/p-storage-pr16-baseline`. On the box, pack **out-of-context** tiles (one macro worth of storage, no full `chip_core`) for each combination:

| Read width P | LUT-INIT | dist ROM | BRAM | const-fold |
|---|:---:|:---:|:---:|:---:|
| 1 | yes | yes | yes | yes |
| 8 | yes | yes | yes | yes |
| 32 | yes | yes | yes | yes |
| 64 | yes | yes | yes | yes |
| 128 | yes | yes | yes | yes |

Twenty out-of-context runs → `results/p_storage_P{P}_{style}.json` via `fpga/box_queue/run_storage_width.sh` (Yosys synth plus optional nextpnr when `CHIPDB` is set). Vivado alternative: `vivado -mode batch -source fpga/vivado/p_storage_ooc.tcl -tclargs <style> <P>`. CI runs a single corner: `fpga/p_storage/synth_smoke.sh lut 1`. Match registered read plus MAC latency (two core clocks) across styles; paper Fig.~A is LUT vs BRAM **area/LUT cost vs P** at fixed throughput target. Optional fifth style: sparsity-aware selector (queue after bank-local step (i)).

### (f) One macro and its controller

`physical/run_slice_probe.sh slice` is `physical/run_hier_box.sh slice` plus the same guard and a manifest. It is one 64×32 macro beside `slice_ctrl`. It does not place `b0_gate`. There is still no Liberty and no SPICE, so a placed black box is not an extracted bitline. `proj3r` remains the controller whose macro area is zero until `results/hier_slice.json` exists.

```bash
physical/run_slice_probe.sh slice
```


## Swapfile (removed 15 Dec 2026)

The 8 GB swapfile at `/workspace/taalas-research/swapfile` was removed on 15 Dec 2026, while no FPGA job was running, to free disk space on `/workspace`. Recreate it **before the next large route or full-model P&R**, and check that no other job needs the space first (`df -h /workspace`):

```bash
fallocate -l 8G /workspace/taalas-research/swapfile
chmod 600 /workspace/taalas-research/swapfile
sudo /sbin/mkswap /workspace/taalas-research/swapfile
sudo /sbin/swapon /workspace/taalas-research/swapfile
cat /proc/swaps   # swapon may not be on PATH
```

When FPGA work is idle again, it can be turned off with `sudo /sbin/swapoff /workspace/taalas-research/swapfile` and removed. `fpga/restore_box_toolchain.sh` only re-enables an existing swapfile; it does not create one.

## Disk cleanup, 15 Dec 2026

Removed from the box after backup to the private HF dataset `saurabh4269/taalas-sim-runs` under `archive/2026-12-15/`:

- SKY130 LibreLane per-step intermediates (`.odb`, `.def`, `.gds`, `.sdf`, `.spef`, step netlists, Magic `.ext`) under `runs/physical/*/runs/*/`. Every `final/` view except `final/mag_gds/` stays on the box, as do the step logs, reports, configs and JSON kept by the curated backup. The intermediates are in `archive/2026-12-15/physical-intermediates-and-fbg676-archive-20261215.tar.zst` with a sha256 manifest beside it.
- `runs/fpga/full_fbg676_pretinystories/` (same archive).
- `final/mag_gds/` in each finished physical run: byte-identical to `final/gds/`, which is kept.

The Nexys Video route-retry inputs `runs/box_queue/nexys_video/chip.json`, `chip_placed.json` and `chip_route_in.json` stay on the box and are backed up at `archive/2026-12-15/taalas-sim/runs/box_queue/nexys_video/`.
