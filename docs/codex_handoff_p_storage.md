# Codex handoff: P-wide storage baseline (PR #16)

PR #16 merged a **prototype** on `main` (`weight_storage_*_p.sv`, `eval/test_weight_storage_p.py`).

**Follow-on (landed on `cursor/p-sweep-storage-9367` / ADR-044):** LUT6_2 emitter (`fpga/p_storage/emit.py`), four styles + `ternary_mac_p`, Verilator at P∈{1,8,32,64,128} (**simulated**, bit-exact vs integer reference), receipt writer (`fpga/p_storage/write_receipt.py` → `eval/receipts.py` on `main`), `fpga/box_queue/run_storage_width.sh`.

**Box:** after `runs/fpga/full` is free, run step **(j)** yourself — not a separate Codex worker. Spec: [specs/p-sweep-storage.md](specs/p-sweep-storage.md).

**Still separate queue items:** divider×I5 pack factorial (b), `parse_bel.py` rollups (other agents/docs).