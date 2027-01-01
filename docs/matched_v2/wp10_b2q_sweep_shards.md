# WP10 B2Q bound sweep — parallel shards (xc7a200t)

Run at pinned git commit **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** (or current `cursor/geometry-reuse-v1-d574` head with checkpoint pin). Each agent:

```bash
cd taalas-sim
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
export PYTHONPATH=.
# verify pinned weights before EDA
.venv/bin/python -c "from model.checkpoint_pin import inspect_primary_checkpoint_model as i; x=i(); print(x); assert not x.get('skip_reason')"
bash fpga/matched_v2/runner/run_geometry_reuse_corrected_bound_sweep.sh
```

Shard env (disjoint cells; same script):

| Shard | `SHARD_INDEX` | `SHARD_COUNT` | Cells (family P seed) |
|------:|---------------|---------------|------------------------|
| A | 0 | 3 | bram P8 s7; init_s P8 s7; lutram P64 s7; logic P64 s7; init_p P8 s13; bram P64 s13; init_s P64 s13; lutram P8 s29; logic P8 s29; init_p P64 s29 |
| B | 1 | 3 | lutram P8 s7; logic P8 s7; init_p P64 s7; bram P8 s13; init_s P8 s13; lutram P64 s13; logic P64 s13; init_p P8 s29; bram P64 s29; init_s P64 s29 |
| C | 2 | 3 | init_p P8 s7; bram P64 s7; init_s P64 s7; lutram P8 s13; logic P8 s13; init_p P64 s13; bram P8 s29; init_s P8 s29; lutram P64 s29; logic P64 s29 |

Example (shard B, auto RAM parallelism):

```bash
export SHARD_INDEX=1 SHARD_COUNT=3
setsid nohup /usr/bin/time -v -o logs/b2q_shard1.time \
  bash fpga/matched_v2/runner/run_geometry_reuse_corrected_bound_sweep.sh \
  > logs/b2q_shard1.log 2>&1 &
```

Job order in the driver (30 lines): seeds **7,13,29** × P **8,64** × families **bram,lutram,init_p,init_s,logic**. Skips cells that already have `gate_ok` audit sidecars under `results/matched_v2/prospective/runs/B2Q/`.

Do not merge area/fmax into cohort scoring until **30/30** gated; report **gated count** only during sweep.

## Merging shard PRs (coordinator on `cursor/geometry-reuse-v1-d574`)

After `cursor/b2q-sweep-shard1` / `shard2` land into the integration branch:

```bash
git merge origin/cursor/b2q-sweep-shard1   # repeat per shard
PYTHONPATH=. python3 eval/matched_v2/prospective/import_shard_b2q_receipts.py \
  --src results/matched_v2/prospective/runs
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py
```

`import_shard_b2q_receipts.py` re-runs `validate_bound_core_receipt`, pinned checkpoint SHA,
**toolchain parity** (`resolved_sources.tools.chipdb` path+sha256 and
`fpga/constraints/p_storage_ooc.xdc` sha256 must match all **30** T16 reference cores —
`xc7a200tsbg484.bin`, not `fbg676`), **nextpnr device attestation** (parse `nextpnr.log` on
publish/import; store `toolchain_verification.nextpnr_log_sha256`; optional
`nextpnr_log_commit` for a git-tracked log — never stamp without a real log file), and per-receipt audit checks (`{receipt_stem}.loaded_memory_audit.json`,
`gate_ok` + family/p/seed match). Prints `cohort gated X/30` via `verify_planned_gated_audits`.
Shard agents: set `CHIPDB` / `ARTIX7_CHIPDB` to **tsbg484**; publish writes one **`.loaded_memory_audit.json` per receipt**, not shared `b2q_loaded_memory_audit.json`. Cohort H1/H2 scores only when
`target_receipts_gated == 30` (`awaiting_all_gated_targets` until then). Failed routes stay out of
`runs/B2Q` (no `gate_ok` publish); the scorer lists them under `invalid_targets` if a non-gated
receipt is present.