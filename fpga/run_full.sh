#!/usr/bin/env bash
# Synthesize the whole 4-layer model for a Xilinx 7-series part.
#
#   fpga/run_full.sh            # chip_top_fpga, synth_xilinx -noiopad
#                               # writes results/fpga_full_synth.json
#   fpga/run_full.sh stat       # re-read an existing yosys.log
#   CHIPDB=... fpga/run_full.sh pnr
#                               # chip_top_fpga_io, IO buffers on, then nextpnr
#   CHIPDB=... fpga/run_full.sh pack
#                               # same synth, then nextpnr --pack-only.
#                               # Prints SLICE_LUTX and stops. Does not place.
#
#   LAYERS=1 fpga/run_full.sh pnr
#                               # first layer only (80 of 320 macros), written
#                               # under runs/fpga/slice1. Not the 4-layer model.
#
# PLACER is sa, heap, or static (nextpnr 1.0.0). Default is static.
# ROUTER is router1 or router2. Default is router2, which is what this
# Xilinx build uses when --router is omitted. PN_TIMEOUT (default 10h) is
# a GNU timeout around each nextpnr invocation. Exit 124 is a failed step.
# STAGE=place writes chip_placed.json and stops. STAGE=route routes that
# file with --no-pack --no-place. STAGE=all (default) is one nextpnr.
# CLK_NS replaces the 11.111 ns clock for this run only.
# Heap also gets --placer-heap-cell-placement-timeout
# (PLACER_HEAP_TIMEOUT, default 300000) so the attempt cap cannot be
# 2147483646. -v is always on.
# NEXTPNR_DEBUG=placer|router|all adds the matching debug flag.
#
# -noiopad skips IBUF/OBUF. nextpnr-xilinx then errors with
# "IO port '...' is missing an IO buffer". The pnr mode therefore
# resynthesizes without -noiopad and will not reuse a -noiopad netlist.
# A chip.json that does not parse is not stamped and is not reused.
# Place-and-route needs nextpnr-xilinx and a chipdb on PATH.
#
# The packed ROM is weight_rom_lut.sv (one LUT6_2 per 32 ternary weights).
# Verilator uses weight_rom_mem.sv instead; do not pass both.
set -euo pipefail
# Line-buffer this process and its children. A redirect to a file is fully
# buffered otherwise, and the 00:30 IST step log stopped at one 4096-byte block.
if [ -z "${TAALAS_LINEBUF:-}" ] && command -v stdbuf >/dev/null 2>&1; then
  export TAALAS_LINEBUF=1
  exec stdbuf -oL -eL "$0" "$@"
fi
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$HERE/..
MODE=${1:-synth}
case "$MODE" in
  synth|stat|pnr|pack) ;;
  *) echo "unknown mode: $MODE" >&2; exit 2 ;;
esac
PLACER=${PLACER:-static}
case "$PLACER" in
  sa|heap|static) ;;
  *) echo "PLACER must be sa, heap, or static (nextpnr 1.0.0). got: $PLACER" >&2; exit 2 ;;
esac
PN_TIMEOUT=${PN_TIMEOUT:-10h}
if [ -z "$PN_TIMEOUT" ]; then
  echo "PN_TIMEOUT is empty" >&2
  exit 2
fi
PLACER_HEAP_TIMEOUT=${PLACER_HEAP_TIMEOUT:-300000}
if ! [[ "$PLACER_HEAP_TIMEOUT" =~ ^[0-9]+$ ]]; then
  echo "PLACER_HEAP_TIMEOUT must be a non-negative integer" >&2
  exit 2
fi
case "${NEXTPNR_DEBUG:-}" in
  ""|placer|router|all) ;;
  *) echo "NEXTPNR_DEBUG must be placer, router, or all" >&2; exit 2 ;;
esac
ROUTER=${ROUTER:-router2}
case "$ROUTER" in
  router1|router2) ;;
  *) echo "ROUTER must be router1 or router2 (nextpnr 1.0.0 --router). got: $ROUTER" >&2; exit 2 ;;
