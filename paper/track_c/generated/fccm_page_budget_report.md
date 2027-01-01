# FCCM 2027 Track C anon PDF page budget

Source: [FCCM 2027 CFP](https://www.fccm.org/call-for-papers-2027/) — long papers **at most 8 pages (excluding references)**; appendix not mentioned as a separate submission category.

| Metric | Count | Limit |
|--------|------:|------:|
| Total PDF pages | **11** | (references uncapped by CFP) |
| Body pages (`\label{lastbodypage}`) | **10** | **8** |
| Reference pages (heuristic from pdf p10) | **~2** | — |
| Body overflow | **2** | must be 0 for submission |

**Overflow:** body exceeds FCCM long-paper budget by **2** page(s). Trim or restructure body content; do not count bibliography toward the 8-page cap.

**measured_ci:** GitHub Actions `paper / track-c-anon` on commit `23c450c` (populations table in body, evidence-audit § present). `make lint-paper` fails with `TRACK_C_ENFORCE_BODY_PAGES=1` as intended. CI `anon-export` rebuild writes the same report with `TRACK_C_ENFORCE_BODY_PAGES=0` (ADR-125).