#!/usr/bin/env bash
# T16 b0_q 128×128: E06 calibration replay — same weight_unit_p OOC top as t16_clean_v1 (ADR-091/L-118).
# Not storage-only: emit._ooc_top_sv → weight_unit_p + ternary_mac_p. Verilator proof: eval/test_t16_consumer.py.
# Receipts: results/p_storage_P{8,32,64}_{family}_s7_t16_consumer_v1.json (E06); holdout EDA: t16_clean_v1 on main.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export TAALAS_WS=${TAALAS_WS:-/workspace/taalas-research}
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
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi
export P_SWEEP_FORCE=1
export P_SWEEP="${P_SWEEP:-8 32 64}"
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"
export S0_IMAGE_ID=T16
unset S0_PARTITION
export S0_EXPERIMENT_ID="${S0_EXPERIMENT_ID:-E06}"
export CLK_NS=10
export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t16_consumer_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
echo "=== T16 consumer OOC sweep seed=${IMPLEMENTATION_SEED} attempt=${IMPLEMENTATION_ATTEMPT} P=${P_SWEEP} ==="
bash "$ROOT/fpga/box_queue/run_storage_width.sh"