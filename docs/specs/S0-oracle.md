# S0 independent numerical and transaction oracle

**Status:** Implemented in `eval/s0_oracle.py` and `eval/s0_scoreboard.py` (Brief C2 / W04+W15).  
**Evidence:** Checkpoint digests are **measured_software**. Reference arithmetic and scoreboard checks are **simulated**.

## Role

This oracle decodes checkpoint coefficients, builds logical/macro/OP/IP streams, computes expected weight transactions and projection results, and supplies the §11.5 golden workload corpus. It does not import `fpga/gen_model.py`, `fpga/p_storage/emit.py`, or generated ROM payloads. RTL builders and golden generators should import these modules rather than duplicating decode logic.

## Encoding (S0 §2.4)

| Trit | Code | Lane 0 |
|---|---|---|
| 0 | `00` | Least significant 2-bit pair in a packed word |
| +1 | `01` | |
| −1 | `10` | |
| illegal | `11` | Raises `IllegalCoefficientError` |

Regression: `[0,+1,−1,0]` → `0x24`.

## Checkpoint identity

`CheckpointBundle.load(path)` reads `model.safetensors` and `vocab.json` directly, validates ternarity, and emits:

- `logical_trits_sha256` — canonical logical stream (655 360 bytes, codes 0–2).
- `weights_hex_sha256` — legacy macro-order hex digit stream (LF after each digit).

Primary anchors match S0 §2.6 (`model/checkpoint/`).

## Layouts

- **Logical index:** `163840·layer + 2048·m_p + i·J + j`
- **Macro index:** `2048·m + a_m` with `m = 80·layer + m_p + ⌊i/64⌋·(J/32) + ⌊j/32⌋`
- **OP packed words:** `w = g·I + i`, lanes `W[i, gP+k]`
- **IP packed words:** `w = j·(I/P) + g`, lanes `W[gP+k, j]`

## Q16.16 reference

Two paths:

1. **Widened math** — `div_round_math` / `dequant_math` with float weight scale (analytic reference).
2. **Width-limited RTL** — `div_r64`, `shr16_rtl`, `dequant_rtl` per S0 §4.5.

**Discrepancy (documented, no contract change in this revision):** `fpga/fixed.py` dequantization matches the **RTL-limited** path when the weight scale is converted with `toq(scale)`. The widened `dequant_math` path can diverge when the float scale is not exactly representable in Q16.16. Future numerical-series work should pick one authoritative path in an ADR before board qualification.

Overflow audit helpers: `wrap64`, `wrap32`, `compare_fixed_py_discrepancy()` in `eval/s0_oracle.py`.

## Scoreboard and mutations

`eval/s0_scoreboard.py` tracks accepted requests, activation alignment, ordering, drain, reset, and fatal behavior. `eval/test_s0_mutations.py` asserts that common MAC defects (activation misalignment, swapped INIT planes, stale reset, missing drain, duplication, tag reordering) fail the scoreboard.

## Regression

```bash
python3 eval/test_s0_oracle.py
python3 eval/test_s0_mutations.py
```

Also wired in `make test`.

## Golden workload corpus

`golden_workload_corpus(itos)` implements S0 §11.5 (32 prompts × eight lengths). Full-model Q16 logit generation uses `fpga.fixed.FixedModel` when `ankhdjet` is installed (simulated); the corpus token IDs are always available from the oracle alone.