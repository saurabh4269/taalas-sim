# Netlist topology vs coefficient content (Codex §c item 4)

**Last updated:** 2026-12-31

## Question

When **T16** and **PR16** share geometry but differ in **65.7%** of logical coefficients (`derived` from checkpoint slices), why do **measured EDA** receipts show **identical** packed `SLICE_LUTX` / `SLICE_FFX` / BRAM tallies for BRAM, LUTRAM, and INIT families at fixed implementation seed, while **LOGIC** does not? When **PR16** alone is held fixed, why do **packed counts** stay equal across placement seeds while **occupied LUT positions** and **nextpnr-timed** fmax move?

This note summarizes `tools/netlist_topology_compare.py` and `results/netlist_topology_v1.json`. Functional equivalence of the streaming MAC contract is **not** claimed here (separate verification).

## Evidence labels

| Label | Meaning |
|---|---|
| `derived` | Computed from committed checkpoint / logical trit slices |
| `post_synthesis` | Yosys `write_json` netlist after `synth_xilinx` (+ family-specific ABC) |
| `measured_eda` | Committed experiment receipts (synthesis + nextpnr census fields) |
| `nextpnr_timed` | Routed fmax and critical-path breakdown from nextpnr logs |
| `post_place` | BEL / LUT half occupancy from nextpnr `--write` JSON |

## Equal-geometry transfer (T16 vs PR16)

At **P=16**, **implementation seed 7**, post-synthesis comparison pairs `runs/fpga/netlist_topology_v1/T16_*` vs `PR16_*` netlists (regenerate via `bash tools/run_netlist_topology_synth.sh` on a VM with openXC7 pin `68a64b21…`).

- **Non-LOGIC families:** WL-refined **topology hash** matches; **content digest** (INIT / RAM literals only) differs. Cell-type inventories match when synthesis uses the matched `map_luts` + `abc -lut 6` closure (`write_synth_ys.py`).
- **LOGIC:** `synth_xilinx -flatten -abc9` allows coefficient-dependent constant propagation; topology hash and LUT mix diverge (`logic_divergence` block in JSON).

Receipt-level coordinate match for non-LOGIC is consistent with **post_place** topology identity; timing coordinates also match on sealed PR16 cohort (`geometry_invariance.json`).

## Seed variability (PR16 fixed design)

From committed receipts (`t16_clean_v1` / `pr16_prospective_v1`) at **P=16**, seeds **7 / 13 / 29**:

- **Packed LUTX / FFX / BRAM:** constant per family across seeds (`pr16_seed_variability.per_family` in JSON).
- **Occupied LUT positions & routed fmax:** vary; critical-path **routing share** and endpoints differ (placement attribution).
- **Post_place** Jaccard / symmetric-diff on LUT BEL halves in `pr16_seed_placement_topology` when `routed.json` exists (`SKIP_SYNTH=1 RUN_NEXTPNR=1 PLACEMENT_SEEDS="7 13 29" PARALLEL_JOBS=6 bash tools/run_netlist_topology_synth.sh`).

Figure: `paper/track_c/generated/fig_netlist_topology_seeds.tex` (bar chart of max seed deltas).

## Commands

```bash
# Receipt-only report (no EDA):
PYTHONPATH=. python3 tools/netlist_topology_compare.py

# Full netlist + placement replay (cloud VM, ~10 Yosys + 15 nextpnr at P=16):
bash tools/run_netlist_topology_synth.sh
```

## LOGIC family: no BRAM storage paramod (post-synthesis audit)

A **`$paramod…weight_storage_bram_aligned_p`** cell appears in **BRAM** netlists (`p_storage_bram_P16/u_unit/…/g_bram/u_rom/…`), not in **LOGIC** netlists.

LOGIC post-synthesis hierarchy (Yosys 0.72, `write_synth_ys.py` matched closure except `-flatten -abc9`):

- Top: `p_storage_logic_inferred_P{P}/u_unit` → `$paramod…weight_unit_p` (STYLE=5).
- Storage: `g_logic.u_rom` → `weight_logic_trit_read_p` → banked `weight_logic_inferred_p` readmemh ROM (see `emit.py` / `weight_unit_p.sv`).

`logic_family_hierarchy_audit` in `results/netlist_topology_v1.json` lists zero BRAM-family paramod instances. T16→PR16 LOGIC divergence is **LUT4/LUT5/LUT6 mix** after ABC, not an extra BRAM macro. Published `logic_inferred` receipts have **no** `RAMB36E1` in `yosys_synth_cells` (e.g. `results/p_storage_P16_logic_inferred_s7_t16_clean_v1.json`).

## Kill criterion (review)

If netlists cannot be regenerated, cite receipt coordinate matches only—do not assert structural isomorphism (`codex_meta_1231.md` Rank 4).