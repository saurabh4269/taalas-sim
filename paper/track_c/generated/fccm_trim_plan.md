# FCCM 2027 long-paper trim plan (8-page body)

**Status:** planning only — B2Q geometry-reuse prospective scored (#144 @ `8911dea`); manuscript § added on #178. Full page trim still pending owner approval.

**measured_ci baseline:** anon PDF on `23c450c` — **11** total pages, **10** body (`\label{lastbodypage}`), **~2** reference pages; **body overflow +2** vs FCCM limit ([CFP](https://www.fccm.org/call-for-papers-2027/): long **≤8 pages excluding references**).

**Target:** **8.0** body pages (figures/tables **inside** section budgets below). References stay outside the 8-page cap (uncapped by CFP).

Claim authority: `paper/track_c/generated/track_c_claim_register_20270101.{md,json}` and `docs/matched_v2/audits/codex_audit_receipts_20270101.md`.

---

## Section-by-section page budget

| Block | Pages | Maps to current `main.tex` | In-body keep (compressed) |
|------|------:|----------------------------|---------------------------|
| **Intro + contributions** | **1.0** | `\S` Introduction, abstract pointers | One-paragraph problem; **4** contribution bullets → **3**; historical linear-layout label; no matched-functional framing; pointer to audit artifact. |
| **Background + related (compressed)** | **1.0** | `\S` Background (immutable, families, positioning) + slim related | Family list as **one** tight table or inline enum; drop legacy LUT arm prose; **merge** `fccm_related_work.tex` highlights into background (full cites → artifact bib note). |
| **Method + matched design** | **1.5** | `\S` Predictive model, `\S` Automatic storage mapper, **half** of `\S` Experimental setup | Ridge v2_selected recipe (64-row pool, 6 features) as **equations + 1 row** feature table; mapper objective ($\mathrm{DF}_{\max}$, bounded loss) **half column**; OOC macro + partitions **half column**; receipt schema one sentence. **Omit** pending `\todo{}` block or one-line footnote. |
| **Evaluation** | **3.0** | `\S` Results (census, crossover fig, tournament, MAE, T16/T32 blind, seed var) | **One** crossover/mechanism figure (in-column). Tournament: **summary table only** (9 scenarios × key comparators). MAE: **one** combined blind table (T2 selected + LOO one-liner each direction). T16: **one** fmax column or single row ($P{=}64$ INIT-S vs BRAM). T32: MAE row + **90/75/74/59** denominator line. PR16: **one** MAE sentence if B2Q still in flux. Seed-variance: **figure OR table**, not both. |
| **Limitations + audit** | **0.75** | `\S` Threats to validity, `\input{evidence_audit_retractions}`, LOGIC/func-equiv **paragraphs** | Threats as **tight itemize** (~6 bullets). Audit: **5-line** withdrawal list + cite artifact register. LOGIC exclusion: **3 sentences** + cite sensitivity table in artifact. **Placeholder** negative result (below) ≤ **4 sentences**. |
| **Conclusion** | **0.25** | `\S` Conclusion | **Single** short paragraph: characterization + predictor + tournament null result; no new numbers. |
| **Figures inside budgets** | (included) | `fig:track-c-crossover`, seed-variance, optional pareto | At most **2** full-width figures in evaluation; mechanism/crossover may share a panel. |

**Not in 8-page body (move to artifact or drop from PDF build):**

- `\S` Related work as standalone chapter → **artifact appendix** (full `paper/sections/fccm_related_work.tex` + additions).
- `\label{sec:evidence-audit}` long prose → **artifact** (full retraction narrative).
- `\S\ref{sec:logic-exclusion}` tables → **artifact** (`table_logic_exclusion_sensitivity`, func-equiv **coverage** table).
- Tournament **populations** narrative table (`table_tournament_populations.tex`) → **artifact**.
- Per-scenario regret / WTL / physical-clamp tables → **artifact** (`table_tournament_scenarios`, `table_tournament_wtl_bram`, `table_tournament_physical_clamp`).
- T16 blind extrapolation **full** table, init sensitivity sidecars, prospective sensitivity JSON → **artifact**.
- Reservation / mechanism **full** tables if not cited in one sentence → **artifact** or single figure only.

---

## Anonymised artifact appendix (HotCRP supplemental / export bundle)

Ship with anon export (`tools/make_anon_export.sh`) as **non-submission** PDF or README-linked `generated/` bundle:

| Artifact | Path | Purpose |
|----------|------|---------|
| Full Codex audit + pins | `docs/matched_v2/audits/codex_audit_receipts_20270101.md`, `receipts/` | Withdrawal receipts and pins |
| Claim register (surviving + withdrawn) | `generated/track_c_claim_register_20270101.{md,json}` | Traceability |
| Tournament populations & WTL | `generated/table_tournament_populations.tex`, `table_tournament_wtl_bram.tex`, … | Denominators and comparator detail |
| Logic / func-equiv sensitivity | `generated/table_logic_exclusion_sensitivity.tex`, `table_functional_equivalence_coverage.tex` | O-01 and coverage inventory |
| LOO / sidecar scores | `generated/loo_image_size_cv.json`, `*_sensitivity_*.md` | Honest extrapolation detail |
| Prospective / PR16 scoring | `generated/prospective_v1_score.md` (update when B2Q rerun lands) | Frozen prospective receipts |
| FCCM page budget history | `generated/fccm_page_budget_report.md`, this file | Gate and trim audit trail |

Anon PDF body cites artifact as: “supplementary tables and audit register in anonymised export.”

---

## Compression tactics (when trim is allowed)

1. **Abstract:** Cap at ~180 words; move T32/T16 numeric laundry to evaluation § or artifact table.
2. **Duplicate denominators:** State **90/75/74/59** and **12/9** tournament groups **once** (setup or evaluation), cross-ref elsewhere.
3. **Setup:** Fold tool-flow + OOC macro into **one** subsection; move PILOT7/T2/T16/T32 partition table to artifact.
4. **Results:** Replace seed-10 table with “BRAM wins all listed corners; see artifact Table seed10.”
5. **Typography:** `\footnotesize` for **one** wide tournament table only if it remains in-body; otherwise artifact-only.
6. **Related work:** Already duplicated (background positioning + late `\S` Related work) — **delete late section** first (−~0.5–0.75 page).

**Estimated recovery:** ~2.0–2.5 body pages without removing claims — aligns with current **+2** overflow.

---

## Claims: supported vs retracted (manuscript policy)

### Supported (may appear in 8-page body)

| ID | Short claim | Label |
|----|-------------|--------|
| `t2_blind_mae_selected` | T2 blind MAE 324.9 LUTX / 13.53 MHz (n=30) | projected |
| `loo_t2_to_t16` | T2→T16 LOO fmax MAE 39.42 MHz | projected on measured_eda |
| `loo_t16_to_t2` | T16→T2 LOO fmax MAE 24.42 MHz | projected on measured_eda |
| `t32_blind_mae_59` | T32 blind MAE on 59 scored rows | measured_eda / projected freeze |
| `t32_cohort_accounting` | T32 90/75/74/59 (+15 LOGIC pruned, 15 FREE) | measured_eda |
| `tournament_12_groups` | 12 workload groups, scenario-specific n | measured_eda + modeled |
| `tournament_100mhz_tie` | 100 MHz / 0% BRAM: mapper ties always_bram | measured_eda |
| `t2_dfmax_census_seed7` | T2 seed-7: BRAM every P on DF_max census | measured_eda |
| `t16_holdout_fmax_seed7` | T16 seed-7 fmax grid (historical linear-layout) | measured_eda |
| `pilot7_seed_variance` | PILOT7 seed spread at P∈{8,16,32} | measured_eda |
| `model_bpc_anchor` | S0 BPC 1.57312 (95% CI) | measured_software |
| `pr16_primary_mae` | PR16 primary MAE (pending B2Q rerun confirmation) | measured_eda / preregistered |
| `logic_exclusion_t32` | T32 LOGIC datapath_pruned 15/90 | measured_eda |
| `o01_t16_logic_diagnosis` | T16 LOGIC O-01 diagnosis | measured_eda / simulated |

### Retracted / do not restate (audit register)

| ID | Withdraw |
|----|----------|
| `matched_mac_functional_ranking` | Cross-family functional MAC ranking |
| `only_weight_realization_varies` | “Only weight realization varies” |
| `logic_rearranged_intervention` | LOGIC rearrangement pooled effect |
| `vivado_six_comparisons` | Six Vivado comparisons / 10–10 validation |
| `ext2_patched_verified_reuse` | EXT2 patched-verified reuse **savings** (see new negative result below) |
| `t32_90_90_nextpnr` | “90/90” wording → use stage accounting |
| `t16_never_in_production_fit` | “T16 never in fit” → 15 T16 cal rows in 64-row pool |
| `func_equiv_coverage_yes` | Coverage table as pass verdict |
| `pnr_identical_rerun` | Identical-seed P&R rerun |
| `t16_p16_bram_10_10_generalization` | Broad 10/10 BRAM-wins generalization |

---

## Placeholder: weight-dependent synthesis vs in-place weight swap (unverified)

> **DRAFT — add to Limitations / Threats when verification closes; label `unverified` until receipts land.**

**B2Q packed-triplet prospective (scored):** §`\ref{sec:b2q-geometry-reuse}` / Table `tab:b2q-geometry-reuse` on #178 (eight effective comparisons; not full preregistration).

**Observation (in flight):** **EXT2-style in-place FASM/init patching** intended to reuse placement while swapping weight images **failed** on B2Q for **`init_p` / `lutram` / `bram`** arms: post-patch synthesis and/or legal INIT closure appears **weight-dependent** (synthesis closure tracks coefficient / INIT content, not merely topology).

**Contrast (supported elsewhere on other checkpoints):** **T16→PR16** permutation / matched-geometry reuse under separate verification showed **non-LOGIC BEL/PIP stability** on audited rows (geometry/adjudication receipts; not a universal weight-opaque patch).

**Manuscript stance:** Do **not** claim router reuse or demonstrated implementation-time savings from EXT2 on B2Q until a **weight-opaque** variant is verified (or report this negative result with committed failure receipts). Retained EXT2 receipts are **archived observations** only; withdraw `ext2_patched_verified_reuse` per claim register.

**Receipts to attach when ready:** B2Q EXT2 patch logs, synthesis manifests pre/post patch, and updated `prospective_v1_score` / B2Q cohort JSON (artifact appendix).

---

## Execution checklist (later, not now)

- [ ] Regenerate `fccm_page_budget_report.md` after each trim candidate (`make -C paper/track_c anon && make lint-paper`).
- [ ] Bump claim register if B2Q / weight-opacity story changes surviving claims.
- [ ] Wire artifact appendix in anon export README (no HotCRP submission until owner accepts trim).
- [ ] **No merge** until owner approves trim and prospective B2Q + EXT2 verification settle.