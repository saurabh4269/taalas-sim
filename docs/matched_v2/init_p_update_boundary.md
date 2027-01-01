# INIT-P independent verified update (Task F)

**Claim scope:** non-circular INIT-P coefficient update on bound WP02 T16 @ git `0a5d430` (P8, seed **7**): patch **parent-only** `routed.fasm` from a BEL template, decode B2Q logical weights with **0/16384** trit error, without a donor target route.

**Drivers:** `fpga/matched_v2/reuse/init_p_lut_pin_perm.py`, `init_p_prjxray_calib.py`, `run_init_p_boundary.py`  
**Receipts:** `results/matched_v2/reuse/committed/init_p_boundary_P8_s7.json`, `verified_independent_update.json`  
**Related:** [verified_independent_update.md](verified_independent_update.md), ADR-130, ADR-131, ADR-132, L-182–L-184

## Results (`measured_eda`, cloud VM, openXC7 pin `68a64b2`, `xc7a200tsbg484` chipdb)

| Stage | Metric | Outcome |
|--------|--------|---------|
| Parent template | Coefficient leaf sites | **1024** (`$LUT6` + `$LUT5` halves) |
| **LHS map (BEL → prjxray)** | `tilegrid.json` + `NEXTPNR_BEL` | **pass** — **1024/1024** `ALUT.INIT[63:0]` keys |
| **Pin permutation calibration** | Per-LUT logical `I0..I5` → physical BEL pins from parent `routed.json` (`X_ORIG_PORT_*`) + LUT6_2 O5/O6 halves | **pass** — **512/512** template self-check vs `routed.fasm` |
| **Naïve merge baseline** | `(LUT6<<32)\|LUT5` without pin perm | **7/512** identity on template (expected) |
| **FASM patch (calibrated)** | `encode_init_p_fasm_from_words` + pin perm | **512** nonzero INIT writes; non-INIT symdiff **0** |
| **Independent decode** | Post-route JSON readback vs B2Q oracle | **0/16384** trit mismatches |
| **Negative controls** | Single-bit corrupt re-encode; swapped LHS pair | flip **1** trit delta; swap **44** trit delta — both **pass** |

**Verdict (P8):** **Non-circular verified INIT-P FASM update is demonstrated** on this anchor when encode expands packed OP `weight_words.hex` to the flat trit stream before `init_p_leaf_init`, and calibration applies per-LUT pin permutation (not a single global 64-bit bit permutation).

**P64 (seed 7, same anchor):** cloud openXC7 route `qualified` on `xc7a200tsbg484.bin` @ `0a5d430` (canonical synth, no donor). Pin-perm **512/512**; B2Q patch decode **0/16384**; swapped-site pair asserted **distinct** INIT literals before exchange. Receipt `init_p_boundary_P64_s7.json`; route summary `bound_wp02_t16_P64_s7_summary.json` (full `routed.*` blobs stay under `results/…` on the runner host, not in git).

## Mechanism

### Addressing vs packing (L-184)

`init_p_leaf_init` indexes coefficients with `trit_at_word(flat_trits, p, addr, lane)` (`idx = addr·p + lane`). Emit and scoreboards store **packed** 2P-bit words per storage address (`pack_words` / `load_words_hex`). Encoder paths must call `coeffs_from_packed_words` before leaf math. Scoreboard trit comparison must use `trit_at_packed_word` (lane bits within each packed word), not flat indexing into the words list.

### Per-LUT INIT bit order (not global permutation)

nextpnr-xilinx chooses **per-cell** LUT input pin permutation at place/route. Each physical `ALUT.INIT[63:0]` therefore needs:

1. Parse `X_ORIG_PORT_A1`…`A6` on the template cell → map Yosys `I0..I5` to physical pins.
2. Permute the 32-bit INIT truth-table halves through that map; merge O5/O6 for LUT6_2.
3. Compare or emit the **64-bit** FASM value for that site only.

A single global 64-bit XOR/permutation across sites fails (prior **6/512** naive merge); pin-perm reaches **512/512** on the **parent template** before any target patch.

### Reclustering (unchanged)

INIT-P keeps **512** fixed RTL leaf sites. Cross-stream weight change still re-optimizes non-storage `LUT6` elsewhere (BEL Jaccard vs B2Q ~0.17); this task patches coefficient INIT on a **fixed T16 placement**, not a donor route.

## Step labels

| Artifact | Label |
|----------|--------|
| Bound WP02 parent route | measured_eda |
| Template / pin-perm calibration / FASM patch | measured_eda |
| Trit readback from patched JSON | measured_eda |
| Verilator smoke (`functional_sim`) | simulated (orthogonal to FASM decode gate) |

## Code map

- Pin perm: `init_p_lut_pin_perm.py` (`yosys_half_to_fasm_half`, `merged_fasm_from_halves`)
- BEL → FASM LHS: `bel_to_fasm_init_lhs`, `extract_init_p_template_bel`, `build_pin_perm_calib`
- Encode/decode overlay: `encode_init_p_fasm_from_words`, `apply_calibrated_fasm_to_routed_init_p`
- Packed-word expansion: `fpga/p_storage/layout.py` `coeffs_from_packed_words`, `trit_at_packed_word`