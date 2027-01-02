# Vendor UpdateMEM vs openXC7 FASM-path baseline

Generated: `2027-01-02T06:32:02Z`

## openXC7 timing source

- Receipt: `results/matched_v2/reuse/committed/incremental_benefit_measure.json` (`matched_v2_incremental_benefit_v3`)
- Statistic: **median_s**, `5` reps
- Recorded: `2027-01-02T03:37:57Z` (ADR-155)
- Not used: Single-rep verified_independent_update.json incremental_update_timing (unequal-arm harness; not used in this table).

## Tooling on this host

- Vivado on PATH: **False**
- updatemem on PATH: **False**
- Label: `unverified`
- Note: No Vivado install on PATH on this host (see docs/vivado-host.md).

## Doc references (URL verified 2027-01-02)

- [ug1580](https://docs.amd.com/r/en-US/ug1580-updatemem): updatemem merges ELF/MEM data into an existing BIT using an MMI file; targets block RAM init.
- [ug898_ch7](https://docs.amd.com/api/khub/documents/LMrDynoMIY0C2Ppn86Jj_w/content): Documents UpdateMEM inputs: BIT, MMI, ELF/MEM; maps contiguous data across block RAMs only.
- [ug835_write_mem_info](https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/write_mem_info): MMI requires an open implemented design with placed BRAM locations.
- [ug658](https://docs.amd.com/v/u/en-US/data2mem): Legacy BRAM init refresh in a fixed .bit via a BMM address map (predecessor to UpdateMEM).
- [ug901_incr](https://docs.amd.com/r/2025.2-English/ug901-vivado-synthesis/Incremental-Synthesis): Partition-level re-synthesis for small RTL edits; not an updatemem substitute for LUT INIT.
- [ug901_ooc](https://docs.amd.com/r/2025.2-English/ug901-vivado-synthesis/Incremental-Synthesis): Incremental synthesis is not supported for out-of-context runs (matched OOC macros).

## Measured openXC7 timings (v3 fair Task C)

| family | P | median outer (s) | label | receipt |
|--------|--:|------------------:|-------|---------|
| lutram | 8 | 0.655 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| lutram | 64 | 3.089 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| bram | 8 | 5.782 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| bram | 64 | 4.238 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| init_s | 8 | 0.359 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| init_s | 64 | 1.537 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| init_p | 8 | 0.684 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| init_p | 64 | 2.529 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |

## Not measured

- **updatemem** (5 reps, outer wall-clock): No Vivado install on PATH on this host (see docs/vivado-host.md).
- **Vivado incremental LUTRAM**: No Vivado install on PATH on this host (see docs/vivado-host.md).

Procedure when Vivado is available: `bash fpga/vivado/run_updatemem_baseline.sh`.
