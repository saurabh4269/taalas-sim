# Artix-7 storage cost model

Analytical first-principles predictions for ternary weight **storage style** `s` and read parallelism **P** (trits/cycle). Implemented in [../eval/storage_model.py](../eval/storage_model.py). Outputs go to `results/storage_model.json` via `make storage-model`.

**Every field in the JSON is `estimated` or `projected` unless compared to a measured receipt** from [specs/p-sweep-storage.md](specs/p-sweep-storage.md).

Default sweep grid **P** (trits per registered read): `1, 8, 32, 64, 128` — matches box queue step (j) and `fpga/p_storage/emit.py`. Verilator bit-exact checks use the same set; those outcomes are **simulated (bit-exact vs integer reference)**, not measured hardware.

## Device constants (XC7A200T)

| Quantity | Value | Source |
|---|---|---|
| SLICE LUT sites | 134,600 | Datasheet / `results/fpga_full_shrunk_synth.json` `device_lut` |
| Flip-flops | 269,200 | Datasheet |
| RAMB36 tiles | 365 | Datasheet |
| Bits per RAMB36 | 36×1,024 = 36,864 | 7-series block RAM |
| Trits per `LUT6_2` INIT row | 32 | 64 INIT bits, 2 bits/trit (ADR-008) |
| Full-model trits `N` | 655,360 | 320 macros × 2,048 |
| Macro tile trits | 2,048 | 64×32 |

Timing constants in the script are **conservative estimates** for an upper bound on `fmax`, not post-route results.

## Storage site counts

Let `N` be trits stored, `B = 2` bits/trit.

### `lut_init`

- Storage LUT6_2 cells: `⌈N / 32⌉`.
- No separate BRAM.

### `distributed_rom` / `constant_folded`

- Bit storage same as inferring a `reg [1:0] mem[N]` array (same bit count as BRAM for `N`).
- Model uses **same BRAM bit count** plus a **synthesis overhead factor** (distributed: 1.15× LUT wrap; const-fold: 1.05×) on read-mux LUTs only — **estimated** packing deltas until receipts exist.

### `bram`

- Storage bits: `N × B`.
- RAMB36 count: `⌈N × B / 36864⌉` (minimum blocks to hold bits).
- Equivalent LUT sites for storage: **0** (BRAM tile); LUT cost is in the read/mux path.

## Read parallelism `P`

Matched **registered** read: one cycle, `P` trits on `trit_pack[2P-1:0]` (see `weight_storage_mem_p.sv`).

### LUT-INIT gather (estimated)

- Parallel row fetches: `P` LUT outputs (each row is one `LUT6_2` or slice of INIT).
- Mux tree LUTs (6-input): `max(0, ⌈2P⌉ - 1)` per bit plane, summed across `2P` bits → model `lut_mux = 2 × max(0, ⌈2P⌉ - 1) × ⌈log2(P)⌉` simplified to **`lut_read = 2 × P × ⌈log2 P⌉`** for `P>1`, else `0`.
- Read logic depth (LUT levels): `1 + ⌈log2 P⌉` (registered row + mux).

### BRAM read (estimated)

- Configure each macro BRAM for port width `W_bits = min(2P, 512)` (capped at one cascade).
- Parallel RAMB36 reads for one macro: `R = ⌈2P / W_bits⌉` (at least 1).
- LUT mux + address expand: `lut_read = 4 × R + 2 × ⌈log2 P⌉`.
- Depth: `2 + ⌈log2 R⌉` (BRAM output reg + mux).
- **Trits per cycle this macro can sustain:** `min(P, (R × W_bits) / 2)`.

### Device BRAM bandwidth ceiling (projected)

All 365 RAMB36 configured independently for wide read `W_trit` trits/cycle each:

`B_device = 365 × W_trit`

Default `W_trit = 32` (64-bit read) → **11,680 trits/cycle** upper bound. Label **projected**; real designs share ports with KV and control.

## Flip-flops

`ff = P × 2` (output register bits) + `ADDR_W` (address, default 11 for macro slice).

## Crossover (LUT vs BRAM total LUT sites)

Total estimated LUT sites:

`LUT_total(s,P) = LUT_storage(s) + LUT_read(s,P) + LUT_control`

where `LUT_storage(lut_init)=⌈N/32⌉`, `LUT_storage(bram)=LUT_read(bram,P)` only, and `LUT_control = 8` (address increment shim, **estimated**).

The model reports `crossover_p` = smallest `P` in the sweep where `LUT_total(lut_init,P) > LUT_total(bram,P)` for the chosen `N`.

**Bandwidth-limited regime:** when `P × T_tokens` demand exceeds `B_device`, required banking multiplies BRAM LUT read cost; the model adds `(⌈P / W_trit⌉ - 1) × 4` LUT per extra bank — **estimated**.

## fmax bound (estimated)

`T_min_ns = T_clk_buf + depth × T_lut + T_ff_setup`

Default `T_lut = 0.35 ns`, `T_ff_setup = 0.10 ns`, `T_clk_buf = 0.50 ns` → `fmax_bound_mhz = 1000 / T_min_ns`.

Not a replacement for nextpnr `fmax`.

## Tokens per second (simulated × estimated)

Uses RTL ternary-only cycles `C = 92,160` per token ([efficiency.md](efficiency.md)) for a **projected** scalar:

`tok_s = fmax_bound_mhz × 10⁶ / C`

Full FPGA token path (`792,993` cycles) is separate in `efficiency.json` (**simulated** cycles).

## Validation

```bash
make storage-model    # writes results/storage_model.json
make test             # includes eval/test_storage_model.py
```

Compare receipt fields `resources.slice_lutx` to `lut_sites` in the model at the same `N`, `P`, and `s`. Mismatch is expected until post-route mux structure is extracted; pack-only falsification is the first gate.