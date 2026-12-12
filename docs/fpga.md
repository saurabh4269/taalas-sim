# FPGA flows

Two open flows live here. They answer different questions.

The ECP5 builds place the ASIC controllers (`cirom_grid_ctrl`, `cirom_dig_ctrl`) with the mask ROM turned into a constant LUT array. Each of those builds programs one real 64×32 chunk and reuses it for every chunk index. They are area and fmax measurements of the controller. They are not the whole model, and they are not the generated-text check.

`chip_top_fpga` is the whole 4-layer model: all 320 compiled macros, plus Q16.16 attention, RMSNorm, RoPE, and the squared ReLU, with tokens in and logits out. The ASIC path is unchanged. Attention and the rest of the off-fabric math stay in Python there. On this top they are in the RTL so a token stream matches the fixed-point twin (`fpga/fixed.py`), and greedy text matches the float reference.

## Device

Option A is the one that was built: Yosys `synth_xilinx -family xc7` targeting an Artix-7 **xc7a200t** (134,600 LUT sites, 269,200 flip-flops, 365 RAMB36, 740 DSP48E1; those four capacities are the part datasheet, not a measurement of this run).

The synthesis cell count fits that part. A Kintex part and a split across several ECP5-85F were left unused because this count fits one device. The 01:37 IST pack did not: `SLICE_LUTX` was 208% after the carry legalizer ([L-30](lessons-learned.md)). Quant, dequant, softmax, and the sqrt divisions are now sequential ([L-31](lessons-learned.md)). That netlist packed at 74.9% on 02:11 IST. The HeAP place was killed after 41 h ([L-32](lessons-learned.md)). The later static place finished, and the router hit a 10 h cap with no bitstream ([L-33](lessons-learned.md)). There is still no routed fmax. `fpga/run_xc7_box.sh slice` is a 1-layer run of the same device, not the 4-layer result. Earlier failed attempts are in [fpga-flow.md](fpga-flow.md).

## Weight packing

Each ternary weight is a 2-bit code: `00` is 0, `01` is +1, `10` is −1. One Xilinx `LUT6_2` with `I5` tied to 1 holds one row of a macro. `O5` is `INIT[col]` and `O6` is `INIT[32+col]`, so the LUT site stores 32 weights. A macro is 64 rows, and the model is 320 macros, which is 20,480 `LUT6_2` and 655,360 weights. `fpga/gen_model.py --lut` writes one module per compiled chunk (`wmacro_000` … `wmacro_319`) from the real `wmat` files. The same INIT values are what synthesis mapped: the stat report contains 20,480 `LUT6_2`.

A denser base-3 packing can put more trits into 64 INIT bits, and then a decoder outside the LUT has to recover one trit. The 2-bit `LUT6_2` encoding uses every INIT bit as a weight bit and uses the column address as the LUT address, so that decoder does not exist. The flow stays with 2 bits per weight.

The row mux and the 320-way macro mux are ordinary logic. They are where the `MUXF7` / `MUXF8` counts come from. Those muxes sit in the slice next to the LUTs. They are not extra LUT sites, and they do make packing tighter.

Verilator loads the same weights through `weight_rom_mem.sv` (`$readmemh`). Synthesis reads `weight_rom_lut.sv`. The two modules share the name `weight_rom` and are never compiled together.

## Full model

```bash
fpga/run_full.sh
```

That regenerates the packed ROM and runs Yosys. The summary is `results/fpga_full_synth.json`. Re-print it from an existing log with `fpga/run_full.sh stat`.

`fpga/run_full.sh` (no argument) is the area run: top `chip_top_fpga`, `synth_xilinx -noiopad`. Place and route is a different top. `chip_top_fpga_io` keeps only clock, reset and UART, and `fpga/run_full.sh pnr` synthesizes it without `-noiopad` so nextpnr-xilinx gets an IBUF or OBUF on every port. The pin file and the reason are in [fpga-flow.md](fpga-flow.md).

```bash
fpga/run_xc7_box.sh pack
```

