# INIT-P shadow matrix (pre-acceptance)

**Label:** `pre-acceptance shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-init_p`  
**Base:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`

## Implementation closure (pinned)

| Component | Commit / pin |
|---|---|
| RTL + generator | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` (`cursor/fccm-matched-v2-wp02`) |
| Runner | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (`cursor/fccm-matched-v2-wp03`) |
| WP04 intervention manifest | branch `cursor/fccm-matched-v2-wp04` (artifact hashes in receipt) |
| Device | `xc7a200tsbg484-1` |
| OOC constraint | 10 ns (100 MHz) |
| openXC7 flake rev | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| CHIPDB | `xc7a200tsbg484.bin` (sha256 recorded per run in `status_summary.json`) |

Shadow receipts count toward the final matrix only if post-acceptance closure is byte-identical; otherwise cells are rerun at gate.

## Cells

| Block | Count | Coordinates |
|---|---:|---|
| WP06+07 core | 18 | T16, PR16 × P8, P32, P64 × seeds 7, 13, 29 |
| WP08 replication | 0 | (none for INIT-P family) |
| WP09 intervention | 1 | T16 P8 seed 7, rearranged synthetic (INIT-P) |

## Run log

_Updated as cells complete._