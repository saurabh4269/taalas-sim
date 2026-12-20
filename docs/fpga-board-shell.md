# Nexys Video board shell (W12)

Digilent Nexys Video **XC7A200T-1SBG484C** (Rev. A pinout in `fpga/constraints/nexys_video.xdc`). Board identity on the lab bench remains **unverified** until recorded under S0 §11.1.

## Clock cohorts (projected)

| ID | Label | Projected core | UART `CLKS_PER_BIT` @ 115200 |
|---:|---|---:|---:|
| 0 | B25 | 25 MHz | 217 |
| 1 | B20 | 20 MHz | 174 |
| 2 | B12P5 | 12.5 MHz | 109 |

RTL: `fpga/rtl/nexys_clk_shell.sv` (MMCME2_BASE in synthesis; integer divider in Verilator — **simulated**). Reset release after `locked`: `fpga/rtl/nexys_reset_ctrl.sv`.

## Smoke image (Gate D1)

Top: `nexys_bringup_board` → `nexys_bringup_top`. Nonzero `BUILD_ID` parameter, `NEXY\n` bootstrap, heartbeat on `led[0]`, MMCM `locked` on `led[1]`, UART echo `0xE0` … `0xE1`.

Program only with volatile SRAM:

```bash
openFPGALoader -b nexysVideo -m /absolute/path/to/image.bit
```

Never use `-f` in ordinary entry points (S0 §11.3, ADR-061).

## Integrated top

`chip_top_nexys_video` uses the clock shell and default **protocol v2** (`taalas_protocol_v2.sv`). Legacy `0xA5` frames remain available with `USE_PROTOCOL_V2=0` (Verilator `chip_top_fpga` unchanged).

Host rehearsal (simulated): `python3 eval/test_protocol_v2.py`, `python3 fpga/host/protocol_v2.py` APIs in `fpga/host/protocol_v2.py`.

Yosys elaboration smoke for the board shell and UART stacks (not full-chip synth): `bash fpga/yosys/check_nexys_elab.sh` after sourcing `fpga/yosys/xilinx_libs.sh`. Nexys place/route synthesis sources are listed in `fpga/nexys_synth.inc.sh` and used from `fpga/box_queue/run_nexys_video.sh` (ADR-066).

Counter FSM ownership and core attribution hooks are specified in S0 §11.7; per-cycle exclusive categories from `chip_core` remain a follow-on (Brief N).