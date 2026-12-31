# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Base:** `e0d3450`  
**Last updated:** 2026-12-31 (IST)  
**Evidence freeze target:** first feasibility verdict **2026-01-02 12:00 IST**

## Research question (Extension 2)

When coefficients change but geometry, access schedule, and implementation seed are fixed, can we **reuse a placed-and-routed parent** by patching only INIT/content fields (BRAM INIT, LUTRAM INIT, LUT INIT-P/INIT-S), instead of running full synthesis and place-and-route again?

We compare:

| Outcome | Label when reported |
|--------|---------------------|
| Functional correctness after patch vs donor oracle | `measured_eda` (netlist/FASM gate) or `simulated` (Verilator, when wired) |
| Wall time: patch vs full reimplementation | `measured_eda` |
| Resource and nextpnr timing preservation | `measured_eda` / `nextpnr_timed` |
| Unsupported families (e.g. LOGIC topology change) | `derived` |
| Eligibility-check CPU overhead | `derived` |

Never claim board measurements from this package.

## Scope in this branch

| Path | Role |
|------|------|
| `fpga/matched_v2/reuse/` | Patch logic, eligibility, historical cell manifest, drivers, unit tests |
| `results/matched_v2/reuse/` | `feasibility_report.json`, `prior_art_verified.json`, patched JSON artifacts |
| `docs/matched_v2/ext2_reuse.md` | This note |

### Coefficient cohort (phase 1)

- **Historical linear layout** (`coeff_stream_linear` / row-major), **not** corrected S0 OP schedule (WP02).
- Images **T16** (parent route) and **PR16** (donor content).
- **P8**, implementation seed **7**, attempts `t16_clean_v1` / `pr16_prospective_v1`.
- Families: `bram`, `lutram`, `init_p`, `init_s`, plus **LOGIC** as expected **unsupported** control.
- Toolchain pin: **openXC7** flake rev `68a64b2137d6229599ae149f43c8dfa43235cd26`.

WP02 corrected RTL: repeat the same protocol when the orchestrator relays WP02 acceptance (swap emit closure only; patch machinery unchanged).

### Oracle

- Preferred: **WP01** branch `cursor/fccm-matched-v2-wp01` (`eval.matched_v2.oracle`).
- Fallback on this base: `fpga.p_storage.memory` historical linear digests via `oracle_bridge.py`.

## Method

1. **Full reimplementation (baseline):** run `fpga/box_queue/run_storage_width.sh` for T16 and PR16 in isolated attempt dirs (`IMPLEMENTATION_ATTEMPT=*_ext2`).
2. **Structural eligibility:** hash logical netlist structure **excluding** INIT/content parameters (`structural.py`). Mismatch ⇒ fall back to full reimplementation (same rule as SMatch-style incremental flows).
3. **Patch:** copy INIT/content parameters from PR16 `netlist.json` onto T16 `routed.json` (`content_patch.py`). Optional FASM string patch (`fasm_patch.py`) when `chip.fasm` exists.
4. **Functional check:** for LUT-leaf families, `verify_ooc_init` / `init_decode` against PR16 `t16_trits.hex` / `pr16_trits.hex` slice (macro trits).
5. **Timing/resources:** read receipts and/or `physical_census` on patched vs full PR16 route (`nextpnr_timed`).

LOGIC: eligibility marks `unsupported_topology` — patch path must reject without manual structural matching.

## Commands

Unit tests (no EDA):

```bash
python3 -m unittest fpga.matched_v2.reuse.test_ext2_reuse -v
```

Write manifest + pending-EDA report:

```bash
python3 -m fpga.matched_v2.reuse.run_feasibility --report-only
```

Full study on the **box** (openXC7 + Yosys installed, `env/openxc7.sh` present):

```bash
# One family at a time; requires ~2–4 GiB peak RSS per P8 cell (unverified on cloud VM).
python3 fpga/p_storage/emit.py --image t16 --p 8
python3 fpga/p_storage/emit.py --image pr16 --p 8
python3 -m fpga.matched_v2.reuse.run_feasibility --run-eda --families init_p
```

Private worktree recommended (see WP03 runner); this package uses attempt suffix `_ext2` and `RECEIPT_FORCE_OVERWRITE=1` only under `results/matched_v2/reuse/private_receipts/`.

## Prior art (verified references)

See `results/matched_v2/reuse/prior_art_verified.json`. Headline comparators:

- **SMatch** (DAC 2019, DOI [10.1145/3316781.3317912](https://doi.org/10.1145/3316781.3317912)) — structural matching for fast resynthesis; updates matched LUT functions in place.
- **AMD UpdateMEM / Data2MEM** ([UG1580](https://docs.amd.com/r/en-US/ug1580-updatemem/Introduction)) — vendor flow to update block RAM initialization in an implemented design.
- **RapidWright** (FCCM 2018, DOI [10.1109/FCCM.2018.00030](https://doi.org/10.1109/FCCM.2018.00030)) and **HEART 2021** shell stitching (DOI [10.1145/3468044.3468047](https://doi.org/10.1145/3468044.3468047)) — reuse of placed/routed physical macros.
- **prjxray / FASM** — INIT feature naming for 7-series ([prjxray](https://github.com/f4pga/prjxray)).
- **Partial / incremental compile** — e.g. ExHiPR (DOI [10.1145/3617837](https://doi.org/10.1145/3617837)) for when reroute is still required.

**Novelty guard:** we do not claim incremental Vivado, bitstream hot-swap, or guaranteed timing transfer. We measure whether **storage-family-specific INIT patching** after **equal-geometry** coefficient change reproduces the donor function and how much **openXC7** wall time it saves vs full rerun.

## Feasibility verdict (2026-12-31 interim)

| Item | Status | Label |
|------|--------|-------|
| INIT patch implementation (JSON + FASM helper) | Complete, unit-tested | `simulated` / `derived` |
| Eligibility rules (LOGIC excluded) | Documented + enforced | `derived` |
| Historical cell manifest | `fpga/matched_v2/reuse/historical_cells.json` | `derived` |
| openXC7 measured patch vs full route on T16→PR16 P8 | **Pending** — no Yosys/nextpnr on cloud VM at interim commit | `unverified` |
| WP01 oracle cross-check | Ready when WP01 merged; fallback digests active | `derived` |

**Interim answer to the 2 Jan question:** The **machinery** for INIT patching without re-place/re-route is in place and rejects topology drift; **measured** functional correctness and wall-time savings require box/openXC7 runs on the historical cells (commands above). Expect INIT-content families to be **eligible** and LOGIC **ineligible**; whether T16/PR16 share logical structure at seed 7 is an **empirical** check recorded in `feasibility_report.json` → `structural_match_pre_patch`.

## Failures preserved

- Topology mismatch ⇒ `structural_mismatch` (see unit test `lut_topology_donor.json`).
- LOGIC ⇒ `expected_unsupported`.

## Handoff

Orchestrator integrates `docs/status.md`, `docs/history.md`, `docs/decisions.md`, and `docs/lessons-learned.md` on PR review (this worker is path-limited).