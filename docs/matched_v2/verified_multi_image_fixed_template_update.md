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

**Images:** `MI2_SPQ`, `MI2_SYN_BLK`, `MI2_B3Q`. **Families:** **dist** (lutram template parent), lutram, init_s, init_p, bram. **P:** 8, 64.

| Outcome | Count |
|--------|------:|
| **Pass** (0/16384 trits + negative controls; BRAM via **#196** FASM dual-RAMB36 path) | **30/30** |

**dist:** same bound_wp02 **lutram** template route as distributed RAM (`storage_impl_family: lutram` on dist rows). No separate dist parent arm in matched_v2 families — update path is the lutram/dist synth style on unchanged T16 placement.

**SPQ P64 BRAM packing contrast** (counts from **nextpnr.log**, not FASM half-line heuristics)

| Route | RAMB36E1 | RAMB18E1 |
|-------|---------:|---------:|
| T16 parent / fixed-template patched | **2** | **0** |
| Full MI2_SPQ recompile | **0** | **3** |

Fixed-template patch is **INIT-only** (`noninit_placement_unchanged: true`); parent keeps **2× RAMB36E1**. Full recompile repacks to **3× RAMB18E1** only while encoding the same SPQ oracle (`measured_eda`).

**BRAM decode path:** `patched_fasm_direct` + `bram_fasm_decode` / `bram_prjxray_map` (prjxray bit-order map); not `routed_json_oracle_fasm_literals_deferred`.

**Ledger:** three gated-hash rows reconciled to on-disk receipt/log bytes (`MI2_SPQ/P64/init_p`, `MI2_SYN_BLK/P8/init_s`, `MI2_SYN_BLK/P8/logic_inferred`); sidecar `.sha256` refreshed.

**Paper claim scope:** **30/30** fixed-template holdout updates across **dist**/lutram/init_p/init_s/bram on three MI2 images at P8/P64 (**measured_eda**). B2Q single-image receipt: `verified_independent_update.json`.

## 2027-01-02 extension (fix #3 — more images)

**Driver:** `fpga/matched_v2/reuse/run_verified_extended_fixed_template_update.py`

**Images (5 new populations vs original SPQ/SYN_BLK/B3Q cohort):** `MI2_B0K` (trained K-proj), `MI2_DEG_Z` (all-zero), `MI2_DEG_P` (all +1), `MI2_CHK_ALT` (checkerboard ±1), `MI2_RND_DEN` (dense random ±1, seed `0xFEED2027`). Catalog: `eval/matched_v2/prospective_v2/fixed_template_extension.py` (not in frozen prospective 50/50 seals).

**Receipt:** `results/matched_v2/reuse/committed/verified_extended_fixed_template_update.json`

| Outcome | Count |
|--------|------:|
| Pass (0/16384 trit decode + coeff-flip negative control + `noninit_placement_unchanged`) | **48/50** |
| Not `overall_pass` (swap negative N/A) | **2/50** |

**Not pass (honest):** `MI2_DEG_Z` × **bram** × P8/P64 only — primary decode **0/16384** and placement check pass; **`negative_control_swapped_site`** is **`negative_control_not_applicable_degenerate_image`** (all-zero → identical encoded literals; swap is a no-op). Not counted as pass; cohort stays **48/50** (**L-239**, **ADR-159**).

**Template bootstrap (cloud VM):** `hydrate_bound_wp02_init_p_from_bound_rerun.sh`; `run_bound_wp02_t16` for lutram/bram/init_s (**L-232** hex skip on **`write_synth_ys.py`**).