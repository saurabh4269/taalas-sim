# PILOT7 `pilot7_c6` openXC7 summary

Provenance: **nextpnr-timed (openXC7, XC7A200T-1SBG484C)**.
Receipts: **42** canonical (`P∈{4,8,16,32,64}`, P8 seeds 7/13/29).

## Per-P winners (fit_eligible families)

### P=4
- lut: **INIT-S** (996.00)
- fmax_mhz: **INIT-S** (213.13)
- throughput: **INIT-S** (852.52)
- throughput_per_lut: **INIT-S** (0.86)

### P=8
- lut: **INIT-S** (1313.00)
- fmax_mhz: **INIT-S** (210.95)
- throughput: **INIT-S** (1687.63)
- throughput_per_lut: **INIT-S** (1.29)

### P=16
- lut: **INIT-S** (2329.00)
- fmax_mhz: **INIT-S** (201.21)
- throughput: **INIT-S** (3219.36)
- throughput_per_lut: **INIT-S** (1.38)

### P=32
- lut: **INIT-S** (4327.00)
- fmax_mhz: **INIT-P** (170.01)
- throughput: **INIT-P** (5440.32)
- throughput_per_lut: **LOGIC** (1.26)

### P=64
- lut: **INIT-P** (8509.00)
- fmax_mhz: **LOGIC** (141.38)
- throughput: **LOGIC** (9048.32)
- throughput_per_lut: **LOGIC** (1.06)

## Predictive model (ridge on structural features)

LOPO grouping: leave_one_P_out_all_seeds.

- slice_lutx: MAPE=0.1072, MAE=230.20 (n=35)
- ff: MAPE=0.0000, MAE=0.00 (n=35)
- routed_fmax_mhz: MAPE=0.1007, MAE=15.88 (n=35)
- throughput_macs_per_s: MAPE=0.2911, MAE=418.19 (n=35)

## Automatic mapper (min predicted LUT, fmax floor 100 MHz)

- In-sample winner accuracy: 0.800
- LOPO winner accuracy: 0.800
- LOPO mean LUT regret vs oracle: -0.0566

