# Fixed-template verified update — prospective MI2 holdouts (Codex re-score 3, fix #3)

**Label:** measured_eda (decode + patch); simulated (MI2 functional_sim skipped — see below).

**Drivers**

- `fpga/matched_v2/reuse/run_verified_multi_image_update.py`
- `fpga/matched_v2/reuse/run_spq_p64_bram_packing_contrast.py`
- `fpga/matched_v2/reuse/bootstrap_bound_wp02_templates.sh`
- `scripts/reconcile_prospective_v2_ledger_disk.py` (ledger vs disk after **#203**)

**Template:** bound WP02 T16 @ `0a5d430`, seed **7**, unchanged `routed.fasm` / placement (no reroute).

**Receipts**

- `results/matched_v2/reuse/committed/verified_multi_image_fixed_template_update.json`
- `results/matched_v2/reuse/committed/spq_p64_bram_fixed_template_vs_recompile.json`

## 2027-01-01 results (cloud VM)

**Images:** `MI2_SPQ`, `MI2_SYN_BLK`, `MI2_B3Q`. **Families:** lutram, init_s, init_p, bram. **P:** 8, 64.

| Outcome | Count |
|--------|------:|
| **Pass** (0/16384 trits + negative controls) | **18** |
| **Fail** (bram `independent_decode`) | **6** |

All **lutram / init_s / init_p** cells: **pass**. All **bram** cells: **fail** (non-zero `trit_mismatch_16384`; routed.json RAMB INIT patch path — FASM-direct bram decode not wired for cross-image oracle on this cohort).

**SPQ P64 BRAM packing contrast**

| Route | RAMB36E1 (tiles) | RAMB18E1 (FASM half-lines) |
|-------|------------------|----------------------------|
| T16 parent / fixed-template patched | **2** | **4** |
| Full MI2_SPQ recompile | **1** | **3** |

Fixed-template row keeps parent inventory; full recompile repacks (3× RAMB18-style vs 2× RAMB36). Fixed-template **decode** for SPQ P64 bram did not reach 0/16384 in this run; recompile route **qualified** (~173 s wall, measured_eda).

**Ledger:** three gated-hash rows reconciled to on-disk receipt/log bytes (`MI2_SPQ/P64/init_p`, `MI2_SYN_BLK/P8/init_s`, `MI2_SYN_BLK/P8/logic_inferred`); sidecar `.sha256` refreshed.

**Paper claim scope:** strongest **measured_eda** evidence is **18/24** non-BRAM families across three holdout images; B2Q-only bram path remains in `verified_independent_update.json` (B2Q P8/P64 **pass**).