#!/usr/bin/env bash
# Bound rerun for 23 provisional matched_v2_accepted cells (excludes bound T16 P8/P64).
set -euo pipefail
REPO=/agent/repos/taalas-sim
cd "$REPO"
OUT_ROOT="${OUT_ROOT:-results/matched_v2/core/init_p/bound_accepted}"
LOG_DIR="${LOG_DIR:-results/matched_v2/core/init_p/logs}"
mkdir -p "$OUT_ROOT" "$LOG_DIR"
MAX_PARALLEL="${MAX_PARALLEL:-3}"

run_bound() {
  local IMAGE=$1 P=$2 SEED=$3 ATTEMPT_ID=$4
  local LOG="$LOG_DIR/${ATTEMPT_ID}.log"
  echo "==> $ATTEMPT_ID" | tee -a "$LOG"
  set +e
  FAMILY=init_p IMAGE="$IMAGE" P="$P" SEED="$SEED" ATTEMPT_ID="$ATTEMPT_ID" OUT_ROOT="$OUT_ROOT" \
    bash fpga/matched_v2/runner/run_bound_cell.sh >>"$LOG" 2>&1
  local ec=$?
  set -e
  echo "exit=$ec $ATTEMPT_ID" | tee -a "$LOG"
  return "$ec"
}

export -f run_bound
export OUT_ROOT LOG_DIR REPO

jobs=()
for p in 8 32 64; do
  for s in 7 13 29; do
    while [ "$(jobs -rp | wc -l)" -ge "$MAX_PARALLEL" ]; do wait -n 2>/dev/null || wait; done
    run_bound PR16 "$p" "$s" "bound_mva_PR16_P${p}_s${s}" &
    jobs+=($!)
  done
done
for s in 7 13 29; do
  while [ "$(jobs -rp | wc -l)" -ge "$MAX_PARALLEL" ]; do wait -n 2>/dev/null || wait; done
  run_bound T16 32 "$s" "bound_mva_T16_P32_s${s}" &
  jobs+=($!)
done
for s in 1 2 3 5 7 11 13 17 23 29; do
  while [ "$(jobs -rp | wc -l)" -ge "$MAX_PARALLEL" ]; do wait -n 2>/dev/null || wait; done
  run_bound T16 16 "$s" "bound_mva_wp08_P16_s${s}" &
  jobs+=($!)
done
for pid in "${jobs[@]}"; do wait "$pid" || true; done

# WP09 intervention held (owner): see docs/matched_v2/shadow_init_p.md
if [ "${RUN_WP09_INTERVENTION:-0}" = "1" ]; then
  set +e
  FAMILY=init_p OUT_ROOT="$OUT_ROOT" ATTEMPT_ID=bound_mva_intervention_p8_s7 \
    bash fpga/matched_v2/runner/run_bound_intervention.sh >>"$LOG_DIR/bound_mva_intervention_p8_s7.log" 2>&1
  intv_ec=$?
  set -e
  echo "exit=$intv_ec intervention" | tee -a "$LOG_DIR/bound_mva_intervention_p8_s7.log"
else
  echo "skip intervention (RUN_WP09_INTERVENTION!=1)" | tee -a "$LOG_DIR/bound_accepted_23.log"
fi

HOLD_WP09=1 python3 results/matched_v2/core/init_p/publish_bound_accepted_23.py