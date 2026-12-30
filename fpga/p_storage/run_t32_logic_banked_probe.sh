#!/usr/bin/env bash
# Probe T32 LOGIC after banked-ROM emitter (ADR-103). New cohort: t32_logic_banked_v1.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
# shellcheck source=/dev/null
. "${ROOT}/env/openxc7.sh" 2>/dev/null || . "${ROOT}/fpga/restore_box_toolchain.sh"
export S0_IMAGE_ID=T32
export S0_EXPERIMENT_ID=E01
export IMPLEMENTATION_ATTEMPT=t32_logic_banked_v1
export IMPLEMENTATION_SEED=7
export CLK_NS=10
export P_SWEEP="8 64"
export STYLE_SWEEP="logic_inferred"
export RECEIPT_FORCE_OVERWRITE=1
export READ_CMD=read_verilog
bash "$ROOT/fpga/box_queue/run_storage_width.sh"
echo "Probe complete; check results/p_storage_P*_logic_inferred_s7_t32_logic_banked_v1.json"