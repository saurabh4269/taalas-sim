# WP11 device matrix — xc7a100tcsg324 (pre-acceptance candidate)

Source: `results/matched_v2/device_replication/runs/wp02_preaccept/matrix_summary.json` (30 cells).
Labels: **measured_eda** (resources), **nextpnr_timed** (routed_fmax_mhz).

## Per-cell table

| image | family | seed | status | lut_yosys | slice_lutx | ramb36 | fmax MHz | 200T lut | 200T lutx | 200T fmax |
|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|
| PR16 | bram | 7 | qualified | 680 | 1116 | 1.0 | 184.88 | — | — | — |
| PR16 | bram | 13 | qualified | 680 | 1116 | 1.0 | 211.01 | — | — | — |
| PR16 | bram | 29 | qualified | 680 | 1116 | 1.0 | 234.14 | — | — | — |
| PR16 | init_p | 7 | qualified | 1614 | 2561 | None | 172.53 | — | — | — |
| PR16 | init_p | 13 | qualified | 1614 | 2561 | None | 178.44 | — | — | — |
| PR16 | init_p | 29 | qualified | 1614 | 2561 | None | 184.91 | — | — | — |
| PR16 | init_s | 7 | qualified | 1384 | 1819 | None | 165.62 | — | — | — |
| PR16 | init_s | 13 | qualified | 1384 | 1819 | None | 174.34 | — | — | — |
| PR16 | init_s | 29 | qualified | 1384 | 1819 | None | 178.86 | — | — | — |
| PR16 | logic | 7 | qualified | 1696 | 2131 | None | 175.62 | — | — | — |
| PR16 | logic | 13 | qualified | 1696 | 2131 | None | 189.57 | — | — | — |
| PR16 | logic | 29 | qualified | 1696 | 2131 | None | 183.02 | — | — | — |
| PR16 | lutram | 7 | qualified | 736 | 1699 | None | 148.54 | — | — | — |
| PR16 | lutram | 13 | qualified | 736 | 1699 | None | 138.66 | — | — | — |
| PR16 | lutram | 29 | qualified | 736 | 1699 | None | 163.8 | — | — | — |
| T16 | bram | 7 | qualified | 680 | 1116 | 1.0 | 184.88 | 677 | 1114 | 227.48 |
| T16 | bram | 13 | qualified | 680 | 1116 | 1.0 | 211.01 | 671 | 1101 | 221.34 |
| T16 | bram | 29 | qualified | 680 | 1116 | 1.0 | 234.14 | 671 | 1101 | 228.36 |
| T16 | init_p | 7 | qualified | 1614 | 2561 | None | 172.53 | 2585 | 4062 | 140.41 |
| T16 | init_p | 13 | qualified | 1614 | 2561 | None | 178.44 | 933 | 1499 | 202.47 |
| T16 | init_p | 29 | qualified | 1614 | 2561 | None | 184.91 | 933 | 1499 | 198.41 |
| T16 | init_s | 7 | qualified | 1384 | 1819 | None | 165.62 | 2125 | 2575 | 166.53 |
| T16 | init_s | 13 | qualified | 1384 | 1819 | None | 174.34 | 869 | 1307 | 202.68 |
| T16 | init_s | 29 | qualified | 1384 | 1819 | None | 178.86 | 869 | 1307 | 220.41 |
| T16 | logic | 7 | qualified | 1620 | 2055 | None | 179.95 | 2797 | 3247 | 137.85 |
| T16 | logic | 13 | qualified | 1620 | 2055 | None | 181.55 | 891 | 1329 | 213.72 |
| T16 | logic | 29 | qualified | 1620 | 2055 | None | 178.57 | 891 | 1329 | 203.87 |
| T16 | lutram | 7 | qualified | 736 | 1699 | None | 148.54 | 851 | 2055 | 155.06 |
| T16 | lutram | 13 | qualified | 736 | 1699 | None | 138.66 | 685 | 1210 | 219.54 |
| T16 | lutram | 29 | qualified | 736 | 1699 | None | 163.8 | 685 | 1210 | 244.44 |

