# Independent physical verified update (BRAM + INIT-P)

Codex rescore fix **#2**: prove BRAM coefficient FASM mapping without parent INIT content or greedy subsequence matching.

## Method

| Family | Map source | Honesty |
| --- | --- | --- |
| **bram** | One-hot probes on **zero** INIT literals → `linear_nine_bit_from_fasm` (prjxray Y0\|Y1 zip) | **Simulated** perm tests on synthetic FASM; **measured_eda** needs bound parent `routed.fasm` |
| **init_p** | `X_ORIG_PORT` pin permutation (existing); naive merge counts in receipt | Same parent-route requirement |

Driver: `fpga/matched_v2/reuse/run_independent_physical_verified_update.py`  
Receipt: `results/matched_v2/reuse/committed/independent_physical_verified_update.json`  
Table: `results/matched_v2/reuse/committed/independent_physical_verified_update_table.md`

Dual **RAMB36** P64: tile order from **physical** `(X,Y)` on `BRAM_*` tiles, not INIT similarity.

## Bootstrap

```bash
bash fpga/matched_v2/reuse/run_independent_physical_verified_update.sh
# or with P&R bootstrap when openXC7 is installed:
python3 -m fpga.matched_v2.reuse.run_independent_physical_verified_update --bootstrap-parent --ps 8,64 --seed 7
```