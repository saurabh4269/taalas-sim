# WP11 — Second Artix-7 device (openXC7 replication)

**Branch:** `cursor/fccm-matched-v2-wp11-device`  
**Base:** `e0d3450`  
**Runs in parallel with** the Vivado WP11 branch; does not replace it.

## Objective

Replicate the matched P8 matrix on **XC7A100T-CSG324-1** (Nexys A7 class) using the same openXC7 revision as the primary cohort (`68a64b2137d6229599ae149f43c8dfa43235cd26`), so device-geometry effects can be read separately from the 200T SBG484 runs.

## Step 1 — Qualification (deadline 1 Jan 2026 12:00 IST)

1. Install toolchain: `bash fpga/cloud_nexys_toolchain_install.sh` (or HF cache tarball when `HF_TOKEN` is set).
2. Run: `bash fpga/matched_v2/device_replication/qualify_part.sh`
3. Acceptance: `bash fpga/matched_v2/device_replication/test_qualification.sh`

Preregistration: [part_preregistration.md](../../fpga/matched_v2/device_replication/part_preregistration.md).

**Kill:** no chipdb build campaign; stop after 2 h unresolved qualification.

## Step 2 — P8 matrix (deadline 3 Jan 2026 20:00 IST)

After orchestrator relays **accepted** WP02 RTL (`cursor/fccm-matched-v2-wp02`), swap emitter/RTL inputs per WP03 runner integration. Until then:

```bash
PRE_ACCEPTANCE=1 bash fpga/matched_v2/device_replication/run_p8_matrix.sh
```

Labels: `measured_eda` (synthesis/routed resources), `nextpnr_timed` (nextpnr delay estimates).

## Artifacts

| Path | Content |
|---|---|
| `results/matched_v2/device_replication/qualification/` | Step 1 receipts |
| `results/matched_v2/device_replication/runs/` | Step 2 matrix receipts |

## Handoff

- One PR into `main`; agent does not merge.
- Orchestrator integrates shared `docs/status.md` / `history.md` at review.

## Step 1 result (2026-12-31 UTC)

| Check | Outcome |
|---|---|
| Toolchain | openXC7 nix flake `68a64b2137d6229599ae149f43c8dfa43235cd26` via `fpga/cloud_nexys_toolchain_install.sh` (`.venv` completed after `python3.12-venv`) |
| Chipdb | `xc7a100tcsg324.bin` + `package_pins.csv` under prjxray `artix7/xc7a100tcsg324-1/` |
| Trivial counter | **nextpnr_timed** routed Fmax ≈ 563 MHz @ 100 MHz target (`runs/fpga/wp11_qual/trivial/`) |
| Historical T16 P8 BRAM s7 | **measured_eda** route completed on 100T CSG324 (`qualification/historical_probe/p_storage_P8_bram_s7_wp11_device_qual.json`) |

Receipt: `results/matched_v2/device_replication/qualification/qualification.json`.  
`bash fpga/matched_v2/device_replication/test_qualification.sh` passes.

_Last updated: 2026-12-31 (Step 1 qualification complete on cloud VM)._