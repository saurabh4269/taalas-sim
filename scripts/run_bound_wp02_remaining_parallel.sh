#!/usr/bin/env bash
# Bound rerun: 23 matched_v2_accepted LOGIC cells without resolved_sources (excl. T16 P8/P64).
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$REPO_ROOT"
export PYTHON="${PYTHON:-/agent/repos/taalas-sim-exec/.venv/bin/python}"
export PYTHONPATH="$REPO_ROOT${PYTHONPATH:+:$PYTHONPATH}"
export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
PAR=${BOUND_PARALLEL:-6}
LOG_DIR="$REPO_ROOT/logs/bound_logic_remaining"
mkdir -p "$LOG_DIR"
SUMMARY="$REPO_ROOT/results/matched_v2/core/logic/bound_logic_remaining_summary.json"

if [ ! -f "$REPO_ROOT/results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes" ]; then
  git -C /agent/repos/taalas-sim-exec fetch origin cursor/fccm-matched-v2-wp04 2>/dev/null || true
  mkdir -p "$REPO_ROOT/results/matched_v2/intervention_definition"
  git -C /agent/repos/taalas-sim-exec checkout origin/cursor/fccm-matched-v2-wp04 -- \
    results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes 2>/dev/null || true
  cp -f /agent/repos/taalas-sim-exec/results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes \
    "$REPO_ROOT/results/matched_v2/intervention_definition/" 2>/dev/null || true
fi

run_core() {
  local IMAGE=$1 P=$2 SEED=$3
  local AID="bound_${IMAGE,,}_p${P}_s${SEED}"
  local OUT="results/matched_v2/core/logic/P${P}/s${SEED}/${IMAGE}"
  local LOG="$LOG_DIR/${AID}.log"
  local RC=0
  {
    echo "=== $AID $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
    FAMILY=logic IMAGE="$IMAGE" P="$P" SEED="$SEED" ATTEMPT_ID="$AID" OUT_ROOT="$OUT" \
      bash fpga/matched_v2/runner/run_bound_cell.sh
    AD="$REPO_ROOT/$OUT/${IMAGE}_OP_logic_P${P}__seed${SEED}/$AID"
    "$PYTHON" scripts/publish_bound_core_receipt.py \
      --attempt-dir "$AD" --family logic --p "$P" --seed "$SEED" --image "$IMAGE" --kind core
  } >"$LOG" 2>&1 || RC=$?
  echo "$RC" >"$LOG_DIR/${AID}.exit"
  return "$RC"
}

run_wp08() {
  local SEED=$1
  local AID="bound_t16_p16_s${SEED}"
  local OUT="results/matched_v2/replication/P16/logic/s${SEED}/T16"
  local LOG="$LOG_DIR/${AID}.log"
  local RC=0
  {
    echo "=== $AID $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
    FAMILY=logic IMAGE=T16 P=16 SEED="$SEED" ATTEMPT_ID="$AID" OUT_ROOT="$OUT" \
      bash fpga/matched_v2/runner/run_bound_cell.sh
    AD="$REPO_ROOT/$OUT/T16_OP_logic_P16__seed${SEED}/$AID"
    "$PYTHON" scripts/publish_bound_core_receipt.py \
      --attempt-dir "$AD" --family logic --p 16 --seed "$SEED" --image T16 --kind wp08
  } >"$LOG" 2>&1 || RC=$?
  echo "$RC" >"$LOG_DIR/${AID}.exit"
  return "$RC"
}

run_wp09() {
  local AID="bound_intervention_s7"
  local LOG="$LOG_DIR/${AID}.log"
  local RC=0
  {
    echo "=== $AID $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
    ATTEMPT_ID="$AID" bash fpga/matched_v2/runner/run_bound_intervention_cell.sh
    AD="$REPO_ROOT/results/matched_v2/intervention_runs/logic/T16_OP_logic_P8__seed7/$AID"
    "$PYTHON" scripts/publish_bound_core_receipt.py \
      --attempt-dir "$AD" --family logic --p 8 --seed 7 --image T16 --kind wp09_intervention
  } >"$LOG" 2>&1 || RC=$?
  echo "$RC" >"$LOG_DIR/${AID}.exit"
  return "$RC"
}

export -f run_core run_wp08 run_wp09
export REPO_ROOT PYTHON PYTHONPATH CHIPDB LOG_DIR

: >"$LOG_DIR/jobs.list"
for P in 8 32 64; do
  for SEED in 7 13 29; do
    echo "core PR16 $P $SEED" >>"$LOG_DIR/jobs.list"
  done
done
for SEED in 7 13 29; do
  echo "core T16 32 $SEED" >>"$LOG_DIR/jobs.list"
done
for SEED in 1 2 3 5 7 11 13 17 23 29; do
  echo "wp08 $SEED" >>"$LOG_DIR/jobs.list"
done
if [ "${RUN_WP09:-0}" = 1 ]; then
  echo "wp09" >>"$LOG_DIR/jobs.list"
else
  echo "=== WP09 intervention skipped (RUN_WP09=0, on hold) ===" >>"$LOG_DIR/skip_wp09.txt"
fi

run_job() {
  set -- "$@"
  if [ "$1" = core ]; then
    run_core "$2" "$3" "$4"
  elif [ "$1" = wp08 ]; then
    run_wp08 "$2"
  else
    run_wp09
  fi
}
export -f run_job

while read -r line; do
  [ -n "$line" ] || continue
  while [ "$(jobs -rp | wc -l)" -ge "$PAR" ]; do
    wait -n 2>/dev/null || sleep 2
  done
  # shellcheck disable=SC2086
  run_job $line &
done <"$LOG_DIR/jobs.list"
wait

"$PYTHON" scripts/summarize_bound_logic_remaining.py --write "$SUMMARY"
FAIL=0
for f in "$LOG_DIR"/*.exit; do
  [ -f "$f" ] || continue
  RC=$(cat "$f")
  if [ "$RC" != 0 ]; then FAIL=$((FAIL + 1)); fi
done
echo "bound_remaining_failures=$FAIL"
exit "$FAIL"