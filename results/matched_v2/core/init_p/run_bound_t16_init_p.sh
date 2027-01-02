#!/usr/bin/env bash
# INIT-P T16 bound rerun: 6 cells (P8/P64 × seeds 7,13,29) for prospective seal.
set -euo pipefail
REPO_ROOT=/agent/repos/taalas-sim
cd "$REPO_ROOT"
# shellcheck disable=SC1091
source /agent/repos/taalas-sim-wp03/env/openxc7.sh
export CHIPDB="/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
OUT_ROOT="${OUT_ROOT:-results/matched_v2/core/init_p/bound_rerun}"
LOG_DIR="${LOG_DIR:-results/matched_v2/core/init_p/logs}"
mkdir -p "$OUT_ROOT" "$LOG_DIR"
MAX_PARALLEL="${MAX_PARALLEL:-3}"

run_one() {
  local P=$1 SEED=$2
  local ATTEMPT_ID="bound_init_p_P${P}_s${SEED}"
  local LOG="$LOG_DIR/${ATTEMPT_ID}.log"
  echo "==> $ATTEMPT_ID" | tee -a "$LOG"
  set +e
  FAMILY=init_p P="$P" SEED="$SEED" ATTEMPT_ID="$ATTEMPT_ID" OUT_ROOT="$OUT_ROOT" \
    bash fpga/matched_v2/runner/run_bound_cell.sh >>"$LOG" 2>&1
  local ec=$?
  set -e
  echo "exit=$ec $ATTEMPT_ID" | tee -a "$LOG"
  return "$ec"
}

export -f run_one
export OUT_ROOT LOG_DIR REPO_ROOT

jobs=()
for spec in 8:7 8:13 8:29 64:7 64:13 64:29; do
  P=${spec%%:*}
  SEED=${spec#*:}
  while [ "$(jobs -rp | wc -l)" -ge "$MAX_PARALLEL" ]; do wait -n 2>/dev/null || wait; done
  run_one "$P" "$SEED" &
  jobs+=($!)
done
for pid in "${jobs[@]}"; do wait "$pid" || true; done

python3 results/matched_v2/core/init_p/publish_bound_t16_init_p.py