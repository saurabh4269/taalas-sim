#!/usr/bin/env bash
# Track C prospective_v1 phase-2 OOC for PR16 b1_q 128×128 (manifest-frozen).
# Same 100 MHz OOC clock / flow as t16_clean_v1; receipts under sealed/prospective_v1/seed7/.
# Does not read preregistered prediction JSON (blind EDA only).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
export PYTHON=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PYTHON" ]; then
  export PYTHON=python3
fi
export RECEIPT_DIR="${RECEIPT_DIR:-sealed/prospective_v1/seed7}"
export S0_IMAGE_ID=PR16
export S0_PARTITION=holdout_content
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pr16_prospective_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/prospective_parallel_jobs.sh")
fi
export PARALLEL_JOBS

PREREG_MANIFEST="$ROOT/paper/track_c/preregistered/prospective_v1/manifest.json"
mkdir -p "$RECEIPT_DIR"
sha256sum "$PREREG_MANIFEST" | awk '{print $1}' >"$RECEIPT_DIR/preregistered_manifest.sha256"

if [ "${PROSPECTIVE_SKIP_TOOLCHAIN:-0}" != 1 ]; then
  bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" || true
fi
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

ALLOW_OVERWRITE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-overwrite) ALLOW_OVERWRITE=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--allow-overwrite]  (env: PARALLEL_JOBS, RECEIPT_DIR, IMPLEMENTATION_SEED)" >&2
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
  local p=$1 style=$2
  export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== PR16 prospective corner P=$p style=$style seed=$IMPLEMENTATION_SEED attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-}"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for P in 4 8 16 32 64; do
  for STYLE in init_p init_s logic_inferred dist bram free; do
    printf '%s %s\n' "$P" "$STYLE" >>"$JOBLIST"
  done
done

echo "=== prospective_v1 seed7 sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT ==="
SWEEP_START=$(date +%s)

if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} :::: "$JOBLIST"
else
  while read -r p style; do
    [ -z "${p:-}" ] && continue
    printf '%s\0%s\0' "$p" "$style"
  done <"$JOBLIST" | xargs -0 -P "$PARALLEL_JOBS" -n 2 bash -c 'run_corner "$1" "$2"' _
fi

SWEEP_END=$(date +%s)
echo "prospective_v1 seed7 sweep wall_s=$((SWEEP_END - SWEEP_START))"

python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" \
  --dir "$ROOT/$RECEIPT_DIR" \
  --attempt "$IMPLEMENTATION_ATTEMPT" \
  --image-id PR16

python3 -m eval.track_c.prospective_phase2 \
  --receipt-dir "$RECEIPT_DIR" \
  --implementation-seed "$IMPLEMENTATION_SEED"