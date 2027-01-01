# WP02 test infrastructure audit

2027-01-01 · **simulated** · `codex/wp02-single-slot` at `5ac4cf63f32954251e6b462a64df86587f4fdaa5` · isolated worktree `/workspace/taalas-research/audit-tests`

**The corrected matrix passed 40/40 twice, including 120/120 continuous-stress runs per sweep.** Both reported failures arose in the tests. The fixed-ready OOC top limits coverage. A separate DUT concern remains about reporting a fatal stored code. No RTL or generator edits, commits, synthesis, routing or board runs.

## Before and after

T16 and PR16 × P8/16/32/64 × LUTRAM, BRAM, INIT-P, INIT-S and LOGIC. Verilator 5.032, Python 3.13.5, pinned Ankhdjet and `PYTHONHASHSEED=0`. Four workers ran disjoint width/family pairs, serializing both images within each pair. Baseline stages ran independently so a failing stage could not suppress later evidence. Both corrected sweeps ran the actual matrix unittest in 20 such shards. The final run began with previous passing rows on disk. It also required exactly six cycles and logged every seed's counters.

| Check | Before | After |
|---|---:|---:|
| Python randomized stalls | 0/40 passed | 40/40 passed, 10,240 responses |
| Random stream mismatches | 10,760 | 0 |
| Directed burst mismatches | 360, ignored by verdict | 0, gated |
| Address-domain fixture | 2/3 passed | 4/4 passed |
| SV continuous stress, run directly before | 120/120 passed | 120/120 passed |
| Configurations gated on stress if earlier stages pass | 16/40 | 40/40 |
| Distinct ready traces at three seeds, T16 P8 LUTRAM | 1/3 | 3/3 |
| Exhaustive Python oracle | 40/40 passed | 40/40 passed |
| SV exhaustive unit walk | 40 build errors on clean paths, 40/40 passed with parent present | 40/40 passed |
| Latency probes returning six cycles | 460/460 | 460/460 |
| Oracle self-tests | 16/16, including vacuous mutations | 19/19 with specific failure checks |
| Generated OOC tops with a dynamic ready input | 0/40 | 0/40, unchanged |

Each exhaustive walk covers 38,400 words. All final stress runs accepted and drained 128 transfers, totaling 15,360, with zero errors and zero lost pulses. Every cell's Python burst, pending, mismatch and hold-failure counts were zero. The same corrected Python tests also passed 40/40 when given the original random streams, ruling out a favorable seed change.

## Verdicts and minimal reproductions

**L-171 driver and scoreboard — two test bugs.** On T16 P8 INIT-P, reset, set word/tag 0 with activation 1, assert valid, issue two `BEAT 1` commands, drop valid and drain. Both edges accept. Without a new payload the DUT returns tags 0,0 and words `58a6,58a6`. Insert `SETREQ 1 1 2 0 0` between the beats and the same executable returns tags 0,1 and words `58a6,8596`. Independently, give the old scoreboard transactions 0 and 1, accept both before responding, and it flags tag 1 without a DUT. Each old randomized run produced 255 ordering, seven tag and seven payload mismatches. Each directed burst added nine ordering failures.

The driver now changes payload only after acceptance, holds it while blocked and drops valid after the last accept. The scoreboard matches a request against the next scheduled transaction after the accepted prefix. A response must match the oldest accepted tag, trits and activation. Retirement removes that entry only on transfer. A reset clears ownership and replays canceled work while retaining prior failures. The burst now gates success. The live hold probe requires a response and a successful HOLD. First/last and lane 0 are checked on BEAT. The original throughput threshold remains, with an additional request-side check.

**L-172 — fixture bug, plus a separate fatal-reporting concern.** The old last word was `999 × 3 = 0x0bb5`, containing forbidden `11` in lanes 2 and 4. After `RESET`, `REQ 999 1 5 0 1`, `POLL 40` and `PEEK`, there was no response, ready was low and fatal was high. With legal base-three words, word 999 returns `0x1440`. Address 1000 returns a tagged error with zero data, and 999 succeeds next without reset. A separate temporary image restores the corruption and checks suppression of normal output, sticky fatal and reset recovery.

