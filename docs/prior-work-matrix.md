# Prior-work and novelty matrix (E16 / Brief I2)

**Last updated:** 2026-12-12 (Brief I2, FCCM W14). Primary metadata rechecked against arXiv abstract pages, Crossref DOIs, and repository URLs on this date. Author-reported throughput, energy, and utilization figures are **not** measurements from this repository unless explicitly labelled in `results/`.

**Inputs:** [bib-audit.md](bib-audit.md), [../paper/refs.bib](../paper/refs.bib), [../paper/related_work_notes.md](../paper/related_work_notes.md), [../paper/related_work_scite.md](../paper/related_work_scite.md), [specs/S0-experiment-spec.md](specs/S0-experiment-spec.md) §6.16, [../reviews/astra-6.3-review-2026-12-12.md](../reviews/astra-6.3-review-2026-12-12.md).

**January 2027 refresh:** Repeat primary-source checks for arXiv revisions, new 2026--2027 preprints on hybrid BRAM/LUT mapping and ternary LLM FPGA, and FCCM anonymous draft claims. Update the matrix rows and [../paper/citation_audit_fccm.md](../paper/citation_audit_fccm.md); append a dated line to [history.md](history.md).

---

## 1. Comparison matrix (primary sources)

Legend for **stored quantity:** W = trained weight/coefficient tensor; F = learned Boolean/polynomial function; T = lookup table of products or partial sums; A = activation/codebook index; ROM = mask or metal-programmed array.

