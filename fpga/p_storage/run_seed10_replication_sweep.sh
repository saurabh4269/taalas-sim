#!/usr/bin/env bash
# Ten-seed replication on selected near-crossover corners (ADR-097).
# Default: 7 new seeds on P8 BRAM pilot7 + top near-crossover margins; parallel GNU parallel.
#
# Usage:
#   fpga/p_storage/run_seed10_replication_sweep.sh
#   PARALLEL_JOBS=3 EXTRA_SEEDS="1 2 3 5 11 17 23" fpga/p_storage/run_seed10_replication_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
ROOT_EARLY=$(cd "$(dirname "$0")/../.." && pwd)
PYTHON=${PYTHON:-$ROOT_EARLY/.venv/bin/python3}
if [ ! -x "$PYTHON" ]; then
  PYTHON=python3
fi
export PYTHONPATH="${PYTHONPATH:+$PYTHONPATH:}$ROOT"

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

export CLK_NS=10
export S0_EXPERIMENT_ID=E01
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-3}
EXTRA_SEEDS=${EXTRA_SEEDS:-"1 2 3 5 11 17 23"}
# Also fill baseline replication seeds when a cohort only had seed 7 (e.g. t2_clean_v1).
TOPUP_SEEDS=${TOPUP_SEEDS:-"13 29"}

CORNER_FILE=$(mktemp)
trap 'rm -f "$CORNER_FILE"' EXIT
"$PYTHON" - <<'PY' >"$CORNER_FILE"
from eval.track_c.near_crossover import default_seed10_corners
for c in default_seed10_corners():
    print(c.image_id, c.attempt, c.read_parallelism_p, c.storage_style)
PY

run_one() {
  local image_id=$1 attempt=$2 p=$3 style=$4 seed=$5
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  export IMPLEMENTATION_ATTEMPT="$attempt"
  export S0_IMAGE_ID="$image_id"
  if [ "$image_id" = "T2" ]; then
    unset S0_PARTITION
  else
    export S0_PARTITION="${S0_PARTITION:-development}"
  fi
  local dest
  dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=int('$p'), style='$style', seed=int('$seed'), attempt='$attempt'))")
  if [ -f "$dest" ]; then
    echo "skip existing $dest"
    return 0
  fi
  echo "=== seed=$seed P=$p style=$style image=$image_id attempt=$attempt ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_one
export ROOT PYTHON

# Emit all widths once — parallel corners share fpga/gen/p_storage/* INIT/LUT files.
"$PYTHON" fpga/p_storage/emit.py --image pilot7 --p 8 --p 16 --p 32
"$PYTHON" fpga/p_storage/emit.py --image t2 --p 8 --p 16 --p 32

echo "Seed10 replication: seeds=[$EXTRA_SEEDS] jobs=$(wc -l <"$CORNER_FILE") corners, PARALLEL_JOBS=$PARALLEL_JOBS"

JOBLIST=$(mktemp)
trap 'rm -f "$CORNER_FILE" "$JOBLIST"' EXIT
while read -r image attempt p style; do
  for seed in $EXTRA_SEEDS $TOPUP_SEEDS; do
    printf '%s %s %s %s %s\n' "$image" "$attempt" "$p" "$style" "$seed"
  done
done <"$CORNER_FILE" >>"$JOBLIST"

if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} {4} {5} :::: "$JOBLIST"
else
  while IFS= read -r line; do
    set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_one "$1" "$2" "$3" "$4" "$5" &
  done <"$JOBLIST"
  wait
fi

"$PYTHON" "$ROOT/eval/track_c/seed_replication_report.py"
echo "seed10 replication sweep complete"