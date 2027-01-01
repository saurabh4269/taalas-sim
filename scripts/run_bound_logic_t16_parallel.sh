#!/usr/bin/env bash
# Six bound T16 LOGIC cells (P8/P64 x seeds 7/13/29) at WP02 0a5d430.
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$REPO_ROOT"
export PYTHON="${PYTHON:-/agent/repos/taalas-sim-exec/.venv/bin/python}"
export PYTHONPATH="$REPO_ROOT${PYTHONPATH:+:$PYTHONPATH}"
if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/env/openxc7.sh"
fi
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
PAR=${BOUND_PARALLEL:-6}
LOG_DIR="$REPO_ROOT/logs/bound_logic_t16"
mkdir -p "$LOG_DIR"
SUMMARY="$REPO_ROOT/results/matched_v2/core/logic/bound_t16_rerun_summary.json"

run_one() {
  local P=$1 SEED=$2
  local AID="bound_logic_P${P}_s${SEED}"
  local OUT="results/matched_v2/core/logic/P${P}/s${SEED}/T16"
  local LOG="$LOG_DIR/${AID}.log"
  local RC=0
  {
    echo "=== $AID $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
    FAMILY=logic P="$P" SEED="$SEED" IMAGE=T16 ATTEMPT_ID="$AID" OUT_ROOT="$OUT" \
      bash fpga/matched_v2/runner/run_bound_cell.sh
    AD="$REPO_ROOT/$OUT/T16_OP_logic_P${P}__seed${SEED}/$AID"
    "$PYTHON" scripts/publish_bound_core_receipt.py --attempt-dir "$AD" --family logic --p "$P" --seed "$SEED"
  } >"$LOG" 2>&1 || RC=$?
  echo "$RC" >"$LOG_DIR/${AID}.exit"
  return "$RC"
}

export -f run_one
export REPO_ROOT PYTHON PYTHONPATH CHIPDB LOG_DIR

JOBS=()
for P in 8 64; do
  for SEED in 7 13 29; do
    JOBS+=("$P $SEED")
  done
done

printf '%s\n' "${JOBS[@]}" | xargs -P "$PAR" -n 2 bash -c 'run_one "$1" "$2"' _

"$PYTHON" scripts/summarize_bound_t16_rerun.py --write "$SUMMARY"
FAIL=0
for P in 8 64; do
  for SEED in 7 13 29; do
    AID="bound_logic_P${P}_s${SEED}"
    RC=$(cat "$LOG_DIR/${AID}.exit" 2>/dev/null || echo 9)
    if [ "$RC" != 0 ]; then FAIL=$((FAIL + 1)); fi
  done
done
echo "bound_failures=$FAIL"
exit "$FAIL"