esac
STAGE=${STAGE:-all}
case "$STAGE" in
  all|place|route) ;;
  *) echo "STAGE must be all, place, or route" >&2; exit 2 ;;
esac
if [ -n "${CLK_NS:-}" ]; then
  if ! [[ "$CLK_NS" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
    echo "CLK_NS must be a positive number of nanoseconds" >&2
    exit 2
  fi
  awk -v p="$CLK_NS" 'BEGIN { if (!(p > 0)) exit 1 }' || {
    echo "CLK_NS must be greater than 0" >&2
    exit 2
  }
fi
# synth and stat always describe the 4-layer model. A slice must not
# overwrite runs/fpga/full, which is the netlist the full run reuses.
if [ "$MODE" = synth ] || [ "$MODE" = stat ]; then
  LAYERS=4
else
  LAYERS=${LAYERS:-4}
fi
case "$LAYERS" in
  1|2|3|4) ;;
  *) echo "LAYERS must be 1, 2, 3, or 4" >&2; exit 2 ;;
esac
if [ "$MODE" = synth ]; then
  FPGA_RUN=full
elif [ "$LAYERS" = 4 ]; then
  FPGA_RUN=${FPGA_RUN:-full}
else
  if [ "${FPGA_RUN:-}" = full ]; then
    echo "LAYERS=$LAYERS must not write runs/fpga/full" >&2
    exit 2
  fi
  FPGA_RUN=${FPGA_RUN:-slice${LAYERS}}
fi
OUT=$ROOT/runs/fpga/$FPGA_RUN
mkdir -p "$OUT" "$ROOT/results"
PY=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PY" ]; then PY=python3; fi
ROM_SV=$HERE/gen/weight_rom_lut.sv
# A route resume loads chip_placed.json. Resynthesizing would not change
# that file, and it must not rewrite the full-model netlist either.
if [ "$MODE" = pnr ] && [ "$STAGE" = route ]; then
  :
elif [ "$MODE" != "stat" ]; then
  if [ "$LAYERS" = 4 ]; then
    "$PY" "$HERE/gen_model.py" --lut
  else
    ROM_SV=$OUT/weight_rom_lut.sv
    "$PY" "$HERE/gen_model.py" --lut --layers "$LAYERS" --lut-out "$ROM_SV"
  fi
fi

CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
if [ "$MODE" != pnr ] || [ "$STAGE" != route ]; then
  if [ ! -f "$CELLS" ]; then
    echo "missing $CELLS" >&2
    exit 1
  fi
fi

if [ "$MODE" = "pnr" ] || [ "$MODE" = "pack" ]; then
  TOP=chip_top_fpga_io
  PADFLAG=""
  # seqdiv: the Q16 dividers are sequential. An older stamp must not
  # reuse the 01:37 IST netlist (208% SLICE_LUTX).
  if [ "$LAYERS" = 4 ]; then
    PADSTAMP=iopad-seqdiv
  else
    PADSTAMP="iopad-seqdiv-L${LAYERS}"
  fi
  if [ "$LAYERS" = 4 ]; then
    if [ "$MODE" = "pack" ]; then
      DEST=$ROOT/results/fpga_full_shrunk_synth.json
    else
      DEST=$ROOT/results/fpga_full_pnr_synth.json
    fi
  elif [ "$MODE" = "pack" ]; then
    DEST=$ROOT/results/fpga_slice${LAYERS}_synth.json
  else
    DEST=$ROOT/results/fpga_slice${LAYERS}_pnr_synth.json
  fi
else
  TOP=chip_top_fpga
  PADFLAG="-noiopad"
  PADSTAMP=noiopad
  DEST=$ROOT/results/fpga_full_synth.json
fi
STAMP="$TOP $PADSTAMP"
PARTIAL=$OUT/chip.json.partial

note() {
  # stderr, so a command substitution never swallows the line.
  printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$OUT/status.log" >&2
}

