# Exact-path storage equivalence diagnosis (v1, simulated)

**Label:** simulated (Verilator only; no LibreLane/nextpnr rerun).

**Artifact:** [results/equivalence_exact_path_v1.json](../results/equivalence_exact_path_v1.json)  
**Driver:** `eval/equivalence_exact_path_v1.py`  
**Bench:** `fpga/sim/weight_unit_exact_path_tb.sv`

## Question

Are the five weight-bearing FPGA storage families compared in the matched benchmark **functionally and interface-matched** when simulated on the **same generated RTL closure** that Yosys OOC scripts elaborate (`ooc_verilator_defines` + `ooc_verilator_sources`, including `-DWEIGHT_STORAGE_YOSYS_OOC` and `WEIGHT_STORAGE_YOSYS_PRIM` where receipts do)?

## Layout vs declared schedule (derived)

Orchestration §1: coefficients are extracted row-major (`memory._projection_slice_codes`) and packed linearly (`emit.py` / `layout.coeff_stream_linear`), not in S0 §4.1 OP word order. **T16 P8 word 1:** linear `2865` vs OP `8596`; **2,045 / 2,048** words differ at the same index (P=8). See JSON `layout_discrepancy`. The TB oracle uses `t16_trits.hex` (trit-linear row-major), not the emitter’s `weight_words_*.hex`, so word-layout bugs require the independent OP packing check (WP01).

## Verdict (T16, P∈{8,32,64})

**No.** The published “matched streaming storage” comparison is **not** functionally matched on this exact-path regression (original implementation preserved; WP05 for corrected path).

| Check | Result |
|---|---|
| Exhaustive legal-base reads vs trit hex oracle | **Fail** all families (INIT/LOGIC/DIST/BRAM) |
| II=1 back-to-back tag scoreboard | **Fail** all families |
| Random `rsp_ready` stalls (distinct reads in flight) | **Fail** all families |
| First failing exhaustive base (trace) | **≥2048** for INIT families (truncation); lower for aligned paths |
| Request→response cycle latency (single sample) | **6 cycles** all families (handshake depth matched) |
| OOC probe address span (`emit.py` LFSR on `req_addr[9:0]`) | **≤2048** bases vs **16377+** legal bases at P=8 |
| INIT-P `base_addr[10:0]` truncation | Bases **≥2048** not uniquely addressed |

Structural confound (independent of sim pass/fail): **aligned word** BRAM/LUTRAM OOC readers (`base/P`) vs **trit-linear two-word+shift** INIT/LOGIC generated wrappers, plus extra pipeline registering on the INIT path.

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

Requires **Verilator** and **Yosys** `cells_sim.v` (for `LUT6_2` under `WEIGHT_STORAGE_YOSYS_PRIM`).