# P-sweep storage receipts (out-of-context)

Box queue step **(j)** in [box-run-queue.md](../box-run-queue.md) packs one macro worth of ternary weights (2,048 trits per macro; full model 655,360 trits) for each **read width** `P` and **storage style** `s`. **Simulated (bit-exact vs integer reference):** Verilator in CI (`eval/test_weight_storage_p.py`, `eval/test_p_storage_reference.py`). These JSON files are **pack / synth** Yosys and optional nextpnr receipts (**measured** when nextpnr pack counts land) for falsifying [storage-cost-model.md](../storage-cost-model.md) (`eval/storage_model.py`).

## Filename convention

```
results/p_storage_P{P}_{style}.json
```

| Field | Values |
|---|---|
| `P` | `1`, `8`, `32`, `64`, `128` (same as `eval/storage_model.py` `P_SWEEP_BOX`; model JSON also sweeps `16`…`1024`) |
| `style` | `lut`, `dist`, `bram`, `const` |

Aliases accepted by `eval/receipts.py`: `lut_init`→`lut`, `distributed_rom`→`dist`, `constant_folded`→`const`.

## JSON schema (version 1)

Top-level object. Every numeric metric that is not `null` must carry a sibling or nested `*_label` of `measured`, `simulated`, `estimated`, or `projected`, or appear under `resources` with per-field labels as below.

| Key | Type | Required | Meaning |
|---|---|---|---|
| `schema_version` | int | yes | `1` |
| `experiment` | string | yes | e.g. `p_sweep_ooc` |
| `device` | string | yes | `xc7a200t` |
| `macro_trits` | int | yes | Weight depth packed (2048 for one 64×32 macro) |
| `read_parallelism_p` | int | yes | `P` trits per registered read |
| `storage_style` | string | yes | `lut`, `dist`, `bram`, or `const` |
| `label` | string | yes | Evidence class for the run outcome (`measured` when pack finished) |
| `source` | string | yes | Path to this file |
| `inputs` | object | yes | Same shape as `fpga/box_queue/manifest.py` `build()` |
| `tools` | object | no | `yosys`, `nextpnr_xilinx` version lines |
| `exit_code` | int | yes | Process exit code |
| `timing` | object | no | `wall_s`, `peak_rss_kb` |
| `resources` | object | yes | Counts below |
| `resources.slice_lutx` | int \| null | yes | Packed `SLICE_LUTX` from nextpnr |
| `resources.slice_lutx_label` | string | yes | Usually `measured` |
| `resources.lut6_2` | int \| null | no | Yosys `LUT6_2` cell count |
| `resources.ff` | int \| null | no | Flip-flop count |
| `resources.ramb36_equiv` | float \| null | no | RAMB36 + 0.5×RAMB18 |
| `resources.read_path_depth` | int \| null | no | Post-synth logic levels on read datapath (if extracted) |
| `resources.read_path_depth_label` | string | no | `measured` or `simulated` |
| `resources.preroute_fmax_mhz` | float \| null | no | From nextpnr report before route |
| `resources.preroute_fmax_mhz_label` | string | no | `estimated` when pre-route |
| `notes` | string | no | Free text |

Producer on the **box** (after `runs/fpga/full` is free): `fpga/box_queue/run_storage_width.sh` (20 corners). CI smoke: `fpga/p_storage/synth_smoke.sh lut 1` (Yosys only, `slice_lutx` null). Writer: `fpga/p_storage/write_receipt.py`; validator: `eval/receipts.py` on `main`.

## taalas-experiment-v2 (new runs)

New box corners write `schema_version: "taalas-experiment-v2"` per [S0-experiment-spec.md](S0-experiment-spec.md) §10. Required outcome fields include `route_completed`, `route_legal`, `timing_met`, `failure_class`, and per-stage `stages.synthesis` / `stages.routing` / `stages.timing`. Evidence labels use S0 §0.6 (`measured_eda`, `nextpnr_timed`, `preroute_estimate`, `unverified` — not bare `measured`).

Clock target uses `target_mhz = 1000.0 / period_ns` from a single manifest: `fpga/box_queue/clock_manifest.py` generates per-run `runs/fpga/p_storage_P{P}_{style}/ooc.xdc` from `fpga/constraints/p_storage_ooc.xdc`. nextpnr is invoked with `--timing-allow-fail`, `--placer static`, `--router router2`, and `--seed`.

A legal route with a missed constraint is `failure_class: timing_miss` (raw exit may be nonzero); that is **nextpnr_timed** implementation evidence, not a tooling crash. Legacy `schema_version: 1` files in `results/` remain; `eval/migrate_historical_p_sweep.py --summary` reclassifies them for analysis without fabricating log evidence.

RTL emitter: `fpga/p_storage/emit.py` (LUT6_2 INIT macro 0, const-fold cases, OOC tops). Matched latency: one storage register + one `ternary_mac_p` register (two clocks).

## Model comparison fields (optional)

When comparing to `eval/storage_model.py`, writers may add:

```json
"model_predictions": {
  "label": "estimated",
  "source": "eval/storage_model.py",
  "git_head": "<sha>",
  "lut_sites": 1234,
  "ff": 56,
  "ramb36_equiv": 2.0,
  "read_path_depth": 4,
  "fmax_bound_mhz": 210.5,
  "bram_bandwidth_trits_per_cycle": 32
}
```

Falsification: `make storage-model` writes `results/storage_model.json`; `make paper-figs` overlays **measured** pack points from these receipts on the crossover figure.