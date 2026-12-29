# T32 `t32_clean_v1` sealed holdout (size)

Blind depth/size holdout receipts for S0 image **T32** (`b1_gate`, 128×256 logical trits). Files here are **measured_eda** openXC7 OOC JSON only.

- **Do not** run Track C / tournament scoring on this cohort until predictions are frozen and released.
- `manifest.json` and `manifest.sha256` enumerate receipt file digests at the cohort root (seed **7** pilot corners). Per-seed full grids may live in subdirectories (e.g. `seed29/`) with their own `manifest.sha256`.
- Logical identity: `logical_trits_sha256` inside each receipt; controller ROM bind is `964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b` (`weights.hex`).