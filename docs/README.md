# Docs index

Start with [../AGENTS.md](../AGENTS.md) (rules, including the mandatory docs upkeep), then [status.md](status.md).

| Doc | Read it for |
|---|---|
| [status.md](status.md) | Current state of every flow, open items, next steps |
| [box-toolchain-restore.md](box-toolchain-restore.md) | How to rebuild Nix, openXC7, Yosys, venv-fasm, and swap after a box replace |
| [box-run-queue.md](box-run-queue.md) | One-at-a-time 200T FPGA queue on the box |
| [history.md](history.md) | Dated timeline, including Phase 0 research (why Ankhdjet, kev-gpt, MiniTaalas, OpenTaalas) |
| [architecture.md](architecture.md) | Model, mask ROM, module hierarchy, LUT6_2 packing, IO, mapping to Taalas |
| [asic-flow.md](asic-flow.md) | SKY130 / LibreLane flow, env, commands, table of every ASIC run |
| [fpga-flow.md](fpga-flow.md) | FPGA flow summary, commands, table of every FPGA build; links to [fpga.md](fpga.md) for detail |
| [fpga-streaming-mac-interface.md](fpga-streaming-mac-interface.md) | W04 streaming `weight_unit_p` req/rsp contract (simulated verification) |
| [equivalence-exact-path-v1.md](equivalence-exact-path-v1.md) | P0 matched-storage benchmark diagnosis (simulated); `results/equivalence_exact_path_v1.json` |
| [fpga-board-shell.md](fpga-board-shell.md) | Nexys Video W12 clock shell, D1 smoke, protocol v2 host contract (projected / simulated) |
| [fpga.md](fpga.md) | Original deep FPGA notes (packing, tokens in/logits out, pipelined ROM, ECP5 tables) |
| [lessons-learned.md](lessons-learned.md) | Every problem: symptom, cause, fix |
| [decisions.md](decisions.md) | Numbered ADRs |
| [specs/S0-experiment-spec.md](specs/S0-experiment-spec.md) | S0 experiment contract (W03, candidate for G0) with review reconciliation in Appendix R; [specs/S0-claude-review.md](specs/S0-claude-review.md) is the Claude second review |
| [specs/S0-fccm-execution.md](specs/S0-fccm-execution.md) | Proposed FCCM 2027 numbered execution amendment (G0 acceptance pending) |
| [fccm-dashboard.md](fccm-dashboard.md) | FCCM orchestration dashboard (gates, capacity, Q1–Q21 checklist) |
| [../plans/fccm-2027-plan.md](../plans/fccm-2027-plan.md) | FCCM 2027 full-paper plan and cloud briefs (§12) |
| [specs/S0-oracle.md](specs/S0-oracle.md) | Independent S0 checkpoint decode, Q16/RTL reference, transaction scoreboard (`eval/s0_oracle.py`, Brief C2) |

The repo [../README.md](../README.md) holds the full measured-results table and the reproduction commands. Numbers there and in the flow docs are the source of truth; other docs link rather than copy.
