#!/usr/bin/env bash
# T32 sealed holdout OOC grid for implementation seed 29 only → sealed/t32_clean_v1/seed29/.
# Same corners as run_t32_clean_v1_sweep.sh (P∈{4,8,16,32,64} × six families + FREE).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
export RECEIPT_DIR=sealed/t32_clean_v1/seed29
export SEEDS=29
export PARALLEL_JOBS=${PARALLEL_JOBS:-1}
mkdir -p "$ROOT/$RECEIPT_DIR"
exec bash "$ROOT/fpga/p_storage/run_t32_clean_v1_sweep.sh" "$@"