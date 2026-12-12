#!/usr/bin/env bash
# One-at-a-time 200T box queue (written after the 6 Dec 2026 box reset).
#   nohup setsid nice -n 19 bash fpga/box_queue/run_reset_queue.sh > runs/fpga/full/queue.out 2>&1 &
# Jobs, strictly in order, never two at once (flock):
#   1. storage_width : fpga/box_queue/run_storage_width.sh (20 OOC corners)
#   2. pack_factorial: run_pack_matrix.sh corners, then analyze_pack_factorial.py
#   3. nexys_sbg484  : INIT gate, then full chip_top_nexys_video place, route
# QUEUE_UNTIL=pack skips job 3. A leftover P_SWEEP cannot shrink job 1 unless P_SWEEP_FORCE=1.
# Watcher contract: logs/fpga_driver.pid (this script's PID), runs/fpga/full/build.pid,
# runs/fpga/full/status.log, runs/fpga/full/nextpnr-route.log (symlink to the live
# route log once job 3 routes). No tool is started with runs/fpga/full in its
# command line; the old guard stays valid. The pre-reset FBG676 route lives in
# runs/fpga/full_fbg676_pretinystories/ and is never written.
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
FULL=$ROOT/runs/fpga/full
mkdir -p "$FULL" "$ROOT/logs" "$ROOT/runs/box_queue" "$ROOT/results"
STATUS=$FULL/status.log
exec 9>"$ROOT/runs/box_queue/queue.lock"
if ! flock -n 9; then echo "another queue holds the lock" >&2; exit 2; fi
echo $$ > "$ROOT/logs/fpga_driver.pid"
echo $$ > "$FULL/build.pid"
if [ -z "${PYTHON:-}" ] || [ ! -x "${PYTHON:-}" ]; then
  for cand in /workspace/taalas-research/venv-sim/bin/python \
      "$ROOT/.venv/bin/python" \
      "$(command -v python3 || true)"; do
    if [ -n "$cand" ] && [ -x "$cand" ]; then
      export PYTHON=$cand
      break
    fi
  done
fi
if [ -z "${PYTHON:-}" ] || [ ! -x "${PYTHON:-}" ]; then
  echo "no python interpreter" >&2
  exit 1
fi
log() { echo "$(TZ=Asia/Kolkata date '+%Y-%m-%d %H:%M:%S') $*" >> "$STATUS"; }
# shellcheck disable=SC1091
. "$ROOT/env/openxc7.sh"
# Yosys 0.71 (nixpkgs; sv-elab/read_slang built in). /workspace/taalas-research/yosys-nix
# is a gc root: nix build --out-link /workspace/taalas-research/yosys-nix nixpkgs#yosys
YOSYS_NIX=${YOSYS_NIX:-/workspace/taalas-research/yosys-nix}
if [ ! -x "$YOSYS_NIX/bin/yosys" ]; then
  echo "Yosys missing at $YOSYS_NIX/bin/yosys (dangling gc-root after a box replace?). Run fpga/restore_box_toolchain.sh" >&2
  exit 1
fi
export PATH=$YOSYS_NIX/bin:$PATH
export YOSYS_XILINX_CELLS=$YOSYS_NIX/share/yosys/xilinx/cells_sim.v
# fasm2frames from the py3.12 venv via the wrap script. Do not export that
# venv onto PYTHONPATH (system python 3.13 would import a 3.12 numpy).
if [ -x "$ROOT/fpga/fasm2frames-wrap" ]; then
  mkdir -p "$ROOT/env/openxc7-bin"
  ln -sfn "$ROOT/fpga/fasm2frames-wrap" "$ROOT/env/openxc7-bin/fasm2frames"
  export PATH=$ROOT/env/openxc7-bin:$ROOT/fpga:$PATH
fi
# env/openxc7.sh defaults CHIPDB to FBG676 when that file is listed first.
# Nexys Video is XC7A200T-1SBG484C; override to the package-named SBG484 db (L-29).
if [ -n "${ARTIX7_CHIPDB:-}" ]; then
  for cand in "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" "$ARTIX7_CHIPDB/xc7a200tsbg484-1.bin"; do
    if [ -e "$cand" ]; then
      export CHIPDB=$cand
      break
    fi
  done
fi
if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "missing CHIPDB (need a package-named xc7a200tsbg484*.bin)" >&2
  exit 1
