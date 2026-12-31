#!/usr/bin/env bash
# Full-chip Nexys Video (xc7a200tsbg484) openXC7 flow for Cursor cloud VM.
# PNR implementation seed 1, multi-threaded nextpnr, checkpointed logs for PR.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video}"
LOG_REPO="$ROOT/logs/cloud_nexys_fullchip_seed1"
CKPT="$OUT/checkpoints_seed1"
PROGRESS="$LOG_REPO/progress"
SEED=${NEXYS_IMPLEMENTATION_SEED:-1}
THREADS=${NEXYS_PNR_THREADS:-$(nproc)}
# Default cap = MemTotal+SwapTotal minus 512 MiB headroom (/proc/meminfo is KiB).
if [ -z "${NEXYS_MEMCAP_KIB:-}" ]; then
  MEMCAP_KIB=$(awk '/^MemTotal:/{mt=$2} /^SwapTotal:/{st=$2} END{print mt+st-524288}' /proc/meminfo)
else
  MEMCAP_KIB=$NEXYS_MEMCAP_KIB
fi
OPENXC7_REV=68a64b2137d6229599ae149f43c8dfa43235cd26
FLOW_LOG="$LOG_REPO/fullchip_seed1_flow.log"
RECEIPT="$ROOT/results/nexys_fullchip_cloudvm_seed1.json"
START_EPOCH=$(date +%s)

mkdir -p "$OUT" "$LOG_REPO" "$PROGRESS" "$CKPT" "$ROOT/results"

log() { echo "[$(date -u +%FT%TZ)] $*" | tee -a "$FLOW_LOG"; }

record_vm_spec() {
  local py=${PYTHON:-python3}
  [ -x "$ROOT/.venv/bin/python3" ] && py="$ROOT/.venv/bin/python3"
  "$py" - "$ROOT/results/cloud_nexys_vm_spec.json" <<'PY'
import json, os, platform, subprocess, sys
from datetime import datetime, timezone
from pathlib import Path

def sh(cmd):
    return subprocess.check_output(cmd, shell=True, text=True, stderr=subprocess.STDOUT).strip()

spec = {
    "recorded_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "nproc": os.cpu_count(),
    "uname": platform.uname()._asdict(),
    "mem_gib": sh("free -g | awk '/^Mem:/{print $2}'"),
    "swap_gib": sh("free -g | awk '/^Swap:/{print $2}'"),
    "mem_available_gib": sh("free -g | awk '/^Mem:/{print $7}'"),
    "disk_root": sh("df -h / | tail -1"),
}
Path(sys.argv[1]).write_text(json.dumps(spec, indent=2) + "\n")
print(json.dumps(spec, indent=2))
PY
}

git_progress_push() {
  local msg=$1
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    return 0
  fi
  git add "$LOG_REPO" "$PROGRESS" "$CKPT"/router_state.json "$CKPT"/phase_*.txt 2>/dev/null || true
  git add results/cloud_nexys_vm_spec.json 2>/dev/null || true
  if git diff --cached --quiet; then
    return 0
  fi
  git commit -m "$msg" || true
  git push -u origin "$(git branch --show-current)" 2>/dev/null || true
}

checkpoint_phase() {
  local tag=$1
  local dst="$CKPT/phase_${tag}.txt"
  {
    echo "phase=$tag utc=$(date -u +%FT%TZ)"
    for f in "$OUT/yosys.log" "$OUT/nextpnr-place.log" "$OUT/nextpnr-route.log"; do
      if [ -f "$f" ]; then
        echo "=== tail $f ==="
        tail -n 80 "$f"
      fi
    done
  } >"$dst"
  cp "$dst" "$PROGRESS/phase_${tag}.txt"
  if [ -f "$OUT/nextpnr-route.log" ]; then
    "$ROOT/.venv/bin/python3" "$ROOT/fpga/cloud_nexys_router_snapshot.py" \
      "$OUT/nextpnr-route.log" "$CKPT/router_state.json" || true
    cp -f "$CKPT/router_state.json" "$PROGRESS/router_state.json" 2>/dev/null || true
  fi
  git_progress_push "nexys fullchip seed1 checkpoint: $tag"
}

