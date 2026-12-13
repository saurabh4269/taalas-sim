# S0 FCCM 2027 execution amendment (proposed)

**Status:** Proposed numbered amendment to [S0-experiment-spec.md](S0-experiment-spec.md). Requires owner/orchestrator acceptance at **G0** together with (or immediately after) S0.2-reconciled sign-off (**Q21**). Until G0 records acceptance, S0.2-reconciled remains the normative scientific contract; this document is planning and governance only.

**Venue:** IEEE FCCM 2027 long paper (abstract **10 January 2027 AoE**, full paper **17 January 2027 AoE** — verified on [fccm.org](https://www.fccm.org/) 13 Dec 2026). Internal abstract target **8 January 2027 18:00 IST**; internal manuscript target **15 January 2027 18:00 IST** (**projected**).

**Parent plan:** [plans/fccm-2027-plan.md](../../plans/fccm-2027-plan.md) (planning judgments and **projected** capacities, not measurements).

**Repository baseline at amendment draft:** `main` through merge of PR #40 (`6af24f0`), planning anchor `4c14822`.

**Evidence discipline:** Unless a cell is explicitly labelled, counts and dates in this amendment are **projected** schedules, **unverified** live box state, or policy proposals. No experimental observations are established here.

---

## Amendment 1 — Accelerated venue and quality directive

1.1 The primary publication target for the S0 evidence program is **FCCM 2027 long paper** (≤8 pages excluding references, double-blind). The FPL 2027 timeline in [plans/publication-plan-2026-12-12.md](../../plans/publication-plan-2026-12-12.md) is superseded for scheduling only; preregistered thresholds and evidence vocabulary in S0 are unchanged unless a later numbered amendment explicitly revises them.

1.2 The owner directive of 13 December 2026 applies: quality is not traded for deadline adherence. A reduced-evidence or method-focused submission remains a documented fallback (see [fccm-2027-plan.md §9](../../plans/fccm-2027-plan.md)), not an silent scope cut.

---

## Amendment 2 — Repository integration workflow (ADR-026 reconciliation)

2.1 **Permanent branch.** Branch `cursor/ternary-mask-rom-asic-1e3b` MUST be preserved indefinitely. It remains the historical box-integration branch name; it MUST NOT be deleted.

2.2 **Authoritative integration path for FCCM cloud work (proposed G0 acceptance).** Independent cloud assignments MUST:

| Step | Requirement |
|---|---|
| 1 | Branch from current `main`. |
| 2 | Use branch name `cursor/fccm-<slug>` or `cursor/<descriptive-name>-<suffix>` per orchestrator assignment. |
| 3 | Pull `main` before final push. |
| 4 | Open a pull request into `main` (not only into `cursor/ternary-mask-rom-asic-1e3b`). |
| 5 | Merge with a **merge commit** after green CI and required scientific review. |
| 6 | Record the exact merged commit SHA for each experimental **series** identifier in receipts. |

2.3 **ADR-026 historical wording.** ADR-026 (push `cursor/ternary-mask-rom-asic-1e3b` after every change) conflicts with §2.2. Until G0, **both** remain on record: agents MUST follow the stricter interpretation currently written in [AGENTS.md](../../AGENTS.md) for box-facing pushes, while FCCM cloud briefs use §2.2 subject to owner approval (**Q7**, **Q21**).

2.4 **Proposed ADR-054** records this reconciliation if G0 accepts §2.2. ADR-026 text is retained for history.

2.5 **Box checkout rule.** The protected box checkout MUST NOT `git pull`, switch branches, regenerate ROMs, or consume merged `main` commits until the active executor archives the protected attempt and releases the reservation (Amendment 4).

---

## Amendment 3 — Protected implementation reservation and `fpga/` development

3.1 A **protected reservation** freezes, for the designated executor only:

- The box checkout commit and dirty/generated state used for the active attempt.
- Complete input closure (checkpoint, vocabulary, `weights.hex`, constraints, scripts).
- Executable environment versions and chip database identity.
- Writable run directories (`runs/fpga/full/`, queue logs, pid files) and shared status paths.
- The machine-wide heavy-job lock on that host.

3.2 **Conservative rule (in force until G0 accepts §3.3).** [AGENTS.md §What not to do](../../AGENTS.md) item 57 prohibits editing `fpga/` while box place-and-route of the current netlist runs. No executor may treat remote `git` isolation as permission to ignore that text.

3.3 **Proposed isolated-cloud rule (requires G0).** Independent cloud checkouts MAY develop and merge `fpga/` through reviewed PRs into `main` when **all** hold:

- No shared writable filesystem with the protected box checkout.
- No self-hosted runner, deployment hook, or automatic sync that updates the box tree.
- CI runs on GitHub-hosted runners only (verify before each merge wave — [fccm-2027-plan.md §4.4](../../plans/fccm-2027-plan.md)).
- The protected checkout does not pull merged changes until release (§2.5).

3.4 **Provenance.** The executor MUST retain or reconstruct the identities listed in [fccm-2027-plan.md §4.2](../../plans/fccm-2027-plan.md). Missing items are labelled **unverified**; later checkouts MUST NOT invent them.

3.5 **Planning-time protected job (unverified here).** The FCCM plan asserts a Nexys Video `nextpnr-himbaechel` route started 13 Dec 2026 with PID `135601` and 12 GiB cap on pre-fix full-model identity. Checked-in [status.md](../status.md) may differ; schedulers MUST reconcile with the live executor before relying on either source.

---

## Amendment 4 — Memory and execution policy

4.1 **Standard cap.** All new S0 experimental series work units use aggregate process-tree **RSS plus swap** cap **9 GiB** (`9437184` KiB), matching S0 §13.1.

4.2 **Integrated recovery exception (requires owner decision Q1).** Nexys **integrated** placement and routing alone MAY use up to **12 GiB** on an otherwise idle machine that holds the machine-wide lock, only when:

- Owner/orchestrator has recorded written authorization in an ADR or G0 minutes (**not granted** in this draft).
- Treatment identity, stage, host, cap, and receipt limits are frozen before launch.
- A prior 9 GiB **censored** attempt remains in the dataset if it occurred.

The historical pre-fix protected route's existing 12 GiB reservation is grandfathered until archived.

4.3 **Matched treatments.** Additional hosts with more physical RAM MUST NOT silently use a higher cap for one arm of a matched comparison.

4.4 **Executor requirements** (unchanged from S0 §13.3; summarized): one heavy Yosys/ABC/nextpnr job per box; detached `setsid nohup /usr/bin/time -v` on real executables; monitor process group; evidence writer outside kill group; confirm descendants dead before next job.

4.5 **Future supervisor.** Canonical invocation per plan §5.2 uses `fpga/box_queue/s0_supervisor.sh` — **unverified** as implemented; qualify at G1.

---

## Amendment 5 — Parallel implementation on independent hosts

5.1 **Eligibility.** Workloads MAY overlap in wall clock only when:

- Each host has its own machine-wide lock and one heavy job at a time.
- Experimental controls (manifest, toolchain pins, device, caps, receipt schema) are identical across hosts for matched cells.
- Scientific prerequisite gates (G1–G5 as applicable) have passed for that workload class.
- No host inspects or modifies the protected reservation's files.

5.2 **Capacity request (**projected**).** The FCCM plan requests **six additional qualified open-flow implementation slots** by ~17 December 2026, plus a separately qualified Vivado host (W13/W21). Availability is **unverified**; failure triggers deferral policy (Amendment 8).

5.3 **W20 overlap.** After prediction seals (G3) and parallel-core acceptance (G5), eligible W20 mechanism workloads MAY run on external hosts in parallel with integrated W23 work, provided §5.1 holds.

---

## Amendment 6 — Accelerated gate calendar

Gate criteria remain S0 + [fccm-2027-plan.md §8](../../plans/fccm-2027-plan.md). Target dates are **projected**; missing a gate updates forecast only.

| Gate | Target (IST) | Amendment note |
|---|---|---|
| G0 | 13 Dec 2026 | Accept S0.2, this amendment, ownership, Q1–Q21 resolutions |
| G1 | 16 Dec | Protected release + collection infrastructure |
| G2 | 19 Dec | W17 pilot + capacity forecast |
| G3 | 19–20 Dec | Calibration + sealed predictions |
| G4 | 21–22 Dec | D1 physical smoke |
| G5 | 22–23 Dec | Parallel core + width freeze |
| G6 | 28–29 Dec | Qualified integrated images |
| G7 | 1 Jan 2027 | D2 model images for lab |
| G8 | 3 Jan | Board measurement completeness |
| G9 | 4 Jan | Evidence freeze |
| G10 | 7–8 Jan | Abstract |
| G11 | 11–13 Jan | Author approval |
| G12 | 15 Jan | HotCRP submission |

---

## Amendment 7 — Evidence custody, change control, and access

7.1 **Calibration and holdout.** No external implementation of a held-out configuration before the relevant open-flow prediction seal (S0 E12, §8.9). Vivado cohorts follow the same boundary.

7.2 **Custodian.** Evidence archive location, retention, timestamp service, and custodian identity require owner decisions **Q10**, **Q19** — **not granted** here.

7.3 **Scientific change control.** Preregistered thresholds, partition manifests, and hypothesis endpoints change only through numbered amendment + dated history entry + orchestrator approval. Urgent safety fixes (programming gate, volatile-only board) may land without threshold changes.

7.4 **AI-use ledger.** Private ledger per [fccm-2027-plan.md §11.6](../../plans/fccm-2027-plan.md); not stored in git.

---

## Amendment 8 — Scope deferral and fallback

8.1 If capacity or hardware gates fail, apply S0 §13.8 ordered deferrals without retroactive cap selection.

8.2 Venue shift toward FPT 2027 or TRETS requires owner authorization (**Q11**) after G4–G5 material failure.

---

## Amendment 9 — Documentation integration

Upon G0 acceptance, maintain:

- [docs/fccm-dashboard.md](../fccm-dashboard.md) — daily orchestration (two reviews ~09:00 and ~21:00 IST).
- [docs/status.md](../status.md) — `Last updated` and gate forecast.
- [docs/history.md](../history.md) — append-only dated entries.
- [docs/decisions.md](../decisions.md) — ADRs for accepted policy changes.

---

## Appendix A — S0 Appendix R Q1–Q21 tracking checklist

Statuses: **Pending** (no owner record), **Proposed** (executor recommendation only), **Granted** / **Denied** (owner/orchestrator only — none recorded in this draft).

| ID | Topic | Named owner lane | Gate / date dependency | Status | Proposed position (not approval) |
|---|---|---|---|---|---|
| Q1 | 12 GiB integrated P&R on idle locked box | Owner / W00 orchestrator | Before recovery cohort | **Pending** | Keep 9 GiB unless owner signs narrow exception (ADR-051) |
| Q2 | Early Nexys smoke session (three clock rungs) | Owner + lab / W24–W26 | Gate C / before bulk integrated | **Pending** | Schedule before 19 Jan **projected** |
| Q3 | Board loan or 4–6 h measurement + recovery visit | Owner / professor | G3–G4 | **Pending** | Reserve full W26 protocol + backup |
| Q4 | 25 → 20 → 12.5 MHz ladder publication | Owner / W00 | G0 | **Pending** | Accept all cohorts; report actual f prominently |
| Q5 | Vivado host, edition, reserved throughput | Owner + admin / W13 | G2 | **Pending** | Qualify by measured daily throughput |
| Q6 | 12 V DC analyzer resolution gate | Owner + lab / W26 | Before lab booking | **Pending** | Block between-family energy claims until gate passes |
| Q7 | Permanent branch vs direct `main` PRs | Owner / W00 | Before first integration | **Pending** | Preserve branch; adopt §2.2 for cloud FCCM work |
| Q8 | Separate parallel quant/dequant series | Owner / W04 | Gate C or extension | **Pending** | Keep sequential division primary |
| Q9 | Ordered deferral policy §13.8 | Owner / W00 | G0 | **Pending** | Accept S0 deferrals unchanged |
| Q10 | Durable evidence archive | Owner + custodian / W10 | Gate A | **Pending** | Off-box immutable archive + hash bundles |
| Q11 | FPT/TRETS fallback if G4–G5 fail | Owner | G4–G5 | **Pending** | Preserve evidence standards |
| Q12 | Nexys model, PCB rev, FPGA marking | Lab / W24 | Before D1 | **Pending** | **unverified** — collect before smoke |
| Q13 | Volatile SRAM programming authorization | Owner + lab / W02 | Before D1 | **Pending** | Brief B implements gate; owner must authorize |
| Q14 | Connectors, supply, measurement topology | Lab / W26 | Before W26 | **Pending** | **unverified** |
| Q15 | Frequency counter / scope for clock check | Lab / W24 | Before D1 | **Pending** | **unverified** |
| Q16 | Additional implementation host or funding | Owner | W17 forecast | **Pending** | Request per Amendment 5 |
| Q17 | Latent QAT / training manifests outside repo | Owner / W11 | W11 | **Pending** | Document gaps as **unverified** |
| Q18 | Redistribution permission for artifacts | Owner | W27 | **Pending** | Required for anonymous bundle |
| Q19 | Timestamp service + evidence custodian | Owner / W18 | Before W18 | **Pending** | Independent seal without source leak |
| Q20 | Author list, conflicts, submission auth | Owner | G6 | **Pending** | **unverified** |
| Q21 | **G0: Accept S0.2-reconciled as research contract** | Owner / orchestrator | **G0** | **Pending** | Required before implementation series IDs |

---

## Appendix B — Cross-reference integrity

Verified at amendment draft time (paths exist on `main`):

| Path | Role |
|---|---|
| [docs/specs/S0-experiment-spec.md](S0-experiment-spec.md) | Normative contract |
| [docs/specs/S0-claude-review.md](S0-claude-review.md) | Independent review |
| [plans/fccm-2027-plan.md](../../plans/fccm-2027-plan.md) | Accelerated plan |
| [plans/publication-plan-2026-12-12.md](../../plans/publication-plan-2026-12-12.md) | Historical FPL schedule |
| [docs/box-run-queue.md](../box-run-queue.md) | Box driver semantics |
| [docs/fccm-dashboard.md](../fccm-dashboard.md) | Operational dashboard |