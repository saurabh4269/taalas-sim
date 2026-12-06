# Related work: Scite literature review for taalas-sim

**Search date:** 6 December 2026 (Asia/Calcutta).
**Corpus:** Scite (`user-scite` connector: `search_literature`, `bibliography`).
**Scope:** a Taalas-style chip with BitNet b1.58 ternary weights hardwired into mask ROM (no multipliers), about 655,360 weights, taken through a fully open-source flow to SKY130 ASIC signoff and to FPGAs (Lattice ECP5, and Xilinx Artix-7 via openXC7 / nextpnr-xilinx with `LUT6_2` packing of 32 ternary weights per LUT).

This note is a source-backed literature review for a research paper on that project. **No reference was invented.** Every paper below was returned by Scite, with metadata taken from Scite (authors, title, year, venue, DOI). Citation tallies are Scite Smart Citation counts at search time. A few abstracts that Scite did not return (licence or empty abstract field) were read from the official arXiv abstract of the **same DOI already returned by Scite**; that is noted on those entries. A machine-formatted BibTeX file of the same records is in [`refs_scite.bib`](refs_scite.bib) (46 entries, 45 unique works).

**How to read a tally.** `citing publications` is the number of distinct citing papers Scite knows. `Smart Citations` are classified citation statements: total (supporting / contrasting / mentioning). A missing tally means Scite had no Smart Citation record yet, which is common for 2025–2026 preprints.

**What this project actually is (for comparisons).** On the ASIC side, mask-ROM arrays are generated with **Ankhdjet** (`gen_macro.sh`); digital logic sums the bitlines. Signoff-clean results reported for this repo are at projection-controller scale (`proj_ctrl`, 1.69 mm², 87.7 mW on SKY130), not a whole-model ASIC place-and-route. On the FPGA side, the same ternary weights become constant LUTs, packed as 32 weights per Xilinx `LUT6_2` for a 655,360-weight BitNet-style model, with an open ECP5 and openXC7 Artix-7 flow.

---

## Method

Targeted Scite queries covered: (i) LUT-mapped neural inference (LogicNets, LUTNet, NullaNet, PolyLUT, and follow-ons); (ii) FINN / hls4ml / BNN FPGA frameworks; (iii) binary and ternary network algorithms and accelerators; (iv) BitNet b1.58 and ternary LLM hardware; (v) compute-in-ROM and hardwired / mask-programmed weights; (vi) OpenROAD, OpenLane, LibreLane, and SKY130 used for accelerators; (vii) nextpnr, openXC7, Project X-Ray, and SymbiFlow. Broad keyword queries were used only to discover candidates. Inclusion was decided on title and abstract relevance, then confirmed by DOI or exact-title lookup. Known canonical works that a keyword ranking missed were looked up by title or DOI and included only when Scite returned a record.

**Excluded.** A retracted 2021 paper that merely mentioned ternary weight networks (`10.1002/int.22457` and its retraction `10.1002/int.22652`). Name collisions on “Taalas” (a person, and Indian classical *taala* music). Unrelated MPEG/NoC “hardwired” papers. No Scite record was found for a peer-reviewed paper by the company Taalas; that commercial context is discussed in the novelty section without a fabricated citation. No paper on **openXC7** itself was found in Scite (the nearest open 7-series flows are nextpnr, SymbiFlow / Project X-Ray, and a 2022 thesis on DSP integration in SymbiFlow, the last of which is listed only in the BibTeX as a verified extra and is not discussed below).

---

## 1. Binary and ternary quantization (the model)

### 1. Courbariaux, Bengio, and David, 2015. BinaryConnect: Training Deep Neural Networks with binary weights during propagations. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.1511.00363)

**Authors:** Matthieu Courbariaux, Yoshua Bengio, Jean-Pierre David.
**Summary:** Trains DNNs with binary (+1/−1) weights during the forward and backward pass, keeping high-resolution weights only for updates.
**Relation:** Establishes multiplier-free binary weights; our weights are ternary {−1, 0, +1} rather than strictly binary, and are frozen into hardware rather than trained on the device.
**Scite tally:** 2,762 citing publications; 117 Smart Citations (1 supporting, 0 contrasting, 116 mentioning).

### 2. Courbariaux, Hubara, Soudry, El-Yaniv, and Bengio, 2016. Binarized Neural Networks: Training Deep Neural Networks with Weights and Activations Constrained to +1 or −1. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.1602.02830)

**Authors:** Matthieu Courbariaux, Itay Hubara, Daniel Soudry, Ran El-Yaniv, Yoshua Bengio.
**Summary:** Extends binarization to both weights and activations, replacing MACs with XNOR and popcount.
**Relation:** Ancestor of FINN-style BNN accelerators. We keep int8 activations and ternary weights, so the arithmetic is add/subtract, not XNOR-popcount.
**Scite tally:** 3,237 citing publications; 1,322 Smart Citations.

### 3. Rastegari, Ordóñez, Redmon, and Farhadi, 2016. XNOR-Net: ImageNet Classification Using Binary Convolutional Neural Networks. Lecture Notes in Computer Science, pp. 525–542. [DOI](https://doi.org/10.1007/978-3-319-46493-0_32)

**Authors:** Mohammad Rastegari, Vicente Ordóñez, Joseph Redmon, Ali Farhadi.
**Summary:** Binary-weight and XNOR networks that approach full-precision ImageNet accuracy with bitwise convolution.
**Relation:** Canonical efficient binary CNN; hardware papers below often start from this approximation. Not an LLM, and weights are not hardwired into a mask.
**Scite tally:** 5,549 citing publications; 3,880 Smart Citations (25 supporting, 2 contrasting, 3,833 mentioning).

