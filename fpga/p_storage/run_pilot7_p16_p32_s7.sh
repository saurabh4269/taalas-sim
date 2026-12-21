#!/usr/bin/env bash
# Canonical six-family PILOT7 OOC sweep at P=16 and P=32 (nextpnr seed 7).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
LOG="${ROOT}/logs/pilot7_p16_p32_s7_sweep.log"
mkdir -p logs runs/fpga

if [[ ! -f fpga/gen/p_storage/pilot7_trits.hex ]]; then
  .venv/bin/python3 fpga/p_storage/emit.py --image pilot7 --p 16 32
fi
# run_storage_width.sh expects weights.hex for the macro slice symlink.
if [[ ! -f fpga/gen/weights.hex ]]; then
  cp fpga/gen/p_storage/pilot7_trits.hex fpga/gen/weights.hex
fi

TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
# shellcheck disable=SC1091
. "${HOME}/.nix-profile/etc/profile.d/nix.sh" 2>/dev/null || true
# shellcheck disable=SC1091
source "$ROOT/env/openxc7.sh"
export CHIPDB="${ARTIX7_CHIPDB}/xc7a200tsbg484.bin"
export PATH="${TAALAS_WS}/yosys-nix/bin:${PATH}"

export PYTHON="${ROOT}/.venv/bin/python3"
export IMPLEMENTATION_SEED=7
export IMPLEMENTATION_ATTEMPT=pilot7_s7_v2
export S0_IMAGE_ID=PILOT7
export P_SWEEP_FORCE=1
export P_SWEEP="16 32"
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"
export MEMCAP_KIB=${MEMCAP_KIB:-12582912}

{
  echo "=== pilot7 P16/P32 six-family sweep start $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  echo "git=$(git rev-parse HEAD) seed=$IMPLEMENTATION_SEED attempt=$IMPLEMENTATION_ATTEMPT"
  echo "chipdb=$CHIPDB"
  yosys -V 2>&1 | head -1 || true
  nextpnr-xilinx --version 2>&1 | head -1 || true
  free -g
} >>"$LOG"

setsid bash "$ROOT/fpga/box_queue/run_storage_width.sh" >>"$LOG" 2>&1
echo "=== sweep exit $? at $(date -u +%Y-%m-%dT%H:%M:%SZ) ===" >>"$LOG"