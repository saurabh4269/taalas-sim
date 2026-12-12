# FCCM 2027 orchestration dashboard

**Purpose:** Single control surface for W00 gate control, scheduling, and daily reviews (~**09:00** and ~**21:00** IST). Update this file when forecasts or gate states change.

**Planning authority:** [plans/fccm-2027-plan.md](../plans/fccm-2027-plan.md) (**projected** capacities and probabilities, not measurements).

**Scientific contract:** [specs/S0-experiment-spec.md](specs/S0-experiment-spec.md) (S0.2-reconciled, **candidate for G0**).

**Proposed execution amendment:** [specs/S0-fccm-execution.md](specs/S0-fccm-execution.md) (**not accepted** until G0).

**Last updated:** 2026-12-13 (Brief Q / W00–W03 documentation assignment; no EDA, no box access).

---

## Snapshot — four dimensions (2026-12-13)

Evidence labels follow S0 §0.6. Simulation is never called measured.

### Correctness

| Field | State |
|---|---|
| Open P0 implementation defects (Astra review) | Streaming MAC activation delay, BRAM/LUTRAM mapping, volatile programming safety — **unverified** fixes; track Briefs B/C/E |
| Interface / receipt schema | `taalas-experiment-v2` specified in S0 §10; supervisor runner **unverified** on box |
| Functional coverage | Verilator full-model on `main` is **simulated** bit-exact; corrected OP/IP matrix **pending** Brief C |
| Primary checkpoint binding | `ead5edb…` / `weights_hex_sha256` `964fe29f…` per ADR-052 (**measured_software** digests in repo) |
| Recent PRs merged to `main` | #35–#40 (claims, bib, S0 spec, held-out eval, FCCM plan) |
| `fpga/` merge policy | **Frozen** per AGENTS.md:57 until G0 accepts [proposed clarification](../AGENTS.md#proposed-fpga-box-isolation-pending-g0) |

### Scientific evidence

| Field | State |
|---|---|
| G0 S0 + amendment acceptance | **Pending** (Q21) |
| Real INIT-P / INIT-S / aligned BRAM arms | **Not attempted** (W05–W06 / W17) |
| Historical OOC `lut` sweep | Routed receipts exist; arms are **not** verified LUT6_2 INIT (ADR-050) |
| Pack factorial | **Incomplete**; zero valid 2×2 treatment cell |
| Prediction seals | **Not attempted** |
| Model quality E15 vs PR #38 mass eval | PR #38 **measured_software**; E15 protocol **pending** W11 completion |
| Integrated timing-qualified full model | **unverified** |
| Board logits / energy | **unverified** |

### Implementation and hardware

| Field | State |
|---|---|
| Box availability | Assumed up; **not inspected** this assignment |
| Protected Nexys reservation | Plan asserts route PID `135601` (13 Dec); status.md cites driver `978435` (12 Dec) — reconcile with executor (**unverified**) |
| Current job | **unverified** — do not inspect live router from cloud doc assignment |
| Next eligible jobs (after release + G1) | W17 pilot matrix per [fccm-2027-plan.md §5.3](../plans/fccm-2027-plan.md) |
| Memory policy | 9 GiB standard; 12 GiB integrated recovery **not authorized** (Q1); grandfathered protected route may use 12 GiB |
| Clock qualification | Nexys place pre-route `core_clk` ~29.25 MHz (**preroute_estimate**); no **nextpnr_timed** full-model route complete in status |
| Lab readiness | D1 smoke **blocked** on Q12–Q15, Q13, Brief B |

### Publication

| Field | State |
|---|---|
| Manuscript | `paper/main.pdf` exists; Astra review **strong reject** baseline 12 Dec; Brief A merged |
| Evidence-linked claims | Audit ongoing; storage crossover claims withdrawn |
| Page budget | FCCM long ≤8 pp excl. references |
| Reproduction / artifact | ADR-047 scaffolding; full S0 artifact **pending** |
| Anonymity | Not started (W27) |
| Owner decisions outstanding | Q1–Q21 (see [S0-fccm-execution.md Appendix A](specs/S0-fccm-execution.md#appendix-a--s0-appendix-r-q1q21-tracking-checklist)) |
| Official deadlines | Abstract 10 Jan 2027 AoE; paper 17 Jan 2027 AoE |
| Internal deadlines (**projected**) | Abstract 8 Jan; manuscript 15 Jan |

---

## Gate forecast (projected IST targets)

| Gate | Target | Forecast readiness (13 Dec) | Blocker summary |
|---|---|---|---|
| G0 | 13 Dec | **At risk** — Q21 + amendment unsigned | Owner/orchestrator session |
| G1 | 16 Dec | **Blocked** on protected release + RTL fixes | Briefs B/C/D/E |
| G2 | 19 Dec | **Blocked** on W17 + host capacity | Q5, Q16 |
| G3 | 19–20 Dec | **Not started** | W18 infrastructure |
| G4 | 21–22 Dec | **Not started** | Q2–Q3, D1 |
| G5 | 22–23 Dec | **Not started** | Parallel MAC + oracle |
| G6 | 28–29 Dec | **Not started** | Integrated queue + caps |
| G7 | 1 Jan | **Not started** | G6 + D2 |
| G8 | 3 Jan | **Not started** | Lab W26 |
| G9 | 4 Jan | **Not started** | — |
| G10 | 7–8 Jan | **Not started** | G9 |
| G11 | 11–13 Jan | **Not started** | Q20 |
| G12 | 15 Jan | **Not started** | G11 |

**Forecast note:** Without six additional open-flow slots and Vivado by ~17 Dec (**unverified**), G6–G9 slip per [fccm-2027-plan.md §1.2](../plans/fccm-2027-plan.md). Updating any gate date requires orchestrator decision.

---

## Capacity forecast (projected hours, not measured)

| Lane | Nominal serial need (plan §1.2) | Calendar to 15 Jan 18:00 IST | Comment |
|---|---:|---:|---|
| W17 pilot | 24–48 h | Overlaps if extra hosts | Starts after G1 |
| W18 OOC aligned | 22.9 h nominal | Needs parallelism | 549 slots × 150 s **projected** |
| W19 factorial | 11.3 h max | Box or host | Historical failures not counted |
| W20 mechanisms | 219.3 h nominal | **Exceeds** serial calendar | Requires Amendment 5 hosts |
| W23 integrated | up to 518 h | **Exceeds** serial calendar | Clock fallbacks add ~168 h each |
| W25 qualification | 24–72 h | After W23 | **projected** |

**Orchestrator action:** Request Q16 capacity on 13 Dec; qualify hosts 17–19 Dec with **measured_eda** pilot timings or mark forecast **unverified**.

---

## Work-package owners (accelerated lane map)

Abbreviated from [fccm-2027-plan.md §4.5](../plans/fccm-2027-plan.md). Named humans are owner/orchestrator unless a cloud brief assigns an agent.

| Package | Owner lane | Cloud brief (if any) | Gate deps |
|---|---|---|---|
| W00 | Orchestrator | Brief Q (this dashboard) | G0 |
| W02 | Cloud | Brief B | G4, D1 |
| W03 | Codex + Claude + owner | S0 + amendment | G0 |
| W04 | Cloud | Brief C / C2 | G1 |
| W05–W09 | Cloud | Briefs D–G | G1–G2 |
| W11 | Cloud | Brief J (partial) / E15 | G0 |
| W13 | Cloud | Vivado scripts | G2, Q5 |
| W17–W26 | Box + cloud | Plan §5 | G1 onward |

---

## Daily review checklist

**Morning / evening (orchestrator):**

1. Read [status.md](status.md) and update gate forecast if box state changed (**measured** only from executor logs, not from this dashboard).
2. For each open Q1–Q21 item, record owner decision or explicit deferral (do not mark **Granted** without owner text).
3. Confirm no second heavy job on box; memcap policy matches Amendment 4.
4. Scan open PRs for `fpga/` merges during protected route — hold unless G0 accepted §3.3.
5. Update scientific-evidence row: planned vs completed vs censored vs blocked attempts.
6. Publication: manuscript section owners, claim register, page count (**projected** until layout).

---

## Protected reservation log (template)

| Field | Value |
|---|---|
| Reservation ID | `nexys-prefix-2026-12` (**unverified**) |
| Executor | Designated box executor (**unverified** this assignment) |
| Host | Box |
| Device | XC7A200T-1SBG484C (Nexys Video) |
| Synthesis SHA | **unverified** — not equated to `main` |
| Release criteria | Archive + provenance packet + explicit release note in status/history |
| Cloud `fpga/` merges while active | **Disallowed** until G0 §3.3 or route exit |

---

## Links

- [AGENTS.md](../AGENTS.md) — operating rules and proposed FPGA isolation
- [decisions.md](decisions.md) — ADRs
- [box-run-queue.md](box-run-queue.md) — queue semantics
- [history.md](history.md) — dated timeline