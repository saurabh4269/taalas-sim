# Legacy vs template update (identical image / P / seed)

**Driver:** `fpga/matched_v2/reuse/run_legacy_vs_template_compare.py`  
**Receipt:** `results/matched_v2/reuse/committed/legacy_vs_template_update.json`

At fixed **B2Q** (or other target image), **P**, and **seed**, both arms use the same **logical oracle** packed words (`emit_cell`; no donor `routed.json` in the template encode).

| Arm | Mechanism | Label |
|-----|-----------|--------|
| **Legacy** | `patch_parent_fasm_from_donor_coefficients` — T16 bound parent + donor full-route `routed.fasm` | measured |
| **Template** | `encode_fasm_values_from_words` + `apply_encoded_literals_to_parent_fasm` using parent-only template | measured |

**Equivalence:** `coefficient_map` (prjxray) legacy patched FASM == template patched FASM, both decode **0/16384** trits vs oracle, placement bits unchanged.

## LUTRAM (2027-01-01, seed 7)

| P | Legacy wall (s) | Template wall (s) | Maps match | Decode |
|--:|----------------:|------------------:|:----------:|--------|
| 8 | 0.263 | 0.161 | yes | 0/16384 both |
| 64 | 1.428 | 0.305 | yes | 0/16384 both |

Donor routes: `verified_update_oracle_routes/*/B2Q_OP_lutram_P*__seed7/oracle_full_b2q_s7` (full rebuild oracle).