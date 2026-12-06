# Codex round-3 review (text from box queue)

| Area | Score (before) | Score (after) | Notes |
|---|---|---|---|
| Release | 1 | — | UART bridge could accept a second frame only after one logit vector |
| Novelty | 2 | 2 | Reframe around reproducible LUT-INIT mapping and matched baselines |
| Paper | 2 | — | Drop broad priority claims; cite LUT/ROM FPGA and CiROM lines |
| Nexys | — | — | Add XC7A200T SBG484 target and host smoke; P&R on box |

## Release blocker: UART rearm

**Symptom:** `chip_core` asserts `m_axis_tlast` on lane 31 of **each** logit vector (prefill positions plus `n_new` decode steps). `uart_axis` and `uart_axis_rearm` treated any `m_tlast` as end-of-response and returned to `W_A5` after the first vector. PR #14 UART tests called harness reset before every command, hiding multi-vector generation on one request.

**Fix:** After the prompt, set `n_out_vecs = n_prompt + n_new`. On each vector's final UART byte (when `m_tlast` was registered for that beat), decrement; return to `W_A5` only when the count reaches zero. `uart_axis_rearm` instances `uart_axis`.

**Regression:** `fpga/test_chip.py` — two UART frames without harness reset between them; one UART frame with `n_new>0` checks all vectors. `fpga/sim/chip_harness.cpp` — `uart_session` resets only before the first UART command in a process.

## Paper

- Remove or narrow any claim of being the **first** FPGA LUT LLM, first CiROM compiler, or first open SKY130 weight tapeout; Ankhdjet owns mask-compiler claims.
- Cite related LUT/ROM work: gateGPT, ZyboGPT, Baked-Weights (repositories); NeuraLUT, TreeLUT, DWN, LUT-LLM, Table-Lookup MAC, BitROM, TOM, LEAF, LL-ViT, BitLogic (arXiv where listed in `refs.bib`).
- Reframe contribution: reproducible `LUT6_2` INIT mapping; latency-matched LUT vs distributed ROM vs BRAM from the same weight image; packing factorial (divider × I5 tie, ROM-only and constant-trit controls) explaining 281,221 → 100,787 cells; board-verified UART inference; SKY130 flows credit Ankhdjet.

## Nexys Video (XC7A200T-1SBG484C)

- Constraints: `fpga/constraints/nexys_video.xdc`
- Top: `chip_top_nexys_video` (100 MHz ÷ 4 core, UART divisor 217)
- Build: `fpga/run_nexys_video.sh`, Vivado fallback `fpga/vivado/nexys_video.tcl`
- Host: `fpga/host/nexys_video_smoke.sh` — program (if tools/bit present), UART prefill + generation, repeated requests without reset, golden logits, timing log
- openXC7 chipdb for `xc7a200tsbg484` may be missing on the AC701 install; box queue step (g)

## PR #14

Resolve doc conflicts on `main` without dropping box-queue or export-fidelity edits. Merge after CI green.