### 4. Li, Liu, Wang, Zhang, and Yan, 2016 (arXiv); archival version Liu, Li, Wang, Zhang, and Yan, ICASSP 2023. Ternary Weight Networks. [arXiv DOI](https://doi.org/10.48550/arxiv.1605.04711), [ICASSP DOI](https://doi.org/10.1109/icassp49357.2023.10094626)

**Authors:** Fengfu Li, Bin Liu, Xiaoxing Wang, Bo Zhang, Junchi Yan (ICASSP author order: Bin Liu, Fengfu Li, Xiaoxing Wang, Bo Zhang, Junchi Yan).
**Summary:** Constrains filters to {−α, 0, +α}, replacing multiplies with sign-controlled adds and a cheap scale.
**Relation:** Direct algorithmic ancestor of our {−1, 0, +1} MACs. BitNet b1.58 is the LLM-scale successor we actually implement.
**Scite tally:** arXiv 1,112 citing publications, 454 Smart Citations; ICASSP 251 citing publications, 34 Smart Citations (1 supporting).

### 5. Zhu, Han, Mao, and Dally, 2016. Trained Ternary Quantization. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.1612.01064)

**Authors:** Chenzhuo Zhu, Song Han, Huizi Mao, W. J. Dally.
**Summary:** Learns ternary weights with trained positive/negative scales, reducing precision for mobile deployment.
**Relation:** Another foundational ternary-weight method; we do not train hardware-specific scales, we compile an already-ternary BitNet-style checkpoint into ROM/LUTs.
**Scite tally:** 1,071 citing publications; 327 Smart Citations (5 supporting).

### 6. Wang, Ma, Dong, Huang, Wang, Ma, Yang, Wang, Wu, and Wei, 2023. BitNet: Scaling 1-bit Transformers for Large Language Models. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2310.11453)

**Authors:** Hongyu Wang, Shuming Ma, Li Dong, Shaohan Huang, Huaijie Wang, Lingxiao Ma, Fan Yang, Ruiping Wang, Yi Wu, Furu Wei.
**Summary:** Introduces 1-bit (later refined) Transformer weights at LLM scale, aiming for quality close to full precision.
**Relation:** Software/model paper that motivates 1-bit LLM hardware. We implement the ternary b1.58 refinement, not the earlier purely 1-bit variant.
**Scite tally:** 318 citing publications; 99 Smart Citations.

### 7. Ma, Wang, Ma, Wang, Wang, Huang, Dong, Wang, Xue, and Wei, 2024. The Era of 1-bit LLMs: All Large Language Models are in 1.58 Bits. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2402.17764)

**Authors:** Shuming Ma, Hongyu Wang, Lingxiao Ma, Lei Wang, Wenhui Wang, Shaohan Huang, Li Dong, Ruiping Wang, Jilong Xue, Furu Wei.
**Summary:** Argues that ternary {−1, 0, +1} weights (1.58 bits) match full-precision LLM quality at the 2B-parameter scale (BitNet b1.58).
**Relation:** The quantization our hardware assumes. The paper is algorithmic; it does not present an ASIC or FPGA implementation.
**Scite tally:** 457 citing publications; 180 Smart Citations (2 supporting, 0 contrasting, 178 mentioning).

---

## 2. LUT-mapped and combinational neural inference on FPGA

These works turn neurons into FPGA LUTs or fixed combinational functions. That is close in *device primitive* (weights become LUT INIT bits) but usually *learns* a compact Boolean or polynomial function, rather than packing a fixed ternary weight ROM.

### 8. Nazemi, Pasandi, and Pedram, 2018. NullaNet: Training Deep Neural Networks for Reduced-Memory-Access Inference. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.1807.08716)

**Authors:** Mahdi Nazemi, Ghasem Pasandi, Massoud Pedram.
**Summary:** Trains networks so inference can be implemented with less memory traffic, toward fixed-function logic.
**Relation:** Early “do not fetch weights at run time” line. Followed by NullaNet Tiny, which makes the logic fully combinational.
**Scite tally:** 28 citing publications; 6 Smart Citations.

### 9. Nazemi, Fayyazi, Esmaili, Khare, Shahsavani, and Pedram, 2021. NullaNet Tiny: Ultra-low-latency DNN Inference Through Fixed-function Combinational Logic. IEEE FCCM, pp. 266–267. [DOI](https://doi.org/10.1109/fccm51124.2021.00053)

**Authors:** Mahdi Nazemi, Arash Fayyazi, Amirhossein Esmaili, Atharva Khare, Soheil Nazar Shahsavani, Massoud Pedram.
**Summary:** Short FCCM paper implementing ultra-low-latency DNN inference as fixed combinational logic (no weight memory in the critical path).
**Relation:** Closest NullaNet artifact to “weights folded into gates.” Targets small, low-latency nets, not a ternary LLM-style model, and uses vendor FPGA tools rather than an open 7-series flow.
**Scite tally:** 19 citing publications; 8 Smart Citations. (arXiv preprint `10.48550/arxiv.2104.05421` also exists; the BibTeX records the FCCM version.)

### 10. Wang, Davis, Cheung, and Constantinides, 2019. LUTNet: Rethinking Inference in FPGA Soft Logic. IEEE FCCM, pp. 26–34. [DOI](https://doi.org/10.1109/fccm.2019.00014)

**Authors:** Erwei Wang, James J. Davis, Peter Y. K. Cheung, George Anthony Constantinides.
**Summary:** Maps binarised DNN inference onto native FPGA LUTs as trainable operators, improving area efficiency over LUT-unaware binarised baselines.
**Relation:** The starting point for “LUT as the neuron.” We also occupy LUT INIT bits, but as a packed ternary *weight ROM* (32 weights / `LUT6_2`), not as a learned K-input Boolean neuron.
**Scite tally:** 113 citing publications; 65 Smart Citations.

### 11. Wang, Davis, Cheung, and Constantinides, 2020. LUTNet: Learning FPGA Configurations for Highly Efficient Neural Network Inference. *IEEE Transactions on Computers* 69, pp. 1795–1808. [DOI](https://doi.org/10.1109/tc.2020.2978817)

