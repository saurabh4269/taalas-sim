# Artifact audit

This is the subset that can be checked without starting EDA. The full Artix route is still using `runs/fpga/full`. Do not hash or copy that directory while the process is running.

## Checked in

| File | sha256 | What it is |
|---|---|---|
| `results/pack_study.json` | `4dba7ffc08c595a7ace66c3b06a6e72755414976966f299ffa50fc4ae682158a` | Four `LUT6_2` cells, Yosys 0.33, nextpnr 1.0.0. Both I5 ties: `SLICE_LUTX` 10, four splits. Not the full-chip 2×2. |
| `model/checkpoint/train_meta.json` | `572f212a8b5c23ecf554af3544d747bf7a5cd9495e09d7af4385288e581edb2d` | 300 CPU steps, loss 0.003647. It does not contain the README's 5.7e-6 logit comparison. |

`make reproduce` runs the Python checks that do not call Yosys, nextpnr, or OpenROAD. It is not a rebuild of the placed blocks. `.github/workflows/smoke.yml` runs `eval/test_pack_study.py`. The PDF workflow still builds `paper/main.pdf`.

`make -C paper anon` writes `paper/main_anon.pdf` with the author block replaced by "Anonymous submission".

## Not packaged

- The Artix routed fmax and the bitstream. Both are still `\TODO{}`.
- The full-chip packing 2×2, the 20,480-LUT ROM pack, and the distributed-ROM versus BRAM synthesis. Commands are in [fpga-flow.md](fpga-flow.md). They wait until the route exits.
- A SKY130 die that contains `b0_gate` and its 16 macros. `physical/run_hier_box.sh proj` prepares that netlist on the box, in a second worktree. No GDS has been written. The controller-only `proj3r` block is not that die.
- A Zenodo deposit. There is no DOI yet.