# /usr/bin/time -v -o opens the file at the start and writes it at the end.
# On the 00:30 IST run the .time files stayed empty and, under set -e, that
# non-zero status aborted the script after a successful yosys. An empty time
# file is a warning. Yosys success is the log, not the time file.
run_timed() {
  local tfile=$1
  shift
  local rc=0
  set +e
  if [ -x /usr/bin/time ]; then
    if command -v stdbuf >/dev/null 2>&1; then
      /usr/bin/time -v -o "$tfile" stdbuf -oL -eL "$@"
    else
      /usr/bin/time -v -o "$tfile" "$@"
    fi
    rc=$?
  else
    "$@"
    rc=$?
  fi
  set -e
  if [ ! -s "$tfile" ]; then
    note "warning: $tfile is empty (wrapper exit $rc); continuing from the tool log"
  fi
  TIMED_RC=$rc
}

HEARTBEAT_PID=
start_heartbeat() {
  stop_heartbeat
  (
    while true; do
      sleep 300
      note "nextpnr still running stage=$STAGE placer=$PLACER router=$ROUTER cap=$PN_TIMEOUT layers=$LAYERS"
    done
  ) &
  HEARTBEAT_PID=$!
}
stop_heartbeat() {
  if [ -n "${HEARTBEAT_PID:-}" ]; then
    pkill -P "$HEARTBEAT_PID" 2>/dev/null || true
    kill "$HEARTBEAT_PID" 2>/dev/null || true
    HEARTBEAT_PID=
  fi
}
trap 'stop_heartbeat' EXIT

# NP_JSON, NP_XDC, NP_LOG, and FREQ_MHZ select this invocation.
# "$@" is extra nextpnr arguments. The wall-clock cap is outside nextpnr.
# Exit 124 is written into the log as a failure.
run_nextpnr() {
  local -a np wrapped
  local json=${NP_JSON:?}
  local log=${NP_LOG:?}
  np=(nextpnr-xilinx
    --chipdb "$CHIPDB"
    --json "$json"
    --placer "$PLACER"
    --router "$ROUTER"
    -v
    -l "$log")
  if [ -n "${NP_XDC:-}" ]; then
    np+=(--xdc "$NP_XDC")
  fi
  if [ -n "${FREQ_MHZ:-}" ]; then
    np+=(--freq "$FREQ_MHZ")
  fi
  if [ "$PLACER" = heap ]; then
    np+=(--placer-heap-cell-placement-timeout "$PLACER_HEAP_TIMEOUT")
    if [ "$PLACER_HEAP_TIMEOUT" -gt 0 ] && [ "$PLACER_HEAP_TIMEOUT" -lt 1000 ]; then
      note "warning: PLACER_HEAP_TIMEOUT=$PLACER_HEAP_TIMEOUT is the class of divisor that prints max attempts 2147483646. The ${PN_TIMEOUT} cap still applies."
    fi
  fi
  case "${NEXTPNR_DEBUG:-}" in
    placer) np+=(--debug-placer) ;;
    router) np+=(--debug-router) ;;
    all) np+=(--debug) ;;
  esac
  np+=("$@")
  if command -v timeout >/dev/null 2>&1; then
    wrapped=(timeout -k 60s "$PN_TIMEOUT" "${np[@]}")
  else
    note "warning: GNU timeout is not installed; nextpnr has no ${PN_TIMEOUT} wall-clock cap"
    wrapped=("${np[@]}")
  fi
  note "nextpnr stage=$STAGE placer=$PLACER router=$ROUTER timeout=$PN_TIMEOUT layers=$LAYERS run=$FPGA_RUN log=$log"
  start_heartbeat
  run_timed "$OUT/nextpnr.time" "${wrapped[@]}"
  stop_heartbeat
  if [ "${TIMED_RC:-1}" -eq 124 ]; then
    local msg="nextpnr hit the ${PN_TIMEOUT} wall-clock cap and was stopped (GNU timeout exit 124). This step did not finish. There is no bitstream from this step."
    printf '%s\n' "$msg" >> "$log"
    note "$msg"
    exit 1
  fi
}