**Authors:** Erwei Wang, James J. Davis, Peter Y. K. Cheung, George Anthony Constantinides.
**Summary:** Journal extension of LUTNet, training residual binary networks into FPGA LUT configurations.
**Relation:** Same distinction as the FCCM paper: learned LUT functions versus constant-folded ternary ROM packing.
**Scite tally:** 64 citing publications; 36 Smart Citations.

### 12. Umuroglu, Akhauri, Fraser, and Blott, 2020. LogicNets: Co-Designed Neural Networks and Circuits for Extreme-Throughput Applications. IEEE FPL, pp. 291–297. [DOI](https://doi.org/10.1109/fpl50879.2020.00055)

**Authors:** Yaman Umuroglu, Yash Akhauri, Nicholas J. Fraser, Michaela Blott.
**Summary:** Co-designs network topology so each neuron maps directly to a small LUT circuit, aimed at very high throughput or very low latency.
**Relation:** Strong related work on Xilinx LUT mapping of neural nets. LogicNets sparsifies and trains the net to fit the LUT; we compile a fixed BitNet-style weight tensor into ROM macros / packed LUTs and keep a conventional (if tiny) Transformer structure.
**Scite tally:** 191 citing publications; 84 Smart Citations.

### 13. Wang, Auffret, Stavrou, et al., 2023. Logic Shrinkage: Learned Connectivity Sparsification for LUT-Based Neural Networks. *ACM TRETS* 16, pp. 1–25. [DOI](https://doi.org/10.1145/3583075)

**Authors:** Erwei Wang, Marie Auffret, Georgios-Ilias Stavrou, Peter Y. K. Cheung, George Anthony Constantinides, Mohamed S. Abdelfattah, James J. Davis.
**Summary:** Learns which LUT connections to drop so LUT-based nets scale with a better area–accuracy trade-off than the original LUTNet.
**Relation:** Documents the scaling problem of LUT-as-neuron designs. Our packing density problem is different (how many *constant ternary weights* fit in a `LUT6_2`, and how a 75%-full Artix-7 200T routes).
**Scite tally:** 3 citing publications; 1 Smart Citation.

### 14. Andronic and Constantinides, 2023. PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference. IEEE FPT, pp. 60–68. [DOI](https://doi.org/10.1109/icfpt59805.2023.00012)

**Authors:** Marta Andronic, George Anthony Constantinides.
**Summary:** Replaces Boolean LUT neurons with piecewise-polynomial functions stored in LUTs, improving accuracy at ultra-low latency.
**Relation:** Same LUT-as-function family as LUTNet/LogicNets; not a ternary weight ROM and not an LLM.
**Scite tally:** 65 citing publications; 19 Smart Citations.

### 15. Lou, Rademacher, and Boland, 2024. PolyLUT-Add: FPGA-based LUT Inference with Wide Inputs. IEEE FPL, pp. 149–155. [DOI](https://doi.org/10.1109/fpl64840.2024.00029)

**Authors:** Binglei Lou, Richard Rademacher, David Boland.
**Summary:** Extends PolyLUT to wider inputs by decomposing with adders, improving scalability of LUT inference.
**Relation:** Addresses LUT input-width limits; complementary to, but distinct from, packing 32 ternary weights into one `LUT6_2`.
**Scite tally:** 23 citing publications; 6 Smart Citations.

### 16. Gerlinghoff, Choong, and Goh, 2024. Table-Lookup MAC: Scalable Processing of Quantised Neural Networks in FPGA Soft Logic. ACM FPGA, pp. 235–245. [DOI](https://doi.org/10.1145/3626202.3637576)

**Authors:** Daniel Gerlinghoff, Benjamin Chen Ming Choong, Rick Siow Mong Goh.
**Summary:** Implements quantised MACs as table lookups in FPGA soft logic, motivated by 3-bit networks reaching full-precision accuracy.
**Relation:** Closest *arithmetic* cousin on the FPGA: soft-logic table-lookup MAC rather than DSP multipliers. Weights are still a quantised compute table, not a compiled BitNet mask ROM, and the work uses conventional vendor tools.
**Scite tally:** 7 citing publications; 0 Smart Citations.

### 17. Zhu, Zhang, Lee, et al., 2026. Mitigating Scalability Challenges in LUT-Based Neural Networks via Pruning Optimisations. *IEEE Transactions on Computers*. [DOI](https://doi.org/10.1109/tc.2026.3703350)

**Authors:** Xuqi Zhu, Huaizhi Zhang, Junkyu Lee (first three as returned by Scite).
**Summary:** Pruning methods to make LUT-based neural nets scale beyond earlier LogicNets/LUTNet-style designs. (Scite also indexed the 2024 arXiv preprint `10.48550/arxiv.2407.02362`.)
**Relation:** Confirms that LUT-as-neuron designs still struggle at scale in 2026; useful contrast for a 100k-LUT packed-ROM netlist.
**Scite tally:** 2 citing publications; 0 Smart Citations.

---

## 3. BNN / QNN FPGA frameworks and direct hardware mapping

### 18. Umuroglu, Fraser, Gambardella, et al., 2017. FINN: A Framework for Fast, Scalable Binarized Neural Network Inference. ACM FPGA, pp. 65–74. [DOI](https://doi.org/10.1145/3020078.3021744)

**Authors:** Yaman Umuroglu, Nicholas J. Fraser, Giulio Gambardella, Michaela Blott, Philip H. W. Leong, Magnus Jahre, Kees Vissers. (Scite’s BibTeX title is shortened to “Finn”; the search record and the official paper title are the longer title used here.)
**Summary:** End-to-end framework that maps BNNs onto FPGAs with streaming, fully customisable folding, replacing MACs with XNOR-popcount.
**Relation:** The standard open BNN-on-FPGA baseline. FINN typically holds parameters in on-chip memories and targets CNNs; we hardwire ternary LLM-style weights into LUT/mask ROM and use an open Xilinx place-and-route path.
**Scite tally:** 1,449 citing publications; 270 Smart Citations.

