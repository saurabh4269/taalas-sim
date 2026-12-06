# Artifact appendix (FCCM / ACM badges)

**Audience:** artifact evaluators and anyone reproducing claims without the private EDA box.  
**Honesty rule:** numbers in this file come from checked-in `results/` JSON, `receipts/`, or commands in this repository. Missing routed Artix fmax, bitstream, and box-queue experiments stay **not reproduced** here until their JSON exists.

## Badge targets

| Badge | What we provide | What is not claimed |
| --- | --- | --- |
| **Available** | Git checkout, `flake.nix` / `docker/Dockerfile`, Zenodo manifest script, private HF dataset id for large logs | No public Zenodo DOI yet (`make archive-manifest` only) |
| **Functional** | `make artifact-quick` (Verilator + compile + LUT decode check + figures) | Full Xilinx P&R inside CI |
| **Results reproduced** | Receipt chain + `scripts/verify_receipts.py`; box steps in `docs/box-run-queue.md` | Artix post-route clock, board tokens/s until box JSON exists |

## Hardware and software requirements

### Artifact-quick (laptop, &lt;1 h)

| Resource | Minimum |
| --- | --- |
| CPU | 4 cores |
| RAM | 8 GB |
| Disk | 5 GB free |
| OS | Linux or macOS; Linux is tested in CI |
| Software | Python 3.12, Verilator 5.x, pip deps from `requirements.txt` |

Optional: Yosys on `PATH` runs the pack-study OOC smoke; absence skips that receipt stage.

### Artifact-full (EDA box)

| Resource | Minimum |
| --- | --- |
| RAM | 15 GB (+ swap only if documented in AGENTS.md) |
| Tools | LibreLane 3.0.3 (`env/eda.sh`), openXC7 install (`fpga/install_openxc7.sh`), Yosys 0.62 for archived Artix netlists |
| Policy | **One** heavy Yosys/nextpnr/OpenROAD job at a time |

Pinned revisions: `toolchain/pins.json` and `flake.nix` (openXC7 `68a64b2…`, Ankhdjet `b9e3643…`, LibreLane tag `3.0.3`).

### Container path

```bash
docker build -f docker/Dockerfile --target quick -t taalas-sim-quick .
docker run --rm taalas-sim-quick make artifact-quick
```

GitHub Actions workflow `.github/workflows/artifact.yml` runs `make artifact-quick` on the runner (Verilator needs disk for 28 grid sims) and separately builds the Docker `quick` image with cache for reproducibility smoke.

## Reproduction entry points

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
make artifact-quick          # fast checks + receipts under receipts/
make artifact-full           # prints docs/box-run-queue.md plan + results/artifact_full_plan.json
make archive-manifest        # Zenodo/HF file list (does not upload)
python3 scripts/verify_receipts.py --quick
```

**Artifact-full** heavy steps (wall time and RAM are expectations, not guarantees):

| Step id | Command | Wall | RAM |
| --- | --- | --- | --- |
| `artix_rom_lut_route` | `fpga/box_queue/run_artix_rom.sh lut route` | ≤10 h cap | ~12–15 GB |
| `pack_matrix_seq_vcc` | `fpga/box_queue/run_pack_matrix.sh seq_vcc` | minutes–1 h | ~4–8 GB |
| `layer_L1_base_route` | `fpga/box_queue/run_layers.sh L1_base_route` | ≤10 h cap | ~12 GB |
| `ecp5_gate_real` | `fpga/box_queue/run_ecp5_gate.sh real` | ~1–3 h | ~4 GB |
| `board_place` | `fpga/box_queue/run_board.sh place` | ~1–2 h | ~8 GB |
| `slice_probe` | `physical/run_slice_probe.sh slice` | hours | ~12 GB peak Yosys |

Run a single heavy step: `ARTIFACT_FULL_RUN=pack_matrix_seq_vcc make artifact-full`

Full ordered queue: [box-run-queue.md](box-run-queue.md).

## Claims mapped to experiments

| Paper / review claim | Experiment | Reproduce |
| --- | --- | --- |
| Integer reference matches Ankhdjet MAC | `model/test_reference.py` | `make artifact-quick` |
| 28 mask-ROM grids bit-exact | `compile/compile_tiny.py`, `sim/run_sim.py` | `model/test_rtl_logit_match.py` |
| FPGA fixed-point logits bit-exact (CI) | `fpga/test_chip.py` | `make artifact-quick` |
| LUT6_2 holds 32 trits (+1/0/−1) | `fpga/lut_trit.py`, `scripts/decode_init.py` | LUT check stage |
| Pack study 2×2 VCC vs literal | `eval/test_pack_study.py` | `make artifact-quick` |
| SKY130 `proj3r` signoff | `physical/run_box.sh`, `results/physical_proj_proj3r.json` | box + LibreLane pin |
| Artix synthesis/pack counts | `results/fpga_full_pack_seqdiv.json` | archived JSON; route still pending |
| Scaling / efficiency denominators | `eval/scaling.py`, `eval/efficiency.py` | tests in `make artifact-quick` |

Labels in results JSON (`evidence`, `exit_code`, manifest hashes) mark censored or partial runs.

## Provenance and receipts

Each `artifact-quick` stage writes `receipts/<stage>_<ts>.json` with:

- input/output SHA-256
- `toolchain/pins.json` snapshot
- `yosys` / `nextpnr` / `verilator` version lines
- command argv and wall seconds

`scripts/verify_receipts.py` checks:

1. `model/checkpoint/train_meta.json` matches `results/artifact_manifest.json`
2. `fpga/gen/weights.hex` decodes consistently from `fpga/gen/weight_rom_lut.sv` INIT values
3. When present, `runs/fpga/full/chip.json` LUT INIT aggregate matches the SV ROM
4. Receipt output digests still match disk

INIT decoding (32 trits per `LUT6_2`, `00/01/10` codes) lives in `scripts/decode_init.py` and matches the box `decode_init.py`.

## Archive plan (not published by this repo)

| Destination | Content | Script |
| --- | --- | --- |
| **Zenodo** (DOI TBD) | Code tarball, `results/*.json`, receipts, anon PDF | `make archive-manifest` |
| **Hugging Face** `saurabh4269/taalas-sim-runs` (private) | `runs/fpga` logs, `.time` files, large netlists | same manifest |

No upload or DOI minting is performed automatically.

## Expected results (quick path)

After successful `make artifact-quick`:

- `results/logit_bitexact_ci.json` — `chip: ok` when Verilator is present
- `results/artifact_manifest.json` — checkpoint sha256 `3c27a2ed…` (TinyStories primary checkpoint)
- `receipts/artifact_quick_verify.latest.json` — `exit_code: 0`
- `paper/figs/*.png` regenerated from archived `results/*.json`

## Related docs

- Input manifest only: [artifact.md](artifact.md)
- Box order: [box-run-queue.md](box-run-queue.md)
- Live state: [status.md](status.md)