# CLK_NS rewrites only this run's copy of the XDC. The committed
# constraint stays 11.111 ns. FREQ_MHZ is 1000/period so a placed JSON
# stores the same target the XDC applied (the route resume does not
# re-read the XDC).
prepare_clock() {
  local period=${CLK_NS:-11.111}
  NP_XDC=$HERE/constraints/chip.xdc
  if [ -n "${CLK_NS:-}" ]; then
    NP_XDC=$OUT/clock.xdc
    sed "s/create_clock -period 11\\.111/create_clock -period ${CLK_NS}/" \
      "$HERE/constraints/chip.xdc" > "$NP_XDC"
    if ! grep -q "create_clock -period ${CLK_NS}" "$NP_XDC"; then
      echo "failed to rewrite the clock period in $NP_XDC" >&2
      exit 2
    fi
    note "clock period ${CLK_NS} ns (committed XDC is 11.111 ns) written to $NP_XDC"
  fi
  FREQ_MHZ=$(awk -v p="$period" 'BEGIN { printf "%.6f", 1000/p }')
}

netlist_ok() {
  local msg rc
  set +e
  msg=$("$PY" "$HERE/parse_xilinx_stat.py" --check-netlist "$1" 2>&1)
  rc=$?
  set -e
  note "$msg"
  return "$rc"
}

if [ "$MODE" = pnr ] && [ "$STAGE" = route ]; then
  :
elif [ "$MODE" = "synth" ] || [ "$MODE" = "pnr" ] || [ "$MODE" = "pack" ]; then
  # No -compat-int: it writes 32-bit LUT5 INIT as plain ints, and nextpnr-xilinx
  # rejects values >= 2^31 ("out-of-range integer parameter"). See L-28.
  JSON_FLAGS=""
  # -noscopeinfo exists on Yosys 0.62 and is absent on 0.33. $scopeinfo
  # cells are not placeable primitives.
  if yosys -p 'help write_json' 2>/dev/null | grep -q -- '-noscopeinfo'; then
    JSON_FLAGS="$JSON_FLAGS -noscopeinfo"
  fi
  note "write_json flags: $JSON_FLAGS"
  if [ "$LAYERS" = 4 ]; then
    DEFINE_LINE=""
  else
    DEFINE_LINE="verilog_defines -DFPGA_LAYERS=$LAYERS"
  fi

cat > "$OUT/synth.ys" <<EOF
${DEFINE_LINE:-}
read_verilog -lib $CELLS
read_verilog -I $HERE/rtl -I $HERE/gen -sv \\
  $HERE/rtl/q16_div.sv \\
  $HERE/rtl/q16_sqrt.sv \\
  $HERE/rtl/uart_axis.sv \\
  $HERE/rtl/chip_core.sv \\
  $HERE/rtl/chip_top_fpga.sv \\
  $HERE/rtl/chip_top_fpga_io.sv \\
  $ROM_SV
