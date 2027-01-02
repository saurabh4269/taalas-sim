# Vendor UpdateMEM vs openXC7 FASM-path baseline

Generated: `2027-01-02T04:09:28Z`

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

## Measured openXC7 timings (committed receipts)

| family | P | openXC7 FASM path | label | receipt |
|--------|--:|-------------------|-------|---------|
| bram | 8 | 29.413 | measured_wall-clock | results/matched_v2/reuse/committed/verified_independent_update.json |
| bram | 64 | 18.71 | measured_wall-clock | results/matched_v2/reuse/committed/verified_independent_update.json |
| lutram | 8 | 0.572 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |
| lutram | 64 | 2.872 | measured_wall-clock | results/matched_v2/reuse/committed/incremental_benefit_measure.json |

## Not measured

- **updatemem** (5 reps, outer wall-clock): No Vivado install on PATH on this host (see docs/vivado-host.md).
- **Vivado incremental LUTRAM**: No Vivado install on PATH on this host (see docs/vivado-host.md).

Procedure when Vivado is available: `bash fpga/vivado/run_updatemem_baseline.sh`.
