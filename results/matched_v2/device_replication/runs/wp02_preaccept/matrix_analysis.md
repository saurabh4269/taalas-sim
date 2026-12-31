# WP11 device matrix — xc7a100tcsg324

**Label:** `pre-acceptance candidate` on all cells. **WP02 source:** `a270789` — confirmed **backpressure defect** (WP05, [PR #151](https://github.com/saurabh4269/taalas-sim/pull/151)); **rerun on the fixed commit when relayed.** Do not treat as acceptance-quality RTL.

Timing: **nextpnr_timed** (`routed_fmax_mhz`). Resources: **measured_eda**.

## Terminology (corrected)

- `slice_lutx` / `lut_cells_yosys` are **packing census counts**, not placement coordinates. Identical counts across seeds do **not** prove seed-invariant placement.
- Placement variability is **which BEL sites** are occupied. We measure **sets of `NEXTPNR_BEL` bindings** from `routed.json` and **non-INIT FASM feature keys** from `routed.fasm`.

## Per-cell resources (100T)

| image | family | seed | status | lut_yosys | slice_lutx | bel_sites | fmax MHz |
|---|---|---:|---|---:|---:|---:|---:|
| PR16 | bram | 7 | qualified | 680 | 1116 | 2356 | 184.88 |
| PR16 | bram | 13 | qualified | 680 | 1116 | 2356 | 211.01 |
| PR16 | bram | 29 | qualified | 680 | 1116 | 2356 | 234.14 |
| PR16 | init_p | 7 | qualified | 1614 | 2561 | 3816 | 172.53 |
| PR16 | init_p | 13 | qualified | 1614 | 2561 | 3816 | 178.44 |
| PR16 | init_p | 29 | qualified | 1614 | 2561 | 3816 | 184.91 |
| PR16 | init_s | 7 | qualified | 1384 | 1819 | 3074 | 165.62 |
| PR16 | init_s | 13 | qualified | 1384 | 1819 | 3074 | 174.34 |
| PR16 | init_s | 29 | qualified | 1384 | 1819 | 3074 | 178.86 |
| PR16 | logic | 7 | qualified | 1696 | 2131 | 3386 | 175.62 |
| PR16 | logic | 13 | qualified | 1696 | 2131 | 3386 | 189.57 |
| PR16 | logic | 29 | qualified | 1696 | 2131 | 3386 | 183.02 |
| PR16 | lutram | 7 | qualified | 736 | 1699 | 3339 | 148.54 |
| PR16 | lutram | 13 | qualified | 736 | 1699 | 3339 | 138.66 |
| PR16 | lutram | 29 | qualified | 736 | 1699 | 3339 | 163.8 |
| T16 | bram | 7 | qualified | 680 | 1116 | 2356 | 184.88 |
| T16 | bram | 13 | qualified | 680 | 1116 | 2356 | 211.01 |
| T16 | bram | 29 | qualified | 680 | 1116 | 2356 | 234.14 |
| T16 | init_p | 7 | qualified | 1614 | 2561 | 3816 | 172.53 |
| T16 | init_p | 13 | qualified | 1614 | 2561 | 3816 | 178.44 |
| T16 | init_p | 29 | qualified | 1614 | 2561 | 3816 | 184.91 |
| T16 | init_s | 7 | qualified | 1384 | 1819 | 3074 | 165.62 |
| T16 | init_s | 13 | qualified | 1384 | 1819 | 3074 | 174.34 |
| T16 | init_s | 29 | qualified | 1384 | 1819 | 3074 | 178.86 |
| T16 | logic | 7 | qualified | 1620 | 2055 | 3310 | 179.95 |
| T16 | logic | 13 | qualified | 1620 | 2055 | 3310 | 181.55 |
| T16 | logic | 29 | qualified | 1620 | 2055 | 3310 | 178.57 |
| T16 | lutram | 7 | qualified | 736 | 1699 | 3339 | 148.54 |
| T16 | lutram | 13 | qualified | 736 | 1699 | 3339 | 138.66 |
| T16 | lutram | 29 | qualified | 736 | 1699 | 3339 | 163.8 |

## BEL placement Jaccard (same image, across seeds)

**PR16 bram** BEL Jaccard across seeds: s7/s13=0.0077, s7/s29=0.2280, s13/s29=0.0140
**PR16 init_p** BEL Jaccard across seeds: s7/s13=0.2901, s7/s29=0.3048, s13/s29=0.3204
**PR16 init_s** BEL Jaccard across seeds: s7/s13=0.3714, s7/s29=0.3653, s13/s29=0.3302
**PR16 logic** BEL Jaccard across seeds: s7/s13=0.3487, s7/s29=0.4053, s13/s29=0.3612
**PR16 lutram** BEL Jaccard across seeds: s7/s13=0.2648, s7/s29=0.3229, s13/s29=0.2135
**T16 bram** BEL Jaccard across seeds: s7/s13=0.0077, s7/s29=0.2280, s13/s29=0.0140
**T16 init_p** BEL Jaccard across seeds: s7/s13=0.2901, s7/s29=0.3048, s13/s29=0.3204
**T16 init_s** BEL Jaccard across seeds: s7/s13=0.3714, s7/s29=0.3653, s13/s29=0.3302
**T16 logic** BEL Jaccard across seeds: s7/s13=0.3532, s7/s29=0.3494, s13/s29=0.3358
**T16 lutram** BEL Jaccard across seeds: s7/s13=0.2648, s7/s29=0.3229, s13/s29=0.2135

## BEL placement Jaccard (T16 vs PR16, same seed)

**bram seed 7** T16 vs PR16 BEL Jaccard=1.0000
**bram seed 13** T16 vs PR16 BEL Jaccard=1.0000
**bram seed 29** T16 vs PR16 BEL Jaccard=1.0000
**init_p seed 7** T16 vs PR16 BEL Jaccard=1.0000
**init_p seed 13** T16 vs PR16 BEL Jaccard=1.0000
**init_p seed 29** T16 vs PR16 BEL Jaccard=1.0000
**init_s seed 7** T16 vs PR16 BEL Jaccard=1.0000
**init_s seed 13** T16 vs PR16 BEL Jaccard=1.0000
**init_s seed 29** T16 vs PR16 BEL Jaccard=1.0000
**logic seed 7** T16 vs PR16 BEL Jaccard=0.2798
**logic seed 13** T16 vs PR16 BEL Jaccard=0.3030
**logic seed 29** T16 vs PR16 BEL Jaccard=0.2989
**lutram seed 7** T16 vs PR16 BEL Jaccard=1.0000
**lutram seed 13** T16 vs PR16 BEL Jaccard=1.0000
**lutram seed 29** T16 vs PR16 BEL Jaccard=1.0000

## T16 vs PR16 route identity (BEL fingerprint + non-INIT FASM)

If non-LOGIC routes differ only in coefficient INIT, expect **BEL set match** and **non-INIT FASM symdiff = 0** with **identical nextpnr_timed fmax**.

bram s7: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=184.88 PR16=184.88 (equal=True)
bram s13: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=211.01 PR16=211.01 (equal=True)
bram s29: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=234.14 PR16=234.14 (equal=True)
lutram s7: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=148.54 PR16=148.54 (equal=True)
lutram s13: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=138.66 PR16=138.66 (equal=True)
lutram s29: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=163.8 PR16=163.8 (equal=True)
init_p s7: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=172.53 PR16=172.53 (equal=True)
init_p s13: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=178.44 PR16=178.44 (equal=True)
init_p s29: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=184.91 PR16=184.91 (equal=True)
init_s s7: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=165.62 PR16=165.62 (equal=True)
init_s s13: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=174.34 PR16=174.34 (equal=True)
init_s s29: BEL fp match=True, Jaccard=1.0000, non-INIT FASM symdiff=0, fmax T16=178.86 PR16=178.86 (equal=True)
logic s7: BEL fp match=False, Jaccard=0.2798, non-INIT FASM symdiff=65891, fmax T16=179.95 PR16=175.62 (equal=False)
logic s13: BEL fp match=False, Jaccard=0.3030, non-INIT FASM symdiff=64214, fmax T16=181.55 PR16=189.57 (equal=False)
logic s29: BEL fp match=False, Jaccard=0.2989, non-INIT FASM symdiff=64338, fmax T16=178.57 PR16=183.02 (equal=False)

## Pattern claims vs historical 200T (qualitative)

| Historical theme (200T SBG484, legacy emitter) | This 100T WP02 pre-acceptance matrix |
|---|---|
| Yosys packed inventory stable across placement seeds | **Yes** — `lut_cells_yosys` / `cells_by_type` identical across seeds 7/13/29 per (image, family). |
| nextpnr **timing** varies with seed | **Yes** — `routed_fmax_mhz` varies for every family (nextpnr_timed). |
| T16 vs PR16 **non-LOGIC** route topology | **Confirmed** — BEL Jaccard=1.0, placement fingerprint match, **non-INIT FASM symdiff=0**, and **identical nextpnr_timed fmax** at every seed for bram/lutram/init_p/init_s (routes identical apart from INIT/coefficient content). |
| Physical **site** placement varies with seed | **Yes** — BEL Jaccard across seeds is low for bram (≈0.01–0.23) and moderate for other families; packing census counts were misleadingly stable. |
| LOGIC image-sensitive | **Yes** — T16 vs PR16 LOGIC differ in counts and placement metrics. |

Absolute numbers are **not** comparable to legacy 200T receipts (different RTL generation and die).

Machine-readable: `results/matched_v2/device_replication/runs/wp02_preaccept/placement_metrics.json`, `wp02_preaccept/placement_metrics_belsets.json`.
