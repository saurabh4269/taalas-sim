# Independent physical verified update (BRAM + INIT-P)

Codex rescore fix **#2**: prove BRAM coefficient FASM mapping without parent INIT content or greedy subsequence matching.

## Method

| Family | Map source | Honesty |
| --- | --- | --- |
| **bram** | One-hot probes on **zero** INIT literals → `linear_nine_bit_from_fasm` (prjxray Y0\|Y1 zip) | **Simulated** perm tests on synthetic FASM; **measured_eda** needs bound parent `routed.fasm` |
| **init_p** | `X_ORIG_PORT` pin permutation (existing); naive merge counts in receipt | Same parent-route requirement |

Driver: `fpga/matched_v2/reuse/run_independent_physical_verified_update.py`  
Receipt: `results/matched_v2/reuse/committed/independent_physical_verified_update.json`  
Table: `results/matched_v2/reuse/committed/independent_physical_verified_update_table.md`

Dual **RAMB36** P64: tile order from **physical** `(X,Y)` on `BRAM_*` tiles, not INIT similarity.

### Primitive decode vs checker (P64 RW72)

**Verdict (2027-01-02 root-cause):** Large P64 `primitive_decode` mismatches on an otherwise **encoder-calibrated 0/16384** B2Q row were a **checker bug**, not a patch encoding bug. Raw `linear_nine_bit_from_fasm` ignores the adjudicated **INIT/INITP segment permutation** that RW72 FASM carries; parent T16 calibrated decode was **0** while the old primitive path showed **~9644/16384** on the **unpatched** parent. The pass-path primitive reader now applies the hash-pinned `p64_adjudicated_bram_map.json` segment perms while still reading **only** the FASM file (no `routed.json` merge). **Missing 4/64** map keys (~1024 trits if entire keys were absent) cannot explain **~9k** mismatches (**L-270**).

### Non-circular anchor (encoder vs primitive)

Holdout **encode** and patched **primitive decode** both use the adjudicated segment perm at P64. The falsifiable anchor is the **unpatched T16 parent** `routed.fasm` (nextpnr/synthesis output, not our encoder): `parent_primitive_mm` must be **0** under the same perm before patch literals are blamed. Receipt rows carry `independence_anchor` + `parent_primitive_mm`.

Additional checks that do not consume the adjudicated map:

1. **Bitstream round-trip (non-circular):** `fasm2frames` → `xc7frames2bit` → `bit2fasm` → canonical **bit-one sets** on store tiles (`tile`, `RAMB18_Y0/Y1`, `INIT_xx|INITP_xx`, bit index); sparse prjxray ranges and set-bit lines (`INIT_xx[n]` without `=`) expanded. Patched nextpnr FASM and readback compared at bit level (`bit_level_diff_total`; absent key = 0). Primitive decode uses **full [255:0] INIT/INITP** reconstructed from readback ones only → `readback_only_primitive_mm`. `bitstream_roundtrip.pass` only when **both** are **0** (blocks `decode_pass` when bit2fasm disassembly succeeded). Chip-wide merge audit is non-gating.
2. **Wrong segment perm (P64):** decode patched FASM with **independent** calibration perms (not adjudicated); expect large `wrong_segment_perm_primitive_mm` (pass when ≫ holdout **0**).

**Gates:** `decode_pass` (primitive + `parent_primitive_mm` + negatives + round-trip / wrong-perm when applicable) is separate from `bitstream_gate` (`fasm2frames` + `xc7frames2bit`, requires `openxc7-cloud.sh` / `PRJXRAY_DB_DIR`). INIT-P calibration needs the same prjxray DB (**L-271**). INIT-P **decode_pass** is primitive **0/16384**, T16 parent **0**, **512/512** `pin_perm`, and learned-vs-independent pin map agreement (not routed-probe sample; **`no_bel`** there is non-gating).

### INIT-P root-cause (2027-01-02)

Earlier `init_p_calibration_failed` was **environment**, not `pin_perm` regression: without `PRJXRAY_DB_DIR`, `build_pin_perm_calib` reported **1024** `missing_lhs` and **0** sites. After sourcing `openxc7-cloud.sh`, calibration returns **512/512** and primitive decode **0/16384** at P8 and P64 on the template LHS map (**L-271**).

