# Streaming weight unit interface (W04 / Brief C)

Evidence for functional behavior is **simulated** (Verilator). Throughput and mapping results remain **unverified** until box receipts exist.

## Modules

| Module | Role |
|---|---|
| `fpga/rtl/weight_unit_p.sv` | S0-style `req`/`rsp` wrapper around P-wide storage + MAC |
| `fpga/rtl/ternary_mac_p.sv` | Registered OP/IP partial products |
| `fpga/sim/weight_unit_smoke_tb.sv` | Scoreboard regression (primary CI entry) |
| `fpga/sim/weight_unit_b2b_tb.sv` | Sustained II=1 (10k accepts), stalls, reset (**simulated**) |
| `fpga/sim/weight_unit_defect_tb.sv` | Legacy misalignment demonstration |

## Request / response

- **Reset:** active-low `rst_n`; clears pipeline and `fatal_error`.
- **Accept:** `req_valid && req_ready` while `!fatal_error`.
- **Backpressure:** global stall when `rsp_valid && !rsp_ready`; all held metadata and ROM address hold off.
- **OP (`SCHEDULE_IP=0`):** `req_act_op` broadcasts to `P` lanes; `rsp_partial_op` carries `P` signed 32-bit lane products.
- **IP (`SCHEDULE_IP=1`):** `req_act_ip` per lane; `rsp_partial_ip` scalar sum (legacy sweep interpretation).
- **Illegal address:** recoverable `rsp_error` with zero data; `diagnostic_error` sticky.
- **Illegal stored code `2'b11`:** `fatal_error`; no further accepts until reset.

Aligned trit-linear addresses: legal `req_addr` satisfies `req_addr + P - 1 < DEPTH`.

**Latency:** two advancing ROM stages (`hold_cnt`) plus one MAC register stage (see `RSP_LAT=4` in smoke tests).

## Generated OOC wrapper

`fpga/p_storage/emit.py` emits OOC tops (`p_storage_{style}_P{P}`) that exercise **`weight_unit_p`** req/rsp ports (Brief D/W05). Legacy sweep aliases `lut|dist|bram|const` map to `STYLE` 0–3; matched families `init_p`, `init_s`, `logic_inferred`, and `free` map to `STYLE` 0, 4, 5, and 6 respectively. Under backpressure, `req_ready = advance && !fatal_error` so the unit sustains **II=1** (one accept per advancing cycle) via a pipelined ROM/MAC shift path—do not hold `req_ready` low for a single in-flight slot (ADR-067 superseded for throughput by ADR-072).

## Regression

```bash
# Quick CI-style (P∈{1,…,128}, A8, simulated n_random=256)
make test   # includes eval/test_weight_storage_p.py

# Full E04-style counts (10k random, A2/A4/A8, 3 seeds) — slow
WEIGHT_STORAGE_FULL=1 python3 eval/test_weight_storage_p.py
```

Defect demo (legacy MAC):

```bash
python3 eval/test_weight_storage_p.py  # includes weight_unit_defect_tb
```