router_monitor() {
  local pid=$1
  while kill -0 "$pid" 2>/dev/null; do
    sleep 300
    checkpoint_phase "route_live"
  done
}

ensure_toolchain() {
  # shellcheck disable=SC1091
  if [ -f "$WS/openxc7-cloud.sh" ]; then
    source "$WS/openxc7-cloud.sh"
    command -v yosys >/dev/null && command -v nextpnr-xilinx >/dev/null && return 0
  fi
  log "installing openXC7 toolchain (Nix pin $OPENXC7_REV)"
  bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" "$WS/toolchain-install-seed1.log"
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
}

write_receipt() {
  local status=$1
  PYTHONPATH="$ROOT" "$ROOT/.venv/bin/python3" "$ROOT/fpga/write_nexys_fullchip_receipt.py" \
    --out "$RECEIPT" \
    --run-dir "$OUT" \
    --status "$status" \
    --seed "$SEED" \
    --threads "$THREADS" \
    --openxc7-rev "$OPENXC7_REV" \
    --vm-spec "$ROOT/results/cloud_nexys_vm_spec.json" \
    --start-epoch "$START_EPOCH" \
    --flow-log "$FLOW_LOG"
}

on_exit() {
  local rc=$?
  if [ -f "$RECEIPT" ]; then
    return "$rc"
  fi
  if [ "$rc" -eq 137 ] || grep -q 'run_memcap: tree RSS+swap' "$FLOW_LOG" 2>/dev/null; then
    write_receipt failed || true
  elif [ "$rc" -ne 0 ]; then
    write_receipt failed || true
  fi
  git add "$RECEIPT" "$LOG_REPO" "$PROGRESS" 2>/dev/null || true
  git commit -m "nexys fullchip seed1: receipt ($(jq -r .status "$RECEIPT" 2>/dev/null || echo failed))" || true
  git push -u origin "$(git branch --show-current)" 2>/dev/null || true
  return "$rc"
}
trap on_exit EXIT

log "=== nexys fullchip cloudvm seed=$SEED threads=$THREADS memcap_kib=$MEMCAP_KIB ==="
record_vm_spec | tee -a "$FLOW_LOG"

ensure_toolchain
export CHIPDB="${ARTIX7_CHIPDB}/xc7a200tsbg484.bin"
export NEXYS_PNR_ONLY=1
export PYTHON="${PYTHON:-$ROOT/.venv/bin/python3}"
PY=$PYTHON

bash "$ROOT/fpga/cloud_nexys_prepare.sh" 2>&1 | tee -a "$FLOW_LOG"
"$PY" "$ROOT/fpga/gen_model.py" --lut
bash "$ROOT/fpga/cloud_nexys_verify_weights.sh" 2>&1 | tee -a "$FLOW_LOG"

# shellcheck disable=SC1091
. "$ROOT/fpga/yosys/xilinx_libs.sh"
ROM="$ROOT/fpga/gen/weight_rom_lut.sv"
export NEXYS_ROM_SV="$ROM"

{
  echo "read_verilog -lib $CELLS_SIM"
  if [ -n "${CELLS_XTRA:-}" ] && [ -f "$CELLS_XTRA" ]; then
    echo "read_verilog -lib $CELLS_XTRA"
  fi
  ROOT=$ROOT NEXYS_ROM_SV="$ROM" bash "$ROOT/fpga/nexys_synth.inc.sh"
  if [ "${NEXYS_USE_LEGACY_UART:-0}" = 1 ]; then
    echo "chparam -set USE_PROTOCOL_V2 0 chip_top_nexys_video"
  fi
  cat <<YS
hierarchy -check -top chip_top_nexys_video
synth_xilinx -top chip_top_nexys_video -family xc7 -run begin:map_luts
select t:LUT6_2 t:LUT6 t:LUT5 t:LUT4 t:LUT3 t:LUT2 t:LUT1 t:VCC t:GND t:INV t:IBUF t:IBUFG t:OBUF t:OBUFT t:BUFG t:FDRE t:FDSE t:FDCE t:FDPE t:CARRY4 t:DSP48E1 t:MUXF7 t:MUXF8 t:XORCY t:MUXCY %n
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx
synth_xilinx -top chip_top_nexys_video -family xc7 -run finalize:
hierarchy -check -top chip_top_nexys_video -purge_lib
write_json $OUT/chip.json
YS
} >"$OUT/synth.ys"

MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
log "yosys synth"
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys" \
  2>&1 | tee -a "$FLOW_LOG"
bash "$ROOT/fpga/bitstream_init_gate.sh" --json "$OUT/chip.json"
cp -f "$OUT/chip.json" "$CKPT/chip_post_synth.json"
checkpoint_phase "post_synth"

log "nextpnr place seed=$SEED threads=$THREADS"
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/nextpnr-place.time" \
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip.json" \
    --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
    --placer static --router router2 --no-route \
    --seed "$SEED" --threads "$THREADS" \
    --write "$OUT/chip_placed.json" --timing-allow-fail -v \
    -l "$OUT/nextpnr-place.log" \
  2>&1 | tee -a "$FLOW_LOG"
cp -f "$OUT/chip_placed.json" "$CKPT/chip_placed_seed${SEED}.json"
checkpoint_phase "post_place"

"$PY" - "$OUT/chip_placed.json" "$OUT/chip_route_in.json" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    design = json.load(f)
def drop_router(obj):
    if not isinstance(obj, dict):
        return
    settings = obj.get("settings")
    if isinstance(settings, dict):
        settings.pop("router", None)
    modules = obj.get("modules")
    if isinstance(modules, dict):
        for module in modules.values():
            drop_router(module)
drop_router(design)
with open(sys.argv[2], "w") as f:
    json.dump(design, f)
    f.write("\n")
PY

log "nextpnr route seed=$SEED threads=$THREADS"
set +e
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/nextpnr-route.time" \
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_route_in.json" \
    --no-pack --no-place --router router2 \
    --seed "$SEED" --threads "$THREADS" \
    --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
    -l "$OUT/nextpnr-route.log" \
  2>&1 | tee -a "$FLOW_LOG" &
route_pid=$!
set -e
router_monitor "$route_pid"
wait "$route_pid"
route_rc=$?
set +e
checkpoint_phase "post_route"
set -e

route_status=route_incomplete
if [ "$route_rc" -eq 0 ] && [ -f "$OUT/chip_routed.json" ]; then
  analysis=$("$PY" -c "
from pathlib import Path
from fpga.box_queue.route_log import analyze_nextpnr_files
import json
a = analyze_nextpnr_files(Path('$OUT/nextpnr-route.log'), target_mhz=25.0, routed_json=Path('$OUT/chip_routed.json'), exit_code=$route_rc)
print(json.dumps(a))
")
  if echo "$analysis" | "$PY" -c "import json,sys; a=json.load(sys.stdin); sys.exit(0 if a.get('route_completed') and a.get('route_legal') else 1)"; then
    route_status=routed
    log "route legal; generating bitstream"
    bash "$ROOT/fpga/bitstream_init_gate.sh" --json "$OUT/chip_routed.json"
    PART=xc7a200tsbg484-1
    ARTIX=${PRJXRAY_DB_DIR}/artix7
    PART_YAML=$(find -L "$PRJXRAY_DB_DIR" -path "*$PART/part.yaml" | head -1)
    export VENV_FASM
    fasm2frames --part "$PART" --db-root "$ARTIX" "$OUT/chip.fasm" >"$OUT/chip.frames"
    xc7frames2bit --part_file "$PART_YAML" --part_name "$PART" \
      --frm_file "$OUT/chip.frames" --output_file "$OUT/chip.bit"
    sha256sum "$OUT/chip.bit" | tee "$OUT/chip.bit.sha256"
  fi
fi

write_receipt "$route_status"
trap - EXIT
git add "$RECEIPT" "$LOG_REPO" "$PROGRESS" "$ROOT/results/cloud_nexys_vm_spec.json"
git commit -m "nexys fullchip cloudvm seed1: receipt status=$route_status" || true
git push -u origin "$(git branch --show-current)" || true

log "=== done status=$route_status route_rc=$route_rc ==="
exit "$route_rc"