### 19. Blott, Preußer, Fraser, et al., 2018. FINN-R: An End-to-End Deep-Learning Framework for Fast Exploration of Quantized Neural Networks. *ACM TRETS* 11, pp. 1–23. [DOI](https://doi.org/10.1145/3242897)

**Authors:** Michaela Blott, Thomas B. Preußer, Nicholas J. Fraser, Giulio Gambardella, Kenneth M. O'Brien, Yaman Umuroglu, Miriam E. Leeser, Kees Vissers. (Scite’s BibTeX title is mangled to “Finn- R”; the TRETS title is the one used here.)
**Summary:** Extends FINN from binary to a broader set of quantised networks, with design-space exploration.
**Relation:** Covers reduced-precision FPGA inference including non-binary quantisation, but still as a programmable/foldable accelerator, not a model-specific mask.
**Scite tally:** 558 citing publications; 140 Smart Citations.

### 20. Duarte, Harris, Jindariani, Kreinar, et al., 2018. Fast inference of deep neural networks in FPGAs for particle physics. *Journal of Instrumentation* 13, P07027. [DOI](https://doi.org/10.1088/1748-0221/13/07/p07027)

**Authors:** J. Duarte, S. Han, P. Harris, S. Jindariani, E. Kreinar, B. Kreis, J. Ngadiuba, M. Pierini, R. Rivera, N. Tran, Z. Wu (and the broader hls4ml collaboration; BibTeX lists these names).
**Summary:** Introduces hls4ml: maps compact DNNs used in LHC triggers onto FPGAs with microsecond-scale latency via HLS.
**Relation:** Another widely used open mapping path (DNN → FPGA). It is latency-oriented and usually keeps weights as constants in HLS, closer in spirit to folding, but at much smaller models than even our 655k-weight net, and typically with vendor Vivado HLS, not openXC7.
**Scite tally:** 740 citing publications; 471 Smart Citations (5 supporting).

### 21. Liang, Yin, Liu, et al., 2018. FP-BNN: Binarized neural network on FPGA. *Neurocomputing* 275, pp. 1072–1086. [DOI](https://doi.org/10.1016/j.neucom.2017.09.046)

**Authors:** Shuang Liang, Shouyi Yin, Leibo Liu (first three as returned by Scite).
**Summary:** FPGA BNN accelerator showing that FPGAs are a strong low-power substrate for bitwise networks.
**Relation:** Early dedicated BNN FPGA design; weights live in on-chip memory, not mask ROM, and the workload is not an LLM.
**Scite tally:** 329 citing publications; 180 Smart Citations.

### 22. Abdelouahab, Pelcat, Sérot, et al., 2017. Tactics to Directly Map CNN Graphs on Embedded FPGAs. *IEEE Embedded Systems Letters* 9, pp. 113–116. [DOI](https://doi.org/10.1109/les.2017.2743247)

**Authors:** Kamel Abdelouahab, Maxime Pelcat, Jocelyn Sérot (first three as returned by Scite).
**Summary:** Argues for *direct hardware mapping* (one hardware instance per CNN operator) and introduces the HADDOC2 tool that emits a synthesizable design from a CNN description.
**Relation:** Conceptual cousin of “the model is the circuit.” It maps CNN dataflow, not a ternary weight mask, and does not go through an open ASIC PDK.
**Scite tally:** 83 citing publications; 40 Smart Citations.

### 23. Su, Seng, and Ang, 2023. Binary Neural Networks in FPGAs: Architectures, Tool Flows and Hardware Comparisons. *Sensors* 23, 9254. [DOI](https://doi.org/10.3390/s23229254)

**Authors:** Yuanxin Su, Kah Phooi Seng, Li-Minn Ang.
**Summary:** Survey of BNN FPGA architectures, tools, and hardware comparisons.
**Relation:** Useful secondary source for positioning FINN-style work; it does not cover BitNet b1.58, compute-in-ROM, or open 7-series P&R at our scale.
**Scite tally:** 16 citing publications; 4 Smart Citations.

### 24. Prakash, Callahan, Bushagour, et al., 2022. CFU Playground: Full-Stack Open-Source Framework for Tiny Machine Learning (tinyML) Acceleration on FPGAs. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2201.01863)

**Authors:** Shvetank Prakash, Tim Callahan, Joseph Bushagour (first three as returned by Scite).
**Summary:** Open software-plus-RTL framework for iterating custom ML function units on FPGAs, integrated with open synthesis and P&R.
**Relation:** Shows that open FPGA toolchains can host ML accelerators, but CFUs sit beside a CPU and do not hardwire a model’s weight tensor into LUT ROM.
**Scite tally:** 10 citing publications; 11 Smart Citations.

---

## 4. Ternary and BitNet LLM accelerators (FPGA and ASIC)

These works run ternary or BitNet-style LLMs on custom hardware. Most still *stream weights from SRAM/HBM* (or keep a compressible on-chip buffer). That is the main split from a mask-ROM / packed-LUT design.

### 25. Yin, Bai, Venkatram, Aggarval, Li, and Mitra, 2025. TerEffic: Highly Efficient Ternary LLM Inference on FPGA. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2502.16473)

**Authors:** Chenyang Yin, Zhenyu Bai, Pranav Venkatram, Shivam Aggarval, Zhaoying Li, Tulika Mitra. (Scite listed the first three; the remaining names are from the official arXiv abstract of this same DOI, which Scite did not return an abstract for.)
**Summary:** FPGA architecture for ternary-quantised LLM inference, with a fully on-chip multi-FPGA configuration and an HBM-assisted single-board configuration. Reports 16,300 tok/s on a 370M model (on-chip) and 727 tok/s on a 2.7B model (HBM, 46 W).
**Relation:** Strong FPGA ternary-LLM baseline. Weights are stored in on-chip memories or HBM, not compiled into a mask or into `LUT6_2` INIT strings, and the flow is not an open-source 7-series / SKY130 signoff path.
**Scite tally:** 21 citing publications; 21 Smart Citations.

