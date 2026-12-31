#!/usr/bin/env bash
# Full-chip Nexys Video openXC7 synth + PNR with explicit implementation seed (parallel replication).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SEED=${NEXYS_IMPL_SEED:?set NEXYS_IMPL_SEED}
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
export CLOUD_NEXYS_OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video_seed${SEED}}"
export CLOUD_NEXYS_LOG_DIR="${CLOUD_NEXYS_LOG_DIR:-$WS/nexys-flow-logs-seed${SEED}}"
export CLOUD_NEXYS_NOHUP_LOG="$WS/nexys-fullchip-seed${SEED}.nohup.log"
export NEXYS_IMPL_SEED="$SEED"
export NEXYS_PNR_THREADS="${NEXYS_PNR_THREADS:-$(nproc)}"
LOG_MAIN="$WS/nexys-fullchip-seed${SEED}.log"
CHECKPOINT_DIR="$ROOT/checkpoints/nexys_fullchip_seed${SEED}"

mkdir -p "$CHECKPOINT_DIR" "$CLOUD_NEXYS_LOG_DIR"

vm_spec_json() {
  python3 - <<'PY'
import json, subprocess
def line(cmd):
    try:
        return subprocess.check_output(cmd, shell=True, text=True).strip()
    except Exception:
        return None
mem = subprocess.check_output(["free", "-b"], text=True).splitlines()
print(json.dumps({
  "cpu_model": line("grep -m1 'model name' /proc/cpuinfo | cut -d: -f2"),
  "nproc": int(subprocess.check_output(["nproc"], text=True)),
  "mem_total_gib": round(int(mem[1].split()[1]) / (1024**3), 2),
  "swap_total_gib": round(int(mem[2].split()[1]) / (1024**3), 2),
}, indent=2))
PY
}

checkpoint() {
  local tag=${1:-progress}
  local out="$CLOUD_NEXYS_OUT"
  mkdir -p "$CHECKPOINT_DIR"
  for f in nextpnr-place.log nextpnr-route.log yosys.log; do
  if [ -f "$out/$f" ]; then
    tail -n 400 "$out/$f" > "$CHECKPOINT_DIR/${f%.log}_${tag}.tail.txt"
  fi
  done
  if [ -f "$out/place_timing_snippet.txt" ]; then
    cp "$out/place_timing_snippet.txt" "$CHECKPOINT_DIR/place_timing_${tag}.txt"
  fi
  if [ -f "$out/route_timing_snippet.txt" ]; then
    cp "$out/route_timing_snippet.txt" "$CHECKPOINT_DIR/route_timing_${tag}.txt"
  fi
  python3 "$ROOT/fpga/write_nexys_fullchip_cloudvm_receipt.py" \
    --seed "$SEED" --out-dir "$out" --status route_incomplete --note "checkpoint:${tag}" || true
  (
    cd "$ROOT"
    git add "checkpoints/nexys_fullchip_seed${SEED}/" "results/nexys_fullchip_cloudvm_seed${SEED}.json" 2>/dev/null || true
    if ! git diff --cached --quiet; then
      git commit -m "Nexys full-chip seed ${SEED}: checkpoint ${tag}"
      git push -u origin "$(git branch --show-current)" || true
    fi
  )
}

init_seed_budget() {
  mkdir -p "$CLOUD_NEXYS_OUT"
  python3 - "$CLOUD_NEXYS_OUT" <<'PY'
import json, sys
from datetime import datetime, timezone
from pathlib import Path
out = Path(sys.argv[1])
doc = {
  "schema": "cloud-nexys-campaign-budget-v1",
  "adr": "ADR-124 parallel seed replication",
  "vm_hours_limit": 72,
  "deadline_utc": "2027-01-03T00:00:00Z",
  "vm_hours_logged": 0,
  "memcap_kills_measured_kib": [],
  "campaign_started_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
(out / "campaign_budget.json").write_text(json.dumps(doc, indent=2) + "\n")
PY
}

on_exit() {
  local rc=$?
  checkpoint "exit${rc}"
}
trap on_exit EXIT

{
  echo "=== seed ${SEED} start $(date -u +%FT%TZ) ==="
  vm_spec_json | tee "$CHECKPOINT_DIR/vm_spec.json"
  echo "OUT=$CLOUD_NEXYS_OUT threads=$NEXYS_PNR_THREADS"
} | tee -a "$LOG_MAIN"

init_seed_budget

if [ ! -f "$WS/openxc7-cloud.sh" ]; then
  if [ -f "$ROOT/env/openxc7.sh" ] && command -v nextpnr-xilinx >/dev/null 2>&1; then
    bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" "$WS/toolchain-install-seed${SEED}-resume.log" || true
  elif ! bash "$ROOT/fpga/cloud_nexys_restore_hf_toolchain.sh" >>"$LOG_MAIN" 2>&1; then
    echo "HF restore failed; falling back to nix install" | tee -a "$LOG_MAIN"
    bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" "$WS/toolchain-install-seed${SEED}.log"
  fi
fi

# shellcheck disable=SC1091
source "$WS/openxc7-cloud.sh"

bash "$ROOT/fpga/cloud_nexys_full_flow.sh" 2>&1 | tee -a "$LOG_MAIN"

FINAL_STATUS=routed
if [ ! -f "$CLOUD_NEXYS_OUT/chip_routed.json" ]; then
  FINAL_STATUS=route_incomplete
fi
python3 "$ROOT/fpga/write_nexys_fullchip_cloudvm_receipt.py" \
  --seed "$SEED" --out-dir "$CLOUD_NEXYS_OUT" --status "$FINAL_STATUS"

checkpoint "final"