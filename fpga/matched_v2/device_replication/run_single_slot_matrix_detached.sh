#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
LOG_DIR="$ROOT/results/matched_v2/device_replication/runs/wp02_single_slot_5ac4cf6/logs"
mkdir -p "$LOG_DIR"
if command -v /usr/bin/time >/dev/null 2>&1; then
  TIME_WR=(/usr/bin/time -v -o "$LOG_DIR/matrix.time")
else
  TIME_WR=()
fi
setsid nohup "${TIME_WR[@]}" bash "$ROOT/fpga/matched_v2/device_replication/run_single_slot_matrix.sh" \
  >"$LOG_DIR/matrix.log" 2>&1 &
echo $! >"$LOG_DIR/matrix.pid"
echo "Started matrix PID $(cat "$LOG_DIR/matrix.pid") log=$LOG_DIR/matrix.log"