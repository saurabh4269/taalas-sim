# Work item B — Divider and I5 packing factorial

## Purpose and evidence

**R-B1.** Isolate the divider and I5 effects on XC7A200T. Attribute packed
`SLICE_LUTX` cells and available occupied LUT positions and slices to ROM,
selector, divider, datapath and other. Deliver scripts, tests and a deferred
box queue. The builder PR may run only the smoke in R-B17.

- Our repo's archived Yosys 0.62/openXC7 runs report **measured EDA pack counts**
  of 281,221 and 100,787 `SLICE_LUTX` out of 134,600 capacity (208% and 74.9%,
  respectively, using the repo's reported percentages). Both logs counted
  20,480 `LUT6_2` splits. Shared carry S-input LUT duplication fell from 16,895
  to 9. The divider schedule and the tie changed in the same revision.
  [Original pack](../../results/fpga_full_pack.json) ·
  [Sequential pack](../../results/fpga_full_pack_seqdiv.json) ·
  [L-30/L-31/L-39](../lessons-learned.md) · [ADR-034](../decisions.md)
- Our repo's **measured EDA** `rom4` control used Yosys 0.33 and the openXC7
  nextpnr build identified in its receipt. Each tie gave ten packed LUT cells
  and four reported source splits. Physical pairing and the full-chip factor
  effects are **unverified**. [Pack study](../../results/pack_study.json)
- Archive checkpoint identity and effect reproduction are **unverified**.
  Bind new claims to the new input manifests. [Status](../status.md) · [History](../history.md)

## Existing code and deliverables

**R-B2.** Extend `fpga/box_queue/run_pack_matrix.sh`. Keep its corner IDs,
`list`, one-corner entry point, guard, IO pads, XDC and pack-only `--write`.
Replace cached variants and minimal receipts with staged, hashed inputs and
outputs. Replace the wholesale `12ff2f3` RTL swap as specified in R-B8.
[Runner](../../fpga/box_queue/run_pack_matrix.sh)

- Extend `fpga/box_queue/bel.py`. Replace its `LUT6_2`-only filter and
  ambiguous `unique_slice_sites`. Packed leaves can be `SLICE_LUTX`.
  [BEL library](../../fpga/box_queue/bel.py)
- Replace `fpga/box_queue/parse_bel.py` with a CLI over the shared library.
  Its current BEL counter counts constraints as pairs. Fix queue (b)'s CLI
  example, which points at synthesis JSON. [CLI](../../fpga/box_queue/parse_bel.py)
- Reuse `fpga/parse_xilinx_stat.py` for log utilization and split/duplication
  counters. Keep its fit status separate from the nextpnr exit.
  [Pack log reader](../../fpga/parse_xilinx_stat.py#L401)
- Keep `steps.py` for the layer queue and `run_xc7_box.sh` for production.
  Borrow the latter's package-qualified chipdb lookup. Preserve the archived
  pack study. Reuse `rom4.sv` and `write_xdc.py` for control RTL and package pins.
  [Layer steps](../../fpga/box_queue/steps.py) · [Production wrapper](../../fpga/run_xc7_box.sh) · [Pack study](../../fpga/pack_study/)
- Reuse `guard.sh` and `manifest.py`. Extend the manifest with experiment
  hashes. [Guard](../../fpga/box_queue/guard.sh) · [Manifest](../../fpga/box_queue/manifest.py)

## Attribution inputs and provenance

**R-B3.** Ingest the following artifacts for the same corner and seed.

| Artifact | Use |
|---|---|
| Yosys `chip.json`, before nextpnr | Source cell types, INITs, hierarchy, ports, `hdlname`/`src` when exported, and source IDs. BEL/LOC attributes here express constraints. |
| `origin.json`, generated from synth input/output | Exact flattened source ID, category, rule/evidence, and each ROM leaf's INIT and output identities. Keep ambiguous origins explicit. |
| nextpnr `nextpnr.log` | Final pack utilization, split/duplicated carry counters, diagnostics and completion evidence. Verbose lines can support provenance. |
| nextpnr `--pack-only --write packed.json` | Packed cell census, name/type, connectivity, origin hints and any serialized pairing constraints or bound BELs. Most LUTs may have no bound BEL after pack. |
| nextpnr `--write placed.json` or `routed.json` | Optional matched-stage input for actual placement. Prefer the tool's bound `NEXTPNR_BEL`, including tool-version-specific normalized aliases validated against fixtures. |
| Routed FASM, if already available for that exact artifact | Optional physical INIT/feature cross-check using the matching chipdb. Tile features alone carry no source cell identity. |

Accept explicit stage and top. Record unique synth and packed tops. Walk reachable synth instances and census
the actual packed top. Require matching input/pack digests and cells for a
placed/routed join. User BEL constraints, cluster offsets, cell names and FASM
features cannot establish placement. Document observed name, port, BEL and
cluster forms and add a versioned fixture for each supported alias.

**R-B4.** Build the provenance map before asking nextpnr to flatten. Match
exact flattened instance-qualified names first. Normalize Yosys escapes and
hierarchy separators according to the format while retaining raw names. Use
`hdlname`, validated instance paths and source spans when available. Keep
origin evidence as a separate artifact if a tool strips attributes. Current
openXC7 source illustrates renamed primitive types and split descendants
`<leaf>$LUT5` and `<leaf>$LUT6`. Verify the forms against the pinned binary.
Map split outputs to the original O5/O6 via verified names or output connectivity.
Use exact origin/driver and sink-pin matches for generated carry LUTs. Charge a
new feed-through to its consuming carry with an auditable pin match. Charge a
duplicate to that consumer and retain the copied driver's origin separately.
[openXC7 pack implementation](https://github.com/openXC7/nextpnr/blob/main/himbaechel/uarch/xilinx/pack.cc)

- **ROM** covers emitter leaves (`u_w.u_NNN.uNN`, definitions `wmacro_NNN`),
  the proven halves of those leaves, and fixture leaves `rom4_*/u0`–`u3`.
  Require source identity. [Emitter](../../fpga/gen_model.py#L116)
- **Selector** covers leaf-to-macro row selection (`addr[10:5]`), macro-to-port
  selection (`chunk[macro_i]`), and dedicated weight address generation
  ending at `macro_i`/`waddr`. Mark row and macro selector output boundaries
  and use source spans plus connectivity to assign generated mux logic. Shared
  `i`/`j` counters and MAC logic belong to datapath.
- **Divider** covers `u_core.u_div` and `u_core.u_sqrt.u_div` and their
  dedicated operand/start/wait logic. For combo, map the explicit arithmetic
  cones for `quant_one`, `deq_q`, softmax `div_r32`, and the two sqrt
  divisions in the historical implementation. Record division-related register
  and wrapper boundaries. Unrelated sqrt and multiply/accumulate logic is
  datapath. Use span/connectivity evidence for inlined arithmetic.
- **Datapath** covers positively identified remaining core compute, control,
  KV/table logic and registers. **Other** covers known infrastructure such as
  clock, reset, IO, UART and packer constants. Use `other` plus
  `unresolved: true` for absent or conflicting provenance, including logic
  optimized across annotated category boundaries with no unique origin.

Preserve the emitter's leaf `keep` and macro `keep_hierarchy` on both ties.
Use provenance annotations and source maps for new boundaries. Put additional
preservation attributes in an opt-in diagnostic and compare its synth and pack
totals with its primary corner. Keep primary timing and constraints fixed.

## Counting, schema and checks

**R-B5.** Count each packed `SLICE_LUTX` exactly once, including packer-generated
LUTs. Reconcile the sum with final log utilization. Keep synth primitives,
packed LUT cells, mux/carry/FF/DSP/BRAM counts, and physical positions separate.
Record NEXTPNR_BEL such as `SLICE_X2Y3/A6LUT` or its validated tile-prefixed
form as `(slice_name, A, 6)`. Use `(slice_name, A)` for an occupied LUT
position and `slice_name` for a slice containing LUTs. Verify pack splits and
placed pairing separately.

- Count A5LUT/A6LUT together as one physical position. A 5LUT and 6LUT proven
  to derive from the same leaf at that position form one paired source
  primitive. Two halves at different positions form one separated source
  primitive and occupy two positions. Two unrelated LUTs sharing a position
  are counted as shared occupancy without a source pair. One unsplit
  dual-output cell with both outputs and a bound position occupies one
  position. One observed half with its mate absent/unbound leaves source
  pairing unknown unless the artifact proves the other output unused.
- Report verified same-position pack constraints separately as
  `pack_pair_intent`. Leave physical results null when no placement is
  available for a nonempty population. Put partial observed occupancy in a
  separate subsection with its denominator. Report physical totals only when
  binding coverage is complete. Reject duplicate half bindings, overlap with
  an unsplit dual-output occupant, unrecognized bound BELs and inconsistent joins.
- For a shared LUT position give each occupying cell equal weight at that
  position, using one share for an unsplit dual-output cell. For a shared
  slice divide the sum of a category's position shares by the number of
  occupied LUT positions in that slice. Report fractional position and slice
  counts, and whole slices containing each category as a separate
  non-additive view. Include unresolved cells in the `other` shares.
  Fractions across categories must sum to the corresponding totals.

**R-B6.** Implement this parser CLI and schema. Store paths relative to the
receipt's run root or repo, record digests, and write sorted stable JSON
atomically. Keep timestamps and wall/RSS in the run receipt outside the
deterministic parser payload. Sort rule outputs and unresolved IDs. Compute
fractions before rounding the serialized display values.

```bash
python3 fpga/box_queue/parse_bel.py --synth chip.json --origins origin.json \
  --netlist packed.json --log nextpnr.log --stage pack --top chip_top_fpga_io \
  --out attribution.json
```

Use `--stage placed|routed --packed packed.json --require-sites` for the
optional placement analysis. Use `--fasm routed.fasm --chipdb FILE` only for
the routed cross-check. Implement the version 1 fields below.

- `schema_version`, `stage`, `top`, `packed_top`, `status` (`ok`,
  `insufficient_coverage`, `invalid`), `sources` (paths and SHA-256), and
  `evidence` (label, scope and attribution method).
- `counts` with `synth_lut6_2`, `packed_lutx`, `logged_lutx`,
  `lutx_capacity`, `logged_lut6_2_split`, `logged_carry_duplicates`,
  `carry_feedthrough_lutx`, `carry_duplicate_lutx`, `pack_pair_intent`, and
  `resources_by_type` (packed FF, CARRY4, MUXF7/F8, RAMB18/36 and DSP).
  Zero requires an observed empty population. Unknown counters are null.
- `physical` with `lut_positions`, `lut_bearing_slices`,
  `paired_source_leaves`, `separated_source_leaves`,
  `unknown_pair_state_leaves`, `mixed_category_slices` and
  `observed_partial` for available but incomplete placement data. Use null
  for unknown totals. Add `by_category` keyed by the five categories, each
  with `packed_lutx`, `lut_position_share`, `slice_share`,
  `slices_containing_category` and count by provenance rule.
- `coverage` with numerator, denominator and percent for origin, BEL binding
  and ROM source-pair status independently. `unresolved` lists cell IDs,
  type, raw name (nullable) and reason. `diagnostics` records missing fields,
  log/census mismatch and rule conflicts. Create stable synthetic IDs from the
  selected module and list index for unnamed cells. Include them in totals.

Gate category contrasts at a proposed minimum 95% known origin by packed LUT
count per cell. Report per-category lower and upper bounds as
assigned count and assigned count plus all unresolved LUTs, respectively.
Require complete binding for `--require-sites`. Gate
source-pair comparisons on complete pair status for the population claimed.
An explicitly empty top with a matching zero log passes with zero counts and
coverage percentage null (denominator zero). Exit 0 for a valid receipt,
2 for invalid inputs or reconciliation failure, 3 for failed coverage.
Missing, malformed or mismatched required inputs produce a diagnostic and
an invalid receipt when output is writable. Pack exits are recorded by the
runner independently of parser exits.

**R-B7.** Add standard-library unit tests in `eval/test_pack_bel_attribution.py`
and wire them to the existing smoke CI and `make test`. All fixture values
below are our proposed synthetic expectations. Include hand-written JSON and
log fixtures with the following cases.

| Fixture | Expected result |
|---|---|
| One source leaf gives A5LUT and A6LUT in one slice | Two ROM packed cells, one position, one slice, one paired leaf |
| Same source split across A5LUT and B6LUT in one slice | Two ROM packed cells, two positions, one slice, one separated leaf |
| Unsplit dual-output leaf with a single bound A6LUT and both outputs present | One ROM packed cell, one position, one slice, one paired leaf |
| Mixed slice with unrelated ROM A5LUT, selector A6LUT and datapath B6LUT | Three packed cells, two positions, one mixed slice, zero source pairs. Position shares 0.5/0.5/1. Slice shares 0.25/0.25/0.5 |
| Unnamed untagged LUT at A6LUT plus a named ROM LUT at B6LUT | Two cells, two positions, 50% origin coverage, one unresolved other, exit 3 |
| Pack-only two known halves, no bound BEL and a valid pair constraint | Two packed LUT cells, zero bound, one pair intent, physical totals null. Exit 0 without and 3 with `--require-sites` |
| Empty valid top with zero log, versus missing top or empty file | Zero census, null coverage percentages, exit 0 for first. Exit 2 for invalid inputs |
| Carry duplication and feed-through with a verified divider sink | Two added divider LUTs with one of each mechanism. Any unattributed clone enters unresolved |
| Duplicate half binding, wrong log count and ambiguous origin cases | First two exit 2. Ambiguous origin enters unresolved and is coverage-gated |
| Reorder keyed records and rerun identical inputs | Stable counts/diagnostics under reordering, byte-identical output on identical inputs, and stable IDs for a fixed list |

## Factorial design and interpretation

**R-B8.** Lock the current `chip_top_fpga_io`, `chip_core`, XDC, generated
constants and the full TinyStories image for all four factorial cells. Vary
the divider in a patch or parameterized source set for the common baseline.
Use Git object `12ff2f3` as the reference for the combinational arithmetic
and its callers. Reintroduce the historical inlining and only its necessary
changes to divider scheduling in `chip_core.sv` and `q16_sqrt.sv`. Record and
review a generated diff. A whole-file historical swap is a separate historical
reproduction. Preserve signedness, widths, rounding and reachable zero-divisor
behavior. Show equivalence on existing divider vectors and available
token/logit regressions in builder CI before interpreting the hardware counts.
The current sequence uses a shared `q16_div` for quant/dequant/softmax and one
inside sqrt. RTL specifies eight restoring iterations of eight bits following
accepted start for a normal operation, with an early zero-divisor response.
The factor includes sharing and caller schedule, as well as arithmetic.
[Core](../../fpga/rtl/chip_core.sv#L125) · [Divider](../../fpga/rtl/q16_div.sv#L45)

**R-B9.** Vary I5 by driving every ROM leaf from either its macro's kept
`VCC u_vcc` or literal `1'b1`. Remove only the corresponding unused wires
and VCC instances for the literal factor. In each attempt generate immutable
copies from the same image and validate decoded INITs, instance counts, address
and output connections, and the tie at the Yosys-to-nextpnr boundary. Reuse
`fpga/rom_integrity.py` checks with explicit input paths. The full model's
20,480 source LUT6_2 leaves follow from 655,360 trits / 32 (our repo's projected
emitter count). If normalization merges both tie representations, report
that treatment collapse and any observed count contrast as conditional on it.

| Corner | Scope / top | Divider | I5 / weight input |
|---|---|---|---|
| `seq_vcc` | Full IO chip | Restoring | Kept VCC, trained image |
| `seq_literal` | Full IO chip | Restoring | Literal high, same image |
| `combo_vcc` | Full IO chip | Combinational | Kept VCC, same image |
| `combo_literal` | Full IO chip | Combinational | Literal high, same image |
| `rom_vcc` | Full standalone `weight_rom` | N/A | Kept VCC, same image |
| `rom_literal` | Full standalone `weight_rom` | N/A | Literal high, same image |
| `weightless_seq` | Full IO chip | Restoring | `weight_rom_zero.sv`, trit 00 |
| `weightless_combo` | Full IO chip | Combinational | `weight_rom_zero.sv`, trit 00 |

**R-B10.** Use one pinned tool suite per matrix (prefer archived tool versions
if available), one package-qualified FBG676 chipdb, one synthesis recipe and
consistent flags across matched levels. Record binaries, chipdb and file
hashes, exact argv, speed grade, constraint hashes and stage exits. Keep
archives and different tool suites as separate comparisons. Plan seed 1 for
all eight corners. Repeat the matched quartet at seeds 2 and 3 from byte-identical
per-corner synthesis netlists, after seed-1 controls, with one job at a time.
Repeat one paired control at seed 1 to check deterministic packing. These seed
values are proposed settings. Report raw paired outcomes, range, identical
counts when observed, and missing rows. Small n and deterministic pack runs
support descriptive contrasts and limited sensitivity evidence.

**R-B11.** For each completed seed and response `Y` let `SV, SL, CV, CL` be
the four cell values in table order. Report `((CV-SV)+(CL-SL))/2` for combo
minus restoring, `((SV-SL)+(CV-CL))/2` for VCC minus literal, and
`(CV-CL)-(SV-SL)` for interaction. Also report the simple effects and
`CL-SV` as the archive-direction difference. Preserve signs and units.
Primary response is total logged `SLICE_LUTX` with census reconciliation.
Secondary responses are each category's packed cells, ROM split/paired
counts, divider CARRY4 and legalizer LUTs, selector MUXF7/F8, FFs, BRAMs, DSPs,
wall time and peak RSS. Show physical position/slice responses where all
matched cells have bindings. Suppress any contrast with a failed required
gate. For a tool over-cap run, include comparable pack counts only if the
packer completed and exported a matching census. Otherwise mark it censored.

**R-B12.** Gate interpretations with the controls.

- ROM-only must decode to the same weights, preserve the expected full-image
  source leaf count in both ties, and show ROM plus selector with zero
  divider LUTs. Compare bound pair rates or verified pair constraints within
  the run's stage. The small archived fixture gives ten packed cells and four
  split events per tie on the archive tool. Require reproduction only for
  the matching tool/inputs. For a new build require correct functions and a
  reconciled count, then record any changed split or pair behavior. Full-ROM
  equality is an outcome, not a pass condition.
- Constant-trit must keep the IO/top contract, drive code 00 for every
  address, and contain zero trained-ROM leaves or weight storage. Exclusive
  weight selectors should disappear. Record residuals with their evidence.
  A surviving nonempty divider cone for both levels and the direction of its
  contrast are required to corroborate a divider mechanism. If the cone folds
  away or its contrast disagrees, mark that corroboration incomplete and
  report the observed result. Downstream liveness changes confound whole-chip subtraction.

## Deferred box queue and smoke

**R-B13.** Append a Work item B entry to [box-run-queue.md](../box-run-queue.md)
and point the old (b) commands to it. These are target runner interfaces for the
builder. Queue them in a separate worktree after the existing route exits.
Never open, scan, source or write anything inside `runs/fpga/full`. Check
active tool commands and free memory with `free -g`. Reuse the guard, check
canonical paths including symlinks, and hold a box-queue lock from preflight
through receipt. Run one job at a time with `nice -n 19`. The runner must
enforce per-stage GNU timeouts and record attempts with separate
`yosys.exit`, `pack.exit`, and `attribution.exit`, plus GNU time wall/RSS.
Record signal/timeout status, retain completed stages and avoid stale output
reuse. Use `--series` to identify one pinned tool suite and input manifest.

**R-B14.** Queue the following with the proposed caps. Use
`synth_xilinx -top TOP -family xc7` with IO pads, no `-compat-int`, and
version-appropriate scopeinfo flags. Use `fpga/constraints/chip_sbg484.xdc` for
chip corners on the Nexys Video SBG484 box queue (not AC701 `chip.xdc`, whose
U19 ball is missing on SBG484) and `write_xdc.py` for standalone ROM corners
(package CSV must match CHIPDB).
Match `nextpnr-xilinx --chipdb CHIPDB --json chip.json --xdc XDC --seed SEED
--placer static --router router2 --pack-only --write packed.json -v -l nextpnr.log`.
Reserve runner exit 2 for guard or preflight refusal. Record stage exits,
including GNU timeout 124, separately. Retry with a fresh attempt ID.

```bash
series=work_b_primary
queue=fpga/box_queue/run_pack_matrix.sh
free -g
for cell in rom_vcc rom_literal weightless_seq weightless_combo \
            seq_vcc seq_literal combo_vcc combo_literal; do
  nice -n 19 "$queue" "$cell" --series "$series" --seed 1 \
    --attempt base --synth-timeout 60m --pack-timeout 20m
  rc=$?
  if [ "$rc" -eq 2 ]; then break; fi
done
```

Check seed-1 receipts and resolve prerequisites before repeats. Use the
same `series` and `queue` settings for this block.

```bash
nice -n 19 "$queue" rom_vcc --series "$series" --seed 1 \
  --attempt repeat --reuse-synth --synth-timeout 60m --pack-timeout 20m || exit "$?"
for seed in 2 3; do
  for cell in seq_vcc seq_literal combo_vcc combo_literal; do
    nice -n 19 "$queue" "$cell" --series "$series" --seed "$seed" \
      --attempt repeat --reuse-synth --synth-timeout 60m --pack-timeout 20m
    rc=$?
    if [ "$rc" -eq 2 ]; then break 2; fi
  done
done
python3 fpga/box_queue/summarize_pack_matrix.py --series "$series" \
  --out "results/pack_factorial_${series}.json"
```

Save each block as a shell script and detach it with
`setsid nohup bash QUEUE_SCRIPT > QUEUE_LOG 2>&1 &`. Record `$!`. Reuse synthesis
only with matching corner, source, script and tool digests. Time stages with
`/usr/bin/time -v -o STAGE.time timeout -k 30s CAP EXECUTABLE ...`.
Without bindings, physical fields stay **unverified** unless a matching isolated
placement already exists. Any future placement study is separate.

**R-B15.** Write scratch files (`synth.ys`, `chip.json`, `origin.json`,
`packed.json`, stage logs/time/exits and `attribution.json`) under
`runs/box_queue/pack/<series>/<corner>/seed-<seed>/<attempt>/`. Publish
`results/pack_factorial_<series>_<corner>_s<seed>_<attempt>.json` with manifest,
stages, factors, metrics and attribution. The summary receipt holds the
cell table, attempts, contrasts and control checks. Link scratch digests.
Expected runtime classes (**projected**, our repo's prior runs) are seconds
for tiny, minutes for ROM-only/restoring, minutes to tens of minutes for combo.

**R-B16.** Parser and unit tests require no EDA. Record command and distinct
statuses for missing prerequisites, timeout, over-cap and tool failure.
Unobserved metrics are unverified.

**R-B17.** Allowed smoke now is the parser tests and, when the queue guard
allows, one tiny pack-only `rom4` slice per tie, serial and low priority.
Use synthetic INITs and stop at pack. [Control RTL](../../fpga/pack_study/rom4.sv)

```bash
python3 eval/test_pack_bel_attribution.py
nice -n 19 fpga/box_queue/run_pack_matrix.sh smoke --series work_b_smoke \
  --seed 1 --attempt smoke --synth-timeout 60s --pack-timeout 60s
```

The smoke wrapper runs the two ties in sequence and names them `rom4_vcc` and
`rom4_literal` in the same receipt layout. Pass when both packs exit 0, the
LUT census reconciles, provenance clears the same threshold, all four
source leaves per tie map to ROM, and missing BEL data is explicit.
Apply R-B12's historical count check. An active guard leaves smoke unverified.

## Evidence, documentation and builder PR checklist

**R-B18.** Label tool counts and runtime/RSS **measured** at the named EDA
stage, attribution as analysis of those counts, functional simulation
**simulated**, planning estimates **projected** and missing outcomes
**unverified**. Cite our repo, prior repo or paper for each. Pack describes
legalization pressure. Routed timing and board behavior require their own
evidence. Pinned tools, seed, hierarchy and keep attributes affect packing.
Control liveness and fan-out differ from the trained design.

**R-B19.** Builder PR checklist

- [ ] Provide CLI/schema, tests, coverage gates and contrasts. Distinguish
  archive evidence from new receipts and mark heavyweight runs queued.
- [ ] Update [status](../status.md) and its Last updated line and next steps.
  Append to [history](../history.md), record new symptoms/causes/fixes in
  [lessons learned](../lessons-learned.md), and append an ADR at the next free
  number after checking the current target branch.
- [ ] Append the guarded recipes and record any smoke timing, RSS and
  configuration with a receipt link. [Box queue](../box-run-queue.md) · [FPGA flow](../fpga-flow.md)
- [ ] Pass parser and queue/archive tests. Record smoke status and test stale-output protection.

## Phase 1 landed on `main` (partial, ADR-046)

| Requirement | Status |
|---|---|
| R-B8 corner runner (`run_pack_matrix.sh`) | **done** — eight corners + `banklocal_seq_*`; `pack_receipt.py` receipts |
| R-B11 contrasts | **done** — `fpga/box_queue/analyze_pack_factorial.py` (simple effects + interaction) |
| Hierarchy buckets (ROM/selector/divider/datapath/UART/KV) | **partial** — `fpga/box_queue/attribute.py`; path/module rules, not `origin.json` |
| R-B5/R-B6 schema, fractional slice shares, coverage gates | **not done** — target remains sections above |
| `eval/test_pack_bel_attribution.py` | **not done** — use `eval/test_attribute.py` on `fixtures/mini_hier.json` |

Box commands: [box-run-queue.md](../box-run-queue.md) section (b). Analysis after receipts:

```bash
python3 fpga/box_queue/analyze_pack_factorial.py
```
