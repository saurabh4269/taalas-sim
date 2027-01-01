#!/usr/bin/env bash
# WP02 prototype decision: frozen 0a5d430 baseline + prototype bfaa8c9 bound T16 core (30 each).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
set -a
source env/openxc7.sh
set +a
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH}"
JOBS="${JOBS:-4}"
PY="${PY:-python3}"
$PY eval/matched_v2/qualification/wp02_prototype_decision.py --fetch-refs
$PY eval/matched_v2/qualification/wp02_prototype_decision.py --run-baseline-frozen --jobs "$JOBS"
$PY eval/matched_v2/qualification/wp02_prototype_decision.py --run-prototype --jobs "$JOBS"
# Delta table (reads JSON artifacts only)
$PY eval/matched_v2/qualification/wp02_prototype_decision.py
echo "prototype decision campaign done"