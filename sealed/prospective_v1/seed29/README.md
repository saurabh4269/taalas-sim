# prospective_v1 phase 2 — implementation seed 29

OpenXC7 OOC grid for holdout **PR16** `b1_q` 128×128 (`attempt_tag` `pr16_prospective_v1`, partition `holdout_content`).

Driver: `fpga/p_storage/run_prospective_v1_seed29_sweep.sh` (P∈{4,8,16,32,64} × six families including **FREE**). **2026-12-30:** **24/30** receipts landed for P∈{4,8,16,32}; P=64 completed by a follow-on agent.

`prospective_preregistered_manifest.sha256` pins the frozen phase-1 manifest at git `3d6c1c3` (`paper/track_c/preregistered/prospective_v1/manifest.json`).

Per-seed receipt manifest: `manifest.json` / `manifest.sha256` from `write_sealed_manifest.py`.