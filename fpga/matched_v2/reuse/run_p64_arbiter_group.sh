#!/usr/bin/env bash
# Detached P64 full-arbiter shard group (one tile-key band per shard_plan group).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
GROUP=${1:?usage: run_p64_arbiter_group.sh GROUP_INDEX}
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"
if [ -f /home/ubuntu/taalas-ws/openxc7-cloud.sh ]; then
  # shellcheck disable=SC1091
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
elif [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
setsid nohup /usr/bin/time -v -o "$LOG_DIR/p64_arbiter_group_${GROUP}.time" \
  python3 -m fpga.matched_v2.reuse.p64_arbiter_shard_group --group "$GROUP" \
  > "$LOG_DIR/p64_arbiter_group_${GROUP}.log" 2>&1 &
echo "pid=$! log=$LOG_DIR/p64_arbiter_group_${GROUP}.log"