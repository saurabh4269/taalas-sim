#!/usr/bin/env bash
# Build BRAM then INIT-S for the same IMAGE/P (sequential; one memcap at a time).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
IMAGE=${IMAGE:-t16}
P=${P:-16}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
CLK_NS=${CLK_NS:-40}
MEMCAP_KIB=${MEMCAP_KIB:-12582912}
export IMPLEMENTATION_SEED CLK_NS MEMCAP_KIB
LOG="$ROOT/runs/fpga/nexys_fallback/build_both.log"
mkdir -p "$(dirname "$LOG")"
{
  echo "=== $(date -u +%Y-%m-%dT%H:%M:%SZ) IMAGE=$IMAGE P=$P seed=$IMPLEMENTATION_SEED ==="
  STORAGE=bram IMAGE="$IMAGE" P="$P" "$ROOT/fpga/nexys_fallback/run_build.sh"
  echo "=== bram done ==="
  STORAGE=init_s IMAGE="$IMAGE" P="$P" "$ROOT/fpga/nexys_fallback/run_build.sh"
  echo "=== init_s done ==="
} 2>&1 | tee -a "$LOG"