### 26. Qiao, Zhang, and Wang, 2025. TeLLMe v2: An Efficient End-to-End Ternary LLM Prefill and Decode Accelerator with Table-Lookup Matmul on Edge FPGAs. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2510.15926)

**Authors:** Ye Qiao, Yifan Zhang, Yian Wang (first three as returned by Scite).
**Summary:** End-to-end edge-FPGA accelerator for ternary LLMs (BitNet-class) using table-lookup matrix multiplication for both prefill and decode.
**Relation:** Shares table-lookup / multiplier-free ternary matmul with our FPGA path, but is an edge accelerator with stored weights, not a model-specific mask ROM, and not an ASIC signoff artifact.
**Scite tally:** 7 citing publications; 6 Smart Citations.

### 27. Kalyanasundaram, Maksymov, and Leong, 2026. PENSA: A Spatial Accelerator for BitNet b1.58 Inference on an HBM-equipped AMD Alveo FPGA. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2611.10648)

**Authors:** Karthikeyan B. Kalyanasundaram, Ivan S. Maksymov, Philip H. W. Leong. (Abstract from the official arXiv page of this Scite-verified DOI.)
**Summary:** End-to-end FPGA accelerator for BitNet b1.58 2B4T on an AMD Alveo U50. Two ternary engines consume packed TQ1_0 weights from eight HBM pseudo-channels (1,280 ternary weights per cycle), with persistent attention and vocabulary units. Reports 58.09 tok/s at context 128 and 24.60 tok/s at context 2048 at 104.1 MHz.
**Relation:** The closest *FPGA BitNet b1.58* system in this set, but it is HBM-fed on a large data-center FPGA with vendor tools, not a hardwired 655k-weight model on an open Artix-7 / ECP5 flow.
**Scite tally:** none at search time.

### 28. Lin and Chang, 2026. VitaLLM: A Versatile, Ultra-Compact Ternary LLM Accelerator with Dependency-Aware Scheduling. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2604.27396)

**Authors:** Zi-Wei Lin, Tian-Sheuan Chang.
**Summary:** 16 nm ASIC accelerator specialised for ternary (BitNet b1.58) LLM inference, with heterogeneous TINT / BoothFlex cores, KV-cache pruning, and dependency-aware scheduling. Reports 70.70 tok/s in 0.223 mm² at 65.97 mW in TSMC 16 nm.
**Relation:** A much more advanced *process node* and a general ternary *engine*, not a model-specific mask. Area and power are not comparable to our 130 nm signoff of a controller/projection slice.
**Scite tally:** 1 citing publication; 5 Smart Citations.

---

## 5. Compute-in-ROM and hardwired weights

This is the family our ASIC side belongs to: the weights are the programming of a ROM or via/mask array, and compute happens on or next to that array.

### 29. Ni, 2021. Compute-in-ROM: a in-memory activation-aware dot-product compute macro for low-cost edge devices. UT Austin thesis. [DOI](https://doi.org/10.26153/tsw/52207)

**Authors:** Can Ni.
**Summary:** Early compute-in-ROM macro for activation-aware dot products aimed at low-cost edge devices.
**Relation:** Documents the CiROM idea before the 2024–2026 digital CiROM series. Not ternary-LLM-specific and not an open-PDK compiler.
**Scite tally:** none at search time.

### 30. Cheong, Wang, Zhou, et al., 2024. A 28 nm 166.9 TOPS/W × Mb/mm² DRAM-Free QLC Compute-in-ROM Macro Supporting High Task-Level Inference Energy Efficiency for Tiny AI Edge Devices. IEEE A-SSCC, pp. 1–3. [DOI](https://doi.org/10.1109/a-sscc60305.2024.10849083)

**Authors:** Ling-An Cheong, Chen Wang, Mufeng Zhou (first three as returned by Scite).
**Summary:** 28 nm digital/QLC compute-in-ROM macro for tiny edge inference without DRAM, reporting a joint energy-density figure of merit.
**Relation:** Silicon-quality CiROM at 28 nm, closed PDK and vendor flow. Our SKY130 work is open-toolchain and ternary, at much older geometry and smaller absolute efficiency.
**Scite tally:** 7 citing publications; 6 Smart Citations. (Scite did not return an abstract.)

### 31. Yu, Liao, Zhou, et al., 2025. DCiROM: A Fully Digital Compute-in-ROM Design Approach to High Energy Efficiency of DNN Inference at Task Level. ASP-DAC, pp. 100–105. [DOI](https://doi.org/10.1145/3658617.3697585)

**Authors:** Tianyi Yu, Tianyu Liao, Mufeng Zhou (first three as returned by Scite).
**Summary:** Fully digital compute-in-ROM methodology aimed at task-level DNN energy efficiency.
**Relation:** Closest *digital CiROM design-method* paper in the commercial-node literature. It is not BitNet-specific, not open-PDK, and not accompanied by an FPGA LUT-packing path.
**Scite tally:** 9 citing publications; 10 Smart Citations. (Scite did not return an abstract.)

### 32. Yu, Chen, Chen, et al., 2025. DSC-ROM: A Fully Digital Sparsity-Compressed Compute-in-ROM Architecture for on-Chip Deployment of Large-Scale DNNs. DATE, pp. 1–6. [DOI](https://doi.org/10.23919/date64628.2025.10993132)

