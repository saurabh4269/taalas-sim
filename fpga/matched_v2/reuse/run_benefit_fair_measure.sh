#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
if [[ -f "$ROOT/env/openxc7.sh" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
export COORDINATOR_ROOT="$ROOT"
PY="${ROOT}/.venv/bin/python"
[[ -x "$PY" ]] || PY=python3
REPS="${BENEFIT_REPS:-5}"
exec /usr/bin/time -v -o "$ROOT/logs/benefit_fair_measure.time" \
  "$PY" -m fpga.matched_v2.reuse.run_incremental_benefit_measure \
  --families "${BENEFIT_FAMILIES:-lutram,bram,init_s,init_p}" \
  --ps "${BENEFIT_PS:-8,64}" \
  --seed 7 \
  --reps "$REPS" \
  >>"$ROOT/logs/benefit_fair_measure.log" 2>&1