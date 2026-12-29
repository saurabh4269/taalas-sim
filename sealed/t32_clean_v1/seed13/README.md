# T32 `t32_clean_v1` sealed holdout — implementation seed **13**

Blind depth/size holdout receipts for S0 image **T32** (`b1_gate`, 128×256). Rows match the parent cohort policy in `../README.md` but are isolated under `seed13/` with their own `manifest.json` / `manifest.sha256`.

- **Do not** run Track C / tournament scoring on this cohort until predictions are frozen and released.
- `logical_trits_sha256`: `a9775f6ba8390dd8eb3251345cebb8b626084ca629af54b6e907a926969172fa`
- Driver: `RECEIPT_DIR=sealed/t32_clean_v1/seed13 SEEDS=13 bash fpga/p_storage/run_t32_clean_v1_sweep.sh` (`PARALLEL_JOBS` from `fpga/p_storage/t32_parallel_jobs.sh` when unset).
- After landing on `main`, regenerate the combined cohort manifest: `fpga/p_storage/write_sealed_manifest.py --combine --dir sealed/t32_clean_v1`.