### Adjudicated map completeness (**#202**)

Pass path pins `p64_adjudicated_bram_map.json` `sha256` on the receipt. When closeout lands **64/64** cases (new hash from coordinator), re-run the driver and commit the updated receipt — no code change required if export schema is unchanged.

## Adjudicated BRAM map (`p64_adjudicated_bram_map.json`)

Single consumption artifact for the pass path (**schema** `p64_adjudicated_bram_map_v1`, **measured_eda**). Regenerate after arbiter shard updates:

```bash
python3 -m fpga.matched_v2.reuse.export_p64_adjudicated_bram_map
```

The driver loads `results/matched_v2/reuse/committed/p64_adjudicated_bram_map.json`, verifies embedded `sha256`, and pins that hash on the receipt. **60/64** tile×INIT keys today (`arbiter_complete: false` until group 10); scoring re-runs cleanly when the export reaches **64** cases (new hash, no code change).

## P64 full arbiter (`p64_routed_map_arbiter_full.json`)

Dense **16384**-probe campaign (**64** tile×INIT keys × **256** Y, `sample_y_step=1`) adjudicates routed walking-one permutations vs learned greedy and independent maps. Gate: `fpga/matched_v2/reuse/verify_p64_arbiter_groups.py` (counts + **`p64_arbiter_shard_identity`**: filename tile/key, optional **`work/*/routed.fasm`** `BRAM_R_*` site).

### L-224 mislabel disclosure (honesty)

Early shard exports (**~groups 0–2, 12**, and a cancelled **`BRAM_R_X51Y130_INIT_50`** `s_` copy) sometimes recorded **`tile`/`routed_probe_tile`=`BRAM_R_X51Y125`** on filenames meant for **`BRAM_R_X51Y130`** (dual-RAMB36 `tile_holder` metadata). **Wrong physical tile** (Y125 FASM under a Y130 filename) required **re-measured_eda** reruns; **metadata-only** mislabels where **`routed.fasm`** shows the filename tile (e.g. **group 9** `INIT_48` / `INITP_09` on Y130) were repaired with FASM evidence and `metadata_repair` stamps — probe perm counts unchanged. Full **Y130** tile-key reruns for groups **0–1**, **2**, **12** landed via helper PRs into **#202**; coordinator reran **Y130/INIT_50** for group **10**. Receipt **`arbiter_complete: true`** is published only after all **16** groups pass identity + **1024/1024**.

**Merge policy (Codex rescore 5):** `merge_p64_arbiter_full.py --groups-only` (default) ingests **only** `p64_arbiter_full/groups/group_XX.json` manifests. It **never** glob loose `shards/BRAM_R_*.json` or legacy totals (**12 576** probes). Interim receipts carry **`coverage_attestation`**: **16 384** walks = **64** tile×key cases × **256** logical Y bit positions on two physical tiles (**`BRAM_R_X51Y130`**, **`BRAM_R_X51Y125`**); this is **not** a 1:1 map to **16 384** model trit coefficients.

**Consumer map:** `results/matched_v2/reuse/committed/p64_adjudicated_bram_map.json` (`schema` **`p64_adjudicated_bram_map_v1`**, top-level **`sha256`**) is the single learned-greedy perm package for `run_independent_physical_verified_update.py` after arbiter closeout. Regenerate: `python3 -m fpga.matched_v2.reuse.export_p64_adjudicated_bram_map`.

**FASM attestation:** `p64_arbiter_fasm_attestation.json` lists per-probe **`fasm_sha256`**, tile/key/y, and **`bram_sites`** for every `routed.fasm` still under the arbiter work tree on disk. Full raw FASM trees may be packaged as **`p64_arbiter_fasm_bundle.tar.xz`** (`export_p64_arbiter_fasm_attestation --bundle-tar …`) as a release asset when the bundle is too large for git. Orchestrator: `bash fpga/matched_v2/reuse/closeout_p64_arbiter_receipt.sh`.

## Bootstrap

```bash
bash fpga/matched_v2/reuse/run_independent_physical_verified_update.sh
# or with P&R bootstrap when openXC7 is installed:
python3 -m fpga.matched_v2.reuse.run_independent_physical_verified_update --bootstrap-parent --ps 8,64 --seed 7
```