| Key | Stored qty | Index / address | Table returns | Mutable? | Precision (weights / act) | Compute boundary | Scheduling / folding | Model & context | Batch / comm | Physical target | Evidence in source |
|-----|------------|-----------------|---------------|----------|---------------------------|------------------|----------------------|-----------------|--------------|-----------------|-------------------|
| `tridgell2019` | W (ternary, sparse) | unrolled MAC indices | partial sums via adder graph | fixed at synth | ternary / — | custom unrolled datapath | streaming unroll | small TNNs | — | FPGA | author synthesis & timing |
| DA / KCM (classical) | W (constant coeffs) | bit-serial address | partial sums | fixed | user-defined | LUT/adder DA engine | folding optional | DSP filters, small NN layers | — | FPGA/ASIC | textbook technique; **not** a separate `refs.bib` entry |
| `tlmac` | T from quantised W | layer MAC addr | products via LUT cascade | reprogrammable INIT | low-bit quant / — | soft-logic MAC | tiled CNN | 3-bit-ish CNNs | — | FPGA (vendor tools) | author P&R, throughput |
| `hybrid_bram_lut` | W bits split | bit-plane map | reconstructed weight bits | fixed weights; remap at compile | full weight bits / SNN | spatial SNN dataflow | spatial | SNN inference | — | FPGA | author-reported BRAM↓, power |
| `finn` | W (binary) | stream addr | XNOR-popcount | reconfig fold params | binary / binary | generated PE array | heavy folding | BNN CNNs | batch-1 stream | ZC706 etc. | author board meas. |
| `finnr` | W (quantised) | as FINN | as FINN | as FINN | multi-bit quant | as FINN | DSE folding | quant CNNs | — | FPGA | author exploration |
| `hls4ml` | W (constants in HLS) | HLS schedule | float/quant MAC folded | re-synth | float→fixed | HLS pipeline | pipeline | tiny DNN triggers | — | FPGA | author latency reports |
| `lutnet` | F (learned K-LUT) | neuron inputs | Boolean fn | retrain | binary / binary | LUT neuron | unrolled/tiled | vision CNNs | — | FPGA | author area/energy |
| `logicnets` | F (truth table) | neuron inputs | Boolean fn | retrain | low-bit / — | LUT neuron | sparse | HEP, intrusion | — | FPGA | author latency |
| `polylut` | F (polynomial in LUT) | neuron inputs | polynomial | retrain | — | LUT neuron | — | vision | — | FPGA | author latency |
| `nullanet` | F (incomplete spec) | neuron inputs | approx Boolean | retrain | binary / — | LUT neuron | FC nets | vision FC | — | FPGA | author memory savings |
| `neuralut` | F (sub-network) | partition inputs | Boolean synth | retrain | — | LUT absorbs subnet | — | vision | — | FPGA | author util. |
| `treelut` | F (GBDT nodes) | tree path | tree decision | retrain model | — | LUT trees | — | GBDT inference | — | FPGA | author speedup |
| `dwn` | F (LUT tables) | interconnect addr | weightless LUT net | train tables | — | edge LUT fabric | — | edge tasks | — | FPGA | author-reported |
| `lutllm` | T / memory ops | layer addr | memory-based matmul | fixed after map | LLM quant | on-chip mem lookup | LLM layers | LLM | — | FPGA | author throughput |
| `leaf` | T (linear attn) | attn addr | tabulated linear | compile-time | — | attention linear | ultra-low latency | transformers | — | FPGA | author latency |
| `llvit` | F (LUT neurons) | ViT addr | LUT neuron | train | — | ViT blocks | — | ViT edge | — | FPGA | author accuracy |
| `bitlogic` | F (LUT-native) | LUT addr | gradient-trained LUT | train | — | unified LUT NN | — | multiple | — | FPGA | author framework |
| `bitnet` | W algorithm | — | — (software) | train | ternary / int8 | GPU | — | LLM 2B+ | — | — | author training |
| `tenet` | W + decompression T | sparse core | ternary MAC + table | load weights | ternary sparse | LUT-centric cores | sparsity | ternary LLM | — | Stratix / 28nm synth | author FPGA report |
| `geens` | T / LUT datapath | generator search | 1.58b GEMM paths | compile | ternary | generated LUT MAC | generator | 1.58b LLM | — | FPGA | author exploration |
| `tellme` | W in URAM | matmul addr | table-lookup matmul | load | ternary LLM | edge accelerator | prefill+decode | BitNet 0.73B | PS vocab head | KV260 | **author board** tok/s |
| `tereffic` | W on-chip / HBM | — | ternary engine | load | ternary LLM | multi-FPGA / U280 | batch-1 | 370M--2.7B | HBM | U280 | **author board** tok/s |
| `pensa` | W from HBM | packed stream | dual ternary engines | load | BitNet b1.58 | spatial+HBM | 2 streams | 2B4T | HBM | Alveo U50 | **author board** tok/s |
| `ankhdjet` | W in mask ROM | BL addr | ROM bitline MAC | mask change only | ternary | mask-ROM + digital add | macro | arbitrary shape | — | SKY130 open PDK | **open** DRC/LVS macro |
| `qlccirom` | W in ROM macro | ROM | compute-in-ROM | mask | multi-bit | analog/digital ROM | macro | tiny AI | — | 28nm | **author silicon** metrics |
| `dcirom` | W in ROM | ROM | digital CiROM | mask | quant DNN | digital ROM | task-level | DNN | — | 65nm eval | author simulation/energy |
| `dscrom` | W compressed ROM | ROM | sparsity CiROM | mask | DNN | digital ROM | sparsity | large DNN | — | — | author-reported |
| `spider` | W compressed ROM | ROM | sparsity CiROM | mask | large NN | digital ROM | on-chip deploy | large NN | — | — | author-reported |
| `bitrom` | W 2 trits/device | ROM | CiROM local accum | mask | 1.58b / 4b act | ROM+KV eDRAM | — | LLM to 7B | on-die KV | 65nm eval | **author** post-layout sim |
| `tom` | W ROM + SRAM adapt | ROM | ternary ROM accel | ROM fixed | ternary LLM | std-cell ROM | sparsity-aware | BitNet-2B edge | SRAM overlay | ASIC sim | **cycle-accurate sim** tok/s |
| `fixynn` | W split fixed/prog | CNN stages | conv features | fixed front | CNN | split accelerator | transfer learning | CV datasets | — | mobile ASIC | **author** TOPS/W |
| `gategpt` | W→LUT (repo) | — | LUT-synth transformer | re-bitstream | char LM | Vitex-5 era | — | char transformer | UART | Xilinx board | **author-reported**, unverified here |
| `zybogpt` | W in BRAM | — | BRAM-fed | reload | char LM | Zynq | — | char LM | — | Zybo | repo metadata |
| `bakedweights` | W baked | — | constant / LUT | compile | — | GitHub experiment | — | — | — | FPGA | repo metadata |
| `taalas-*` | W mask ROM (claimed) | — | hardwired product | mask change (claimed) | Llama 8B (product) | proprietary | — | 8B LLM | SRAM KV/tune | N6 ASIC (claimed) | **press/vendor** only |
| **This repo (S0 target)** | W ternary in LUT/BRAM/dist | aligned word addr | trit MAC add/sub | fixed checkpoint | ternary / int8 (SW) | matched P-wide read | output-parallel plan | 655k char LM | UART planned | XC7A200T open P&R | **mixed:** simulated / nextpnr-timed / projected / incomplete |

