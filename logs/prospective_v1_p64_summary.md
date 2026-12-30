# prospective_v1 phase-2 P=64 sweep (PR16 b1_q)

- **Cohort:** `pr16_prospective_v1`, partition `holdout_content`, CLK 10 ns OOC
- **Corners:** P=64 × five families (`init_p`, `init_s`, `logic_inferred`, `dist`, `bram`) × seeds **7**, **13**, **29** → **15** receipts
- **Toolchain:** openXC7 Nix `68a64b2137d6229599ae149f43c8dfa43235cd26`, `xc7a200tsbg484`
- **Parallelism:** `PARALLEL_JOBS=4` (driver `fpga/p_storage/run_prospective_v1_p64_sweep.sh`)
- **Wall:** **4789** s (`logs/prospective_v1_p64_sweep_20251230T182538Z.log`)
- **Routed:** **15/15** (`route_completed=true`, `wire_overuse=0` on all measured rows)
- **Timing met (100 MHz OOC):** **15/15**
- **Paths:** `sealed/prospective_v1/seed{7,13,29}/p_storage_P64_*_s{seed}_pr16_prospective_v1.json`
- **ADR:** ADR-112 (shared prospective phase-2 receipt record)

PR #112 filename check: no `P64` under `sealed/prospective_v1/seed29/` on that branch (seed 29 stops at P≤32). PR #116 had only seed13 `P64` **free** before this run; this PR adds the five scoring families at P=64 for all three seeds.