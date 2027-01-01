# LUTRAM shadow matrix (pre-acceptance)

**Label:** pre-acceptance shadow

Shadow runs ahead of the 2 Jan 18:00 IST gate. Receipts count toward the final matrix only if the accepted implementation closure is byte-identical; otherwise rerun at gate.

## Implementation closure

- RTL / generator: `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1`
- Runner: `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9`
- Constraints: `fpga/constraints/p_storage_ooc.xdc` sha256 `d748bede7c45788db951898b6912b28773695dcdf2b6f0f5a9c1989600ddd877`
- openXC7 rev: `68a64b2137d6229599ae149f43c8dfa43235cd26`
- CHIPDB sha256: `3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224`
- Device: xc7a200tsbg484-1, 10 ns OOC (100 MHz)

**Aggregated measured EDA wall (yosys + nextpnr, 29 cells):** 3396 s.

## Cell table

| Path | Cell | Status | fmax MHz | route legal | yosys s | nextpnr s | nextpnr RSS KiB |
|---|---|---:|---:|---:|---:|---:|---:|
| core/lutram/P32/s13/PR16 | PR16_OP_lutram_P32::seed13 | qualified | 142.23 | True | 11 | 106 | 2379520 |
| core/lutram/P32/s29/PR16 | PR16_OP_lutram_P32::seed29 | qualified | 150.72 | True | 10 | 96 | 2379504 |
| core/lutram/P32/s7/PR16 | PR16_OP_lutram_P32::seed7 | qualified | 140.67 | True | 10 | 108 | 2379232 |
| core/lutram/P64/s13/PR16 | PR16_OP_lutram_P64::seed13 | qualified | 134.28 | True | 14 | 280 | 2454412 |
| core/lutram/P64/s29/PR16 | PR16_OP_lutram_P64::seed29 | qualified | 140.37 | True | 14 | 231 | 2454432 |
| core/lutram/P64/s7/PR16 | PR16_OP_lutram_P64::seed7 | qualified | 143.49 | True | 14 | 234 | 2454472 |
| core/lutram/P8/s13/PR16 | PR16_OP_lutram_P8::seed13 | qualified | 144.95 | True | 8 | 54 | 2276184 |
| core/lutram/P8/s29/PR16 | PR16_OP_lutram_P8::seed29 | qualified | 142.69 | True | 6 | 52 | 2275884 |
| core/lutram/P8/s7/PR16 | PR16_OP_lutram_P8::seed7 | qualified | 140.21 | True | 7 | 54 | 2275752 |
| replication/P16/lutram/s1/T16 | T16_OP_lutram_P16::seed1 | qualified | 176.03 | True | 7 | 64 | 2286032 |
| replication/P16/lutram/s11/T16 | T16_OP_lutram_P16::seed11 | qualified | 148.59 | True | 6 | 64 | 2286236 |
| replication/P16/lutram/s13/T16 | T16_OP_lutram_P16::seed13 | qualified | 161.37 | True | 7 | 65 | 2286048 |
| replication/P16/lutram/s17/T16 | T16_OP_lutram_P16::seed17 | qualified | 155.64 | True | 7 | 67 | 2286348 |
| replication/P16/lutram/s2/T16 | T16_OP_lutram_P16::seed2 | qualified | 166.53 | True | 7 | 67 | 2286080 |
| replication/P16/lutram/s23/T16 | T16_OP_lutram_P16::seed23 | qualified | 154.94 | True | 7 | 67 | 2286088 |
| replication/P16/lutram/s29/T16 | T16_OP_lutram_P16::seed29 | qualified | 161.84 | True | 7 | 70 | 2286312 |
| replication/P16/lutram/s3/T16 | T16_OP_lutram_P16::seed3 | qualified | 154.99 | True | 7 | 75 | 2286276 |
| replication/P16/lutram/s5/T16 | T16_OP_lutram_P16::seed5 | qualified | 157.7 | True | 8 | 65 | 2286136 |
| replication/P16/lutram/s7/T16 | T16_OP_lutram_P16::seed7 | qualified | 130.87 | True | 8 | 72 | 2286424 |
| core/lutram/P32/s13/T16 | T16_OP_lutram_P32::seed13 | qualified | 142.23 | True | 9 | 98 | 2379648 |
| core/lutram/P32/s29/T16 | T16_OP_lutram_P32::seed29 | qualified | 150.72 | True | 10 | 95 | 2379536 |
| core/lutram/P32/s7/T16 | T16_OP_lutram_P32::seed7 | qualified | 140.67 | True | 10 | 104 | 2379328 |
| core/lutram/P64/s13/T16 | T16_OP_lutram_P64::seed13 | qualified | 134.28 | True | 15 | 265 | 2454396 |
| core/lutram/P64/s29/T16 | T16_OP_lutram_P64::seed29 | qualified | 140.37 | True | 16 | 239 | 2454408 |
| core/lutram/P64/s7/T16 | T16_OP_lutram_P64::seed7 | qualified | 143.49 | True | 14 | 232 | 2454472 |
| core/lutram/P8/s13/T16 | T16_OP_lutram_P8::seed13 | qualified | 144.95 | True | 6 | 57 | 2275896 |
| core/lutram/P8/s29/T16 | T16_OP_lutram_P8::seed29 | qualified | 142.69 | True | 6 | 52 | 2275848 |
| core/lutram/P8/s7/T16 | T16_OP_lutram_P8::seed7 | qualified | 140.21 | True | 6 | 50 | 2275668 |
| intervention_runs/lutram/T16_P8_s7_rearranged | T16_OP_lutram_P8::seed7::intervention_rearranged | qualified | 140.21 | True | 6 | 50 | 2275912 |

## Failures

None (29/29 qualified).


---

**Fix-candidate rerun (fix_candidate_shadow):** see [shadow_lutram_fix_candidate.md](shadow_lutram_fix_candidate.md) for WP02 `1266d14` receipts and deltas vs the `a270789` table above.
