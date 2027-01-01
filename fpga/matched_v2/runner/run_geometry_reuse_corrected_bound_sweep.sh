#!/usr/bin/env bash
# WP10 corrected prospective: 30 B2Q cells via bound matched_v2 runner (P8/P64 only).
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

PYTHON="${PYTHON:-$REPO_ROOT/.venv/bin/python}"
if [ ! -x "$PYTHON" ]; then
  python3 -m venv "$REPO_ROOT/.venv"
  "$REPO_ROOT/.venv/bin/pip" install -q -r "$REPO_ROOT/requirements.txt"
  PYTHON="$REPO_ROOT/.venv/bin/python"
fi
export PYTHON

"$PYTHON" - <<'PY' || exit 2
from model.checkpoint_pin import inspect_primary_checkpoint_model
info = inspect_primary_checkpoint_model()
print(
    "sweep checkpoint:",
    f"sha256={info.get('sha256')}",
    f"bytes={info.get('bytes')}",
    f"pinned={info['pinned_sha256']}",
)
if info.get("skip_reason"):
    raise SystemExit(info["skip_reason"])
PY

PRED="$REPO_ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.json"
if [ ! -f "$PRED" ]; then
  echo "missing frozen predictions seal" >&2
  exit 2
fi

# nextpnr peak ~2.2–2.4 GiB/cell on this cloud VM; default parallel = RAM budget (~2.5 GiB/job).
if [ -z "${PARALLEL_JOBS:-}" ] && command -v free >/dev/null 2>&1; then
  _avail_kb=$(free | awk '/^Mem:/{print $7}')
  _ram_jobs=$(( _avail_kb / 2500000 ))
  if [ "$_ram_jobs" -lt 1 ]; then _ram_jobs=1; fi
  if [ "$_ram_jobs" -gt 6 ]; then _ram_jobs=6; fi
  PARALLEL_JOBS=$_ram_jobs
else
  PARALLEL_JOBS=${PARALLEL_JOBS:-$(nproc 2>/dev/null || echo 4)}
fi
export PARALLEL_JOBS

SHARD_INDEX=${SHARD_INDEX:-0}
SHARD_COUNT=${SHARD_COUNT:-1}
export SHARD_INDEX SHARD_COUNT

run_one() {
  local fam=$1 p=$2 seed=$3
  local style
  case "$fam" in
    lutram) style=dist ;;
    logic) style=logic_inferred ;;
    *) style="$fam" ;;
  esac
  local dest="$REPO_ROOT/results/matched_v2/prospective/runs/B2Q/P${p}/s${seed}/B2Q"
  local canon="p_storage_P${p}_${style}_s${seed}_geometry_reuse_corrected_v1.json"
  local audit="${canon%.json}.loaded_memory_audit.json"
  if [ -f "$dest/$canon" ] && [ -f "$dest/$audit" ]; then
    if "$PYTHON" -c "
import json,sys
p='$dest/$audit'
d=json.load(open(p))
sys.exit(0 if d.get('gate_ok') else 1)
" 2>/dev/null; then
      echo "skip gated $fam P$p s$seed"
      return 0
    fi
  fi
  FAMILY="$fam" P="$p" SEED="$seed" ATTEMPT_ID="geometry_reuse_corrected_v1_P${p}_${fam}_s${seed}" \
    bash "$REPO_ROOT/fpga/matched_v2/runner/run_prospective_b2q_cell.sh"
}
export -f run_one
export REPO_ROOT

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for SEED in 7 13 29; do
  for P in 8 64; do
    for FAM in bram lutram init_p init_s logic; do
      printf '%s %s %s\n' "$FAM" "$P" "$SEED" >>"$JOBLIST"
    done
  done
done

SHARD_LIST=$(mktemp)
trap 'rm -f "$JOBLIST" "$SHARD_LIST"' EXIT
awk -v s="$SHARD_INDEX" -v n="$SHARD_COUNT" '((NR - 1) % n) == s' "$JOBLIST" >"$SHARD_LIST"

echo "bound B2Q sweep: $(wc -l <"$SHARD_LIST")/$(wc -l <"$JOBLIST") cells shard=${SHARD_INDEX}/${SHARD_COUNT} PARALLEL_JOBS=$PARALLEL_JOBS"
if command -v parallel >/dev/null 2>&1 && [ "$PARALLEL_JOBS" -gt 1 ]; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$SHARD_LIST"
else
  while read -r fam p seed; do
    run_one "$fam" "$p" "$seed"
  done <"$SHARD_LIST"
fi