hierarchy -check -top $TOP
synth_xilinx -top $TOP -family xc7 $PADFLAG
# Drop unused cells_sim.v blackboxes. write_json otherwise dumps that
# library, and src attributes point at lut_map.v (where the 00:30 IST
# chip.json was cut off).
hierarchy -check -top $TOP -purge_lib
setattr -mod -unset src
setattr -unset src
stat
write_json $JSON_FLAGS $PARTIAL
EOF

  HAVE=$(cat "$OUT/synth.stamp" 2>/dev/null || true)
  if [ "${REUSE_SYNTH:-0}" = 1 ] && [ "$HAVE" = "$STAMP" ] && netlist_ok "$OUT/chip.json"; then
    note "reusing $OUT/chip.json ($STAMP)"
  else
    if [ "${REUSE_SYNTH:-0}" = 1 ]; then
      note "not reusing $OUT/chip.json (stamp '${HAVE:-none}' != '$STAMP', or the file does not parse); resynthesizing"
    fi
    rm -f "$OUT/synth.stamp" "$PARTIAL" "$OUT/yosys.log"
    if [ -e "$OUT/stat.json" ] && [ ! -s "$OUT/stat.json" ]; then
      rm -f "$OUT/stat.json"
    fi
    run_timed "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    yrc=$TIMED_RC
    if [ ! -f "$OUT/yosys.log" ] || ! grep -q "End of script" "$OUT/yosys.log"; then
      note "yosys did not finish (wrapper exit ${yrc:-unknown})"
      exit 1
    fi
    if grep -q '^ERROR:' "$OUT/yosys.log"; then
      note "yosys log contains ERROR (wrapper exit ${yrc:-unknown})"
      exit 1
    fi
    if [ "${yrc:-1}" -ne 0 ]; then
      note "warning: yosys wrapper exit $yrc but the log finished with no ERROR; continuing"
    fi
    if [ -e "$OUT/stat.json" ] && [ ! -s "$OUT/stat.json" ]; then
      note "warning: stat.json is empty; cell counts come from yosys.log"
    fi
    if ! netlist_ok "$PARTIAL"; then
      note "refusing to stamp or place a truncated netlist"
      exit 1
    fi
    mv "$PARTIAL" "$OUT/chip.json"
    stamp_tmp=$(mktemp "$OUT/synth.stamp.XXXXXX")
    printf '%s\n' "$STAMP" > "$stamp_tmp"
    mv "$stamp_tmp" "$OUT/synth.stamp"
    note "stamped $STAMP"
  fi
fi

if [ "$MODE" = "stat" ] && grep -q 'chip_top_fpga_io' "$OUT/yosys.log"; then
  DEST=$ROOT/results/fpga_full_pnr_synth.json
  TOP=chip_top_fpga_io
  PADSTAMP=iopad
fi

if [ "$MODE" = pnr ] && [ "$STAGE" = route ]; then
  note "STAGE=route does not resynthesize"
else
  "$PY" "$HERE/parse_xilinx_stat.py" "$OUT" "$DEST" "$TOP" "$PADSTAMP"
fi

if [ "$MODE" = "pack" ]; then
  if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
    echo "nextpnr-xilinx is not on PATH" >&2
    exit 2
  fi
  if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
    echo "set CHIPDB to the xc7a200tfbg676 chipdb" >&2
    exit 2
  fi
  if ! netlist_ok "$OUT/chip.json"; then
    note "not starting nextpnr"
    exit 1
  fi
  note "starting nextpnr-xilinx --pack-only (no place)"
  NP_JSON=$OUT/chip.json
  NP_XDC=$HERE/constraints/chip.xdc
  NP_LOG=$OUT/nextpnr.log
  FREQ_MHZ=
  run_nextpnr --pack-only
  nrc=$TIMED_RC
  note "nextpnr wrapper exit ${nrc:-unknown}; log $OUT/nextpnr.log"
  set +e
  "$PY" "$HERE/parse_xilinx_stat.py" --pack-log "$OUT/nextpnr.log" "$OUT/pack_util.json"
  prc=$?
  set -e
  if [ "$prc" -eq 0 ] && [ "${nrc:-1}" -eq 0 ]; then
    note "SLICE_LUTX is under 100%. This command does not place."
    note "place only now, reusing this netlist: REUSE_SYNTH=1 $ROOT/fpga/run_xc7_box.sh"
    exit 0
  fi
  if [ "$prc" -eq 3 ]; then
    note "SLICE_LUTX is not under 100%. Do not place."
    exit 3
  fi
  note "no SLICE_LUTX utilisation line; nextpnr exit ${nrc:-unknown}"
  exit "${nrc:-1}"
fi

if [ "$MODE" != "pnr" ]; then
  if command -v nextpnr-xilinx >/dev/null 2>&1 && [ -n "${CHIPDB:-}" ]; then
    echo "nextpnr-xilinx is installed; rerun: CHIPDB=$CHIPDB $0 pnr"
  else
    echo "synthesis only. Place and route on the box:"
    echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr"
  fi
  exit 0
