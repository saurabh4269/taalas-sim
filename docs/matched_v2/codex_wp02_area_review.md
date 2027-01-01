# WP02 area regression and local fix

2027-01-01 · `wp02-codex` on `1266d14` · uncommitted

**My earlier output skid was expensive. Keep the address replay and delete the spill slot.** On T16 P8 the change takes Yosys from **1,928 to 1,299 LUTs** and **667 to 363 INV**. Disabling replay alone saves **zero LUTs** and breaks stall correctness. The local replacement passed 240/240 stress runs. It reintroduces combinational backpressure, so timing needs a new route.

## Where the routed LUTs went

Published LOGIC core receipts, xc7a200tsbg484-1, 10 ns OOC, seeds 7/13/29. I checked both branches' individual receipts for all 18 old/new pairs. T16 totals below. PR16 has the same deltas.

| P | Old → fix slice_lutx | Δ slice_lutx | Δ LUT1–6 | Δ INV | Δ unexplained |
|---:|---:|---:|---:|---:|---:|
| 8 | 2,039 → 2,652 | **613** | 316 | 297 | 0 |
| 32 | 4,782 → 6,981 | **2,199** | 1,134 | 1,065 | 0 |
| 64 | 8,531 → 12,845 | **4,314** | 2,225 | 2,089 | 0 |

In every one of the 36 receipts, `slice_lutx = lut_cells_yosys + INV + 57`. The fixed residual cancels. This is an observed packing relationship for this flow. `slice_lutx` counts packed logical cells. Physical LUT positions can share a site, e.g. T16 P8 seed 7 went from 1,928 to 2,474 occupied positions (+546).

**The old pin is suspect.** Both archived wrappers declare 8-bit tags. Actual `a270789` declares 16 in both the unit and generator. Synthesizing its unit with the archived wrapper gives 1,620 LUTs and 378 INV. The wrapper does not override the unit parameter. The generator in the checkout also shifts only eight bits into the 16-bit tag, so do not use this probe to qualify full-range tag behavior. Yosys warns about port extension/truncation. Changing only the unit default to 8 yields byte-identical RTL to `8661311`, the parent of `a270789`, and reproduces the old LUT and INV inventories at **all three widths**. The two archived wrappers and coefficient files agree between branches at each tested width. This is strong evidence of a source mismatch. The old execution checkout itself is unverified. Do not credit the entire receipt delta to a 16-bit versus 16-bit RTL diff.

## Hierarchy attribution · measured_eda

I ran Yosys 0.72+post (v0.72, GNU 16.2.0) locally. T16 P8 LOGIC, archived seed-7 wrapper, reader, bank hex and `synth.ys`, changing paths and the unit under test. Counts come from mapped JSON, exclusive by module. The storage wrapper adds zero LUTs. INV and FDRE are whole-design counts.

| Unit source | ROM | MAC | OOC top | Unit only | LUTs | INV | FDRE |
|---|---:|---:|---:|---:|---:|---:|---:|
| Old receipt match, TAG_W=8 | 941 | 257 | 73 | 341 | 1,612 | 370 | 1,166 |
| Actual a270789 | 941 | 257 | 73 | 349 | 1,620 | 378 | 1,222 |
| 8095c4c FIFO, **invalid datapath** | 941 | 257 | 73 | 38 | 1,309 | 348 | 784 |
| 1266d14 skid | 941 | 257 | 73 | 657 | 1,928 | 667 | 1,559 |
| Skid without replay, unsafe control | 941 | 257 | 73 | 657 | 1,928 | 667 | 1,548 |
| Local single slot | 941 | 257 | 73 | 28 | 1,299 | 363 | 1,235 |
| Single slot without replay, unsafe control | 941 | 257 | 73 | 28 | 1,299 | 363 | 1,224 |

The actual 16-bit P8 comparison is **+308 LUTs, +289 INV**. The remaining +8 LUTs and +8 INV in the receipts match the tag change.

### Bit-level accounting

- At `1266d14` lines 166–220, each beat has **34P + 55** declared bits. The wide portion is 32P OP, 32 IP and 2P trits. Even the IP bus survives inside this unit because the MAC is a separate module. At P8 those 304 bits each have a LUT4 driving output D and a LUT6 driving spill D. Yosys logs 304 D/CE merges for `skid_beat`. The old unit used one LUT6 per wide bit for the single output. The extra 304 LUTs plus eight additional tag data LUTs and four net other LUTs explain **316**.
- In the old mapping the 288 partial-result bits folded reset into D. The new output uses an explicit active-low reset inversion into each FDRE.R. **288 + 8 tag + 1 valid = 297** added INV. This is why the packed delta is almost twice the LUT-only delta. The old trit registers already had reset inverters.
- P32/P64 map the same two wide functions differently. Each bit has a LUT2 masking error data into spill D and a LUT6 selecting the output. Relative to the receipt-matching old unit the extra wide data LUTs are 1,120/2,208, with 14/17 other LUTs. Extra partial-result reset inverters are 1,056/2,080, with nine other INV at each width.
- Replay is already shared before fan-out. P8 has eleven LUT5s into one storage address port in place of eleven LUT2s gating `s1`. It costs eleven retained `s2.word` flip-flops. Neither bank nor the MAC grows. The address was always dynamic. Changing ready from tied-high to an independent top input gave identical LUT, INV and FDRE totals for both the skid and single slot. The hierarchical mapping retains the stall logic.
- `8095c4c` is a dead end. Its two-entry packed-struct array plus pending path is gone from `1266d14`. In the FIFO netlist Yosys removes the top 326 bits of `live_beat`. Only one OP bit survives, with tag, trits, IP and 255 OP bits tied low. A mapped Icarus probe allowing its extra latency still received an all-zero first response instead of the expected nonzero tag and trits. Its area cannot serve as a functional reference.

