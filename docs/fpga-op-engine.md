# Output-parallel projection engine (Brief N / W15)

**Status:** RTL and software oracle on branch `cursor/fccm-parallel-core-df50`; physical timing **unverified** (no Nexys re-route during protected queue).

## Modules

| File | Role |
|---|---|
| `fpga/rtl/proj_op_engine.sv` | OP multiply FSM: P accumulators, broadcast activation, group drain |
| `fpga/rtl/proj_layer_store.sv` | Registered P-wide reads with chip_core macro addressing |
| `fpga/rtl/proj_serial_engine.sv` | `P=1` wrapper preserving historical serial schedule |
| `fpga/rtl/chip_core.sv` | `PROJ_P` parameter: `1` = legacy `S_MVM`; `8/16/32` delegates to `proj_op_engine` |

## Evidence labels

| Check | Label |
|---|---|
| `eval/test_proj_op.py` (28 projections, P∈{1,8,16,32}) | **measured_software** |
| `eval/test_proj_op_sim.py` (Verilator) | **simulated** when Verilator runs |
| `eval/s0_cycle_breakdown.py` | **simulated** issue/drain counts; **projected** fractions |
| OpenXC7 / board throughput | **unverified** until post-freeze routes |

## Storage backends

`proj_layer_store` parameter `STORAGE_STYLE=0` uses behavioral INIT (`weights_init.svh`). Distributed/block `weight_storage_mem_p` is wired for aligned linear reads (`P=1`); full INIT-P/BRAM/LUTRAM/LOGIC interchange at `P>1` is coordinated with Briefs C–E (not claimed complete here).

## Regression

- Serial reference: `PROJ_P=1` (default) and `proj_serial_engine.sv`.
- Independent oracle: `eval/proj_op_reference.py`.