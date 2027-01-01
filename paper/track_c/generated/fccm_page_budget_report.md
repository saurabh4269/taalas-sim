# FCCM 2027 Track C anon PDF page budget

Source: [FCCM 2027 CFP](https://www.fccm.org/call-for-papers-2027/) — long papers **at most 8 pages (excluding references)**; appendix not mentioned as a separate submission category.

| Metric | Count | Limit |
|--------|------:|------:|
| Total PDF pages | unverified | (references uncapped by CFP) |
| Body pages (`\label{lastbodypage}`) | unverified | 8 |
| Reference pages | unverified | — |
| Body overflow | unverified | must be 0 for submission |

**Pending:** regenerate via `make track-c-pipeline && make -C paper/track_c anon && make lint-paper` (CI **track-c-anon** on PR **#178**).

**Last measured_ci (pre–ADR-125, commit `209058d`, populations table inlined):** anon PDF **11** total pages (`make -C paper/track_c anon` in GHA); body page count from `\label{lastbodypage}` not captured in that job log — historical **#124** checkout reported **9** body / **10** total before audit edits.