# INIT-P shadow matrix (pre-acceptance)

**Label:** `pre-acceptance shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-init_p`  
**Base:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`

Shadow receipts count toward the final matrix only if post-acceptance implementation closure is **byte-identical** to the pinned record below; otherwise cells are rerun at gate G1.

## Implementation closure (pinned)

| Field | Value |
|---|---|
| RTL commit | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` (`cursor/fccm-matched-v2-wp02`) |
| Generator (RTL pin) | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` |
| Generator (executed on runner) | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (absolute `weight_words` hex path) |
| Runner | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (`cursor/fccm-matched-v2-wp03`) |
| WP04 intervention manifest | `origin/cursor/fccm-matched-v2-wp04` |
| Device | `xc7a200tsbg484-1` |
| OOC constraint | 10 ns (100 MHz) |
| openXC7 flake rev | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| CHIPDB file | `xc7a200tsbg484.bin` |
| CHIPDB SHA-256 | `3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224` |

## WP06+WP07 core matrix (INIT-P)

- **Design:** T16, PR16 × P8, P32, P64 × seeds 7, 13, 29 → **18 cells**
- **Driver wall time (2-wide parallel):** **1747 s** (`shadow_matrix_summary.json`)
- **Outcome:** **18/18 qualified**, `route_legal=true`, `measured_eda` + `nextpnr_timed` fmax on all cells
- **Artifacts:** `results/matched_v2/core/init_p/P<P>/s<seed>/<image>/` (terminal receipt, taalas-experiment-v2 JSON, logs)

## WP08 replication

None for INIT-P family.

## WP09 intervention

- **Cell:** T16 P8 seed 7, rearranged synthetic (WP04 histogram-preserving lane sort)
- **Recipe:** unchanged matched_v2 INIT-P synthesis path; coefficients from WP04 `t16_p8_op_rearranged_synthetic.codes`
- **Path:** `results/matched_v2/intervention_runs/init_p/t16_p8_s7_rearranged_synthetic/`
- **Outcome:** qualified (`terminal_receipt.json`)

## Run log

| UTC window | Event |
|---|---|
| 2026-12-31 | openXC7 `68a64b2` installed on cloud VM; SBG484 `CHIPDB` pinned |
| 2026-12-31 | Core 18-cell matrix completed |
| 2026-12-31 | WP09 intervention cell completed |