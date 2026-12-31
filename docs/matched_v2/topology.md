# Topology and structural mechanism (agent D)

**Population:** historical PILOT7 / PR16 prospective OOC series (pre–`matched_v2` alignment).  
**Corrected series:** same machinery under `eval/matched_v2/topology/` once WP06+ receipts exist.

## Research question (mechanism)

When T16 and PR16 share geometry but **65.75%** of logical coefficients differ (`derived`, N=16 384), why do **non-LOGIC** families show **identical** packed LUTX/FFX/BRAM tallies while **LOGIC** does not? When PR16 alone is held fixed, why do packed counts stay equal across placement seeds while **occupied LUT positions** and **nextpnr-timed** fmax move?

## Three evidence levels (WP12)

| Level | Historical source | What it shows |
|------|-------------------|---------------|
| Structural inventory | Yosys `write_json` cell/paramod counts | BRAM vs dist vs INIT vs logic reader markers |
| Connectivity | WL-refined hash **excluding** INIT/RAM payload fields; separate **content digest** | Non-LOGIC: topology-identical, content differs → **payload-only** |
| Physical | `routed.json` BEL sets, seeds 7/13/29 | Placement seed changes LUT half occupancy (Jaccard &lt; 1) while netlist unchanged |

## Coefficient-aware classification

`eval/matched_v2/topology/structural.py` classifies each T16→PR16 pair:

- **`payload_only`:** topology identical, INIT/RAM digests differ → structural resource characterization may transfer; timing/occupancy still seed-sensitive.
- **`logic_restructure`:** LOGIC topology differs under `flatten+abc9` → do **not** reuse LOGIC characterization across coefficient images.
- **`topology_change`:** graph mismatch → fresh synthesis characterization required.

Negative-control mutations on real netlists verify that **selector/wiring** edits flip the topology hash while **INIT-only** edits flip the content digest.

## `weight_storage_bram_aligned_p` in LOGIC?

**No.** The `+1` `weight_storage_bram_aligned_p` instance appears in **BRAM-family** inventory rows in `equal_geometry_netlist_pairs` (both T16 and PR16 list it once). LOGIC hierarchy audit (`logic_family_hierarchy_audit`) finds **zero** BRAM-family paramods; storage path is `g_logic` → `weight_logic_trit_read_p` / `weight_logic_inferred_p`. Published `logic_inferred` receipts report **no** `RAMB36E1` in yosys synth cells.

## Artifacts

| Path | Role |
|------|------|
| `results/matched_v2/topology/historical_p16_s7_v1.json` | Integrated historical mechanism report |
| `results/netlist_topology_v1.json` | Legacy rollup (same core compare) |
| `runs/fpga/netlist_topology_v1/` | Local netlists + optional `routed.json` (gitignored) |

## Regenerate

```bash
# Synthesis (once): bash tools/run_netlist_topology_synth.sh RUN_NEXTPNR=0
# Post-place replay (openXC7, SBG484 chipdb, unset FASM in script):
SKIP_SYNTH=1 RUN_NEXTPNR=1 PLACEMENT_SEEDS="7 13 29" PARALLEL_JOBS=4 bash tools/run_netlist_topology_synth.sh
python3 -m eval.matched_v2.topology.structural
```

## Corrected `matched_v2`

When `results/matched_v2/core/…` netlists or runner archives are available, point `emit_historical_report(netlist_dir=…, out=…/corrected_….json)` at the corrected closure. Histogram-preserving intervention (WP09) uses the same compare; do not mask LOGIC LUT INIT fields into “topology” for reuse claims.

**Deadline (historical):** 2 Jan 2026 12:00 IST — findings in committed JSON above.  
**Corrected mechanism:** 3 Jan 2026 22:00 IST (orchestration).