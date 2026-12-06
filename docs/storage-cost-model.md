# Artix-7 storage cost model

Analytical **projected** predictions for ternary weight **storage style** `s` and read parallelism **P** (trits/cycle). Implemented in [../eval/storage_model.py](../eval/storage_model.py). Outputs go to `results/storage_model.json` via `make storage-model`.

**Every analytic field in the JSON is `projected` unless compared to a measured receipt** from [specs/p-sweep-storage.md](specs/p-sweep-storage.md). Geometry follows AMD UG474, UG473, UG953, and DS180 — not post-place netlists.

Grid **P**: `1, 8, 16, 32, 64, 128, 256, 512, 1024` in the model document; box queue step **(j)** and Verilator keep anchors `1, 8, 32, 64, 128` (`P_SWEEP_BOX`).

## Device constants (XC7A200T, published)

| Quantity | Value | Source |
|---|---|---|
| SLICE LUT positions | 134,600 | UG474 / DS180 |
| SLICE count | 33,650 | UG474 |
| SLICEM slices | 11,550 | UG474 |
| Flip-flops | 269,200 | DS180 |
| RAMB36 tiles | 365 | DS180 |
| Bits per RAMB36 | 36×1,024 = 36,864 | UG473 |
| Trits per `LUT6_2` row (32×2, I5=1) | 32 | UG953; 64 INIT bits, 2 bits/trit |
| Full-model trits `N` | 655,360 | 320 macros × 2,048 |
| Macro tile trits | 2,048 | 64×32 |

Report **LUT6_2 leaf positions**, **INIT bit budget** (`2N`), and **read mux** separately. Packed `SLICE_LUTX` after Yosys may differ.

## LUT6_2 ROM geometry (projected)

Published modes per LUT6_2 (UG953):

- **64×1** — one bit per address; one LUT6 position.
- **32×2** — shared I0–I4, **I5=1**; O5/O6 are low/high halves; **32 trits** per paired leaf (two bits per address).

For a `D×W`-bit aligned ROM with `W = 2P` and word depth `D = ⌈N/P⌉`, compare leaf mappings before depth select:

- `W × ⌈D/64⌉` (64×1),
- `⌈W/2⌉ × ⌈D/32⌉` (32×2).

Trit-packed storage for `N` trits uses `⌈N/32⌉` paired leaf positions and `2N` INIT bits.

### Read path (`lut_init`)

- **P = 1:** projected **64:1** row select per bit plane → charged as **MUXF7/8 equivalent** (`muxf7_8_read_equiv_projected`), not merged into `lut_sites` at macro anchor.
- **P ≥ 32 aligned II=1:** parallel gather from one trit per leaf; **no depth-bank K:1** when `D ≤ 32` at macro scale; wide pack wiring `≈ W × (⌈log2 D⌉ + 1)` projected LUT6 muxes (macro **P = 64:** 64 leaves + 768 read + 8 control = **840** projected LUT sites).
- **1 < P < 32:** log-depth mux estimate per output bit (`2⌈log2 D⌉ − 1` projected LUT6 per bit).

`lut_sites = lut_storage_sites + lut_read_sites + lut_control_sites` (8 projected control).

## BRAM geometry (projected)

RAMB36E1 (UG473) data-only payloads:

| Mode | Depth × width (bits) | Trits per block (2 bit/trit) |
|---|---|---|
| SDP | 512 × 64 | 32 trits × 512 words |
| TDP | 1024 × 36 | 16 trits × 1024 words |

**No fictitious 512-bit single-port width** and **no min-cap on `R`**. For aligned wide read at II=1:

`ramb36_equiv = max(⌈2N/36864⌉, ⌈P/32⌉ × ⌈D/512⌉)` with `D = ⌈N/P⌉`.

Macro **P = 64** needs **≥ 2** RAMB36 equivalents (`⌈64/32⌉ × ⌈32/512⌉ = 2`). BRAM style **LUT sites** are read/decode only (zero LUT storage): macro **P = 1** → **12** projected LUT sites (4 read + 8 control); **P = 64** → **24** (16 read + 8 control).

**P < 32:** narrow sequential read from storage-sized banking (`ramb36_equiv = ⌈2N/36864⌉`, `lut_read = 4`).

`distributed_rom` / `constant_folded` charge **zero BRAM** in this model unless receipts show inference into block RAM. Distributed uses the same leaf count as INIT for bits in SLICEM; read mux uses the BRAM read formula with overhead factors 1.15× / 1.05× on LUT read.

There is **no device-level “128 bits/cycle” or 11,680 trits/cycle** claim in the JSON; sustained trits/cycle per macro is `min(P, N)`.

## LUT vs BRAM on projected LUT-site totals

Compare `lut_init` vs `bram` **LUT-site** totals (BRAM tiles excluded from that coordinate). `build_document()` emits:

| Field | Meaning |
|---|---|
| `dominance_lut_init_lut_sites_lower` | P where INIT style has fewer projected LUT sites |
| `dominance_bram_lut_sites_lower` | P where BRAM style has fewer projected LUT sites |
| `ties_lut_eq_bram_lut_sites` | Equal projected LUT sites |
| `first_sign_change_lut_minus_bram` | First P in sorted sweep where `(lut_init − bram)` changes sign vs previous P |
| `capacity_infeasible_p` | P where leaf count or `ramb36_equiv` exceeds device |

**Dominance at P = 1 is not a crossover.** For the 2,048-trit macro tile, architect review anchors: LUT **72** vs BRAM **12**; at **P = 64**, LUT **840** vs BRAM **24** — BRAM stays lower on projected LUT-site totals across `P_SWEEP_BOX`; **no sign change** in the default sweep.

Full-model / layer SDP banking rows are in `full_model_sdp_banking` / `layer_sdp_banking` in the JSON (review table at P = 64…16,384).

## Flip-flops

`ff = P × 2` (output register) + `ADDR_W` (default 11 for macro).

## Validation

```bash
make storage-model    # writes results/storage_model.json
make test             # includes eval/test_storage_model.py
make paper-figs       # projected curves + measured overlays when receipts exist
```

Compare receipt `resources.slice_lutx` to projected `lut_sites` at the same `N`, `P`, and `s`. Pack-only falsification is the first gate.