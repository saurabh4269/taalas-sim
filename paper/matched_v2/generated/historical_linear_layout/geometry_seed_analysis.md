# Geometry vs implementation seed — linear-layout historical series

Historical implementations used linear packed coefficient order in fpga/p_storage/layout.py; functional equivalence and declared OP execution schedule remain under separate verification (Operation Geometry orchestration §1). Treat as linear-layout microbenchmark series.

**Series:** `linear_layout_historical` (not S0 OP packing; see orchestration §1).

## Population reconciliation

- T16 vs PR16: {'expected_pairs': 75, 'complete_pairs': 33, 'incomplete_pairs': 42}
- PILOT7 vs T2: {'expected_pairs': 75, 'complete_pairs': 55, 'incomplete_pairs': 20}
- PR16 seed change: {'expected_pairs': 40, 'complete_pairs': 40, 'incomplete_pairs': 0}

## Codex discrepancy check

- t16_pr16_non_logic_seed7: recomputed **20/20**, Codex **20/20** — OK
- t16_pr16_non_logic_all: recomputed **28/28**, Codex **28/28** — OK
- t16_pr16_logic_seed7: recomputed **0/5**, Codex **0/5** — OK
- pilot7_t2_non_logic: recomputed **44/44**, Codex **44/44** — OK
- pilot7_t2_logic: recomputed **0/11**, Codex **0/11** — OK
- pr16_seed_lutx: recomputed **40/40**, Codex **40/40** — OK
- pr16_seed_ffx: recomputed **40/40**, Codex **40/40** — OK
- pr16_seed_bram: recomputed **40/40**, Codex **40/40** — OK
- pr16_seed_occupied: recomputed **0/40**, Codex **0/40** — OK
- pr16_seed_fmax: recomputed **0/40**, Codex **0/40** — OK
- t16_p64_init_s_wins: recomputed **5/10**, Codex **5/10** — OK
- t16_p16_bram_wins: recomputed **10/10**, Codex **10/10** — OK
- pr16_mean_abs_dfmax_mhz: recomputed **12.0083**, Codex **12.01** — OK
- pilot7_t2_logic_packed_lutx_ffx_bram_only: recomputed **4/11**, Codex **n/a (full-coordinate 0/11)** — OK
