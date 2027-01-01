#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"
if [[ -f "$ROOT/env/openxc7.sh" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
elif [[ -f /home/ubuntu/taalas-ws/openxc7-cloud.sh ]]; then
  # shellcheck disable=SC1091
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
fi
export COORDINATOR_ROOT="$ROOT"
PY="${ROOT}/.venv/bin/python"
[[ -x "$PY" ]] || PY=python3
exec /usr/bin/time -v -o "$LOG_DIR/codex_rescore_eda.time" \
  "$PY" "$ROOT/fpga/matched_v2/reuse/run_codex_rescore_eda_campaign.py" \
  >>"$LOG_DIR/codex_rescore_eda.log" 2>&1