# S0 external Vivado host (W13 / Brief M)

Scripts only on the cloud VM and build box: **Vivado is not installed on the primary box** and must not be run there. All implementation outcomes from these scripts alone are **unverified** until an authorized external host completes synthesis, placement, routing, and report validation.

## Primary target

| Field | Value |
|---|---|
| Board | Digilent Nexys Video |
| Part | `xc7a200tsbg484-1` |
| Integrated top | `chip_top_nexys_video` |
| OOC P-storage | `p_storage_<style>_P<P>` |

The legacy OOC script incorrectly used `xc7a200tfbg676-1`; manifest generation now pins **SBG484** for OOC and integrated flows.

## Host qualification (record before bulk E12)

Before scheduling W21 bulk work, record on the external machine (labels: **measured** on the host, **projected** for capacity forecasts):

1. `vivado -version` (release, build, device support for `xc7a200t` and any E22 `xc7a100t` cohort).
2. License entitlement (edition, Artix-7 coverage, expiry).
3. `df -h` and `free -h` on the build filesystem; plan **70–100+ GB** install plus run directories under `runs/vivado/`.
4. `nproc` and safe concurrent jobs (`k_c` in S0 §6.12); default recipe assumes **one impl job at a time** per host.
5. Pilot runtimes (projected until measured): one small OOC impl, one large-depth case after seal, one integrated impl after Gate C.

Template checklist JSON lives in `fpga/vivado/fixtures/host_qualification_template.json`.

## Development-only commands (no held-out execution)

From repo root on the external host, after `python3 -m venv .venv && .venv/bin/pip install -r requirements.txt`:

```bash
# Projected E12/E22/E24 workload inventory (569 + 48 + 144 projected external attempts for E12+E22+E24 planning)
python3 fpga/vivado/generate_manifests.py inventory

# Exact integrated Nexys fileset (requires fpga/gen/weight_rom_lut.sv from fpga/gen_model.py --lut)
python3 fpga/gen_model.py --lut
python3 fpga/vivado/generate_manifests.py write-integrated runs/vivado/manifest_integrated_nexys.json

# OOC calibration example (emit generated sources first)
python3 fpga/p_storage/emit.py --p 32 --styles lut
python3 fpga/vivado/generate_manifests.py write-ooc --storage INIT-P --p 32 runs/vivado/manifest_ooc_lut_p32.json

# Implementation (measured_eda / vivado_postroute_sta only after successful impl + open_run)
vivado -mode batch -source fpga/vivado/run_manifest.tcl -tclargs runs/vivado/manifest_ooc_lut_p32.json
```

Held-out partitions in the E12 index are gated by `seal_allows_execution` in `fpga/vivado/s0_manifest.py`; do not export or run withheld manifests before the open-flow and tool-transfer seals in S0 §8.9.

## Cloud VM install (E12 pilot)

1. Download the Linux **unified web installer** `.bin` from AMD (login required; temporary signed URL). Do **not** commit the `.bin`, extracted trees, or licence files.
2. `AMD_INSTALLER_BIN=/path/to/FPGAs_AdaptiveSoCs_Unified_*_Lin64.bin bash fpga/vivado/install_vivado_standard.sh`
3. Auth: interactive `./xsetup -b AuthTokenGen` once, or set `AMD_EMAIL` / `AMD_PASSWORD` for the install script (token valid ~7 days).
4. `source /opt/Xilinx/Vivado/*/settings64.sh`
5. `bash fpga/vivado/run_e12_ooc_crosscheck.sh` then inspect `results/vivado_e12_crosscheck_summary.json`.
6. Optional EXT2 vendor baseline: after BRAM OOC `impl_1` produces `.bit` + `.mmi`, set `UPDATEMEM_*` env vars and run `bash fpga/vivado/run_updatemem_baseline.sh` (5 outer-timed reps → `results/matched_v2/reuse/vivado_updatemem_timed.json`). Documented in [matched_v2/vendor_updatemem_baseline.md](matched_v2/vendor_updatemem_baseline.md).

Trimmed device list: `fpga/vivado/install_config_artix7_ooc.txt` (Artix-7 + Zynq-7000 only). Expect on the order of tens of GB download and ~70+ GB install footprint even when trimmed.

## Report and success contract

- Synth and impl **run progress** must reach 100% with non-failed status (`fpga/vivado/lib/vivado_common.tcl`).
- **`open_run impl_1`** must complete before timing/util/DRC reports are collected.
- Model bitstreams stay disabled unless `bitstream_allowed` is true in the manifest (D1/D2 gates).
- `fpga/vivado/validate_reports.py` distinguishes **missing/failed runs** from **reports present**; timing closure is read from `timing_summary.rpt` and labeled separately.

## Evidence labels

| Label | When |
|---|---|
| projected | Inventory counts, schedules, unexecuted manifests |
| unverified | Scripts present, no completed vendor run |
| measured_eda | Completed vendor implementation with `measurement_kind=vivado_postroute_sta` |

See also [fpga-flow.md](fpga-flow.md) and S0 §6.12 (E12).