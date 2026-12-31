# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Base:** `e0d3450`  
**Last updated:** 2026-12-31 (cloud VM, measured)  
**Evidence freeze target:** first feasibility verdict **2026-01-02 12:00 IST**

## Research question (Extension 2)

When coefficients change but geometry, access schedule, and implementation seed are fixed, can we **reuse a placed-and-routed parent** by patching only INIT/content fields (BRAM INIT/INITP, LUTRAM INIT, LUT INIT-P/INIT-S), instead of running full synthesis and place-and-route again?

## Scope in this branch

| Path | Role |
|------|------|
| `fpga/matched_v2/reuse/` | Patch logic, eligibility, WP03 runner bridge, drivers, unit tests |
| `results/matched_v2/reuse/` | `feasibility_report.json`, EDA artifacts, patched JSON |
| `docs/matched_v2/ext2_reuse.md` | This note |

### Coefficient cohort (measured)

- **matched_v2 WP02** closure via WP03 runner (`fda3e11`, `fpga/matched_v2/runner/run_matched_cell.sh`).
- Images **T16** (parent route) and **PR16** (donor content), **P8**, seed **7**, device **xc7a200tsbg484-1** (Nexys Video OOC).
- Cloud toolchain: `fpga/cloud_nexys_toolchain_install.sh` → `env/openxc7.sh`; Yosys from `/home/ubuntu/taalas-ws/yosys-nix/bin`.
- **CHIPDB** override: `xc7a200tsbg484.bin` (not default FBG676 in `openxc7.sh`).

## Method

1. **Full route (baseline):** WP03 `run-single` for T16 and PR16 per family (~Yosys 4–5 s, nextpnr 31–39 s per cell on cloud VM).
2. **Structural eligibility:** synthesis `netlist.json` fingerprints match (INIT/INITP scrubbed); `u_unit` hookup excluded from cross-image compare (coefficient retiming only).
3. **Patch:** copy INIT/content from PR16 **`routed.json`** onto T16 **`routed.json`** (placed parent keeps sites; synth and routed cell keys differ).
4. **Functional check:** patched T16 routed INIT map equals PR16 routed on all shared cells.
5. **Timing/resources:** nextpnr receipt fields on T16 vs PR16 full routes (`nextpnr_timed`).

LOGIC remains `unsupported_topology` (no INIT-only reuse).

## Commands

```bash
export PATH=/home/ubuntu/taalas-ws/yosys-nix/bin:$PATH
cd /path/to/taalas-sim
python3 -m unittest fpga.matched_v2.reuse.test_ext2_reuse -v
python3 -m fpga.matched_v2.reuse.run_feasibility --run-eda    # full sweep
python3 -m fpga.matched_v2.reuse.run_feasibility --report-only  # from eda_runs_wp03/
```

WP03 worktree defaults to `/tmp/wp03-fda3e11` at commit `fda3e11`.

## Feasibility verdict (2026-12-31 measured, cloud VM)

Source of truth: `results/matched_v2/reuse/feasibility_report.json` (`schema: matched_v2_ext2_feasibility_v2`).

| Family | Structural match (synth) | INIT patch → PR16 routed | Wall time saved vs PR16 full route | Label |
|--------|--------------------------|---------------------------|-------------------------------------|-------|
| BRAM | yes | functional OK | ~36.8 s (full ~38 s, patch ≪1 s) | `measured_eda` |
| LUTRAM | yes | functional OK | ~45.5 s | `measured_eda` |
| INIT-P | yes | functional OK | ~46.4 s | `measured_eda` |
| INIT-S | yes | functional OK | ~39.7 s | `measured_eda` |
| LOGIC | no (expected) | not attempted | — | `derived` |

**Answer for 2 Jan:** For WP02 matched storage families at fixed seed, **INIT/content patching on the placed T16 parent reproduces PR16 coefficient content** without re-running Yosys/nextpnr, with **~40–46 s saved per cell** vs a full PR16 implementation on this VM. **LOGIC** is correctly rejected. We do **not** claim bitstream merge or guaranteed Fmax after patch; routed Fmax compares are recorded per family in the report.

## Prior art

See `results/matched_v2/reuse/prior_art_verified.json`.

## Handoff

Orchestrator integrates repo-wide `docs/status.md`, `docs/history.md`, etc. on PR review (this worker is path-limited).