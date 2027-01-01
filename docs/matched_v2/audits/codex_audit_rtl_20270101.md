# WP02 adversarial RTL audit · 2027-01-01

**Block full S0 sign-off.** The single response slot and ROM replay survived the stall tests. I found two counterexamples to the [S0 candidate contract](audit-rtl/docs/specs/S0-experiment-spec.md). A stored fault never gets an identifiable error response, even on an idle interface. A partial final word returns an ordinary numerical result. Only the first affects the supported geometries, and it needs corrupt data. I also reproduced an internal out-of-range read and an integration-dependent combinational loop.

Audited [matched_weight_unit.sv](audit-rtl/fpga/matched_v2/rtl/matched_weight_unit.sv) at `5ac4cf63f32954251e6b462a64df86587f4fdaa5` in the detached `audit-rtl` worktree, identical commit to `codex/wp02-single-slot`. Read the [area](audit-rtl/docs/matched_v2/codex_wp02_area_review.md) and [skid](audit-rtl/docs/matched_v2/codex_wp02_skid_review.md) reviews. No changes to the DUT, generators or existing tests. No commit.

## 1. Fatal notification is missing · formal counterexample and simulation

[S0 §3.7](audit-rtl/docs/specs/S0-experiment-spec.md#37-request-errors-and-fatal-stored-data-errors) calls for an identifiable fatal error response when ordering permits. Start empty, keep the sink ready, issue exactly one request. No older beat could prevent an error response. `fatal_error` is a global sticky bit with no tag. The only path to `rsp_error` is an illegal **address**.

[P3 LUTRAM witness](audit-rtl/runs/rtl_audit/edge/fault.vcd) with depth 5, address width 3 and hex words `01 02 24 30 19`. Word 3 has code `11` in lane 2. Rows use values immediately before a rising edge. Edge 0 resets the unit. A request accepted at edge 1 would ordinarily become visible just after edge 7 and transfer at edge 8.

| Edge | Request valid / ready | Response valid / ready | Fatal | Observation |
|---|---|---|---|---|
| 1 | 1 / 1 | 0 / 1 | 0 | Accept tag BEEF, address 3 |
| 2–5 | 0 / 1 | 0 / 1 | 0 | Read at 3, raw word 0x30 at 4 |
| 6 | 0 / 1 | 0 / 1 | 0 | MAC input valid. Detection latches fatal on this edge |
| 7 | 0 / 0 | 0 / 1 | 1 | MAC output valid, response slot empty |
| 8–9 | 0 / 0 | 0 / 1 | 1 | No error, no BEEF, no transfer |

The deadline assertion fails at SMT step 9 (sample at age 8). The stronger failure follows from lines 95, 147–149, 167–187 and 250–251. Detection uses the same advancing edge as the MAC. On every subsequent edge fatal forces advance low and prevents loading valid into the free slot. No wait duration can recover BEEF. No corrupted numerical beat escaped. The MAC does run internally on the bad word. The affected and younger work stays frozen until reset.

**Production-width reproduction.** [Icarus](audit-rtl/runs/rtl_audit/corner.sv) with P8, depth 2048 and both LUTRAM and BRAM, replacing only word 2047 in a private T16 copy with 0xC001. Same BEEF request at edge 1, fatal by 7, no response through 14, reset at 15, good request at 16 transfers at 23. The stock images were left intact.

**Fix direction.** Preserve the faulting tag and metadata, suppress its MAC result and send one zero-data fatal error with a distinct code after any older beat drains. Keep admission closed and cancel younger work. The fault notification must be able to advance while normal computation is halted. Document which requests are canceled, including an acceptance on the detection edge.

### Ready transitions at detection · simulated

These separate [Verilator traces](logs/auditrtl_sim.log) use the P3 fault fixture. `fatal_error` can coexist with a **good older response**. Treating that beat's tag as the fault identity is wrong.

| Edge | Pre-edge situation | Outcome |
|---|---|---|
| 15, 16, 21 | A0 good, A1 corrupt. Ready falls at 21 with an empty slot | A6 is accepted at 21. After 21 fatal and valid are both high with good tag A0, error 0 |
| 22–24 | Ready 0, 0, 1 | A0 holds, transfers once at 24. A1 never appears |
| 29–31 | A0, A1 good, A2 corrupt | Two older responses precede the fault |
| 36 | A0 blocked, A7 offered, A2 at detector | No advance, no detection, no A7 acceptance |
| 37 | Ready rises | A0 transfers and A7 is accepted. Fatal rises, A1 fills the slot |
| 38–40 | Ready 0, 0, 1 | A1 remains stable and transfers once at 40. A2 through A7 produce nothing |

A sink that stops draining solely because fatal is high can strand the last good beat. Either allow that drain or explicitly reset. See also the global fatal handling in [the oracle](audit-rtl/eval/matched_v2/oracle/scoreboard.py#L53).

## 2. Partial final word passes as legal · simulated counterexample

[S0 §3.2](audit-rtl/docs/specs/S0-experiment-spec.md#32-aligned-access-family-a) allocates ceil(N/P) physical words but allows only floor(N/P) full words. Lines 47–50 compare against physical depth alone. [Icarus test](audit-rtl/runs/rtl_audit/tail.sv), both RAM families, final word padded with zeros except lane 0 = +1, activation +7.

| P | N | Depth / address bits | Last full address | Partial address accepted |
|---:|---:|---:|---:|---:|
| 3 | 16,384 | 5,462 / 13 | 5,460 | 5,461 |
| 8 | 16,383 | 2,048 / 11 | 2,046 | 2,047 |

At edges 1 and 2 accept CA01 (last full) and CA02 (partial). At 8 CA01 returns −7. At 9–10 CA02 is stalled, then at 11 it transfers with trits 1, lane 0 = +7, error 0, code 0 and diagnostic 0. Expected a tagged zero-data error and sticky diagnostic. [Trace](logs/auditrtl_tails.log). Use a sufficiently wide full-word bound and check parameter consistency. The WP02 generator restricts P to 8/16/32/64 and N to 16,384, so this is a parameterized RTL defect outside the standard matrix. P3 with N=15 passed the ordinary lane and address checks.

## 3. Illegal reads reach memory · simulated internal hazard

[Four-state probe](audit-rtl/runs/rtl_audit/internal.sv), P8, depth 1000, width 10, BRAM and LUTRAM. Accept addresses 999, 1000, 1023, 0 on edges 1–4. The enabled reads on edges 3–6 produce `1264, xxxx, xxxx, 58a6` respectively. The errors still retire in order. Tag 2 holds on edges 9–11 and transfers at 12, tag 3 at 13 and good tag 4 at 14. Both errors have code 1 and zero data. [Trace](logs/auditrtl_probe.log).

Lines 98–102 drive the illegal address whenever the stage is valid. [Storage lines 31 and 68](audit-rtl/fpga/matched_v2/rtl/matched_weight_storage.sv#L31) index beyond the declared array. The error bypass masked the unknowns at the interface. Disable RAM reads for request errors and select a safe address on both launch and replay for free-running readers. Keep the error metadata moving.

## 4. Ready and valid audit

**Structural, T16 P8 LOGIC.** Lines 95–96 implement `req_ready = rst_n && !fatal_error && (!rsp_valid || rsp_ready)`. It is combinational across the unit. S0 §3.5 explicitly permits this. A strict no-combinational-path AXI boundary needs isolation. A producer waiting for ready to assert valid also violates the usual source rule.

[Yosys SCC check](audit-rtl/runs/rtl_audit/closed.sv) with `req_valid = have && req_ready` found **zero** combinational loops with independent sink readiness. Request valid reaches registered state only. With `rsp_ready = sink && req_valid`, Yosys found **one** loop. For a full slot, reset released, no fatal and have = sink = 1, both all-zero and all-one handshake levels satisfy the equations. The zero solution can deadlock. Break the return path or register backpressure with adequate buffering. [Structural log](logs/auditrtl_loop.log). The generated OOC top ties ready high and cannot test this integration risk.

The table covers all eight normal pre-edge combinations. A slash separates the cases req_valid = 0 / 1. “Due” means an older completion, including an ordered address error.

| rsp_valid | rsp_ready | req_ready | Request action for 0 / 1 | Response action |
|---:|---:|---:|---|---|
| 0 | 0 | 1 | bubble / accept | Load if due, no transfer |
| 0 | 1 | 1 | bubble / accept | Load if due, no transfer |
| 1 | 0 | 0 | ignore / ignore | Hold slot, MAC and metadata, replay s2 or disable RAM |
| 1 | 1 | 1 | bubble / accept | Retire once, replace if due, else clear |

- **Fatal already high.** Request ready stays low for all inputs. An empty slot stays empty. A valid slot holds while blocked and clears on its first transfer. A new fatal cannot be detected while a valid response is blocked.
- **Reset.** Active-low synchronous reset wins even during a stall or potential transfer. Ready drops immediately, a previously valid response can remain visible until the edge, and S0 counts neither transfer during reset. A pulse missing the rising edge will not flush the unit.
- **Illegal during stall.** No diagnostic or ownership change until acceptance. Consecutive accepted illegal requests produce separate ordered tagged errors. Later legal requests proceed despite sticky diagnostic. The depth-1000 run included 40,188 blocked illegal offers and 9,090 adjacent illegal accepts.
- **Withdrawn or changed request.** Deliberately hostile source behavior. No phantom acceptance, valid drop or payload change observed. A correct producer must hold the request through acceptance. The checker allows the source to violate that rule.
- **Address boundaries.** P1 depth 1 with one address bit returned +128 for −128 × −1 at address 0 and an error at 1. All production addresses were exercised, including 1023/1024 across LOGIC banks. With 11 bits at depth 2048 or 8 bits at 256 the first illegal address truncates to zero upstream. Check before narrowing. Non-power-of-two depths can encode illegal addresses even with minimum width.

## 5. Evidence and limits

### Formal

No `sby`, `yosys-smtbmc`, `z3` or `boolector` on the initial PATH. Used cached Yosys 0.72+post, its Python `yosys-smtbmc` and a private Debian Z3 4.13.3 binary verified against the local package index. Bounded model checking only. Depth is SMT steps including initialization, indexed from 0. Clocked checks lowered with `async2sync` can report one step after the sampled condition. No induction, fairness assumption or unbounded liveness claim.

| Evidence | Configuration | Depth | Result |
|---|---|---:|---|
| Formal-proved, bounded | [T16 P8, actual two-bank LOGIC](audit-rtl/runs/rtl_audit/hold.sv) | 20 | [Pass](logs/auditrtl_hold.log). Ready equation, reset clears valid and sticky flags, no valid drop and all 327 response bits stable across stalls. Two consecutive blocked cycles covered at step 10 |
| Formal-proved, bounded | [P3 depth 5 LUTRAM](audit-rtl/runs/rtl_audit/props.sv) | 16 | [Pass](logs/auditrtl_formal3.log). Full comparison to the reference below. Covers for held error and held older beat during fatal reached at step 9 |
| Formal-proved, bounded | [P3 depth 5 LOGIC](audit-rtl/runs/rtl_audit/edge/reader.sv), generated via low-level case-ROM emitter | 14 | [Pass](logs/auditrtl_replay.log). Same full comparison including replay |
| Formal counterexample | P3 LUTRAM, one bad request, always ready | 10 | [Fail at step 9](logs/auditrtl_formal3.log). Missing fatal response, §1 |
| Formal negative control | P3 LOGIC, private copy with only replay removed | 14 | [Fail at step 13](audit-rtl/runs/rtl_audit/edge/mutant.vcd). At step 8 word 2 owns 0x24 but stalled read takes word 3. Raw data becomes 0x30 at 9, causing early fatal |

Apart from initial synchronous reset, the ordinary formal runs allow arbitrary reset, request bus, valid and ready every step. The P3 reference computes expected values from the five known words at acceptance, moves a seven-position history on advances, and checks validity, first/last, tag, trits, both partial buses, error/code and both sticky flags. Its **cancellation model explicitly matches the observed fatal behavior**. It checks older-beat integrity and suppression of faulted/younger output. The separate BEEF assertion checks the missing S0 notification. An initial checker error omitted −1 in the top lane. The corrected model includes it. Yosys warns about undriven s0 trit bits, which are overwritten from the read result at capture.

### Simulated

[Independent C++ monitor](audit-rtl/runs/rtl_audit/monitor.cpp), Verilator 5.032. Each row includes 1,000,000 randomized cycles plus directed testing and drain. Direct unit ports, behavioral INIT models, no Python scoreboard. The monitor settles inputs low, samples both handshakes before the edge, queues accepted requests by due advancing edge and compares every visible field every cycle including holds. It derives all signed products from hex lanes, checks IP zero and verifies exact occupancy timing. Each row hit all eight handshake combinations, an 8,192-request continuous run with alternating −128/+127, every good address, reset under stall, s2 valid with s1 empty under stall and withdrawn offers. Deterministic seeds use `101 + 100 × FAMILY + P`.

| Image / family | P / depth | Cycles | Accepted | Retired | Reset flushed | Fatal canceled incl. fault | Blocked response cycles |
|---|---|---:|---:|---:|---:|---:|---:|
| T16 LUTRAM | 8 / 2048 | 1,008,217 | 555,229 | 543,679 | 11,550 | 0 | 333,548 |
| T16 BRAM | 8 / 2048 | 1,008,217 | 554,535 | 543,431 | 11,104 | 0 | 334,280 |
| T16 INIT-P | 8 / 2048 | 1,008,217 | 554,337 | 543,118 | 11,219 | 0 | 334,021 |
| T16 INIT-S | 8 / 2048 | 1,008,217 | 554,727 | 542,951 | 11,776 | 0 | 333,361 |
| T16 LOGIC | 8 / 2048 | 1,008,217 | 554,094 | 542,899 | 11,195 | 0 | 334,436 |
| PR16 LOGIC | 64 / 256 | 1,008,217 | 554,013 | 543,322 | 10,691 | 0 | 334,775 |
| Synthetic LUTRAM | 3 / 5 | 1,008,382 | 485,799 | 312,125 | 12,198 | 161,476 | 197,806 |
| T16 prefix BRAM | 8 / 1000 | 1,008,340 | 553,985 | 542,553 | 11,432 | 0 | 334,674 |

[Eight rows](logs/auditrtl_sim.log), 8,066,024 simulated clocks, 4,114,078 response transfers, 91,165 reset flushes and 161,476 fatal cancellations account for all 4,366,719 accepted requests. Zero unexpected mismatches under the cancellation model. On the six stock cells alone, 2,004,421 blocked response cycles, 287,090 with s2 occupied and s1 empty, 3,878 resets with the output blocked and 52,182 withdrawn offers while still blocked. The directed S0 failures above stand independently. Icarus 12.0 supplied the four-state and width-edge probes.

### Generated sources

**20/20 pairs passed** across all five families and P8/16/32/64. [Fresh separate directories](audit-rtl/runs/rtl_audit/generate.py) for 40 cells gave the WP01 packed OP digests for every cell. LOGIC bank files reassembled correctly. Separate output roots make absolute `$readmemh` paths and manifest paths differ. [Second run at identical paths](audit-rtl/runs/rtl_audit/samepath.py) removed that ambiguity. Compared all emitted SV/SVH, including unused readers, all hex files and the synthesis manifest. Masked only 16 hex digits inside 64-bit INIT literals and the hex payload digits. No remaining differences, including defines, tops, filenames, sizes of hex fields, LOGIC source and manifests. Image identity and digests in `cell_meta.json` are metadata, excluded. [Separate-path results](logs/auditrtl_gen.log) and [same-path results](logs/auditrtl_samepath.log). This does not establish post-synthesis equivalence or timing.

### Reproduction

Local [harness directory](audit-rtl/runs/rtl_audit/) and [run ledger](audit-rtl/docs/fpga-flow.md#wp02-adversarial-audit-2027-01-01). From that directory the saved binaries run in their cell directories with `bash sim`. `bash corner`, `bash probe` and `bash tailtest` repeat the Icarus probes. The tail test prints failed requirements while completing all four cases. `bash checkloop` repeats the loop test. `bash formal`, `bash replay` and `bash hold` run the formal harnesses with the cached tools. Use the local `./launch NAME bash SCRIPT` wrapper for detached timed execution and the pinned Python dependencies. The fatal assertion and replay mutation are intentional failing subtests. Inspect the traces and solver status, not just shell exit codes. No route, netlist simulation or board qualification performed in this audit.
