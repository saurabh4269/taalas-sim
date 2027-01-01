# WP02 acceptance carry-over (`0a5d430`)

Acceptance record: [results/matched_v2/qualification/wp02_acceptance_record.json](../../results/matched_v2/qualification/wp02_acceptance_record.json).

**Tip:** `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea` on `cursor/fccm-matched-v2-wp02` (PR **#147**).

**Pinned generator artifacts:**

| File | sha256 |
|---|---|
| `fpga/matched_v2/rtl/matched_weight_unit.sv` | `986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d` |
| `fpga/matched_v2/generator/emit_ooc.py` | `37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca` |

`matched_weight_unit.sv` is byte-identical to `codex/wp02-single-slot` @ `5ac4cf6`, but `emit_ooc.py` on that branch is a different hash — shadow codegen is not automatically accepted.

## Rule

A `5ac4cf6` (or any non-acceptance) LUTRAM receipt counts toward the final matrix only if, for that cell:

1. Regenerate at `0a5d430` with `emit_one_cell`.
2. Every path in `synthesis_manifest.json` `generated[]` plus `weight_words*.hex` used in synthesis matches the candidate `gen/` tree byte-for-byte.
3. Record per-file sha256 under `implementation_closure.wp02_acceptance_codegen`.

If identical: relabel `matched_v2_accepted`, set `rtl_commit` to `0a5d430`, keep the receipt.

If not: rerun Yosys/nextpnr at `0a5d430` with the acceptance generator (do not relabel shadow receipts).

## Audit tool

```bash
python3 eval/matched_v2/wp02_carryover.py \
  --out results/matched_v2/qualification/single_slot_wp02_carryover_audit.json
```

## `single_slot_shadow` interim audit (2026-01-01)

While the shadow matrix on `5ac4cf6` was in flight, **0/16** completed cells passed carry-over (all `top_lutram_P*.sv` mismatches vs acceptance; acceptance manifest also includes `top_*_dynready.sv`, absent on `5ac4cf6` emit). Full report: [single_slot_wp02_carryover_audit.json](../../results/matched_v2/qualification/single_slot_wp02_carryover_audit.json).

**T16 core layout (agent E / PR #144):** under each `results/matched_v2/core/<family>/P*/s*/T16/` keep only canonical `p_storage_P<P>_<style>_s<seed>.json` with `inputs.git_head` `0a5d430…`. Shadow or duplicate publish artifacts live in `shadow_publish/` (see `scripts/t16_core_layout_cleanup.py`). Validate: `PYTHONPATH=. python3 eval/matched_v2/prospective/validate_core_receipts.py --dry-run-finalize`.

**Next:** finish `single_slot_shadow` for delta reporting vs `a270789` / `1266d14`; remaining T16 families at `0a5d430` for geometry prospective (18/30 rows still open).