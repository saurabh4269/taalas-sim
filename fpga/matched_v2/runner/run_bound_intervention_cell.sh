#!/usr/bin/env bash
# WP09 LOGIC intervention @ WP02 0a5d430 with rearranged op stream (bound closure).
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

SAVED_CHIPDB=${CHIPDB:-}
if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/env/openxc7.sh"
fi
if [ -n "$SAVED_CHIPDB" ] && [ -f "$SAVED_CHIPDB" ]; then
  export CHIPDB="$SAVED_CHIPDB"
else
  export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
fi
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
PYTHON=${PYTHON:-python3}
export PYTHONPATH="${REPO_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
export ATTEMPT_ID="${ATTEMPT_ID:-bound_intervention_s7}"

exec "$PYTHON" scripts/run_bound_intervention_wp09.py