fi

if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "nextpnr-xilinx is not on PATH. Install the openXC7 nextpnr and a chipdb, then:" >&2
  echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr" >&2
  exit 2
fi
if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "set CHIPDB to the xc7a200t chipdb file" >&2
  exit 2
fi
if [ "$STAGE" != route ] && ! netlist_ok "$OUT/chip.json"; then
  note "not starting nextpnr"
  exit 1
fi
note "starting nextpnr-xilinx stage=$STAGE router=$ROUTER"
# --timing-allow-fail keeps a negative slack as a result instead of
# aborting before the router report.
if [ "$STAGE" != route ]; then
  prepare_clock
fi
if [ "$STAGE" = route ]; then
  NP_JSON=$OUT/chip_placed.json
  if [ ! -f "$NP_JSON" ]; then
    note "STAGE=route needs $NP_JSON from a finished STAGE=place. Not starting nextpnr."
    exit 1
  fi
  if ! grep -q 'NEXTPNR_BEL' "$NP_JSON"; then
    note "$NP_JSON has no NEXTPNR_BEL. It is not a placed netlist. Not routing it."
    exit 1
  fi
  # nextpnr loads the JSON after it applies --router, and the file's
  # settings replace the command line. Drop "router" from a copy so this
  # run's ROUTER is the one that routes. Leave target_freq: --no-pack does
  # not read the XDC, and that saved value is the clock from STAGE=place.
  ROUTE_JSON=$OUT/chip_route_in.json
  "$PY" - "$NP_JSON" "$ROUTE_JSON" << 'PY'
import json, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src) as f:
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
with open(dst, "w") as f:
    json.dump(design, f)
    f.write("\n")
PY
  NP_JSON=$ROUTE_JSON
  NP_XDC=
  FREQ_MHZ=
  NP_LOG=$OUT/nextpnr-route.log
  note "routing $ROUTE_JSON (from $OUT/chip_placed.json) with --no-pack --no-place. The measured delay matrix is not rebuilt (it is built in prePlace). A* uses the tuned formula. The clock target is the target_freq stored at place time. The saved router setting was removed so --router $ROUTER applies."
  run_nextpnr \
    --no-pack \
    --no-place \
    --fasm "$OUT/chip.fasm" \
    --write "$OUT/chip_routed.json" \
    --timing-allow-fail
elif [ "$STAGE" = place ]; then
  if ! netlist_ok "$OUT/chip.json"; then
    note "not starting nextpnr"
    exit 1
  fi
  NP_JSON=$OUT/chip.json
  NP_LOG=$OUT/nextpnr-place.log
  note "placing only. --freq ${FREQ_MHZ} MHz is stored in the placed JSON for a later route. -o delay-matrix caches the table measured during placement."
  run_nextpnr \
    --no-route \
    --write "$OUT/chip_placed.json" \
    --timing-allow-fail \
    -o "delay-matrix=$OUT/delay_matrix.txt"
  if [ ! -f "$OUT/chip_placed.json" ]; then
    note "place finished without writing $OUT/chip_placed.json"
    exit 1
  fi
  note "placed JSON is $OUT/chip_placed.json. Route it with STAGE=route (no bitstream yet)."
else
  if ! netlist_ok "$OUT/chip.json"; then
    note "not starting nextpnr"
    exit 1
  fi
  NP_JSON=$OUT/chip.json
  NP_LOG=$OUT/nextpnr.log
  run_nextpnr \
    --fasm "$OUT/chip.fasm" \
    --write "$OUT/chip_routed.json" \
    --timing-allow-fail
fi
nrc=$TIMED_RC
note "nextpnr wrapper exit ${nrc:-unknown}; log ${NP_LOG:-$OUT/nextpnr.log}"
if [ "${nrc:-1}" -ne 0 ]; then
  exit "$nrc"
fi
