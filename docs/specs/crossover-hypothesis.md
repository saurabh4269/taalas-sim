# Crossover hypothesis (LUT-resident vs BRAM)

**Status:** analytical model in `eval/storage_model.py`; measured points pending box queue step **(j)**. Aligns with Fig.~A in [main.tex](../../paper/main.tex) and ADR-041.

## Claim (falsifiable)

On **XC7A200T**, for a **fixed** ternary weight image and **matched registered read latency**, initialized **LUT6_2** storage plus a **P-wide** gather path eventually costs **more LUT sites** than **block RAM** plus a **P-wide** port mux tree, as read parallelism `P` increases. The crossover is driven by the **aggregate BRAM port bandwidth ceiling** (365 RAMB36 devices, typically one read port per block per cycle) rather than by raw bit density alone.

## Definitions

| Symbol | Meaning |
|---|---|
| `N` | Ternary weights stored (2048 per macro tile; 655,360 full model) |
| `P` | Trits read per cycle (1, 8, 16, 32, 64 in the sweep) |
| `s` | Storage style: `lut_init`, `distributed_rom`, `bram`, `constant_folded` |

**Throughput target (for fair comparison):** sustain `P` trits/cycle on the read port. The serial `chip_core` path remains `P=1`; the sweep RTL is `weight_storage_*_p.sv` (ADR-041).

## Model predictions (estimated, not measured)

From [storage-cost-model.md](../storage-cost-model.md):

1. **Storage density:** LUT-INIT holds 32 trits per `LUT6_2` INIT (64 bits, 2 bits/trit). BRAM holds `36×1024` bits per RAMB36. For large `N`, BRAM uses fewer equivalent sites for bits alone.
2. **Read path:** LUT-INIT wide reads touch `P` rows in parallel; mux depth scales as `O(log P)` LUT levels (estimated). BRAM wide reads need `⌈2P / W_port⌉` parallel RAMB36 or a wide inferred port; effective trits/cycle per macro is `min(P, B_macro)`.
3. **Device bandwidth:** discussed in the architect review with explicit port/mode assumptions; not emitted as a single JSON scalar in the storage model (ADR-045).
4. **LUT-site comparison:** For each `P`, compare projected `LUT_sites(P,s)` (INIT leaves + read mux + control; BRAM style excludes block tiles from that coordinate). JSON reports **dominance**, **ties**, **`first_sign_change_lut_minus_bram`** (first `P` where `lut_init − bram` changes sign vs the previous swept `P`), and **capacity_infeasible_p**. Dominance at P=1 alone is **not** reported as a crossover (ADR-045). Current macro projection: BRAM lower at every `P_SWEEP_BOX`; **no sign change** in that domain.

## What would refute the hypothesis

- Measured `results/p_storage_P{P}_lut.json` **below** BRAM total `SLICE_LUTX` for all `P ≥ 32` at macro depth (BRAM never wins).
- Measured BRAM receipts showing **higher** LUT cost than LUT-INIT at `P=1` (would imply the model's mux or storage terms are wrong).
- Aggregate read sustained above the modeled RAMB36 bandwidth without extra banking (would break the bandwidth ceiling term).

## Receipts

See [p-sweep-storage.md](p-sweep-storage.md). Until those files exist, figures show **estimated** model curves only; markers use the legend in `paper/figs/evidence_styles.py`.