#!/usr/bin/env bash
set -euo pipefail
REPO=/agent/repos/taalas-sim
cd "$REPO"
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
set -a
if [ -f "$REPO/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO/env/openxc7.sh"
else
  # shellcheck disable=SC1091
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
fi
set +a
OUT_ROOT=${OUT_ROOT:-results/matched_v2/runner_tests/bound_cells_lutram}
mkdir -p "$OUT_ROOT"
run_one() {
  local p=$1 seed=$2
  local aid="bound_lutram_P${p}_s${seed}"
  FAMILY=lutram P="$p" SEED="$seed" ATTEMPT_ID="$aid" OUT_ROOT="$OUT_ROOT" \
    bash fpga/matched_v2/runner/run_bound_cell.sh \
    >"$OUT_ROOT/${aid}.launcher.log" 2>&1
  echo "done $aid"
}
export -f run_one
export REPO OUT_ROOT
PARR=()
for p in 8 64; do
  for seed in 7 13 29; do
    PARR+=("$p $seed")
  done
done
# Up to 2 concurrent nextpnr jobs (~2.3 GiB peak each on this VM).
printf '%s\n' "${PARR[@]}" | xargs -P 2 -n 2 bash -c 'run_one "$1" "$2"' _