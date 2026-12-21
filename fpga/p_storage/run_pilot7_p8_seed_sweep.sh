#!/usr/bin/env bash
# Matched six-family PILOT7 OOC at P=8 on XC7A200T-1SBG484C (openXC7).
# Usage: IMPLEMENTATION_SEED=7 fpga/p_storage/run_pilot7_p8_seed_sweep.sh
# Or:    SEEDS="7 13 29" fpga/p_storage/run_pilot7_p8_seed_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}

if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  set +u
  source "$ROOT/env/openxc7.sh"
  set -u
fi
YOSYS_NIX=${YOSYS_NIX:-/home/ubuntu/taalas-research/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

export P_SWEEP_FORCE=1
export P_SWEEP=8
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"
export S0_IMAGE_ID=PILOT7
export S0_PARTITION="${S0_PARTITION:-development}"
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pilot7_p8_main}"
export RECEIPT_FORCE_OVERWRITE=1
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export MEMCAP_KIB

SEEDS=${SEEDS:-${IMPLEMENTATION_SEED:-7}}
for SEED in $SEEDS; do
  export IMPLEMENTATION_SEED="$SEED"
  echo "=== PILOT7 P=8 six-family OOC seed=${SEED} attempt=${IMPLEMENTATION_ATTEMPT} ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
  "$PYTHON" "$ROOT/fpga/p_storage/pilot7_summary.py" \
    --seed "$SEED" \
    --attempt "$IMPLEMENTATION_ATTEMPT" \
    --out "$ROOT/results/pilot7_p8_ooc_summary_s${SEED}_${IMPLEMENTATION_ATTEMPT}.json"
done
echo "PILOT7 P=8 seed sweep complete"