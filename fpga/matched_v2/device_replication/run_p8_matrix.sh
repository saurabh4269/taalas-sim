#!/usr/bin/env bash
# Step 2: ten P8 cells (T16 + PR16 × five families), multiple seeds.
# Invoke after WP02 RTL acceptance; until then set PRE_ACCEPTANCE=1 for labelling.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
# shellcheck disable=SC1091
source "$ROOT/fpga/matched_v2/device_replication/source_toolchain.sh"
PART_STEM=${PART_STEM:-xc7a100tcsg324}
export CHIPDB=$(bash "$ROOT/fpga/matched_v2/device_replication/resolve_chipdb.sh" "$PART_STEM")
SEEDS=${WP11_SEEDS:-7 13 29}
PRE=${PRE_ACCEPTANCE:-0}
LABEL=$([ "$PRE" = 1 ] && echo pre_acceptance_candidate || echo matched_v2_corrected)
OUT_ROOT=results/matched_v2/device_replication/runs
export RECEIPT_DIR="$OUT_ROOT"
export IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-wp11_device}
CLK_NS=${CLK_NS:-10}
export CLK_NS

for IMG in T16 PR16; do
  export S0_IMAGE_ID=$IMG
  for STYLE in bram dist init_p init_s logic_inferred; do
    for P in 8; do
      for SEED in $SEEDS; do
        export IMPLEMENTATION_SEED=$SEED
        echo "=== WP11 device $LABEL $IMG P$P $STYLE seed=$SEED chipdb=$CHIPDB ==="
        bash "$ROOT/fpga/matched_v2/device_replication/route_p_storage_cell.sh" "$STYLE" "$P" || true
      done
    done
  done
done
echo "matrix dispatch complete under $OUT_ROOT (failures retained per cell)"