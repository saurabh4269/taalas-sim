# Related-work notes

Searched 6 December 2026. Links were opened or returned by a web search that day. Claims below are what those pages say. They are not measurements from this repository. Our own numbers stay in `results/` and `docs/`.

## What this repository actually is

A 4-layer character model, 655,360 ternary weights, compiled with Ankhdjet (`b9e3643`) into 320 macros of 64×32. Verilator is bit-exact on 28/28 projections. SKY130 signoff exists for three blocks, not for the whole model:

- `tiny_cirom_tile` includes the mask array (4-bit MAC, TinyTapeout tile).
- `slice_ctrl` and `proj_ctrl` are controllers. In `physical/rtl/proj_ctrl.sv` the ROM is not in the netlist. The 512-bit bitline buses are ports. The final `proj3r` die (1.69 mm², 87.7 mW, setup +4.38 ns at `max_ss_100C_1v60`) is that controller.
- The whole-model ASIC was not placed. The Ankhdjet area estimate for BitNet b1.58 2B on `sky130_v4` is 13,981.40 mm² (`README.md`). That row is an estimate.

FPGA: ECP5 block bitstreams exist (`results/fpga_{slice,tile,proj}.json`). The published projection block is 54.5 MHz. The Artix-7 full model packed at 74.9% `SLICE_LUTX` (`results/fpga_full_pack_seqdiv.json`). Yosys on that netlist reports 54,626 / 269,200 flip-flops, 164 / 365 RAMB36, and 59 / 740 DSP48E1 (`results/fpga_full_shrunk_synth.json`). There is no routed Artix fmax and no Artix bitstream. Pre-route estimates of 29.28 MHz (1 layer) and 29.22 MHz (4 layers) are not routed results.

## Taalas HC1

