# INIT-P independent verified update — failure boundary (Task F)

**Claim scope:** whether a **non-circular** INIT-P coefficient update can patch **parent-only** `routed.fasm` at bound WP02 T16 @ git `0a5d430` (P8, seed **7**) and decode B2Q logical weights with **0/16384** trit error, without reading a donor target route.

**Drivers:** `fpga/matched_v2/reuse/init_p_prjxray_calib.py`, `run_init_p_boundary.py`  
**Receipt:** `results/matched_v2/reuse/committed/init_p_boundary_P8_s7.json`  
**Related:** [verified_independent_update.md](verified_independent_update.md), ADR-130, ADR-131, L-182, L-183

## Results table (`measured_eda`, cloud VM, openXC7 pin `68a64b2`, `xc7a200tsbg484` chipdb)

| Stage | Metric | Outcome |
|--------|--------|---------|
| Parent template | Coefficient leaf sites | **1024** (`$LUT6` + `$LUT5` halves) |
| **LHS map (literal equality)** | `build_lhs_to_cell_map(parent,parent)` | **fail** — Yosys `INIT` ≠ `routed.fasm` on **LUT5** halves (L-182) |
| **LHS map (BEL → prjxray)** | `tilegrid.json` site index + `NEXTPNR_BEL` | **pass** — **1024/1024** `ALUT.INIT[63:0]` keys |
| **Yosys ↔ FASM calibration** | Merged `LUT6_2` 64-bit pairs at physical site | **fail** — **6/486** identity; **no** global 64-bit permutation |
| **FASM patch (naïve)** | Copy Yosys literals into FASM with BEL map | **486** nonzero INIT writes; non-INIT symdiff **0** |
| **Decode (simulated)** | Post-route JSON readback vs B2Q oracle | **1375** trit mismatches + **27** illegal (code 3) slots |
| **Prior routed-json oracle** | Literal-map attempt (ADR-130 receipt) | **0** FASM writes; **1410** trit mismatches |

**Verdict:** **Non-circular verified INIT-P FASM update is not demonstrated** on this anchor. BEL placement fixes the **site addressing** layer; the **INIT bit encoding** layer remains blocked.

## Mechanism (why two layers diverge)

### 1. Fixed coefficient geometry vs global recluster

INIT-P storage keeps **512** named `weight_init_p_read_p` **`LUT6_2`** leaves at fixed RTL sites (8 lanes × 64 groups). Cross-stream weight change (T16 → B2Q) does **not** rename those leaves.

Post-synthesis, Yosys/ABC still re-optimizes on the order of **~314** other **`LUT6`** cells (`matched_weight_unit_p` paramod glue, decode/interconnect). That changes the global netlist and placement binding (BEL Jaccard **~0.17** vs PR16 **1.0** on the same seed) even when non-INIT FASM is unchanged after opaque/B2Q experiments (ADR-128, ADR-129).

**Implication for reuse:** coefficient **names** are stable; **fabric LUT truth-table bitstrings** in `routed.json` are not guaranteed to be prjxray-canonical FASM literals after place-and-route.

### 2. Two INIT representations on the same BEL

For each physical `ALUT.INIT[63:0]`:

- **Yosys / nextpnr `routed.json`:** separate `$LUT6` and `$LUT5` cells each carry a **32-bit** `INIT` parameter (tool emission order).
- **prjxray `routed.fasm`:** one **64-bit** INIT feature for the packed LUT6_2 site.

Decode merges `(LUT6 << 32) | LUT5` in Yosys order (`patched_hardware.py`). On the parent template, that merged value matches FASM on only **6/512** coefficient sites; the rest differ in ways that are **not** explained by a single global bit permutation (XOR differential inference leaves **>99%** pairs inconsistent).

Full **prjxray segbits / LUT equation** remapping was **not** available in the cloud openXC7 bundle (tilegrid only; no `devices.yaml` mapping DB). A database-backed truth-table→INIT-bit map may still exist per bel type, but was **not** validated here.

### 3. What independent paths prove anyway

| Path | Uses donor route? | INIT-P P8 B2Q readback |
|------|-------------------|-------------------------|
| Cell-name INIT graft on parent `routed.json` | yes (donor INIT fields) | **0/16384** trits (**simulated**) |
| Opaque synth + identical placement family | no (FASM patch) | **0/16384** with opaque parent (ADR-129) |
| Verified independent (this task) | **no** | **blocked** at FASM encode |

Functional **simulated** Verilator smoke on independent B2Q emit still passes; that does not establish bitstream/FASM correctness.

## Step labels

| Artifact | Label |
|----------|--------|
| Bound WP02 parent route | measured_eda |
| Template / calibration / patch | measured_eda |
| Trit readback from patched JSON | simulated |
| Verilator (independent gen) | simulated |

## Code map

- BEL → FASM LHS: `bel_to_fasm_init_lhs`, `extract_init_p_template_bel`
- Calibration attempt: `collect_yosys_fasm_pairs`, `discover_global_perm`, `calibrate_from_parent`
- Boundary experiment: `run_init_p_boundary.py`