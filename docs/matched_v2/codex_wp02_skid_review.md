# WP02 response stalls and ROM data alignment

2027-01-01 · Local changes in `wp02-codex`, detached HEAD at `8095c4c`. No commit or push. Original line references below refer to that revision. Patched line references refer to [the working tree RTL](wp02-codex/fpga/matched_v2/rtl/matched_weight_unit.sv).

**The payload defect is fixed in simulation.** All 40 configurations passed continuous request stress. The broader release gate remains open because two other tests fail on both revisions and synthesis is unverified.

## Root cause at 8095c4c

- `fpga/matched_v2/rtl/matched_weight_unit.sv` lines 94–95 launch the read from `s1`. On an advancing edge, lines 221–232 shift the owner into `s2` and pair the **previous** registered read with the **previous** `s2` in `cap_word`. Lines 247–257 pass trits, activation and metadata to the MAC.
- Lines 177–193 and 221 gate the pipeline and response state. With a valid blocked response the pipeline stops. The MAC gets the same enable at line 147. In `fpga/rtl/ternary_mac_p.sv` lines 67–84, `out_valid` is a registered **level**. It holds across a freeze and can stay high across distinct consecutive completions. There is no `mac_beat_rise` at this tip. A rising-edge detector would lose contiguous beats.
- `fpga/matched_v2/rtl/matched_weight_storage.sv` lines 27–32 and 60–69 enable BRAM and LUTRAM output updates only on an enabled read. Lines 82–88, 99–105 and 116–122 accept `advance` but never forward it to INIT-P, INIT-S or LOGIC. Their combinational lookups feed **unconditionally clocked output registers**. See `fpga/p_storage/explicit_init.py` lines 133–138, 213–218, 303–317 (banked LOGIC) and 335–340 (single bank), instantiated via `fpga/matched_v2/generator/emit_cell.py` lines 120–127.

| Edge | Metadata and read-data ownership |
|---|---|
| After an advancing read of A | `s2=A`, `trit_pack_raw=ROM[A]`, `s1=B` |
| First blocked edge | Metadata freezes. The generated reader clocks B, overwriting A. A bubble in `s1` instead reads word zero. |
| First advancing edge after the freeze | Original line 227 samples B with A's metadata. Both the trits and lane products can be wrong by the time the FIFO sees them. |

The T16 P8 seed-41 first error is decisive. `eval/matched_v2/qualification/continuous_req_stress_tb.sv` lines 106–118 give index 5, tag `0xE005`, address 156, data `0x0202`. Index 6 reads address 179, data `0x4024`. The observed tag was `0xE005` and the observed data was `0x4024`. Disabling only the address replay in a temporary copy of the patched design reproduced this exact first error and all 119 errors in each failing family.

The old FIFO cannot fill from reset in normal operation. Every advancing edge has a drain slot, so a nonempty FIFO pops before at most one replacement is counted. Frozen edges do nothing. Occupancy is at most one and the pending slot is unreachable (lines 178–192, 214–221, 288–323). The mandatory FIFO hop still costs a cycle. The original INIT-P `LAT 156` probe returned **7**. The requested contract and `eval/matched_v2/qualification/run_matrix.py` line 106 require **6**.

## Design and diff

Chose option (a), global stall with a registered two-entry output skid. These readers all have one registered stage. Replaying a narrow address avoids a wide history register or a credit FIFO holding many P-lane results.

- Patched lines 94–139 select the ordinary `s1` address on advance and the held valid `s2` address on every frozen edge for the three free-running readers. The resume edge captures A before the nonblocking read update for B. BRAM and LUTRAM retain their original enables and addresses.
- Lines 94–97, 177–220 and 222–270 use `advance = rst_n && !fatal_error && !skid_valid`. The output register takes the MAC result directly if empty or retiring. If blocked, one more completion can enter the spill register. With spill occupied, request admission and the MAC freeze. On a ready edge, spill replaces the retiring output even though the pipeline is still frozen. The held MAC result transfers once on the next advance. There is no combinational path from `rsp_ready` to `req_ready`. A full buffer costs one input cycle on recovery while continuing to supply the output.
- Original lines 140–141 and 267–284 selected a request error one stage ahead of an older valid MAC completion. Patched lines 148–150, 179–190, 231 and 267 carry the error through the same metadata stage and zero the error data. This is separate from the legal-address ROM failure.
- Unstalled timing, measured after the accepting edge by `fpga/matched_v2/sim/cosim_cli.cpp` lines 154–179, is `s0(0) → s1(1) → s2/read(2) → cap_word(3) → dly_mac(4) → MAC(5) → rsp_valid(6)`. The next rising edge can transfer that visible response. Throughput is one per cycle after fill.
- One RTL file changed, 52 lines added and 106 removed. Ports, TAG_W default 16, storage generators, MAC, testbench and scoreboards are unchanged. The output now has two packed storage slots in place of four declared slots. This comparison is at RTL only. The patch uses no image or coefficient tests. Required repository documentation was also updated.