fi
CAP_STORAGE=${CAP_STORAGE:-4h}; CAP_PACK=${CAP_PACK:-90m}; CAP_PLACE=${CAP_PLACE:-8h}; CAP_ROUTE=${CAP_ROUTE:-30h}
# 9 GiB RSS+swap per yosys/nextpnr tree. Linux does not enforce RLIMIT_RSS.
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
# Do not inherit a leftover P_SWEEP=1 from a smoke test (that is why the
# relaunched storage-width job only ran P=1). The box sweep is P_SWEEP_BOX.
# Override only with P_SWEEP_FORCE=1 (used by the post-Nexys follow-on for
# the remaining P=8,32,64,128 corners).
# shellcheck disable=SC1091
. "$ROOT/fpga/box_queue/p_sweep_env.sh"
# QUEUE_FROM=storage|pack|nexys|route  (default: full sequence; route = route existing placed JSON only)
# QUEUE_UNTIL=storage|pack|nexys (default: nexys). pack skips the 200T route.
QUEUE_FROM=${QUEUE_FROM:-storage}
QUEUE_UNTIL=${QUEUE_UNTIL:-nexys}

cap_to_sec() {
  local d=$1 n
  n=${d%[smhd]}
  case $d in
    *s) echo "$n" ;;
    *m) echo $((n * 60)) ;;
    *h) echo $((n * 3600)) ;;
    *d) echo $((n * 86400)) ;;
    *) echo "$d" ;;
  esac
}

log "queue start pid=$$ chipdb=$CHIPDB yosys=$(yosys -V 2>&1 | head -1) nextpnr=$(command -v nextpnr-xilinx) from=$QUEUE_FROM until=$QUEUE_UNTIL p_sweep=$P_SWEEP nexys_memcap_kib=${NEXYS_MEMCAP_KIB:-12582912}"
run() { # run NAME CAP CMD...
  # Start the job in its own session (pgid == pid). On cap, TERM then KILL
  # the negative pgid so memcap/yosys/abc cannot outlive the timer.
  # A wall-clock deadline (date +%s) is used instead of relying only on
  # GNU timeout: under heavy swap the timeout process can be delayed, and
  # a setsid grandchild is outside timeout's process group anyway.
  local name=$1 cap=$2; shift 2
  local logf="$ROOT/logs/queue_$name.log"
  local cap_s start now pid pgid rc t
  cap_s=$(cap_to_sec "$cap")
  log "job=$name start cap=$cap (${cap_s}s) free=$(free -m | awk '/Mem:/{print $7}')MB_avail"
  setsid "$@" >> "$logf" 2>&1 &
  pid=$!
  pgid=$pid
  echo "$pid" > "$FULL/job.pid"
  echo "$pgid" > "$FULL/job.pgid"
  start=$(date +%s)
  rc=0
  while kill -0 "$pid" 2>/dev/null; do
    now=$(date +%s)
    if [ $((now - start)) -ge "$cap_s" ]; then
      echo "queue: $name cap $cap exceeded after $((now-start))s; TERM -$pgid" >> "$logf"
      kill -TERM -- "-$pgid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
      t=0
      while kill -0 "$pid" 2>/dev/null && [ "$t" -lt 60 ]; do
        sleep 1
        t=$((t + 1))
      done
      if kill -0 "$pid" 2>/dev/null; then
        echo "queue: $name still alive after TERM; KILL -$pgid" >> "$logf"
        kill -KILL -- "-$pgid" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
      fi
      wait "$pid" 2>/dev/null || true
      rc=124
      log "job=$name exit=$rc"
      return $rc
    fi
    sleep 1
  done
  wait "$pid"
  rc=$?
  log "job=$name exit=$rc"
  return $rc
}
# Job 1
if [ "$QUEUE_FROM" = storage ]; then
  run storage_width "$CAP_STORAGE" bash fpga/box_queue/run_storage_width.sh
fi
# Job 2
if { [ "$QUEUE_FROM" = storage ] || [ "$QUEUE_FROM" = pack ]; } && { [ "$QUEUE_UNTIL" = pack ] || [ "$QUEUE_UNTIL" = nexys ]; }; then
for c in rom_vcc rom_literal weightless_seq weightless_combo seq_vcc seq_literal combo_vcc combo_literal; do
  run "pack_$c" "$CAP_PACK" sh fpga/box_queue/run_pack_matrix.sh "$c"
  [ $? -eq 2 ] && { log "pack matrix refused (guard); stopping job 2"; break; }
