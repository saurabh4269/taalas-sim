#!/usr/bin/env bash
# Matched PILOT7 P=8 BRAM vs LUTRAM (dist) ten-seed replication (Codex review §4 experiment #1).
# Reuses seed set and run_one() from ADR-097; skips existing receipts; pre-emits shared weights.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}
export PYTHONPATH="${PYTHONPATH:+$PYTHONPATH:}$ROOT"

if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
  # Keep repo first on PYTHONPATH; openxc7.sh prepends nix fasm paths for bitgen only.
  export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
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
export PARALLEL_JOBS=${PARALLEL_JOBS:-2}
EXTRA_SEEDS=${EXTRA_SEEDS:-"1 2 3 5 11 17 23"}
TOPUP_SEEDS=${TOPUP_SEEDS:-"13 29"}
ATTEMPT=pilot7_clean_v1
IMAGE=PILOT7
P=8

run_one() {
  local style=$1 seed=$2
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$P"
  export STYLE_SWEEP="$style"
  export IMPLEMENTATION_ATTEMPT="$ATTEMPT"
  export S0_IMAGE_ID="$IMAGE"
  export S0_PARTITION="${S0_PARTITION:-development}"
  local dest
  dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=int('$P'), style='$style', seed=int('$seed'), attempt='$ATTEMPT'))")
  if [ -f "$dest" ]; then
    echo "skip existing $dest"
    return 0
  fi
  echo "=== paired seed=$seed P=$P style=$style attempt=$ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_one
export ROOT PYTHON P ATTEMPT IMAGE

"$PYTHON" fpga/p_storage/emit.py --image pilot7 --p "$P"

echo "PILOT7 P8 BRAM/LUTRAM paired replication: seeds=[$EXTRA_SEEDS $TOPUP_SEEDS] PARALLEL_JOBS=$PARALLEL_JOBS"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for seed in $EXTRA_SEEDS $TOPUP_SEEDS 7; do
  for style in dist; do
    printf '%s %s\n' "$style" "$seed"
  done
done | sort -u -k2,2n >"$JOBLIST"

# Verify BRAM receipts exist for every seed before burning LUTRAM jobs.
while read -r style seed; do
  bram=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='bram', seed=int('$seed'), attempt='$ATTEMPT'))")
  if [ ! -f "$bram" ]; then
    echo "missing BRAM peer receipt for seed $seed: $bram" >&2
    exit 1
  fi
done <"$JOBLIST"

if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} :::: "$JOBLIST"
else
  while IFS= read -r row; do
    set -- $row
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_one "$1" "$2" &
  done <"$JOBLIST"
  wait
fi

"$PYTHON" "$ROOT/eval/track_c/paired_family_replication.py" --write-report
echo "pilot7 P8 BRAM/LUTRAM paired replication complete"