## 100T seed sensitivity (packed vs placed vs timed)

**PR16 bram** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 680, 13: 680, 29: 680}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1116, 13: 1116, 29: 1116}); routed_fmax invariant=False ({7: 184.88, 13: 211.01, 29: 234.14})
**PR16 init_p** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1614, 13: 1614, 29: 1614}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 2561, 13: 2561, 29: 2561}); routed_fmax invariant=False ({7: 172.53, 13: 178.44, 29: 184.91})
**PR16 init_s** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1384, 13: 1384, 29: 1384}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1819, 13: 1819, 29: 1819}); routed_fmax invariant=False ({7: 165.62, 13: 174.34, 29: 178.86})
**PR16 logic** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1696, 13: 1696, 29: 1696}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 2131, 13: 2131, 29: 2131}); routed_fmax invariant=False ({7: 175.62, 13: 189.57, 29: 183.02})
**PR16 lutram** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 736, 13: 736, 29: 736}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1699, 13: 1699, 29: 1699}); routed_fmax invariant=False ({7: 148.54, 13: 138.66, 29: 163.8})
**T16 bram** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 680, 13: 680, 29: 680}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1116, 13: 1116, 29: 1116}); routed_fmax invariant=False ({7: 184.88, 13: 211.01, 29: 234.14})
**T16 init_p** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1614, 13: 1614, 29: 1614}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 2561, 13: 2561, 29: 2561}); routed_fmax invariant=False ({7: 172.53, 13: 178.44, 29: 184.91})
**T16 init_s** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1384, 13: 1384, 29: 1384}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1819, 13: 1819, 29: 1819}); routed_fmax invariant=False ({7: 165.62, 13: 174.34, 29: 178.86})
**T16 logic** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 1620, 13: 1620, 29: 1620}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 2055, 13: 2055, 29: 2055}); routed_fmax invariant=False ({7: 179.95, 13: 181.55, 29: 178.57})
**T16 lutram** (100T WP02): Yosys LUT cells seed-invariant=True ({7: 736, 13: 736, 29: 736}); cells_by_type invariant=True; routed slice_lutx invariant=True ({7: 1699, 13: 1699, 29: 1699}); routed_fmax invariant=False ({7: 148.54, 13: 138.66, 29: 163.8})

## T16 vs PR16 synthesis topology (non-LOGIC)

bram s7: T16 vs PR16 Yosys topology match=True (LUT 680 vs 680)
bram s13: T16 vs PR16 Yosys topology match=True (LUT 680 vs 680)
bram s29: T16 vs PR16 Yosys topology match=True (LUT 680 vs 680)
lutram s7: T16 vs PR16 Yosys topology match=True (LUT 736 vs 736)
lutram s13: T16 vs PR16 Yosys topology match=True (LUT 736 vs 736)
lutram s29: T16 vs PR16 Yosys topology match=True (LUT 736 vs 736)
init_p s7: T16 vs PR16 Yosys topology match=True (LUT 1614 vs 1614)
init_p s13: T16 vs PR16 Yosys topology match=True (LUT 1614 vs 1614)
init_p s29: T16 vs PR16 Yosys topology match=True (LUT 1614 vs 1614)
init_s s7: T16 vs PR16 Yosys topology match=True (LUT 1384 vs 1384)
init_s s13: T16 vs PR16 Yosys topology match=True (LUT 1384 vs 1384)
init_s s29: T16 vs PR16 Yosys topology match=True (LUT 1384 vs 1384)

## Comparison to historical 200T narrative

- Historical discovery (200T SBG484, *legacy* emitter): **packed LUT inventory** stable across placement seeds; **routed occupancy and nextpnr fmax** seed-variant; **T16 vs PR16** matched for non-LOGIC families on equal geometry.
- This matrix uses **WP02 matched_v2 @ a270789** on **100T CSG324** — not bit-comparable to legacy 200T receipts; qualitative pattern check only.
- Where `hist_200t_*` columns are populated (T16 clean_v1 seed 7 only in this checkout), absolute counts differ as expected across device and RTL generation.
