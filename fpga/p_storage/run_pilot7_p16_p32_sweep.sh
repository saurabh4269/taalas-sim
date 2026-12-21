#!/usr/bin/env bash
# Matched six-family PILOT7 OOC at P=16 and P=32 on XC7A200T-1SBG484C (openXC7).
# Usage: fpga/p_storage/run_pilot7_p16_p32_sweep.sh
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
export P_SWEEP="16 32"
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"
export S0_IMAGE_ID=PILOT7
export S0_PARTITION="${S0_PARTITION:-development}"
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pilot7_c6}"
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export MEMCAP_KIB

echo "=== PILOT7 P=16/32 six-family OOC seed=${IMPLEMENTATION_SEED} attempt=${IMPLEMENTATION_ATTEMPT} ==="
bash "$ROOT/fpga/box_queue/run_storage_width.sh"
echo "PILOT7 P=16/32 sweep complete"