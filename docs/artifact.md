# Artifact audit

The FCCM / ACM artifact appendix is [ARTIFACT.md](ARTIFACT.md) (`make artifact-quick`, `make artifact-full`, receipts, Docker/Nix pins).

Hashes are computed when a report is written. `python3 fpga/box_queue/manifest.py` reads the checkpoint, vocab, weight image, and `b0_gate` wmats if they are on disk, and records a missing file as `present: false`. It does not start EDA.

```bash
python3 fpga/box_queue/manifest.py --write results/artifact_manifest.json
```

The earlier table in this file named `train_meta.json` as `572f212a…` and 300 steps. That was the pre-TinyStories checkpoint. At `da2d133`, `model/checkpoint/train_meta.json` hashes to `3c27a2ed970dbc7b90bcd4a81fdf0889628327d5f28dc301e0169c43ff32a499`. `results/artifact_manifest.json` is that snapshot, including the regression and sparse checkpoints. The queue recomputes the manifest when it runs (`docs/box-run-queue.md`).

`make reproduce` runs the Python checks, including `eval/test_box_queue.py`. It does not call Yosys, nextpnr, or OpenROAD. `make artifact-quick` adds Verilator logit checks, LUT INIT decode verification, figure regeneration, and JSON receipts. `.github/workflows/artifact.yml` builds the Docker quick image (cached) and runs `artifact-quick`. `.github/workflows/smoke.yml` runs the pack-study test and that queue test. The PDF workflow still builds `paper/main.pdf`.

`make -C paper anon` writes `paper/main_anon.pdf` with the author block replaced by "Anonymous submission".

## Not packaged

- The Artix routed fmax and the bitstream. The full route was still using `runs/fpga/full` when this queue was written.
- The latency-matched ROM comparison, the eight-corner pack matrix, the layer sweeps, the real ECP5 gate, the board place, and the one-macro SKY130 probe. Commands are in [box-run-queue.md](box-run-queue.md).
- A Zenodo deposit. There is no DOI yet.
