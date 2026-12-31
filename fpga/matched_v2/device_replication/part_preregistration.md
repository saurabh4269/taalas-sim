# WP11 device branch — part preregistration

**Recorded before any routed outcomes on the second device (WP11 alternative branch).**

| Field | Value |
|---|---|
| Preferred part | `XC7A100T-CSG324-1` (Digilent Nexys A7-100T class) |
| openXC7 flake rev | `68a64b2137d6229599ae149f43c8dfa43235cd26` (`toolchain/pins.json`) |
| Primary flow reference | `xc7a200tsbg484-1` on Nexys Video (historical openXC7 cohort) |
| Fallback policy | If `xc7a100tcsg324*.bin` chipdb or `package_pins.csv` is missing, or trivial/P8 qualification route fails without a fixable constraint mismatch, choose another **prebuilt** Artix-7 chipdb from `ARTIX7_CHIPDB` (no chipdb construction). Document the substitute before any matrix receipts. |
| Kill | Two hours of unresolved qualification → stop branch (orchestrator plan). |

**Rationale (S0 E22):** same Artix-7 family, smaller die, board-mappable CSG324 pins for optional Nexys A7 wrapper; isolates device capacity/geometry from the 200T primary openXC7 runs.

**Not claimed:** Vivado equivalence, bitstream portability, or cross-vendor validation.