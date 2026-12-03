# Decisions (ADRs)

Format: number, date, decision, reason. Add at the bottom.

- **ADR-001 (2026-12-03)**: Use Ankhdjet (pin `b9e3643`) as the single codebase for compile, RTL, estimates and tile flow. Reason: owner asked for closest to Taalas down to P&R in one codebase (t9u); avoids a parallel toolchain.
- **ADR-002 (2026-12-03)**: ASIC first, FPGA second; open-source tools only (LibreLane, Yosys, OpenROAD, nextpnr). Reason: owner requirement (t9u/t16u).
- **ADR-003 (2026-12-03)**: Ternary weights as mask-ROM contents, no multipliers; signed int8 as two unsigned passes. Reason: Taalas-like hardwiring; int16 accumulator fits fan-in 256.
- **ADR-004 (2026-12-03)**: Keep attention/RMSNorm/RoPE/squared ReLU in Python on the ASIC path; put them in Q16.16 RTL only in `chip_top_fpga`. Reason: matches Ankhdjet's twin split; FPGA shows end-to-end tokens in, logits out.
- **ADR-005 (2026-12-03)**: Do not P&R the whole model on ASIC; place `slice_ctrl`, tile and `proj_ctrl` and use estimates for the rest. Reason: 320 macros exceed 15 GB box memory.
- **ADR-006 (2026-12-03)**: `proj_ctrl` at 40 ns, 1300 um die, repair margins 20/30% and limited corners (`proj3`), then post-GRT repair (`proj3r`) as final. Reason: `proj1` failed setup at 25 ns; `proj2` OOM.
- **ADR-007 (2026-12-03)**: Accept remaining slow-corner max-slew as a warning. Reason: cap 0, typical-corner slew 13, setup/hold/DRC/LVS clean.
- **ADR-008 (2026-12-03)**: Full-model FPGA target is xc7a200t with `LUT6_2` packing, 2 bits per weight, 32 weights per LUT. Reason: fits one device (92.8% LUT) and needs no external decoder; a base-3 packing and multi-ECP5 split were rejected.
- **ADR-009 (2026-12-03)**: Pipelined ROM (`rom_lut_pipe`) is FPGA-only RTL; ASIC RTL untouched. Reason: raised ECP5 fmax (slice 48.5->89.7 MHz).
- **ADR-010 (2026-12-03)**: Cursor Cloud writes code; the box runs heavy EDA; long jobs detached. Reason: owner asked to use Cursor Cloud and save tokens (t17u/t18u); cloud VM lacks tools and RAM.
- **ADR-011 (2026-12-03)**: Abandon pipelined ECP5 `proj_ctrl`. Reason: 7.5 h without convergence; unpipelined result already stands.
- **ADR-012 (2026-12-03)**: Standing docs-upkeep rule in `AGENTS.md` and PR template. Reason: owner request so any agent can take over at any time.
- **ADR-013 (2026-12-03)**: Routine tool use (e.g. `gh` login on the box) needs no confirmation. Reason: owner said so (t21u); irreversible external actions still do.

- **ADR-014 (2026-12-03)**: All-digital flow: SystemVerilog, Verilator, Yosys, OpenROAD, nextpnr. No SPICE, no analog/transistor-level tools, no Quartus. Reason: t5u/t6u. Taalas' weights are digital mask ROM and metal; "quarters" was Quartus, which is the Intel/Altera FPGA tool and does not fit these Xilinx/Lattice/SKY130 targets.
- **ADR-015 (2026-12-03)**: Do not use OpenTaalas / Kanagawa as the primary codebase. Reason: t7u and the t9u "one codebase, closest to Taalas" rule. Kanagawa adds a Haskell compiler, a Docker pin, and machine-written RTL that is hard to debug. OpenTaalas is useful for reading a Llama decoder, not for going through P&R on day one. OpenTallas (bojieli, a different repo) is a performance model only.
- **ADR-016 (2026-12-03)**: Two-stage model plan: a tiny ternary model (hundreds of thousands to about 1M weights) all the way through P&R, then BitNet b1.58 2B as an Ankhdjet estimate plus one representative block. Reason: t15u/t16u; a whole 2B ROM will not fit on the 15 GB box (L-22).
- **ADR-017 (2026-12-03)**: Run the EDA work on the Linux box, not on the owner's Mac. Reason: t12u/t13u. LibreLane, OpenROAD, Yosys and SKY130 are Linux-native; Vivado does not run on macOS. The box had 8 cores, about 15 GB RAM and enough disk for medium blocks.
- **ADR-018 (2026-12-03)**: Keep MiniTaalas and kev-gpt as research checkouts only; adopt kev-gpt's method of matching RTL to a Python integer model bit for bit. Reason: t4u research. kev-gpt was cloned because it was the only surveyed project with measured hardware results (3.16M INT4 on a KV260, about 19k tok/s) and that bit-exact method. MiniTaalas was cloned because its Verilator sims came up in about 15 minutes. Neither is a mask-ROM ASIC flow, so neither became the codebase (ADR-001).
- **ADR-019 (2026-12-03)**: FPGA work uses fully open tools (Yosys, nextpnr, ecppack, later openXC7), not Vivado, even though Vivado ML Standard is a free vendor option for Artix-7 / Zynq-7020 / KV260. Reason: the owner asked for open-source tools (t4u, t16u, ADR-002). ECP5 has the most solid open support and was used for the block builds; the full model needs a larger Xilinx 7-series part, still through openXC7.
- **ADR-020 (2026-12-03)**: Use a Verilator C++ harness for `chip_top_fpga`, not cocotb. Reason: cocotb appeared in the MiniTaalas path and in the early plan, but it is not installed here (L-20).
