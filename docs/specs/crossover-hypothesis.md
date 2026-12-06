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
3. **Device bandwidth ceiling:** `365 × W_trits` trits/cycle upper bound when every RAMB36 is configured for read width `W_trits` trits per cycle (optimistic; labeled **projected** in plots).
4. **Crossover curve:** For each `P`, compare total estimated `LUT_sites(P,s)` including storage and read mux. The **LUT vs BRAM** crossover is the smallest `P` where `LUT_sites(lut_init) > LUT_sites(bram)` at the same `N` and latency class.

## What would refute the hypothesis

- Measured `results/p_storage_P{P}_lut.json` **below** BRAM total `SLICE_LUTX` for all `P ≥ 32` at macro depth (BRAM never wins).
- Measured BRAM receipts showing **higher** LUT cost than LUT-INIT at `P=1` (would imply the model's mux or storage terms are wrong).
- Aggregate read sustained above the modeled RAMB36 bandwidth without extra banking (would break the bandwidth ceiling term).

## Receipts

See [p-sweep-storage.md](p-sweep-storage.md). Until those files exist, figures show **estimated** model curves only; markers use the legend in `paper/figs/evidence_styles.py`.