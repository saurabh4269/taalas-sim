# Codex handoff: P-wide storage baseline (PR #16)

Cloud agent merged a **prototype** only. **Codex box worker owns** all follow-on work on `codex/*` branches:

- Extend `fpga/rtl/weight_storage_*_p.sv` and Verilator proofs (P=1/32/64+).
- Box queue step **(j)**: 4 styles × 5 read widths, out-of-context pack recipes.
- Divider×I5 pack factorial and BEL attribution (`parse_bel.py` rollups).

Files on `main` from PR #16 (do not delete; extend in place or supersede in Codex PRs):

- `fpga/rtl/weight_storage_mem_p.sv`
- `fpga/sim/weight_storage_tb.sv`, `eval/test_weight_storage_p.py` (CI may be re-enabled on Codex branches)

Cloud agent will **not** implement pack-factorial or P-sweep scripts. Coordinate in [status.md](status.md#agent-work-split-coordinate-here).