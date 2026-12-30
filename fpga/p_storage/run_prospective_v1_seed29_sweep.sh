#!/usr/bin/env bash
# prospective_v1 phase-2 OOC grid, implementation seed 29 only → sealed/prospective_v1/seed29/.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
export RECEIPT_DIR=sealed/prospective_v1/seed29
export SEEDS=29
export IMPLEMENTATION_SEED=29
export PARALLEL_JOBS=${PARALLEL_JOBS:-}
mkdir -p "$ROOT/$RECEIPT_DIR"
exec bash "$ROOT/fpga/p_storage/run_pr16_prospective_v1_sweep.sh" "$@"