The 40 native cells fill their address buses. To represent the first illegal index, an additional Icarus 12.0 simulation widened only the address parameter by one bit for each cell. All **40/40** passed consecutive last-legal, first-illegal and last-legal transactions with correct tags, zero error payload, error code 1, sticky diagnostic and continued readiness. These are diagnostic variants. The original depth-1000, 10-bit LUTRAM fixture remains a standalone test.

**DUT follow-up.** With no earlier response outstanding, a lone corrupt word produced no tagged fatal response. S0 §3.7 calls for an identifiable fatal error response when the prior sequence permits it. The unit latches fatal and inhibits response loading. The new negative test checks the latch and numerical suppression, without claiming that tagged fatal notification passes. This does not explain a failure on a validly encoded last word. RTL was left untouched.

**SV ready seed — test coverage bug.** A temporary copy printed ready after each random draw. Seeds 41, 7 and 99 changed request data but produced the same 267-bit trace beginning `0000000011111001`. Seeding the process once with `$urandom(SEED)` yielded these results. Repeating 41 reproduced its entire trace.

| Seed | First 16 ready bits | Total draws |
|---:|---|---:|
| 41 | `1011111111000010` | 257 |
| 7 | `1101000010110101` | 227 |
| 99 | `1000000110111101` | 210 |

**Matrix reuse and partial gating — test bugs.** A synthetic prior RAM row with pass strings and handshake v2 caused zero build calls before and one afterward. With other stages stubbed successful, the old matrix invoked stress 48 times and accepted an injected INIT-S failure and uniform seven-cycle latency. The new one made 120 calls and rejected both faults. These are control-flow probes, excluded from simulation pass counts. The matrix clears prior results, regenerates inputs and records only current passes. A separate clean-build error came from a missing parent of Verilator's output directory. Creating it recursively fixed the runner.

**OOC tie-high — synthesis coverage limit.** Every emitted top contains `assign rsp_ready = 1'b1;`. With alternating `stim` in Icarus, each top held the unit's ready input high for all 64 sampled cycles after reset and showed 57 valid cycles. This wrapper cannot exercise backpressure or establish dynamic-ready timing. The cosim and stress benches instantiate the unit independently and drive ready. The generator was left unchanged.

## Diff and verification

- `eval/matched_v2/oracle/{scoreboard.py,test_wp01_oracle.py}` and `qualification/scoreboard_suite.py` track accepted activations, detect unsolicited, duplicate, reordered and missing transfers, and set up real mutation expectations. Layout word 0 is identical in both layouts. Word 1 differs, linear `2865` versus OP `8596`.
- `fpga/matched_v2/sim/{oracle_cosim.py,test_addr_domain.py,test_full_matrix.py,run_verilator.py}` implement the handshake, reset, hold, legal fixture and fresh-matrix changes. Python seed mixing now uses stable image bytes.
- `eval/matched_v2/qualification/continuous_req_stress_tb.sv` seeds ready, compares queued first/last and catches extra responses on an empty queue. The existing full-width arithmetic, trit, tag and lost-pulse checks remain.
- Six one-at-a-time corruptions of real T16 P8 LUTRAM simulator output were rejected, covering a burst-only tag fault and randomized tag, lane-0 MAC, last, error and trit faults. The unmodified control passed. All eight directed scoreboard checks across the four widths passed.
- Repository documentation records the local findings and timings under ADR-128. `git diff --check` passed. No staged changes.

[Final per-cell results](audit-tests/runs/matched_v2/matrix/sim_matrix_results.json) · [Run timings and peak RSS](audit-tests/docs/fpga-flow.md#wp02-tests-2027-01-01) · [Local probes and baseline rows](audit-tests/runs/audit/) · [Local logs](logs/)

For a normal serial rerun from the worktree with dependencies installed, use the following commands.

```bash
export PYTHONHASHSEED=0
python3 eval/matched_v2/oracle/test_wp01_oracle.py
python3 fpga/matched_v2/sim/test_addr_domain.py
python3 fpga/matched_v2/sim/test_full_matrix.py
```