**Authors:** Tianyi Yu, Zhonghao Chen, Yiming Chen (first three as returned by Scite).
**Summary:** Adds sparsity compression so larger DNNs can be deployed entirely in digital compute-in-ROM.
**Relation:** Same group’s scaling step for on-chip weight deployment. Still a custom 28 nm-class architecture, not an open SKY130 / FPGA compiler stack.
**Scite tally:** 6 citing publications; 7 Smart Citations.

### 33. Liao, Yu, Yi, et al., 2025. SPIDER: A Sparsity-Aware High-Density Compute-in-ROM Architecture for Large-Scale Neural Networks On-Chip Deployment. CCMCC, pp. 1–7. [DOI](https://doi.org/10.1109/ccmcc67628.2025.11380409)

**Authors:** Tianyu Liao, Tianyi Yu, Teng Yi (first three as returned by Scite).
**Summary:** Sparsity-aware, high-density compute-in-ROM architecture for deploying large NNs entirely on chip.
**Relation:** Further evidence that “put the whole model in ROM on the die” is an active 2025 line of work, in closed advanced-node tooling.
**Scite tally:** none at search time. (Scite did not return an abstract.)

### 34. Jiang, Li, Pan, et al., 2026. A 28 nm 105.4 TOPS/W Via-Programmed Digital Compute-in-ROM Accelerator With In-Cell Multiplication and Trimmed Adder Tree. IEEE ESSERC, pp. 149–152. [DOI](https://doi.org/10.1109/esserc71398.2026.11781878)

**Authors:** Minghan Jiang, Xinran Li, Jianan Pan (first three as returned by Scite).
**Summary:** Via-programmed digital compute-in-ROM accelerator at 28 nm, with in-cell multiplication and a trimmed adder tree, reporting 105.4 TOPS/W.
**Relation:** Via- or mask-programmed weights plus digital accumulation is mechanically close to our ASIC ROM. It is a commercial-node custom macro, not an open-PDK, BitNet-compiler, or FPGA artifact.
**Scite tally:** none at search time. (Scite did not return an abstract.)

### 35. Guan, Zhang, and Wang, 2026. TOM: A Ternary Read-only Memory Accelerator for LLM-powered Edge Intelligence. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2602.20662)

**Authors:** Hongyi Guan, Yijia Zhang, Wenqiang Wang.
**Summary:** Addresses the edge-LLM memory wall with a ternary *read-only memory* accelerator, so model weights sit in ROM rather than being repeatedly fetched from off-chip DRAM.
**Relation:** One of the two closest *idea-level* papers after Ankhdjet: ternary weights in ROM for LLM inference. It is an accelerator architecture, not an open SKY130 compiler plus open FPGA packing flow, and Scite’s abstract does not claim a LibreLane/OpenROAD signoff on an open PDK.
**Scite tally:** 3 citing publications; 3 Smart Citations (1 supporting).

### 36. Pai, 2026. Ankhdjet: An Open-Source Compiler for Mask-Programmed Ternary Compute-in-ROM on an Open PDK. arXiv preprint. [DOI](https://doi.org/10.48550/arxiv.2608.26206)

**Authors:** Mohnish Pai.
**Summary:** Open-source compiler that lowers a HuggingFace ternary (BitNet b1.58-class) checkpoint to a via-mask program of a fixed compute-in-ROM macro on the open SKY130 PDK, verified with open tools. Claims (1) a weights-to-mask CiROM compiler on a fabricable open PDK, taken through full open-toolchain signoff twice with two weight matrices in an identical flow in which only the mask differs, and (2) a CiROM macro submitted for fabrication on an open PDK (TinyTapeout). The abstract also cites a commercial chip, Taalas HC1, as having validated hardwired weights on an advanced node with closed tooling.
**Relation:** **The closest prior work, and not merely “related”: this repo’s ASIC mask-ROM arrays are generated by Ankhdjet.** Novelty claims in a taalas-sim paper must treat Ankhdjet as infrastructure being *used*, not as a result being introduced. What this repo adds around that compiler is a BitNet-style *model integration* (655,360 weights, 320 macros), projection-controller signoff numbers, a full FPGA mapping with `LUT6_2` packing, and an open ECP5 / openXC7 Artix-7 path. The whole-model ASIC is not place-and-routed here (macros exceed the build machine); area for a 2B-class BitNet on SKY130 is an Ankhdjet estimate, not a layout in this repo.
**Scite tally:** none at search time.

---

## 6. Open-source ASIC flows and SKY130 accelerators

### 37. Ajayi, Chhabria, Fogaça, et al., 2019. Toward an Open-Source Digital Flow. ACM/IEEE DAC, pp. 1–4. [DOI](https://doi.org/10.1145/3316781.3326334)

**Authors:** Tutu Ajayi, Vidya A. Chhabria, Mateus Paiva Fogaça (first three as returned by Scite).
**Summary:** Early public report on the OpenROAD project: a self-driving, open-source digital layout implementation toolchain.
**Relation:** The P&R engine behind LibreLane / OpenLane, which this project (and Ankhdjet) use for SKY130 signoff. The paper is about the EDA system, not ML accelerators.
**Scite tally:** 329 citing publications; 103 Smart Citations. (Scite did not return an abstract.)

### 38. Ghazy and Shalan, 2024. OpenLane: The Open-Source Digital ASIC Implementation Flow. CISPA record. [DOI](https://doi.org/10.60882/cispa.27195945)

**Authors:** Ahmed Ghazy, Mohamed Shalan.
**Summary:** Record describing OpenLane, the open-source RTL-to-GDSII flow built around Yosys and OpenROAD. Scite’s official metadata gives year 2024 and this CISPA DOI; no Smart Citation tally or journal venue was attached.
**Relation:** Direct ancestor of the LibreLane flow used for our SKY130 runs. Not an ML paper.
**Scite tally:** none at search time.

### 39. Modaresi, Guthaus, and Eshraghian, 2023. OpenSpike: An OpenRAM SNN Accelerator. IEEE ISCAS, pp. 1–5. [DOI](https://doi.org/10.1109/iscas46773.2023.10182182)

