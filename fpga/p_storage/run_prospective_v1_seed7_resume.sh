#!/usr/bin/env bash
# Resume prospective_v1 seed7 OOC skipping completed receipts and optional P widths.
# SKIP_WIDTHS_P: space-separated P values to omit (default empty; helper may own P64).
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
SKIP_WIDTHS_P=${SKIP_WIDTHS_P:-}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/prospective_parallel_jobs.sh")
fi
export PARALLEL_JOBS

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

skip_p() {
  local p=$1
  for s in $SKIP_WIDTHS_P; do
    if [ "$s" = "$p" ]; then
      return 0
    fi
  done
  return 1
}

run_corner() {
  local p=$1 style=$2
  export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== PR16 resume corner P=$p style=$style seed=$IMPLEMENTATION_SEED ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for P in 4 8 16 32 64; do
  if skip_p "$P"; then
    continue
  fi
  for STYLE in init_p init_s logic_inferred dist bram free; do
    receipt="$ROOT/$RECEIPT_DIR/p_storage_P${P}_${STYLE}_s${IMPLEMENTATION_SEED}_${IMPLEMENTATION_ATTEMPT}.json"
    if [ -f "$receipt" ]; then
      continue
    fi
    printf '%s %s\n' "$P" "$STYLE" >>"$JOBLIST"
  done
done

pending=$(wc -l <"$JOBLIST")
echo "=== prospective_v1 resume: ${pending} pending corners, PARALLEL_JOBS=$PARALLEL_JOBS SKIP_WIDTHS_P=${SKIP_WIDTHS_P:-none} ==="
if [ "$pending" -eq 0 ]; then
  exit 0
fi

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
echo "prospective_v1 resume wall_s=$((SWEEP_END - SWEEP_START))"