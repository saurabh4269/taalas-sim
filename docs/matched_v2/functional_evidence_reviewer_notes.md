# Functional evidence reviewer notes (PR #213 / ADR-165)

All Task A cosim numbers in `patched_implementation_sim.json` are **simulated** (Verilator + Yosys-synth `matched_weight_unit`) unless a sub-field is **measured_eda** (FASM merge / prjxray decode / nextpnr bootstrap).

## 1. `mac_mismatches` vs `scoreboard_mismatches` in negatives

| Counter | What it checks | Golden reference |
|--------|----------------|------------------|
| **mac_mismatches** | DUT partial MAC lanes vs partial ops **implied by the DUT-reported `trit_word`** and driven activation | DUT output self-consistency (RTL math on corrupted storage) |
| **scoreboard_mismatches** | DUT `trit_word`, tag order, activation alignment, error/fatal protocol | Checkpoint **B2Q** coefficient word for that transaction (`tx.trit_word`) |

A corrupted-storage negative therefore often shows **mac_mm=0** and **sb_mm>0**: the RTL is internally consistent on the wrong coefficients loaded into the DUT, but the **golden B2Q contract** is violated.

**Why PR #207 differed:** verified-update / INIT-P swap rows on **#207** reported large **mac_mm** because negatives compared MAC against **golden** checkpoint weights or EDA paths where FASM literal swap changed decode with high **trit_mm** (e.g. LUTRAM thousands of lane mismatches on decode probe). Task A patched-impl cosim (**ADR-165**) deliberately keeps MAC self-consistent and treats **scoreboard payload mismatch** (or fatal/MAC error) as the DUT sensitivity proof.

## 2. BRAM / INIT-S swap negative (patch-site vs DUT corruption)

FASM **apply-cell lhs literal swap** does **not** change packed B2Q decode for **BRAM** and **INIT-S** (decode `trit_mismatch_16384=0`). That EDA probe is **`not_applicable`**, not a pass.

The **swap negative that gates `overall_pass`** is the **DUT corruption** arm: **word-index swap** on patched B2Q decode words (`dut_corruption.trit_mismatch_16384` ≥ 2). DUT cosim must **detect** that corruption (**scoreboard_mismatches** > 0). A swap negative **fails** if applied corruption has `trit_mismatch_16384=0` or DUT cosim does not detect.

**LUTRAM / INIT-P:** measured_eda **lhs literal** swap remains the primary decode probe when it moves decode; DUT may still use word-index corruption when lhs decode is illegal or zero `trit_mm` (**ADR-157** INIT-P word path).

## 3. Matrix table

See [functional_evidence_matrix.md](functional_evidence_matrix.md) (auto-rendered from committed JSON).

## 4. INIT-S `illegal code 3` root cause and fix

**Symptom:** Task A cosim prepare failed with packed-lane **illegal code 3** on INIT-S rows.

**Cause:** Cosim loaded **INIT plane parameters merged from `routed.json`** (post-merge RAM/INIT image). That merge path did not match the **pin-permutation calibrated FASM decode** used for verified independent update (**#196** / **L-240**; not extension-cohort **L-238**): decode showed 0/16384 mismatch vs golden while merged JSON still contained illegal packed lanes when read as storage.

**Fix:** `read_patched_storage_words_for_cosim()` — load patched storage from **patched FASM** via `read_op_words_init_s_from_fasm` (same closure as measured_eda verify), not from merged `routed.json` planes alone.