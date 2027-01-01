# BRAM — `single_slot_shadow` (WP02 5ac4cf6)

**Label:** `single_slot_shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-bram-single-slot-684c` (extends [#156](https://github.com/saurabh4269/taalas-sim/pull/156))  
**Do not merge** until G0 / accepted closure.

## Pinned closure

| Field | Value |
|---|---|
| WP02 candidate | `5ac4cf63f32954251e6b462a64df86587f4fdaa5` (`codex/wp02-single-slot`) |
| Runner | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` |
| WP04 intervention manifest | `a31a6d4d95375e3da945bbe74916bd3826b8c9d0` |
| OOC wrapper | `fpga/matched_v2/generator/emit_ooc.py` (16-bit `req_tag`/`rsp_tag`, `TAG_W=16`) — SHA on each receipt |
| openXC7 / device / constraint | `68a64b2`, `xc7a200tsbg484-1`, 10 ns OOC |

**TAG_W note:** Archived `pre-acceptance shadow` (`a270789`) receipts may have been produced with an 8-bit OOC tag bundle in the local coordinator; this run pins **16-bit** tags aligned with RTL `TAG_W=16` and records `ooc_wrapper_sha256` in closure.

## Scope

Full BRAM shadow matrix (**36** cells): WP06/07 core (18), WP08 replication P16 (10) + P64 (7), WP09 intervention (1).

Results: `results/matched_v2/single_slot_shadow/bram/**`  
Deltas: `results/matched_v2/single_slot_shadow/bram/delta_summary.json` vs `a270789` shadow and partial `1266d14` `fix_candidate_shadow` where present.

**Carry-forward:** `results/matched_v2/single_slot_shadow/bram/carryover_verdict.json` — **0/9** cells eligible (`emit_ooc` @ `5ac4cf6` ≠ acceptance `37436edc…`).

## T16 core publish (agent E / PR #144)

Canonical WP02 acceptance receipts (`0a5d430`) for **T16 × BRAM × P∈{8,64} × s∈{7,13,29}**:

`results/matched_v2/core/bram/P{8,64}/s{7,13,29}/T16/p_storage_P<P>_bram_s<seed>.json`

Pre-acceptance `*_shadow_*` artifacts moved to sibling `shadow_publish/` (not under `…/T16/`).