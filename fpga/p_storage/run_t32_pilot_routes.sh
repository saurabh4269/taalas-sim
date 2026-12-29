#!/usr/bin/env bash
# Six representative T32 OOC corners (seed 7) before the full t32_clean_v1 grid.
# If any corner exceeds ~4 h wall, set T32_P_SWEEP_REDUCED=1 before the full sweep.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export RECEIPT_DIR=sealed/t32_clean_v1/seed7
export S0_IMAGE_ID=T32
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_SEED=7
export IMPLEMENTATION_ATTEMPT=t32_clean_v1
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-1}
bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" || true
if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
YOSYS_NIX=${YOSYS_NIX:-/home/ubuntu/taalas-research/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

run_corner() {
  local p=$1 style=$2
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== T32 pilot seed=7 P=$p style=$style ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR
export -f run_corner

# One corner per family at mixed P (representative depth/size stress).
CORNERS=(
  "8 bram"
  "8 init_p"
  "16 dist"
  "32 logic_inferred"
  "64 init_s"
  "64 free"
)

if command -v parallel >/dev/null 2>&1 && [ "${PARALLEL_JOBS:-1}" -gt 1 ]; then
  printf '%s\n' "${CORNERS[@]}" | parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2}
else
  for line in "${CORNERS[@]}"; do
    read -r p style <<<"$line"
    run_corner "$p" "$style"
  done
fi

python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" --dir "$ROOT/sealed/t32_clean_v1/seed7"