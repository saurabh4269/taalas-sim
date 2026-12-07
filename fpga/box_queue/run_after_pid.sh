#!/usr/bin/env bash
# Wait for a live queue driver, then exec run_reset_queue.sh.
# Does not overwrite logs/fpga_driver.pid or runs/fpga/full/{build,job}.pid
# while waiting. The new queue writes those paths when it starts.
#   nohup setsid nice -n 19 bash fpga/box_queue/run_after_pid.sh <pid> \
#     >> runs/fpga/full/queue.out 2>&1 &
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
WAIT_PID=${1:?usage: run_after_pid.sh <pid>}
FULL=$ROOT/runs/fpga/full
mkdir -p "$FULL" "$ROOT/logs"
echo $$ > "$ROOT/logs/followon_waiter.pid"
log() { echo "$(TZ=Asia/Kolkata date '+%Y-%m-%d %H:%M:%S') $*" >> "$FULL/status.log"; }
log "follow-on waiter pid=$$ waiting for driver $WAIT_PID (QUEUE_FROM=${QUEUE_FROM:-storage} QUEUE_UNTIL=${QUEUE_UNTIL:-nexys} p_sweep=${P_SWEEP:-default})"
while kill -0 "$WAIT_PID" 2>/dev/null; do
  sleep 15
done
# After the driver exits, wait until no leftover Yosys/nextpnr remains
# so a 12 GiB Nexys cap is only used when the box is otherwise idle.
WAIT_IDLE=${WAIT_IDLE:-1}
if [ "$WAIT_IDLE" = 1 ]; then
  while pgrep -x yosys >/dev/null || pgrep -x yosys-abc >/dev/null || pgrep -x nextpnr-xilinx >/dev/null; do
    log "follow-on waiter: driver $WAIT_PID exited; waiting for idle (yosys/nextpnr still running)"
    sleep 15
  done
fi
# Do not inherit a CHIPDB that env/openxc7.sh or a shell pointed at FBG676.
unset CHIPDB
log "follow-on waiter: driver $WAIT_PID exited; starting queue"
exec bash "$ROOT/fpga/box_queue/run_reset_queue.sh"