- Product page: [The path to ubiquitous AI](https://taalas.com/the-path-to-ubiquitous-ai/). Taalas describes a hard-wired Llama 3.1 8B, with a chatbot demo and an inference API. The page, as retrieved, does not publish the die photo, the ROM circuit, or a repo.
- EE Times, [Taalas Specializes to Extremes for Extraordinary Token Speed](https://www.eetimes.com/taalas-specializes-to-extremes-for-extraordinary-token-speed/): HC1 runs Llama 3.1 8B only; more than 16,000 tokens/s/user in the company's account, about 17,000 in some internal tests, and 15,000+ when the reporter tried the demo. The weights are hardwired. A small SRAM holds fine-tunes and a KV cache. Reported build: TSMC N6, about 815 mm², about 250 W, two masks change weights and dataflow. The article compares the idea to structured ASICs (eASIC, gate arrays) and quotes Taalas that the circuit is not the same.
- The Next Platform, 19 February 2026, [Taalas etches AI models onto transistors](https://www.nextplatform.com/compute/2026/02/19/taalas-etches-ai-models-onto-transistors-to-rocket-boost-inference/4092140): "mask ROM recall fabric" plus SRAM. Public comment that a weight and its multiply sit in one transistor, and that the trick is not being published. Next generation described as up to 20 billion parameters on the hard-wired part.
- Patent application [US20250238726A1](https://patents.google.com/patent/US20250238726A1/en): a model core in mask ROM (wires or implant masks) plus a fine-tuning portion. This is a filing, not a datasheet of the shipped HC1.
- A third-party reading, [Saipranav Venkatakrishnan](https://sai-pra.github.io/blog/2026/taalas-architecture/), argues from the patents that the shipped part is exact binary mask ROM plus SRAM, and that multi-bit analog cells are a later density idea. That is an interpretation, not Taalas's own measurement.

None of those pages give a netlist, a PDK, or a way to rebuild HC1. The 17k tok/s figure is theirs. This repo does not confirm it.

## LUT-based neural nets on FPGA

These designs use the LUT as the arithmetic, usually for a whole neuron or an XNOR-popcount. Ours uses a `LUT6_2` as a ROM row: 32 ternary weights, addressed by the column. The multiply is still an add or a subtract in the controller. That is a different use of the LUT.

- [LUTNet](https://arxiv.org/abs/1904.00938), Wang, Davis, Cheung, and Constantinides, FCCM 2019. The K-LUT replaces XNOR-popcount in a binarized net so the Boolean function can be learned. Unrolled and tiled versions. Area and energy claims are on standard vision models, not an LLM, and not a mask ROM.
- [NullaNet](https://arxiv.org/abs/1807.08716), Nazemi, Pasandi, and Pedram, 2018. Binary activations become incompletely specified Boolean functions so the parameters are not fetched from memory. The function is an approximation. Fully connected nets only, in that paper.
- [LogicNets](https://arxiv.org/abs/2004.03021), Umuroglu, Akhauri, Fraser, and Blott, 2020. Sparse, low-bit neurons are enumerated as truth tables and mapped to LUTs. The paper's own comparison says NullaNet samples the table and LogicNets does not. Targets are high-energy physics and intrusion detection, with latency under 15 ns in their abstract. Fan-in is the cost, so the topologies are small and sparse.
- [PolyLUT](https://arxiv.org/abs/2309.02334), Andronic and Constantinides, 2023. The neuron is a multivariate polynomial still hidden inside the same LUT inputs. Same three small tasks. A later pruning paper is [arXiv:2501.08043](https://arxiv.org/abs/2501.08043). Neither is a weight ROM.
- [FINN](https://doi.org/10.1145/3020078.3021744), Umuroglu et al., FPGA 2017. A streaming framework for binarized nets (XNOR and popcount), with a ZC706 result (MNIST and CIFAR-10). Weights are a design parameter of a generated accelerator, not a via mask, and the network is not ternary.
- Survey that places the LUT-neuron line: [arXiv:2506.07367](https://arxiv.org/abs/2506.07367).

A survey of those papers does not turn up a 32-weight-per-`LUT6_2` packing of a ternary checkpoint, and it does not need to: the idea of baking a constant into INIT bits is ordinary FPGA ROM inference. The packing ratio and the rejected base-3 alternative are recorded in `docs/fpga.md`. They are an engineering choice, not a new LUT-neuron algorithm.

## BitNet b1.58 and ternary LLM accelerators

- [BitNet b1.58](https://arxiv.org/abs/2402.17764), Ma et al., 2024. Weights in {-1, 0, +1}, int8 activations, absmean quantization. The abstract says full-precision quality is matched from about the 3B scale under their training recipe. Our model is 655,360 weights and a character corpus. It is the same alphabet, not that result. Training here is 300 steps, final cross-entropy 0.0036 (`README.md`), which is memorisation of a short text.
- [TENET](https://arxiv.org/abs/2509.13765), Huang et al., 2025. Sparse ternary LUT cores, activation sparsity, a decompression table. FPGA prototype on a Stratix 10 MX at 400 MHz (their post-fit report) and a 28 nm synthesis at 500 MHz with SRAM. Weights move; they are not a mask.
- [TeLLMe v2](https://arxiv.org/abs/2510.15926), Qiao, Chen, Zhang, Wang, and Huang, 2025. Table-lookup matmul for a BitNet 0.73B on a KV260, 250 MHz bitstream, up to 25 tok/s decode in their measurement, weights in URAM / off-chip. End-to-end prefill and decode. Much closer to a deployed ternary LLM than this repo, and it is not mask ROM.
- [BitROM](https://arxiv.org/abs/2509.08542), Zhang, Li, Ando, and Yoshioka, 2025. CiROM co-designed with 1.58-bit weights: two ternary weights per transistor, local accumulator, on-die KV eDRAM. Evaluated as a 65 nm design (20.8 TOPS/W and 4,967 kB/mm² in their abstract). They also say a 7B model is more than 1,000 cm² even in an advanced node if you naively lay the weights out. Code: [github.com/Wenlun-Zhang/BitROM](https://github.com/Wenlun-Zhang/BitROM). This is a simulated or layout-estimated accelerator, described by its authors as overcoming the area wall. It is not an open SKY130 signoff of a full LLM, and it is not this flow.
- [Geens, Heldens, Dumoulin, and Verhelst](https://arxiv.org/abs/2604.25183), 2026. A generator that explores LUT accelerators for 1.58-bit GEMM. Again the LUT is the datapath, and the weights are a program for that datapath.
- ISLPED paper "Codebook-Based Acceleration for Ternary Language Model Inference" ([ACM 10.1145/3816440.3818578](https://doi.org/10.1145/3816440.3818578)): a 28 nm GEMV that ingests 6-bit codebook indices. Listed here because the abstract is about ternary LLM inference. The page available to this search was a publisher abstract, so the body was not re-read.

## Hardwired and ROM-weight chips

- Ankhdjet, above, is the compiler this repo calls. Its paper's own claims, which we should not repeat as ours: first open-source weights-to-mask compute-in-ROM compiler on a fabricable open PDK; open-tool signoff (KLayout DRC 0, netgen LVS 0) of the macro; a TinyTapeout / ChipFoundry SKY130 shuttle submission (ttsky26c, silicon expected 2027); digital readout versus an analog sense variant; a negative result on two ternary weights per transistor at 130 nm. The macro contract is that only the via/jog mask changes between weight matrices. Repo: [github.com/mpai17/ankhdjet](https://github.com/mpai17/ankhdjet).
- Taalas HC1, above. Closed tooling, advanced node, an 8B model, product numbers from the company and from press.
- BitROM, above. A research CiROM for billion-parameter ternary models, two weights per device, 65 nm evaluation.
- Older structured-ASIC practice (two-mask or via-programmable gate arrays) is the analogy Taalas offers in the EE Times interview. It is not a neural-net paper. This repo does not re-survey that literature.

## What is not novel

- Ternary weights in {-1, 0, +1}. BitNet b1.58.
- Hardwiring those weights into a mask ROM, or into LUT INIT bits. Taalas, Ankhdjet, BitROM, and ordinary FPGA constant folding.
- Replacing a multiply with an add or a subtract. That is what ternary weights are for, and TENET, TeLLMe, and BitROM all do a version of it.
- Using a LUT as a Boolean neuron, or as a soft-logic MAC table. LogicNets, LUTNet, NullaNet, PolyLUT, FINN, Table-Lookup MAC.
- Digital compute-in-ROM at 28 nm (the A-SSCC QLC macro, DCiROM, DSC-ROM, SPIDER) and a ternary ROM accelerator for edge LLMs (TOM, Guan, Zhang, and Wang, 2026). Those are closed or non-open-PDK designs. The Scite review is `paper/related_work_scite.md`.
- FPGA ternary or BitNet accelerators fed from memory. TerEffic, TeLLMe v2, and PENSA.
- An open SKY130 flow from a ternary checkpoint to a mask and a clean DRC/LVS on a ROM macro. Ankhdjet already published that, and this repo pins their compiler rather than replacing it.
- A full-model Artix bitstream or a routed fmax. We do not have one.
- A language-model quality claim. The network memorizes a short character text.

## What is actually ours

An open, rerunnable artifact around that compiler, for one small model, with the measurements written down:

- The character model, the integer reference, and bit-exact Verilator of all 28 projections, plus a tokens-in / logits-out FPGA top (Q16.16 attention lives only on that top).
- SKY130 signoff of the digital controllers at slice and projection scale, and of the 4-bit tile that does contain a 64×32 mask. `proj3r` is the projection controller: 1.69 mm², 87.7 mW, setup +4.38 ns at the slow corner, hold clean, DRC/LVS/antenna 0, max-cap 0, max-slew not zero (7,123 at `max_ss`). Slack-implied fmax 28.07 MHz at a 40 ns constraint. That is not a frequency sweep, and the weights are not on that die.
- ECP5 bitstreams for the tile controller (103.68 MHz), the slice (79.60 MHz), and one projection plus a LUT ROM (54.5 MHz). No block RAM in those builds.
- A `LUT6_2` encoding that stores 32 ternary weights in one LUT site (2 bits per weight, `I5` tied to 1). 20,480 such cells hold the whole model. A denser base-3 packing was considered and not used, because it needs a decoder outside the LUT (`docs/fpga.md`).
- The Artix pack of that netlist after the dividers were made sequential: 100,787 / 134,600 `SLICE_LUTX` (74.9%). The combinational-divider pack was 281,221 / 134,600 (208%) and was not placed.
- A written record of where the open FPGA tools stop on this netlist. nextpnr 1.0.0 HeAP printed `max placement attempts per cell = 2147483646` and was killed after 41 h. Static placement then finished, and router2 hit a 10 h cap. Full-model overuse went 203134, 92862, 39858 across the first three iterations. The 1-layer slice was already near 5,000 overused wires and falling slowly. Two place-and-route jobs at once on a 15 GB machine used 5 GB of swap. Pre-route estimates for the slice and the full model differ by 0.06 MHz, so the critical path that the placer reports is the shared controller, not the extra ROM layers.

That last item is a scaling study of the tools on this design. It is not a new placer.

## Venues, checked 6 December 2026

arXiv has no deadline. A preprint can go up as soon as the PDF is built. FCCM and FPGA are double-blind, so a submission PDF would drop the author block that this preprint keeps.

| Venue | What was on the official page | Deadline relative to 6 Dec 2026 |
|---|---|---|
| arXiv | always open | open |
| [FPGA 2027](https://www.isfpga.org/call-for-papers/) (California, 14–16 March 2027) | Abstracts 1 Oct 2026 AoE, papers 8 Oct 2026 AoE. Long ≤10 pages, short ≤6, references excluded. HotCRP said the registration deadline had passed. | passed |
| [MLSys 2027](https://mlsys.org/Conferences/2027) (Bellevue, 21–25 June 2027) | Submissions open 19 Oct 2026, deadline 30 Oct 2026, 14:00 PDT. | passed |
| [DATE 2027](https://www.date-conference.com/call-for-papers) (Dresden, 22–24 March 2027) | Research papers: abstract 13 Sep 2026 AoE, paper 20 Sep 2026 AoE, up to 6 pages plus one reference page. Late-breaking results: 29 Nov 2026 AoE. | passed |
| [ASPLOS 2027 workshops](https://www.asplos-conference.org/call-for-workshops-and-tutorials/) | Workshop proposals were due 11 Nov 2026. That call is for proposals to run a workshop, not for our paper. | passed |
| [FCCM 2027](https://www.fccm.org/call-for-papers-2027/) (9–12 May 2027) | Abstract 10 Jan 2027 AoE, paper 17 Jan 2027 AoE. Long ≤8 pages, short ≤4, references excluded. Rebuttal 23–27 Feb 2027. Notification 14 Mar 2027. | **open** |
| [FPL 2027](https://2027.fpl.org/index.html) (Lyon, 30 Aug–3 Sep 2027) | The welcome page names the dates and says workshops are the Thursday and Friday. It does not list a paper deadline. | not verified |

FCCM 2027 is the peer-reviewed venue whose deadline was still in the future on the official call. A 6-page preprint is longer than their short paper and shorter than their long paper, so a submission would be the long category with room to add, or a cut to 4 pages for the short category. FPGA 2027 would have fitted the short-paper length, and that deadline has passed.

Aggregator listings (a "World Conference on TinyML" and similar) were not treated as calls for papers. No official tinyML 2027 symposium page turned up in this search. The 2025 symposium deadline on [researchr](https://conf.researchr.org/home/tinyml-symp-2025) was in 2024.
