# LUTRAM fix-candidate shadow (`fix_candidate_shadow`)

**Label:** fix_candidate_shadow

WP02 stall-fix candidate `codex/wp02-init-rom-replay` @ `1266d14bad106f6367b400dde8422bce7d3ae787` (parent `8095c4c`). Compared against pre-acceptance shadow receipts at RTL `a270789`.

If final WP02 acceptance has byte-identical `matched_weight_unit.sv` to this candidate, these receipts carry over subject to full closure identity.

`matched_weight_unit.sv` @ `1266d14` sha256: `9797ed8f7c40ef6874540e296a330114cc01c106f8fbc2ee9f05c54f10707547` (baseline `a270789` unit file differs).

## Implementation closure

- RTL / generator: `1266d14bad106f6367b400dde8422bce7d3ae787`
- Runner: `fda3e113eb86a0b6cc8ac6129f098693903f9b9a9`
- Constraints sha256: `d748bede7c45788db951898b6912b28773695dcdf2b6f0f5a9c1989600ddd877`
- openXC7: `68a64b2137d6229599ae149f43c8dfa43235cd26`
- CHIPDB sha256: `3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224`

**Wall time (yosys+nextpnr, 29 cells):** 3927 s.

## Per-cell deltas vs a270789

| Path | Status | fmax (was→now, Δ) | slice_lutx (was→now, Δ) |
|---|---:|---|---|
| results/matched_v2/core/lutram/P32/s13/PR16 | qualified | 142.23→142.23 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P32/s13/T16 | qualified | 142.23→142.23 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P32/s29/PR16 | qualified | 150.72→150.72 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P32/s29/T16 | qualified | 150.72→150.72 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P32/s7/PR16 | qualified | 140.67→140.67 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P32/s7/T16 | qualified | 140.67→140.67 (+0.00) | 4535→4535 (+0) |
| results/matched_v2/core/lutram/P64/s13/PR16 | qualified | 134.28→134.28 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P64/s13/T16 | qualified | 134.28→134.28 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P64/s29/PR16 | qualified | 140.37→140.37 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P64/s29/T16 | qualified | 140.37→140.37 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P64/s7/PR16 | qualified | 143.49→143.49 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P64/s7/T16 | qualified | 143.49→143.49 (+0.00) | 8270→8270 (+0) |
| results/matched_v2/core/lutram/P8/s13/PR16 | qualified | 144.95→144.95 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/core/lutram/P8/s13/T16 | qualified | 144.95→144.95 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/core/lutram/P8/s29/PR16 | qualified | 142.69→142.69 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/core/lutram/P8/s29/T16 | qualified | 142.69→142.69 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/core/lutram/P8/s7/PR16 | qualified | 140.21→140.21 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/core/lutram/P8/s7/T16 | qualified | 140.21→140.21 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/intervention_runs/lutram/T16_P8_s7_rearranged | qualified | 140.21→140.21 (+0.00) | 1683→1683 (+0) |
| results/matched_v2/replication/P16/lutram/s1/T16 | qualified | 176.03→176.03 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s11/T16 | qualified | 148.59→148.59 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s13/T16 | qualified | 161.37→161.37 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s17/T16 | qualified | 155.64→155.64 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s2/T16 | qualified | 166.53→166.53 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s23/T16 | qualified | 154.94→154.94 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s29/T16 | qualified | 161.84→161.84 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s3/T16 | qualified | 154.99→154.99 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s5/T16 | qualified | 157.7→157.7 (+0.00) | 2609→2609 (+0) |
| results/matched_v2/replication/P16/lutram/s7/T16 | qualified | 130.87→130.87 (+0.00) | 2609→2609 (+0) |

## Failures

None.
