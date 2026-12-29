#!/usr/bin/env bash
# OOC T16/T2 storage routes on SBG484 (seed 7) — receipts under results/p_storage_*.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
IMAGE=${IMAGE:-t16}
P=${P:-16}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
CLK_NS=${CLK_NS:-40}
ATTEMPT=${IMPLEMENTATION_ATTEMPT:-nexys_fb}
case "$IMAGE" in
  t16) S0_IMAGE_ID=T16 ;;
  t2) S0_IMAGE_ID=T2 ;;
  *) echo "IMAGE must be t16 or t2" >&2; exit 2 ;;
esac
export P_SWEEP_FORCE=1 P_SWEEP="$P" STYLE_SWEEP="bram init_s"
export S0_IMAGE_ID IMPLEMENTATION_SEED IMPLEMENTATION_ATTEMPT="$ATTEMPT" CLK_NS
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ]; then
  for cand in "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" "$ARTIX7_CHIPDB/xc7a200tsbg484-1.bin"; do
    if [ -f "$cand" ]; then export CHIPDB="$cand"; break; fi
  done
fi
bash "$ROOT/fpga/box_queue/run_storage_width.sh"