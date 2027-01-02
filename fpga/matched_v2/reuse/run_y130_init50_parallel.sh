#!/usr/bin/env bash
# Y130/INIT_50: four y-range partials in parallel, merge to canonical shard.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
elif [ -f "$WS/openxc7-cloud.sh" ]; then
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
fi
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
export P64_PROBE_WORKERS="${P64_PROBE_WORKERS:-4}"
PAR="${PAR:-4}"
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
TILE="BRAM_R_X51Y130"
KEY="INIT_50"
SAFE="${TILE}_${KEY}"
SHARD_DIR="$WORK_ROOT/shards"
PART_DIR="$WORK_ROOT/partials/${SAFE}"
LOG_DIR="$WORK_ROOT/logs"
mkdir -p "$SHARD_DIR" "$PART_DIR" "$LOG_DIR" "$WORK_ROOT/work"
PY="${ROOT}/.venv/bin/python3"
[ -x "$PY" ] || PY=python3

"$PY" -c "from pathlib import Path; from fpga.matched_v2.reuse.p64_arbiter_work_guard import write_work_lock; write_work_lock(Path('$WORK_ROOT/work/$SAFE'), label='$SAFE')"
"$PY" -c "from fpga.matched_v2.reuse.wp03_runner import ensure_runner_worktree; ensure_runner_worktree()"

if [ -f "$SHARD_DIR/${SAFE}.json" ] && "$PY" -c "
import json,sys
d=json.load(open('$SHARD_DIR/${SAFE}.json'))
c=d.get('probe_counts') or {}
sys.exit(0 if int(c.get('n_probes',d.get('n_probes',0)))>=256 else 1)
"; then
  echo "Shard already complete"
  exit 0
fi

run_chunk() {
  local ys="$1" ye="$2" tag="$3"
  local w="$WORK_ROOT/work/${SAFE}_y${ys}_${ye}"
  local pout="$PART_DIR/partial_y${ys}_${ye}.json"
  echo "=== chunk y=${ys}:${ye} work=$w ==="
  rm -rf "$w"
  "$PY" -c "from pathlib import Path; from fpga.matched_v2.reuse.p64_arbiter_work_guard import write_work_lock; write_work_lock(Path('$w'), label='${SAFE}_y${ys}_${ye}')"
  /usr/bin/time -v -o "$LOG_DIR/${SAFE}_y${ys}_${ye}.time" \
    "$PY" -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$TILE" --key "$KEY" --sample-y-step 1 \
    --y-start "$ys" --y-end "$ye" \
    --probe-workers "$P64_PROBE_WORKERS" \
    --work "$w" \
    --partial-out "$pout"
}

export -f run_chunk
export ROOT WORK_ROOT TILE KEY SAFE SHARD_DIR PART_DIR LOG_DIR PY P64_PROBE_WORKERS

chunks=( "0 64" "64 128" "128 192" "192 256" )
if [ "$PAR" -ge 4 ]; then
  # Tail chunk first when racing a coordinator that starts at y=0.
  run_chunk 192 256 d &
  run_chunk 128 192 c &
  run_chunk 64 128 b &
  run_chunk 0 64 a &
  wait
else
  for c in "${chunks[@]}"; do
  # shellcheck disable=SC2086
    set -- $c
    run_chunk "$1" "$2" "$1"
  done
fi

"$PY" -m fpga.matched_v2.reuse.merge_p64_arbiter_shard_partials \
  --tile "$TILE" --key "$KEY" \
  --partials "$PART_DIR"/partial_y*.json \
  --out "$SHARD_DIR/${SAFE}.json"

CANON="$WORK_ROOT/work/${SAFE}/${SAFE}"
mkdir -p "$CANON"
for w in "$WORK_ROOT/work/${SAFE}_y"*; do
  [ -d "$w" ] || continue
  inner="$w/${SAFE}"
  [ -d "$inner" ] && w="$inner"
  shopt -s nullglob
  for probe in "$w"/probe_*; do
  cp -a "$probe" "$CANON/"
  done
  shopt -u nullglob
done

"$PY" -c "
import sys
from pathlib import Path
sys.path.insert(0,'$ROOT')
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import check_shard_file
errs=check_shard_file(Path('$SHARD_DIR/${SAFE}.json'), work_root=Path('$WORK_ROOT'), check_fasm=True)
if errs:
    for e in errs: print(e, file=sys.stderr)
    sys.exit(1)
print('identity+FASM OK')
"

echo "Wrote $SHARD_DIR/${SAFE}.json"