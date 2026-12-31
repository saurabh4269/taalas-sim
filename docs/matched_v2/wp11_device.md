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

_Last updated: 2026-12-31 (qualification scripts landed; toolchain install in progress on cloud VM)._