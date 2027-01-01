#!/usr/bin/env bash
# Fill missing T16 P=16 openXC7 receipts for cross-check seeds 13 and 29.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
export S0_IMAGE_ID=T16
export S0_PARTITION=holdout_size
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT=t16_clean_v1
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export P_SWEEP_FORCE=1
export P_SWEEP=16

if [ -f "$ROOT/fpga/restore_box_toolchain.sh" ]; then
  bash "$ROOT/fpga/restore_box_toolchain.sh" || echo "WARN: toolchain restore partial/failed" >&2
fi
set +u
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
    export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
  fi
fi
set -u
export TAALAS_WS=${TAALAS_WS:-/workspace/taalas-research}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if ! command -v yosys >/dev/null 2>&1; then
  echo "ERROR: yosys not on PATH after openxc7 env" >&2
  exit 127
fi

for seed in 13 29; do
  export IMPLEMENTATION_SEED=$seed
  for style in init_p init_s logic_inferred; do
    out="results/p_storage_P16_${style}_s${seed}_t16_clean_v1.json"
    if [ -f "$out" ]; then
      echo "skip existing $out"
      continue
    fi
    export STYLE_SWEEP=$style
    echo "=== openXC7 T16 P16 $style seed $seed ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
  done
done
echo "Done seed fill"