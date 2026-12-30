#!/usr/bin/env bash
# PR16 prospective_v1 phase-2 OOC: P=4,8,16,32,64 × six families (+FREE); CLK_NS=10 (100 MHz OOC).
# Partition holdout_content, attempt pr16_prospective_v1, receipts under RECEIPT_DIR (default sealed/.../seedN).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export RECEIPT_DIR="${RECEIPT_DIR:-sealed/prospective_v1/seed7}"
export S0_IMAGE_ID=PR16
export S0_PARTITION=holdout_content
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pr16_prospective_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/pr16_parallel_jobs.sh")
fi
export PARALLEL_JOBS

# Frozen preregistered manifest (phase 1 @ git 3d6c1c3) — pins blind-test contract for this cohort.
PROSPECTIVE_MANIFEST_SHA256="${PROSPECTIVE_MANIFEST_SHA256:-79187e16ac39fabb396980a2b9e3d1db8c3b455d3761f29f629cdaf364365961}"

WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$WS/openxc7-cloud.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
  set -u
else
  bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" || true
  if [ -f "$WS/openxc7-cloud.sh" ]; then
    set +u
    # shellcheck disable=SC1091
    source "$WS/openxc7-cloud.sh"
    set -u
  elif [ -f "$ROOT/env/openxc7.sh" ]; then
    set +u
    # shellcheck disable=SC1091
    source "$ROOT/env/openxc7.sh"
    set -u
    YOSYS_NIX=${YOSYS_NIX:-$WS/yosys-nix}
    if [ -x "$YOSYS_NIX/bin/yosys" ]; then
      export PATH="$ROOT/env/openxc7-bin:$YOSYS_NIX/bin:$PATH"
    fi
    if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
      export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
    fi
  fi
fi

mkdir -p "$ROOT/$RECEIPT_DIR"
echo "$PROSPECTIVE_MANIFEST_SHA256" >"$ROOT/$RECEIPT_DIR/prospective_preregistered_manifest.sha256"

ALLOW_OVERWRITE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-overwrite) ALLOW_OVERWRITE=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--allow-overwrite]  (env: SEEDS, PARALLEL_JOBS, RECEIPT_DIR, IMPLEMENTATION_SEED)" >&2
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
if [ "$ALLOW_OVERWRITE" = 1 ]; then
  export RECEIPT_FORCE_OVERWRITE=1
else
  unset RECEIPT_FORCE_OVERWRITE
fi

run_corner() {
  local seed=$1 p=$2 style=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== PR16 prospective corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-}"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-7}
for SEED in $SEEDS; do
  for P in 4 8 16 32 64; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "PR16 prospective_v1 sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT partition=$S0_PARTITION"

SWEEP_START=$(date +%s)
if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  while read -r seed p style; do
    [ -z "${seed:-}" ] && continue
    printf '%s\0%s\0%s\0' "$seed" "$p" "$style"
  done <"$JOBLIST" | xargs -0 -P "$PARALLEL_JOBS" -n 3 bash -c 'run_corner "$1" "$2" "$3"' _
fi
SWEEP_END=$(date +%s)
echo "PR16 prospective_v1 sweep wall_s=$((SWEEP_END - SWEEP_START))"

PYTHON=${PYTHON:-python3}
"$PYTHON" "$ROOT/fpga/p_storage/write_sealed_manifest.py" \
  --dir "$ROOT/$RECEIPT_DIR" \
  --attempt pr16_prospective_v1 \
  --image-id PR16

"$PYTHON" "$ROOT/fpga/p_storage/summarize_prospective_corners.py" --dir "$ROOT/$RECEIPT_DIR" || true