**Authors:** Farhad Modaresi, Matthew R. Guthaus, Jason K. Eshraghian.
**Summary:** Spiking-neural-network accelerator built with fully open EDA tools, the SkyWater 130 nm PDK, and OpenRAM memory macros; taped out with over one million synaptic weights, clocked at the frequency reported in the paper.
**Relation:** The clearest published precedent for *an ML accelerator taken through open tools on SKY130 to tapeout*. Weights are reprogrammable SRAM (OpenRAM), not a model-specific mask ROM, and the model is an SNN, not BitNet.
**Scite tally:** 18 citing publications; 5 Smart Citations.

---

## 7. Open-source FPGA place-and-route

### 40. Hung, Wolf, Bazanski, Shah, et al., 2019. Yosys+nextpnr: An Open Source Framework from Verilog to Bitstream for Commercial FPGAs. IEEE FCCM, pp. 1–4. [DOI](https://doi.org/10.1109/fccm.2019.00010)

**Authors:** David Shah, Eddie Hung, Clifford Wolf, Serge Bazanski, Dan Gisselquist, Miodrag Milanovic.
**Summary:** Introduces a fully free Verilog-to-bitstream flow: Yosys for synthesis and nextpnr for place, route, and bitstream, initially for Lattice iCE40 and ECP5.
**Relation:** This is the P&R tool of our ECP5 builds and, via nextpnr-xilinx, of the Artix-7 builds. The paper does not discuss ML netlists or 7-series at 75% LUT occupancy; our routing runtime and congestion are a workload the 2019 paper did not characterise.
**Scite tally:** 151 citing publications; 37 Smart Citations.

### 41. Murray, Elgammal, and Betz, 2020. SymbiFlow and VPR: An Open-Source Design Flow for Commercial and Novel FPGAs. *IEEE Micro* 40, pp. 49–57. [DOI](https://doi.org/10.1109/mm.2020.2998435)

**Authors:** Kevin E. Murray, Mohamed A. Elgammal, Vaughn Betz.
**Summary:** Describes the SymbiFlow / VPR open flow, including support for commercial devices (the 7-series family via Project X-Ray is part of that ecosystem).
**Relation:** The open 7-series device database (prjxray) that openXC7 and nextpnr-xilinx depend on. No Scite paper on openXC7 itself was found; this and the nextpnr FCCM paper are the citable tool foundations.
**Scite tally:** 44 citing publications; 8 Smart Citations.

---

## Novelty assessment

### Already done

Hardwiring or folding a neural net into digital logic is not a new idea. Direct hardware mapping of CNNs (HADDOC2), weight-stationary constants in hls4ml, and especially the LUT-as-neuron line (NullaNet, LUTNet, LogicNets, PolyLUT, Table-Lookup MAC) already turn parameters into FPGA LUT configuration. Binary and ternary *algorithms* are mature (BinaryConnect, BNN, XNOR-Net, TWN, TTQ). BitNet and BitNet b1.58 supply the LLM-scale ternary recipe. FPGA and ASIC *accelerators* for ternary / BitNet models already exist (FINN and FINN-R for BNNs; TerEffic, TeLLMe v2, and PENSA for ternary LLMs on FPGA; VitaLLM as a 16 nm ternary LLM ASIC). A substantial 2024–2026 literature on **digital compute-in-ROM** (Ni; Cheong et al.; DCiROM, DSC-ROM, SPIDER; Jiang et al.; TOM) puts DNN or LLM weights in ROM macros at commercial nodes. Open EDA is also published: OpenROAD, OpenLane, nextpnr, SymbiFlow, and at least one ML chip (OpenSpike) taped out on SKY130 with open tools, using reprogrammable SRAM.

**Taalas**, the commercial inspiration, did not appear in Scite as a peer-reviewed paper. Pai (2026) refers to a commercial chip, Taalas HC1, as having validated hardwired weights with closed tooling. That is industry context, not a citable academic result from this search.

### The closest paper, and a conflict of credit to avoid

**Ankhdjet (Pai, 2026, arXiv:2608.26206) is very close, and this repository uses it.** It is an open-source compiler from a BitNet b1.58-class checkpoint to a mask-programmed ternary compute-in-ROM macro on SKY130, with open-toolchain signoff and a TinyTapeout submission. Our ASIC ROMs are generated by that compiler. A paper on taalas-sim cannot claim “the first open-source mask-programmed ternary CiROM on SKY130,” “the first open weights-to-mask compiler,” or the Ankhdjet bitcell/macro architecture as its own. Those claims belong to Pai (2026). TOM (Guan et al., 2026) is the next-closest *independent* system idea (ternary ROM for edge LLMs) but is not an open-PDK compiler and is not used by this repo.

### What is still plausibly new in *this* project

Framed honestly, the contribution is a **reproducible, dual-target implementation and measurement** around Ankhdjet’s ASIC macros, not a new CiROM compiler:

1. **FPGA mapping of the same ternary mask-ROM model**, including a specific packing of 32 ternary weights per Xilinx `LUT6_2`, a complete 655,360-weight BitNet-style netlist, and an attempt to close P&R on an Artix-7 200T with **openXC7 / nextpnr-xilinx** (plus a completed ECP5 block-level bitstream path). LUTNet/LogicNets learn LUT functions; PENSA/TerEffic/TeLLMe run BitNet-class models from HBM or on-chip RAM with vendor FPGA tools. A fully open 7-series flow at ~75% LUT occupancy on a hardwired ternary weight ROM is not something the papers above report.
2. **One documented stack from a single small model to both SKY130 signoff (controller / projection level) and two FPGA families**, with bit-exact references, utilisation, and a written record of open-tool failures at this scale (placer hangs, router congestion, JSON/`compat-int` issues). OpenSpike is the open-SKY130 ML tapeout precedent, but for a reprogrammable SNN, not this model or this FPGA path.
3. **Measured pack and (when routing finishes) fmax / bitstream numbers** for that 655k-weight FPGA design, and signoff metrics for `proj_ctrl` (1.69 mm², 87.7 mW, +4.38 ns setup slack at the slow corner). These are implementation benchmarks, not a new algorithm.