---

## 2. Closest precedents to S0 claims

| S0 claim thread | Most threatening prior work | Why it threatens | Mitigation (evidence we must show) |
|-----------------|----------------------------|------------------|-----------------------------------|
| Predictive storage-family selection (LUT vs LUTRAM vs BRAM) | `hybrid_bram_lut` (2026), FINN/FINN-R memory folding, hls4ml constant folding | Already trade BRAM for LUT fabric with compile-time mapping heuristics | Different workload (ternary LLM projection, matched read contract); preregistered model on held-out P/depth/image partitions; cite and compare bit-mapping vs macro-level storage families |
| Explicit `LUT6_2` INIT for immutable weights | `tlmac`, LogicNets, gateGPT, ordinary ROM inference | INIT-as-constant is standard; soft-logic MAC is the arithmetic analogue | Do not claim “first INIT ROM”; claim **matched** comparison + predictive rule at integrated scale |
| Immutable ternary LLM on FPGA | Tridgell 2019, TeLLMe, TerEffic, PENSA, TENET, Geens | Ternary datapaths and table matmul already published | Weights frozen; open nextpnr flow; honesty on model size; no cross-workload tok/s tables |
| Immutable ternary in silicon | Ankhdjet, BitROM, TOM, Taalas, CiROM line | Mask-ROM LLM/accelerator story is crowded in 2024--2026 | Credit Ankhdjet; ASIC results at block granularity only; FPGA paper centers resource selection |
| Character transformer in LUTs | gateGPT, ZyboGPT | Same application niche | Different scientific question (storage selection); board execution still unverified here |
| Tool-chain / open P&R scaling | CFU Playground, SymbiFlow literature | Open FPGA ML flows exist | Document nextpnr congestion on 100k-LUT ROM netlists as reproducible artifact |

