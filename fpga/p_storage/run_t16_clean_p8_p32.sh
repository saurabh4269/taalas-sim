#!/usr/bin/env bash
# T16 matched-storage OOC subset for E12 openXC7 receipts (P=8,32; seed 7; attempt t16_clean_v1).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
export P_SWEEP_FORCE=1
export P_SWEEP="8 32"
export STYLE_SWEEP="init_p init_s logic_inferred dist bram"
export S0_IMAGE_ID=T16
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t16_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
echo "=== T16 OOC subset P={8,32} seed=${IMPLEMENTATION_SEED} attempt=${IMPLEMENTATION_ATTEMPT} ==="
bash "$ROOT/fpga/box_queue/run_storage_width.sh"