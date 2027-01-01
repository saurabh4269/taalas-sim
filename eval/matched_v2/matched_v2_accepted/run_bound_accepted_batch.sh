#!/usr/bin/env bash
# Bound rerun for matched_v2_accepted INIT-S (20 cells: PR16 all, T16 P32, WP08×7, WP09).
set -euo pipefail
REPO=/agent/repos/taalas-sim
cd "$REPO"
export CHIPDB=/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin
# shellcheck disable=SC1091
source "$REPO/env/openxc7.sh"
export CHIPDB=/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin
export PATH=/home/ubuntu/taalas-ws/yosys-nix/bin:$PATH
export PYTHON=$REPO/.venv/bin/python
export FAMILY=init_s
LOG=${LOG:-/home/ubuntu/taalas-ws/matched-v2-bound-accepted.log}
PAR=${PAR:-3}
PY=eval/matched_v2/matched_v2_accepted/run_bound_accepted_cell.py

echo "bound matched_v2_accepted $(date -u +%FT%TZ) PAR=$PAR" | tee "$LOG"

run_one() {
  local img=$1 p=$2 seed=$3 series=${4:-matched_v2_core}
  echo "START $img P$p s$seed $series" | tee -a "$LOG"
  if PYTHONPATH=. "$PYTHON" "$PY" "$img" "$p" "$seed" "$series" >>"$LOG" 2>&1; then
    echo "OK $img P$p s$seed $series" | tee -a "$LOG"
  else
    echo "FAIL $img P$p s$seed $series" | tee -a "$LOG"
  fi
}

cells=(
  "PR16:8:7:matched_v2_core" "PR16:8:13:matched_v2_core" "PR16:8:29:matched_v2_core"
  "PR16:32:7:matched_v2_core" "PR16:32:13:matched_v2_core" "PR16:32:29:matched_v2_core"
  "PR16:64:7:matched_v2_core" "PR16:64:13:matched_v2_core" "PR16:64:29:matched_v2_core"
  "T16:32:7:matched_v2_core" "T16:32:13:matched_v2_core" "T16:32:29:matched_v2_core"
  "T16:64:1:matched_v2_replication" "T16:64:2:matched_v2_replication"
  "T16:64:3:matched_v2_replication" "T16:64:5:matched_v2_replication"
  "T16:64:11:matched_v2_replication" "T16:64:17:matched_v2_replication"
  "T16:64:23:matched_v2_replication"
  "T16:8:7:matched_v2_intervention"
)

for spec in "${cells[@]}"; do
  IFS=: read -r img p seed series <<<"$spec"
  while [ "$(jobs -rp | wc -l)" -ge "$PAR" ]; do
    wait -n 2>/dev/null || sleep 10
  done
  run_one "$img" "$p" "$seed" "$series" &
done
wait
echo "bound matched_v2_accepted end $(date -u +%FT%TZ)" | tee -a "$LOG"