The diff from `a270789` to `1266d14` changes only `matched_weight_unit.sv` in synthesizable RTL. The script generator adds JSON output after mapping. The other six paths are simulation, tests and synthesis reporting. The FIFO arrived in `8095c4c`. Commit `ac86143` replaced it with the skid, added replay and aligned illegal requests with the registered MAC metadata. Commit `1266d14` added no further RTL changes. The archived LOGIC runner uses split `synth_xilinx -family xc7`, `abc -lut 6`, Xilinx LUT mapping, `xilinx_dffopt` and `opt_lut_ins`. The checkout's standalone LOGIC recipe uses `-flatten -abc9` and would answer a different question.

## Patch and cost

[Local RTL](wp02-codex/fpga/matched_v2/rtl/matched_weight_unit.sv) lines 94–102 and 165–201. Use one registered response and freeze the entire pipeline, including the registered MAC, whenever that response is blocked. On retirement replace it on the same edge if a completion is waiting. Retain aligned error metadata and the ROM replay. Use one shared synchronous clear for reset or an advancing illegal request and clock-enable the wide data only on a valid MAC completion. At P8 a single LUT3 drives the 304 payload resets. A final visible response may drain once after fatal.

The trade is one less in-flight slot and a combinational `rsp_ready → req_ready` path. Check the surrounding design for a ready loop and time that path under realistic backpressure. I also corrected [cosim BEAT](wp02-codex/fpga/matched_v2/sim/cosim_cli.cpp) to settle ready at clock low before sampling acceptance. With a full pipeline and readiness 0,0,1 the old driver reported accepts 1,0,0. It now reports 0,0,1. The stress harness and scoreboards were untouched.

| T16 LOGIC P | Actual a270789 LUTs | 1266d14 LUTs | Local LUTs | Local INV | Local unit LUTs | Estimated slice_lutx |
|---:|---:|---:|---:|---:|---:|---:|
| 8 | 1,620 | 1,928 | **1,299** | 363 | 28 | ~1,719 |
| 32 | 3,365 | 4,485 | **2,226** | 1,318 | 41 | ~3,601 |
| 64 | 5,762 | 7,978 | **3,546** | 2,601 | 59 | ~6,204 |

Last column extrapolates the observed +57 relationship. **No new nextpnr run.** Routed area and fmax for the patch are unverified. All six P8 candidate critical paths in the receipts end inside the generated reader, with 77.67–80.71% routing delay. Replay can hurt address timing even at zero incremental LUTs. Removing the spill cannot guarantee timing recovery.

| T16 P8, local family scripts | a270789 | 8095c4c invalid | 1266d14 | Δ vs a270789 | Local | Fixed storage resources |
|---|---:|---:|---:|---:|---:|---|
| BRAM | 680 | 369 | 988 | +308 | 359 | 1 RAMB36E1 |
| LUTRAM | 736 | 425 | 1,044 | +308 | 415 | 128 RAM256X1S |
| INIT-P | 1,614 | 1,303 | 1,922 | +308 | 1,293 | 512 LUT6_2, included |

## Verification · simulated

- Unchanged `runs/wp02_verify/sweep.py` copied to a private output directory. T16 and PR16 × P8/16/32/64 × all five families × 41/7/99, stock and explicitly seeded Verilator runs. **240/240 pass**, 128 accepted and drained each, 30,720 total, zero comparison errors, lost pulses or timeouts.
- All 40 WP01 exhaustive legal-word and latency checks passed. Six cycles to visible valid. Icarus pre-edge all-field checks passed on all five P8 families and depth-1500 LUTRAM with bubbles, long stalls, II=1, resets and mixed illegal requests.
- **Mapped netlist simulation** with Icarus and Yosys Xilinx primitives also passed 5,000 cycles on each T16 P8 LOGIC unit at `1266d14` and the local fix. I drove the mapped unit directly so readiness could stall and every output bit was checked. The single slot accepted 2,239, drained 2,227 and flushed 12 on reset. The FIFO control failed latency and then payload when given its extra cycle.
- The separate Python stall suite remains red on T16 P8 INIT-P, 269 mismatches (255 ordering, 7 tag, 7 payload), zero hold failures. This matches the previous breakdown. See L-171 for the driver and scoreboard problems. The L-172 address fixture remains open. This is not a full release qualification.

## Evidence

Shadow branches `origin/cursor/fccm-matched-v2-shadow-logic-4250` (`d7dc111`) and `origin/cursor/fccm-matched-v2-shadow-logic-fix-4250` (`e567636`), under `results/matched_v2/core/logic/`. The latter includes `fix_candidate_shadow_summary.json`. Local [run ledger](wp02-codex/docs/fpga-flow.md#wp02-area-2027-01-01), [scripts and mapped JSON](wp02-codex/runs/wp02_area/) and [GNU time logs](logs/) with prefix `codexwp02_area_`. No commit or push.

For a local recount from `wp02-codex`, use the saved mapped designs. The second command groups LUTs by actual input nets and FF destinations.

```bash
python3 runs/wp02_area/count.py runs/wp02_area/{a270789,tag8,8095c4c,1266d14,noreplay,single}_logic8
python3 runs/wp02_area/detail.py runs/wp02_area/{tag8,1266d14,single}_logic8
```
