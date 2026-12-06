# Codex handoff: P-wide storage baseline (PR #16)

PR #16 merged a **prototype** on `main` (`weight_storage_*_p.sv`). PR #23 / **ADR-044** landed sim RTL (`fpga/p_storage/emit.py`, four styles, `ternary_mac_p`, Verilator P∈{1,8,32,64,128}, `fpga/box_queue/run_storage_width.sh`, `eval/receipts.py`).

**Cursor builder [bc-2d6be89e](https://cursor.com/agents/bc-2d6be89e)** owns box step **(j)** measured pack receipts and any follow-on on branch `codex/p-storage-pr16-baseline`. **Codex** reviews only.

Pack factorial and BEL rollups are **bc-1f76feff**, not this handoff.

**Box:** after `runs/fpga/full` is free, run step **(j)** — spec: [specs/p-sweep-storage.md](specs/p-sweep-storage.md).

**Still separate queue items:** divider×I5 pack factorial (b), `parse_bel.py` rollups (**bc-1f76feff**).

Coordinate in [status.md](status.md#agent-work-split).