## Simulated results

Verilator 5.032, continuous requests, random response readiness. Each run accepts and drains 128 transactions with `lost_pulse=0` on both revisions. Error counts are individual failed comparisons. A single bad word can fail both the trit and OP checks.

| Family | Original T16 P8 seed 41 errors | Patched same case | Patched runs across both images and all widths | Total patched errors |
|---|---:|---:|---:|---:|
| LUTRAM | 0 | 0 | 48 | 0 |
| BRAM | 0 | 0 | 48 | 0 |
| INIT-P | 119 | 0 | 48 | 0 |
| INIT-S | 119 | 0 | 48 | 0 |
| LOGIC | 119 | 0 | 48 | 0 |

The unchanged TB samples at lines 148–186 and queues accepted requests at lines 193–201. The Python runner passes `-GSEED` at line 113 to vary addresses and activations. The TB uses `$urandom_range` at line 158 without seeding it from that parameter. I ran 120 stock calls to `continuous_req_stress.run_one` and replayed every binary once with `+verilator+seed+<seed>`. **240/240 passed, 30,720 responses drained.** The runner's static failure note at lines 167–173 claims a dropped response even for payload errors. Use the counters and first mismatch.

The WP01 exhaustive legal-word checks and latency probes passed on all 40 cells. `test_matched_acceptance.py` passed 4/4. A separate Icarus 12.0 monitor checked every response field, stalled stability, reset, bubbles, unbroken throughput and extra responses after drain on all five T16 P8 families and a non-power-of-two LUTRAM case. All six passed. See [run metrics](wp02-codex/docs/fpga-flow.md#wp02-stall-replay-2027-01-01) and local `logs/codexwp02_*.log` and `.time` files. The local sweep script is `wp02-codex/runs/wp02_verify/sweep.py`.

To reproduce the stock stress cases from the checkout with the pinned project dependencies and Verilator installed, use a private build directory. The runner replaces its per-cell object directory.

```bash
python3 - <<'PY'
from itertools import product
from eval.matched_v2.qualification.continuous_req_stress import run_one
from fpga.matched_v2.sim.test_full_matrix import IMAGES, P_VALUES, FAMILIES, STRESS_SEEDS
for i, p, f, s in product(IMAGES, P_VALUES, FAMILIES, STRESS_SEEDS):
    r = run_one(image=i, p=p, family=f, seed=s)
    print(i, p, f, s, r.errors, r.accepted, r.drained, r.lost_rsp_pulse)
    assert r.passed and r.errors == 0 and r.accepted == r.drained == 128 and not r.lost_rsp_pulse
PY
```

## Remaining risks and exact acceptance checklist

- [x] Keep the public interface, pre-edge handshake scoring and source coefficient independence. The 20 T16/PR16 generated source pairs matched after normalizing only INIT values and cell paths. Their hex contents differed.
- [x] Run T16 and PR16 × P8/16/32/64 × all five families × 41/7/99. Require build and simulation success, 128 accepted, 128 drained, zero errors, zero lost pulses and no timeout on each run.
- [x] Require every legal word to match WP01, zero pending and zero MAC mismatches, and every latency probe to return 6. Check pre-edge full-beat stability, no extra output, II=1, reset flush and mixed legal/error traffic in the supplemental P8 tests.
- [ ] Close the Python stall gate with zero ordering, tag, payload, hold, burst or drain failures on all 40 cells. T16 P8 INIT-P with `PYTHONHASHSEED=0` failed before and after (699 and 269 scoreboard mismatches). The patched count is 255 ordering, 7 tag and 7 payload. `fpga/matched_v2/sim/oracle_cosim.py` lines 268–290 advance the driven payload only on a response while incrementing the accepted index earlier. `eval/matched_v2/oracle/scoreboard.py` lines 39–49 and 83–85 compare each issued tag with the oldest unretired tag. A second request accepted before the first response already triggers an ordering error. These tests were left intact.
- [ ] Close `test_addr_domain.py` with 3/3. Both versions passed 2/3. Lines 24–31 write `999*3 = 0x0bb5`, which contains forbidden `11` trits. The last-address test sees sticky fatal and no normal response. Use a legal payload for that address test and qualify fatal handling separately.
- [ ] Run a fresh combined matrix after resolving the independent test issues. `test_full_matrix.py` lines 60–70 can reuse old rows, lines 150–156 check uniformity alone and lines 158–191 gate stress only for RAM families. Require actual all-family stress results and six cycles. The complete runner has no passing verdict here.
- [ ] Rebuild all 20 OOC synthesis cases at P8/P64 with fresh results. Check RAM mappings, INIT leaf counts, INIT-S topology fingerprints and T16/PR16 control equivalence. Also exercise dynamic readiness in synthesis because `fpga/matched_v2/generator/emit_ooc.py` line 82 ties ready high and can hide the stall logic. Check timing on the address mux and its fanout. Yosys was unavailable. Mapped area, topology, timing and board behavior remain **unverified**.