done
run pack_analyze 30m "$PYTHON" fpga/box_queue/analyze_pack_factorial.py
fi
# Job 3: Nexys Video SBG484, TinyStories weights, behind the INIT gate
# QUEUE_FROM=route skips synth/place and routes the existing chip_placed.json.
if [ "$QUEUE_UNTIL" = nexys ] && [ "$QUEUE_FROM" = route ]; then
NX=$ROOT/runs/box_queue/nexys_video
export NEXYS_PNR_ONLY=1
NEXYS_MEMCAP_KIB=${NEXYS_MEMCAP_KIB:-12582912}
if [ ! -f "$NX/chip_placed.json" ] || ! grep -q NEXTPNR_BEL "$NX/chip_placed.json"; then
  log "job=nexys_route REFUSED: no placed $NX/chip_placed.json"; exit 4
fi
if ! sh fpga/bitstream_init_gate.sh --json "$NX/chip.json" >> "$ROOT/logs/queue_nexys_gate.log" 2>&1; then
  log "job=nexys_sbg484 REFUSED before route: synthesized INIT does not match checkpoint"; exit 3
fi
ln -sfn "$NX/nextpnr-route.log" "$FULL/nextpnr-route.log"
ln -sfn "$NX/nextpnr-place.log" "$FULL/nextpnr-place.log"
( while sleep 300; do pgrep -x nextpnr-xilinx >/dev/null && log "nextpnr still running stage=route placer=static router=router2 target=xc7a200tsbg484 (TinyStories ead5edb)"; done ) &
HB=$!
run nexys_route "$CAP_ROUTE" env NEXYS_MEMCAP_KIB="$NEXYS_MEMCAP_KIB" MEMCAP_KIB="$NEXYS_MEMCAP_KIB" sh fpga/box_queue/run_nexys_video.sh route
rc=$?
kill $HB 2>/dev/null
log "queue done route_exit=$rc"
elif [ "$QUEUE_UNTIL" = nexys ]; then
log "job=nexys_sbg484 INIT gate on fpga/gen/weight_rom_lut.sv"
if ! sh fpga/bitstream_init_gate.sh --lut fpga/gen/weight_rom_lut.sv >> "$ROOT/logs/queue_nexys_gate.log" 2>&1; then
  log "job=nexys_sbg484 REFUSED: INIT gate mismatch (stale weight ROM)"; exit 3
fi
export NEXYS_PNR_ONLY=1
# 12 GiB RSS+swap for the Nexys headline job only (box is 16 GiB + 8 GB
# swap). Storage and pack keep the 9 GiB default. The follow-on waiter
# starts this after the previous driver exits and the box is idle.
NEXYS_MEMCAP_KIB=${NEXYS_MEMCAP_KIB:-12582912}
NX=$ROOT/runs/box_queue/nexys_video
run nexys_place "$CAP_PLACE" env NEXYS_MEMCAP_KIB="$NEXYS_MEMCAP_KIB" MEMCAP_KIB="$NEXYS_MEMCAP_KIB" sh fpga/box_queue/run_nexys_video.sh place || { log "nexys place failed"; exit 4; }
if ! sh fpga/bitstream_init_gate.sh --json "$NX/chip.json" >> "$ROOT/logs/queue_nexys_gate.log" 2>&1; then
  log "job=nexys_sbg484 REFUSED before route: synthesized INIT does not match checkpoint"; exit 3
fi
ln -sfn "$NX/nextpnr-route.log" "$FULL/nextpnr-route.log"
ln -sfn "$NX/nextpnr-place.log" "$FULL/nextpnr-place.log"
( while sleep 300; do pgrep -f "nextpnr-xilinx.*nexys_video" >/dev/null && log "nextpnr still running stage=route placer=static router=router2 target=xc7a200tsbg484 (TinyStories ead5edb)"; done ) &
HB=$!
run nexys_route "$CAP_ROUTE" env NEXYS_MEMCAP_KIB="$NEXYS_MEMCAP_KIB" MEMCAP_KIB="$NEXYS_MEMCAP_KIB" sh fpga/box_queue/run_nexys_video.sh route
rc=$?
kill $HB 2>/dev/null
log "queue done route_exit=$rc"
else
log "queue done skipped_nexys until=$QUEUE_UNTIL"
fi
