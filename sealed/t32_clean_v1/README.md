# T32 `t32_clean_v1` sealed holdout (size)

Blind depth/size holdout receipts for S0 image **T32** (`b1_gate`, 128×256 logical trits). Files here are **measured_eda** openXC7 OOC JSON only.

- **Do not** run Track C / tournament scoring on this cohort until predictions are frozen and released.
- **Seed 7** receipts live in this directory (cohort root). **Seeds 13 and 29** use `seed13/` and `seed29/` on other VMs/branches.
- `manifest.json` and `manifest.sha256` enumerate seed-7 receipt digests. After merging seed subdirs, run `fpga/p_storage/write_sealed_manifest.py --combine`.
- **`logic_inferred`** at N=32 768: Yosys often infers **RAMB36** instead of LUT ROM → `datapath_pruned` receipts are **documented infeasible/excluded** arms (not synthesis hacks). See L-111 / ADR-090.
- Logical identity: `logical_trits_sha256` inside each receipt; controller ROM bind is `964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b` (`weights.hex`).