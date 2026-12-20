# Bibliography audit (`paper/refs.bib`)

**Last updated:** 2026-12-12 (Brief I2, FCCM W14 / E16). Metadata checked against arXiv abstract pages, Crossref DOI lookups, patent/product URLs, and GitHub repository home pages. External HC1 throughput figures remain author- or press-reported, not measurements from this repository. Full comparison matrix: [prior-work-matrix.md](prior-work-matrix.md).

| BibTeX key | Primary source | Status |
|------------|----------------|--------|
| `taalas-eetimes` | https://www.eetimes.com/taalas-specializes-to-extremes-for-extraordinary-token-speed/ | **verified** (title and author; direct HTTP fetch blocked from audit host, confirmed via public index) |
| `taalas-blog` | https://taalas.com/the-path-to-ubiquitous-ai/ | **verified** (HTTP 200) |
| `taalas-nextplatform` | https://www.nextplatform.com/compute/2026/02/19/taalas-etches-ai-models-onto-transistors-to-rocket-boost-inference/4092140 | **verified** (HTTP 200) |
| `taalas-patent` | https://patents.google.com/patent/US20250238726A1/en | **verified** (HTTP 200) |
| `ankhdjet` | https://arxiv.org/abs/2608.26206 | **verified** |
| `bitnet` | https://arxiv.org/abs/2402.17764 | **verified** |
| `logicnets` | https://arxiv.org/abs/2004.03021 | **verified** |
| `lutnet` | https://arxiv.org/abs/1904.00938 | **verified** (matches FCCM 2019 entry) |
| `nullanet` | https://arxiv.org/abs/1807.08716 | **verified** |
| `polylut` | https://doi.org/10.1109/icfpt59805.2023.00012 | **verified** (Crossref) |
| `tlmac` | https://doi.org/10.1145/3626202.3637576 | **verified** (Crossref) |
| `finn` | https://doi.org/10.1145/3020078.3021744 | **verified** (Crossref; proceedings title longer than short DOI label) |
| `tenet` | https://arxiv.org/abs/2509.13765 | **verified** |
| `bitrom` | https://arxiv.org/abs/2509.08542 | **verified** |
| `tellme` | https://arxiv.org/abs/2510.15926 | **verified** |
| `geens` | https://arxiv.org/abs/2604.25183 | **verified** |
| `tereffic` | https://arxiv.org/abs/2502.16473 | **verified** (table claims in `main.tex` should follow v2 where numbers differ) |
| `pensa` | https://arxiv.org/abs/2611.10648 | **verified** |
| `tom` | https://arxiv.org/abs/2602.20662 | **verified** |
| `qlccirom` | https://doi.org/10.1109/a-sscc60305.2024.10849083 | **verified** (Crossref) |
| `dcirom` | https://doi.org/10.1145/3658617.3697585 | **verified** (Crossref) |
| `dscrom` | https://doi.org/10.23919/date64628.2025.10993132 | **verified** (Crossref) |
| `spider` | https://doi.org/10.1109/ccmcc67628.2025.11380409 | **verified** (Crossref) |
| `neuralut` | https://arxiv.org/abs/2403.00849 | **verified** (authors added) |
| `treelut` | https://arxiv.org/abs/2501.01511 | **fixed** (title was wrong; now matches arXiv/FPGA 2025; DOI added) |
| `dwn` | https://arxiv.org/abs/2410.11112 | **fixed** (title was wrong; entry is Differentiable Weightless Neural Networks) |
| `lutllm` | https://arxiv.org/abs/2511.06174 | **fixed** (title: memory-based computations on FPGAs) |
| `leaf` | https://arxiv.org/abs/2610.27078 | **fixed** (title: LUT-aware efficient attention on FPGAs) |
| `llvit` | https://arxiv.org/abs/2511.00812 | **fixed** (title: edge deployable ViT with LUT neurons) |
| `bitlogic` | https://arxiv.org/abs/2602.07400 | **fixed** (title: gradient-based LUT-native framework) |
| `tridgell2019` | https://doi.org/10.1145/3359983 | **added** (TRETS 2019; preprint arXiv:1909.04509) |
| `hls4ml` | https://doi.org/10.1088/1748-0221/13/07/p07027 | **added** (hls4ml JINST 2018 paper) |
| `gategpt` | https://github.com/fguzman82/gateGPT | **verified** (repository metadata; no peer-reviewed paper) |
| `zybogpt` | https://github.com/mpai17/ZyboGPT | **verified** (repository metadata) |
| `bakedweights` | https://github.com/Geometrically/baked-weights | **verified** (repository metadata) |
| `finnr` | https://doi.org/10.1145/3242897 | **added** (TRETS 2018) |
| `fixynn` | https://arxiv.org/abs/1902.11128 | **added** (SysML 2019 per arXiv comment) |
| `hybrid_bram_lut` | https://arxiv.org/abs/2611.32288 | **added** (DATE 2027 accepted per arXiv comment) |

## Changes in this audit

- Repaired six bibliography keys called out in [astra-6.3-review-2026-12-12.md](../reviews/astra-6.3-review-2026-12-12.md) (`treelut`, `dwn`, `lutllm`, `leaf`, `llvit`, `bitlogic`); rechecked unchanged in Brief I2.
- Added `tridgell2019` and `hls4ml` prior work cited from the same review and publication Brief I.
- Brief I2: added `finnr`, `fixynn`, `hybrid_bram_lut`; matrix in [prior-work-matrix.md](prior-work-matrix.md); LaTeX in `paper/sections/fccm_related_work.tex`.
- Brief I: updated `paper/main.tex` FPGA mapping prose to separate NeuraLUT vs TreeLUT and to match corrected titles.
- No entries removed; no fabricated DOIs or titles.
- **Next refresh:** January 2027 (S0 E16 / FCCM plan Brief I2).