That resynthesizes and runs `nextpnr --pack-only`. It stops after the `SLICE_LUTX` line. Place is `fpga/run_xc7_box.sh` with no argument, and only if that count is under 134,600. The exact box command is in [status.md](status.md#next-steps). It has not produced a route. It does not invent an fmax.

Yosys 0.33 on this VM, `synth_xilinx -family xc7 -noiopad`, top `chip_top_fpga`:

| Resource | Used | Part | Share |
|---|---:|---:|---:|
| LUT sites (`LUT1`–`LUT6` + `LUT6_2`) | 124,966 | 134,600 | 92.8% |
| of which `LUT6_2` (the weight ROM) | 20,480 | | |
| Flip-flops | 53,720 | 269,200 | 20.0% |
| Block RAM | 164× `RAMB36E1` + 13× `RAMB18E1` (170.5) | 365 | 46.7% |
| `DSP48E1` | 70 | 740 | 9.5% |
| `CARRY4` | 14,068 | | |
| `MUXF7` / `MUXF8` | 30,027 / 12,471 | | |

248,375 cells in total. Yosys wall time 7:21.78, peak RSS 4,185,128 kB. `fits_lut` is true. At 92.8% LUT, with a wide macro mux, place-and-route can still fail to pack. That is what the `pnr` command is for. This table is synthesis only.

## Tokens in, logits out

`chip_top_fpga` (`fpga/rtl/chip_top_fpga.sv`) has two ways in. `uart_sel=0` is an AXI-stream: prompt bytes on `s_axis_*` with `tlast` on the last byte, `n_new` sampled at `tlast`, then 32 signed Q16.16 logits per step on `m_axis_*` with `tlast` on lane 31. `uart_sel=1` is a UART frame at `CLKS_PER_BIT` (104, which is 12 MHz / 115200; the test overrides it to 4): `0xA5`, `n_new`, `n_prompt`, then the tokens. Logits come back as four little-endian bytes each. One interface is live at a time.

```bash
make compile      # writes the wmat bundle the pipe test reads
make fpga-test    # fpga/test_q16.py, fpga/test_pipe.py, fpga/test_chip.py
```

`make fpga-test` is not part of `make test`. The proof is a Verilator 5.020 C++ harness (`fpga/sim/chip_harness.cpp`). Cocotb is not installed in this environment, so there is no cocotb test.

`fpga/test_chip.py` checks four things against `FixedModel` logits and against `TinyModel.generate`:

- AXI, one token `"T"`, `n_new=0`
- AXI, `"A "`, `n_new=0`, in the same process, so the core returns to the load state with the KV memory left in place
- UART, `"T"`, `n_new=0`
- AXI, prompt `"The mask holds every weight."` plus 16 new tokens

The 16-token run matches. The greedy text is `The mask holds every weight.` followed by a newline and `A weight is min`. The published ASIC simulation text is 120 new characters. The chip harness stops at 80e6 cycles, and 16 new tokens already take about 33.5e6 cycles, so that longer string was not replayed through `chip_top_fpga`.

`fpga/test_q16.py` checks the Q16.16 operators (285 vectors). `fpga/test_pipe.py` checks the pipelined controllers below against `unsigned_mvm` / `signed_mvm` and against the 4-bit tile.

## Timing: pipelined ROM on ECP5

The critical path in the block builds was the combo mask ROM: the wordline decode and the wide bitline OR, feeding a carry chain. Splitting the accumulator and registering the result byte, while leaving that ROM combo, did not raise fmax.

`rom_lut_pipe` adds the two cycles the default controller already waits (precharge, then evaluate, then sample). It registers the one-hot wordline, then registers four 16-input ORs of that wordline. `cfg_bypass_pre` would remove the slack those stages use, and these builds leave it at its default. The pipelined controllers are `fpga/rtl/cirom_grid_ctrl_pipe.sv` and `fpga/rtl/cirom_dig_ctrl_pipe.sv`. They keep the Ankhdjet module names and are FPGA-only. The ASIC RTL is not edited. Both-hits on the 4-bit tile still skip the column, matching the original case statement.

Local rebuilds use the apt tools on this VM: Yosys 0.33 and nextpnr-ecp5 0.6, `LFE5U-25F` CABGA256 speed 6, target 150 MHz, seed 1, `--timing-allow-fail`, no `ecppack`. They are a before/after pair on that tool. They are a different nextpnr than the published 0.8 bitstreams further down, so the two tables stay apart.

```bash
fpga/run_ecp5_local.sh slice 150
PIPE=1 fpga/run_ecp5_local.sh slice 150
fpga/run_ecp5_local.sh tile 150
PIPE=1 fpga/run_ecp5_local.sh tile 150
```

| Block | What changed | LUT4 | FF | Fmax | At 150 MHz |
|---|---|---:|---:|---:|---|
| `slice_ctrl` | combo `rom_lut` | 7,709 (6,485 logic + 1,224 carry) | 1,121 | 48.49 MHz | misses |
| `slice_ctrl` | accumulator split only | 7,205 (6,653 + 552) | 1,229 | 48.7 MHz | misses |
| `slice_ctrl` | `rom_lut_pipe` | 6,736 (6,184 + 552) | 1,545 | 89.69 MHz | misses |
| tile controller | combo `rom_lut` | 1,851 (1,711 + 140) | 144 | 72.45 MHz | misses |
| tile controller | accumulator split only | 1,855 (1,731 + 124) | 200 | 69.86 MHz | misses |
| tile controller | `rom_lut_pipe` | 1,561 (1,437 + 124) | 516 | 95.1 MHz | misses |

JSON: `results/fpga_{slice,tile}_local.json`, `results/fpga_{slice,tile}_local_pipe_acc.json`, `results/fpga_{slice,tile}_local_pipe.json`.

`proj_ctrl` was not rebuilt here. Its Yosys run peaks near 12 GB (`results/fpga_proj.json` records 12,051,302 kB on the published combo-ROM run), which does not fit this VM. On the box, from a shell that can `source env/eda.sh` (the script sources it itself):

```bash
fpga/run_fpga.sh proj 45k 100
PIPE=1 fpga/run_fpga.sh proj 45k 100
```

`PIPE=1` swaps in the pipelined controller and `rom_lut_pipe` and writes `runs/fpga/proj_45k_pipe`. It does not touch `runs/physical/proj`.

## Published ECP5 bitstreams (nextpnr 0.8)

These three were already measured on the box with Yosys `synth_ecp5`, nextpnr-ecp5 0.8, and `ecppack`. Same rolled chunk, unconstrained I/O, no board. Fmax is the frequency nextpnr reports at the target it was given, with timing failure allowed. It is not a sweep. The JSON `device` string says `LFE5U-25K` / `LFE5U-45K` because the summarizer uppercases the `25k` / `45k` flag. The part that was passed to nextpnr is `LFE5U-25F` or `LFE5U-45F`.

```bash
fpga/run_fpga.sh slice 25k 150
fpga/run_fpga.sh tile 25k 150
fpga/run_fpga.sh proj 45k 100          # REUSE_SYNTH=1 skips a long Yosys rerun
python3 fpga/summarize.py slice 25k    # also tile, proj
```

| Block | Device | LUT4 | FF | Fmax | Bitstream |
|---|---|---:|---:|---:|---|
| `slice_ctrl` | LFE5U-25F | 3,251 / 24,288 (13.4%; 2,201 logic + 1,050 carry) | 1,114 | 79.6 MHz at 150 MHz (misses) | 152,480 B |
| tile controller | LFE5U-25F | 1,494 / 24,288 (6.2%) | 144 | 103.68 MHz at 150 MHz (misses) | 119,643 B |
| `proj_ctrl` + 128×256 ROM | LFE5U-45F | 26,440 / 43,848 (60.3%; 18,208 logic + 8,232 carry) | 5,670 | 54.5 MHz at 100 MHz (misses) | 599,470 B |

No block uses block RAM. A 25 MHz target passes on the published slice run. The 128×256 ROM is most of the 45F. The same bitline style for all 320 macros does not fit one ECP5, which is why the full model uses the packed `LUT6_2` ROM on the 200T.

## Limits

- Yosys 0.33 synthesis reports 124,966 synthesized LUT cells (not a pack or site census). The 01:37 IST FBG676 pack was 208% `SLICE_LUTX` cells ([L-30](lessons-learned.md)). The sequential-divider shrink ([L-31](lessons-learned.md)) packed at 74.9% (`SLICE_LUTX` 100,787 / 134,600 cells). Current TinyStories SBG484 placement records 93,131 packed cells (69%). The archived FBG676 route was censored at a box reset ([L-33](lessons-learned.md)); Nexys route is pending. There is no model bitstream and no routed or board-measured fmax. A slice (`LAYERS=1` or `2`) is a separate, smaller run.
- `chip_top_fpga` contains the Q16.16 math. The SKY130 fabric is still the ternary matmul only.
- The ECP5 block rows use one rolled chunk. Bit-exact text is `make fpga-test` and the ASIC `make sim` run.
- The local 0.6 fmax table and the published 0.8 bitstream table are different tools. Read them separately.
- The pipelined `proj_ctrl` rebuild is the box command above. It has not been run.
- The chip test covers the published prompt plus 16 new tokens, plus the one-token AXI and UART cases. It does not replay the 120-character ASIC transcript.
- Generated ROM images (`fpga/gen/*.hex`, `*.svh`, `weight_rom_lut.sv`) are gitignored. `fpga/run_full.sh` and `make fpga-test` regenerate them. `make fpga-test` needs the bundle from `make compile`.