### What not to claim

- Not the invention of weights-in-silicon or of ternary / BitNet quantization.
- Not the first FPGA LUT-based neural inference, and not a new LUT-training method.
- Not the first ternary LLM FPGA or ASIC *accelerator* (PENSA, TerEffic, TeLLMe, VitaLLM).
- Not the first open SKY130 ML tapeout (OpenSpike) and not the first open CiROM compiler (Ankhdjet).
- Not a whole-model SKY130 place-and-route of 320 macros, and not a 2B-parameter chip (Ankhdjet’s own SKY130 estimate for BitNet b1.58 2B is far beyond a reasonable die).
- Until the Artix-7 router finishes, not a measured post-route fmax or a released bitstream.

A defensible paper pitch is: **an open, reproducible weights-in-logic implementation and benchmark of BitNet-style ternary mask ROM, built on Ankhdjet for ASIC and extended with a packed-LUT open FPGA flow**, with honest comparisons to LUTNet/LogicNets (different LUT use), to PENSA/TerEffic/TeLLMe (same model family, stored weights, vendor tools), to TOM and the DCiROM family (ROM weights, closed or non-open-PDK tooling), and to OpenSpike (open SKY130, different model and memory).

---

## The five closest prior works

| Rank | Work | Why it is close |
|---|---|---|
| 1 | Pai, 2026. Ankhdjet. arXiv:2608.26206 | Same idea (BitNet b1.58 ternary weights as a SKY130 mask-programmed CiROM) and the **compiler this repo actually runs**. Credit must be explicit. |
| 2 | Guan, Zhang, and Wang, 2026. TOM. arXiv:2602.20662 | Independent ternary ROM accelerator for edge LLMs; closest *non-Ankhdjet* “weights live in ROM” LLM system in this search. |
| 3 | Yu / Liao / Cheong et al., 2024–2025. DCiROM, DSC-ROM, SPIDER, A-SSCC QLC CiROM | A mature digital compute-in-ROM line for putting a whole DNN on the die, at 28 nm-class closed tooling. |
| 4 | Umuroglu et al., 2020, LogicNets; Wang et al., 2019/2020, LUTNet (and PolyLUT / Table-Lookup MAC) | Closest FPGA-primitive work: neural parameters become LUT configuration. They learn a LUT function; we pack a constant ternary weight ROM. |
| 5 | Kalyanasundaram et al., 2026, PENSA; also Yin et al., 2025, TerEffic, and Qiao et al., 2025, TeLLMe v2 | Closest FPGA *BitNet / ternary LLM* systems, but HBM- or memory-fed on vendor toolchains, not a hardwired open-flow Artix-7/ECP5 design. |

---

## Search limitations

- Scite keyword ranking on short Boolean queries is very broad (millions of hits). Inclusion is based on title/abstract screening plus exact-title and DOI lookups, not on a PRISMA-style exhaustive screen of every hit.
- Several 2024–2026 conference papers (A-SSCC, DCiROM, SPIDER, ESSERC, OpenROAD) had no abstract in the Scite payload; their one-line summaries stay close to the verified title and venue and are marked.
- TerEffic and PENSA abstracts were read from arXiv for the same DOIs Scite had already returned.
- Scite author lists on some conference records are truncated to the first three names; where the BibTeX export had a longer list, the longer list is used.
- Full text was often licence-restricted in Scite (`contentDenied`); this review does not claim to have read those PDFs.
- LibreLane, as a named fork, did not appear as a distinct scholarly paper in this search (OpenLane / OpenROAD did).
- Counts are whatever Scite’s index held on 6 December 2026 and include self-citations; they are not a substitute for reading the papers.

## Bibliography file

All 46 verified DOIs, including the 2016 and 2023 records of Ternary Weight Networks, are in [`refs_scite.bib`](refs_scite.bib), produced by Scite’s `bibliography` tool (46 found, 0 not found).


---

## Additional verified records in the BibTeX

These DOIs were returned by Scite and are in [`refs_scite.bib`](refs_scite.bib) but are only listed here, to keep the numbered review near the 25–40 target:

- Conti, Schiavone, and Benini, 2018. XNOR Neural Engine: A Hardware Accelerator IP for 21.6-fJ/op Binary Neural Network Inference. *IEEE TCAD* 37, pp. 2940–2951. [DOI](https://doi.org/10.1109/tcad.2018.2857019). Scite tally: 179 citing publications; 99 Smart Citations. A silicon BNN IP (not LUT-ROM or open-PDK).
- Lane and Sahafi, 2025. ADNA: Automating Application-Specific Integrated Circuit Development of Neural Network Accelerators. *Electronics* 14, 1432. [DOI](https://doi.org/10.3390/electronics14071432). Scite tally: 2 citing publications; 1 Smart Citation. Automation of NN ASICs, not weights-in-ROM.
- Baungarten-Leon, 2026. From RTL to Fabrication: Survey of Open-Source EDA Tools and PDKs. *Electronics* 15, 1048. [DOI](https://doi.org/10.3390/electronics15051048). Scite tally: 1 citing publication. A survey of the open digital flow, useful background for OpenROAD/OpenLane/SKY130.
- Hartnett, 2022. Integration of Digital Signal Processing Block in SymbiFlow FPGA Toolchain for Artix-7 Devices. University of Massachusetts Amherst report. [DOI](https://doi.org/10.7275/31161105). No Scite tally. Documents open Artix-7 tooling (DSP in SymbiFlow), not an ML design.
