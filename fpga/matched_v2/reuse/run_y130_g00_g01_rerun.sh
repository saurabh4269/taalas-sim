#!/usr/bin/env bash
# Rerun BRAM_R_X51Y130 tile-keys for shard_plan groups 0 and 1 (four shards, parallel).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
elif [ -f "$WS/openxc7-cloud.sh" ]; then
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
else
  echo "openXC7 env missing" >&2
  exit 1
fi
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
export CHIPDB="${CHIPDB:-${ARTIX7_CHIPDB}/xc7a200tsbg484.bin}"
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
SHARD_DIR="$WORK_ROOT/shards"
LOG_DIR="$WORK_ROOT/logs"
mkdir -p "$SHARD_DIR" "$LOG_DIR" "$WORK_ROOT/work"
PY="${ROOT}/.venv/bin/python3"
if [ ! -x "$PY" ]; then
  PY=python3
fi
run_shard() {
  local tile="$1" key="$2"
  local safe="${tile}_${key}"
  local out="$SHARD_DIR/${safe}.json"
  echo "=== RUN $tile $key ==="
  rm -rf "$WORK_ROOT/work/${safe}"
  /usr/bin/time -v -o "$LOG_DIR/y130_rerun_${safe}.time" \
    "$PY" -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$tile" --key "$key" --sample-y-step 1 \
    --work "$WORK_ROOT/work/${safe}" \
    --shard-out "$out"
  "$PY" -c "
import re, sys
from pathlib import Path
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import fasm_errors
work_root, tile, key = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
errs = fasm_errors(work_root, tile, key, label=f'{tile}_{key}')
n = sum(1 for _ in (work_root / 'work' / f'{tile}_{key}').rglob('routed.fasm'))
if errs:
    print('FASM CHECK FAIL', tile, key, file=sys.stderr)
    for e in errs:
        print(e, file=sys.stderr)
    sys.exit(1)
print(f'FASM OK {tile} {key}: {n} routed.fasm files')
" "$WORK_ROOT" "$tile" "$key"
  "$PY" -c "import json; d=json.load(open('$out')); print(json.dumps(d.get('probe_counts') or {'n_probes': d.get('n_probes')}))"
}
export -f run_shard
export ROOT WORK_ROOT SHARD_DIR LOG_DIR PY
t0=$(date +%s)
pairs=(
  "BRAM_R_X51Y130	INIT_00"
  "BRAM_R_X51Y130	INITP_00"
  "BRAM_R_X51Y130	INIT_08"
  "BRAM_R_X51Y130	INITP_01"
)
pids=()
for pair in "${pairs[@]}"; do
  tile="${pair%%	*}"
  key="${pair#*	}"
  run_shard "$tile" "$key" &
  pids+=($!)
done
fail=0
for pid in "${pids[@]}"; do
  if ! wait "$pid"; then
    fail=1
  fi
done
if [ "$fail" -ne 0 ]; then
  echo "One or more shards failed" >&2
  exit 1
fi
for g in 0 1; do
  "$PY" -m fpga.matched_v2.reuse.rebuild_p64_arbiter_group_manifest \
    --group "$g" --wall-s "$(($(date +%s) - t0))"
done
"$PY" -m fpga.matched_v2.reuse.verify_p64_arbiter_groups --expect 0 1
echo "Y130_G00_G01_RERUN_OK wall_s=$(($(date +%s) - t0))"