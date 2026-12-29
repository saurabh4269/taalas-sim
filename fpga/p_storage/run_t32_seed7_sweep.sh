#!/usr/bin/env bash
# Seed 7 only: full t32_clean_v1 grid → sealed/t32_clean_v1/ (seeds 13/29 use sibling subdirs on other VMs).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export RECEIPT_DIR=sealed/t32_clean_v1/seed7
export S0_IMAGE_ID=T32
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t32_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export SEEDS=7
export PARALLEL_JOBS="${PARALLEL_JOBS:-$(bash "$ROOT/fpga/p_storage/t32_parallel_jobs.sh")}"

echo "T32 seed-7 sweep: PARALLEL_JOBS=$PARALLEL_JOBS MemAvailable=$(awk '/MemAvailable:/{print $2/1024/1024 " GiB"}' /proc/meminfo)"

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

SESSION_NAME="t32-seed7-commit"
if ! tmux -f /exec-daemon/tmux.portal.conf has-session -t "=$SESSION_NAME" 2>/dev/null; then
  tmux -f /exec-daemon/tmux.portal.conf new-session -d -s "$SESSION_NAME" -c "$ROOT" -- "${SHELL:-zsh}" -l
  tmux -f /exec-daemon/tmux.portal.conf send-keys -t "$SESSION_NAME:0.0" \
    'while true; do bash fpga/p_storage/commit_sealed_seed7.sh || true; sleep 90; done' C-m
fi

bash "$ROOT/fpga/p_storage/run_t32_clean_v1_sweep.sh"
bash "$ROOT/fpga/p_storage/commit_sealed_seed7.sh"