**Additional competitor found in this audit (not in PR #36 bib):** Sekertzis and Dimitrakopoulos, “Trading BRAM for LUTs…” (arXiv:2611.32288, DATE 2027 accepted per arXiv comment). Added as `hybrid_bram_lut` in `refs.bib`.

---

## 3. Claim-to-source inventory (manuscript-facing)

| Claim ID | Wording (supported or forbidden) | Evidence category | Source / path |
|----------|----------------------------------|-------------------|---------------|
| C-ROM-1 | Ternary weights can be stored in mask ROM or LUT INIT | established prior | Ankhdjet, Taalas patent, Xilinx ROM inference |
| C-ROM-2 | We provide the first open mask-ROM compiler | **forbidden** | Ankhdjet already claims (ADR-029) |
| C-MAP-1 | Under matched read latency, explicit INIT vs dist vs BRAM is an open empirical question on XC7A200T | planned hypothesis | S0 E01/E10/E19; incomplete receipts in `results/p_storage_*.json` |
| C-MAP-2 | Distributed ROM beats LUT INIT at every P | **forbidden** (sweep invalid) | Astra P0-1/P0-2; OOC receipts not fair |
| C-MODEL-1 | A predictive model can choose storage family on held-out configurations | planned | S0 E08/O; `eval/storage_model.py` projected until validated |
| C-LLM-1 | We match TeLLMe/PENSA throughput | **forbidden** | Different model, scale, measurement |
| C-BOARD-1 | Board-verified UART logits | **forbidden today** | ADR-050; retracted from `main.tex` |
| C-SW-1 | Held-out TinyStories BPC on official validation | measured_software | `results/model_accuracy.json` (Brief J scope) |
| C-ASIC-1 | SKY130 signoff of projection controller without ROM on die | measured_eda (archived) | `proj3r` receipts, documented in status |

---

## 4. Reviewer objection list (with responses)

1. **“LUT INIT for constants is decades old.”** Agree. Response: contribution is **matched** heterogeneous storage comparison and (when validated) a predictive allocator, not INIT invention.
2. **“Table-Lookup MAC already does LUT-based quant MAC.”** Agree on arithmetic. Response: different stored object (quantised product tables vs packed ternary weights), different scale (LLM projection macros), plus BRAM/dist arms.
3. **“Tridgell already unrolled ternary networks.”** Agree. Response: cite TRETS 2019; differentiate by storage-family study on 7-series with open tools and blind prediction.
4. **“Hybrid BRAM/LUT bit mapping is already in print.”** Cite `hybrid_bram_lut`. Response: SNN bit-plane heuristic vs ternary projection geometry; LLM context; preregistered validation.
5. **“TeLLMe/PENSA/TerEffic solved ternary LLM on FPGA.”** Agree they are stronger **systems**. Response: memory-fed accelerators vs immutable checkpoint; no tok/s ranking; 32-symbol toy model.
6. **“Ankhdjet / Taalas / BitROM / TOM obsolete the ASIC story.”** Response: FPGA paper; cite ROM line; own evidence is open reproducibility and resource law, not 8B silicon.
7. **“655k weights is not an LLM.”** Agree. Response: deliberate small open artifact; quality metrics labelled; hardware claims scoped.
8. **“Open tools cannot route this design anyway.”** Treat as empirical risk. Response: publish scaling limits (pre-route estimates, nextpnr-timed partial routes) as **tool evidence**, not as algorithm failure.
9. **“Where is blind prediction?”** Response: S0 preregistration; until seals exist, label model outputs **projected** only.
10. **“Init gate / bitstream proves weights.”** Partial. Response: INIT decode gate exists; integrated bitstream not shipped; distinguish image identity from functional board proof.

---

## 5. Supported novelty sentences (use only with listed guards)

1. **Resource question:** “We formulate where immutable ternary projection weights should reside on a Xilinx 7-series FPGA—explicit `LUT6_2` initialization, inferred distributed ROM, or initialized block RAM—under a single aligned read contract and output-parallel schedule.” (*Guard:* requires completed matched receipts per S0.*)
2. **Method:** “We pair controlled open-tool implementations with a preregistered predictive model fit only on calibration partitions and evaluated on held-out configurations.” (*Guard:* model blind-validation receipts not yet accepted.*)
3. **Artifact:** “We release a pinned open pipeline from a BitNet-style ternary checkpoint through Verilator bit-exact checks, partial nextpnr-timed placement studies, and documented INIT verification hooks.” (*Guard:* no full-model bitstream; labels per ADR-050.*)
4. **Negative result readiness:** “If explicit INIT offers no advantage, a publishable outcome is a measured explanation of selector and routing costs coupled to a predictor that anticipates that regime.” (*Guard:* honest if sweep confirms null.*)

**Do not use:** “first,” “board-verified,” “outperforms TeLLMe/PENSA,” “dist faster at all P,” “first open mask-ROM compiler,” or vendor tok/s cited as our measurements.

---

## 6. Six repaired bibliography keys (recheck 2026-12-12)

| Key | arXiv / DOI | Title match (primary page) |
|-----|-------------|----------------------------|
| `treelut` | 2501.01511 | OK — TreeLUT / GBDT FPGA |
| `dwn` | 2410.11112 | OK — Differentiable Weightless Neural Networks |
| `lutllm` | 2511.06174 | OK — LUT-LLM memory-based computations |
| `leaf` | 2610.27078 | OK — LEAF LUT-aware efficient attention |
| `llvit` | 2511.00812 | OK — LL-ViT LUT neurons |
| `bitlogic` | 2602.07400 | OK — Framework for Gradient-Based LUT-Native NN (arXiv title uses “Framework”; Scite index variant noted in bib-audit) |

---

## 7. LaTeX deliverable

Anonymous related-work prose for FCCM manuscript integration: [../paper/sections/fccm_related_work.tex](../paper/sections/fccm_related_work.tex) (`\input` from manuscript owner; `main.tex` not edited in Brief I2).