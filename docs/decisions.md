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
