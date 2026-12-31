# Exact-path storage equivalence diagnosis (v1, simulated)

**Label:** simulated (Verilator only; no LibreLane/nextpnr rerun).

**Artifact:** [results/equivalence_exact_path_v1.json](../results/equivalence_exact_path_v1.json)  
**Driver:** `eval/equivalence_exact_path_v1.py`  
**Bench:** `fpga/sim/weight_unit_exact_path_tb.sv`

## Question

Are the five weight-bearing FPGA storage families compared in the matched benchmark **functionally and interface-matched** when simulated on the **same generated RTL closure** that Yosys OOC scripts elaborate (`ooc_verilator_defines` + `ooc_verilator_sources`, including `-DWEIGHT_STORAGE_YOSYS_OOC` and `WEIGHT_STORAGE_YOSYS_PRIM` where receipts do)?

## Finding categories (verdict structure)

### A — Layout / schedule semantics (documented difference)

**Historical series = linear-layout storage microbenchmark**, not S0 §4.1 OP execution on word payloads.

| Item | Value |
|---|---|
| T16 P8 words differing at same index | **2045 / 2048** |
| T16 P8 word 1 (linear vs S0 OP) | **0x2865** vs **0x8596** |
| Independent oracle | **WP01 PR [#143](https://github.com/saurabh4269/taalas-sim/pull/143)** reproduced; historical `digest_trits` anchors match |
| Exact-path TB oracle | `t16_trits.hex` (row-major trits), not emitter `weight_words_*.hex` |

This category is **separate** from arbitrary-base alignment, inter-family pipeline depth, and 11-bit OOC probe / INIT-P truncation (category B).

### B — Access interface (simulated exact-path)

| Check | Result |
|---|---|
| Exhaustive legal-base reads vs trit hex oracle | **Fail** all families |
| II=1 back-to-back tag scoreboard | **Fail** all families |
| Random `rsp_ready` stalls | **Fail** all families |
| First failing exhaustive base (trace) | INIT* **base=8**; BRAM/DIST **base=1** (typical) |
| Handshake depth (latency sample) | **6 cycles** all families |
| OOC probe address span | **≤2048** vs **16377+** legal bases (P=8) |
| INIT-P `base_addr[10:0]` truncation | Bases **≥2048** not uniquely addressed |
| Aligned RAM vs trit-linear wrappers | BRAM/LUTRAM `base/P` vs INIT/LOGIC two-word+shift |

## Verdict (T16, P∈{8,32,64})

**No** for a fair **matched** benchmark. Category A is a **documented semantic** gap (linear microbenchmark vs declared OP). Category B shows **access-path** failures on original OOC RTL (preserved; WP05 for corrected path). Deadline: first failing trace or credible pass by **1 Jan 06:00 IST** (trace on record; pass **not** credible on original path).

Post-synthesis netlist sim: **not run** in v1 (pre-synth Verilator only; see JSON `postsynth_sim`).

## Receipts affected

Any **clean/sealed** receipt that claims a matched six-family OOC comparison under cohorts **`t16_clean_v1`**, **`t32_clean_v1`**, **`pr16_prospective_v1`**, and **`pilot7_clean_v1`** should be treated as comparing **physically routed implementations whose functional equivalence was not established** on the synthesis-path RTL. EDA resource/timing numbers may still be useful as implementation observations; the **fair matched benchmark** claim is not supported until RTL/probe/tests are repaired and this regression is green.

## Reproduce

```bash
# Full T16 matrix (slow; ~15–30 min depending on host)
PYTHONPATH=. python3 eval/equivalence_exact_path_v1.py

# CI quick gate (P=8 only, smaller b2b depth)
EQUIV_EXACT_PATH_QUICK=1 EQUIV_EXACT_PATH_P=8 PYTHONPATH=. python3 -m pytest eval/test_equivalence_exact_path_v1.py -q
```

Requires **Verilator** and **Yosys** (`/usr/share/yosys/xilinx/cells_sim.v` for `LUT6_2` under `WEIGHT_STORAGE_YOSYS_PRIM`; CI installs `yosys` apt package).